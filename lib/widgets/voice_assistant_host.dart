import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:record/record.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/ai_coach_routine_prompt.dart';
import '../core/router/app_router.dart';
import '../core/subscription/subscription_features.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/exercise_picker_merge.dart';
import '../core/utils/exercise_text_search.dart';
import '../core/utils/muscle_inference.dart';
import '../core/voice/voice_command.dart';
import '../core/voice/voice_ear.dart';
import '../core/voice/voice_exercise_match.dart';
import '../core/voice/voice_lines.dart';
import '../core/voice/voice_tts.dart';
import '../core/voice/voice_mic_gate.dart';
import '../core/voice/voice_wake_phrase.dart';
import '../core/subscription/plan_upgrade.dart';
import '../core/subscription/routine_limit_gate.dart';
import '../l10n/l10n_extensions.dart';
import '../models/exercise.dart';
import '../models/profile.dart';
import '../models/routine.dart';
import '../models/workout.dart';
import '../providers/app_providers.dart';
import '../services/ai_coach_service.dart';
import '../services/exercise_service.dart';
import '../services/voice_action_runner.dart';
import 'voice_floating_button.dart';

enum _VoicePhase { idle, listening, busy }

/// Botón flotante del asistente, solo en Gymrat Pro. El micrófono se abre al
/// tocarlo y se cierra al terminar cada turno.
class VoiceAssistantHost extends ConsumerStatefulWidget {
  const VoiceAssistantHost({super.key});

  @override
  ConsumerState<VoiceAssistantHost> createState() => _VoiceAssistantHostState();
}

class _VoiceAssistantHostState extends ConsumerState<VoiceAssistantHost>
    with WidgetsBindingObserver {
  static const _noSpeechTimeout = Duration(seconds: 7);

  final AudioRecorder _recorder = AudioRecorder();
  final VoiceEar _ear = VoiceEar();
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _player = AudioPlayer();
  late final Future<void> _playerReady = _preparePlayer();
  StreamSubscription<Uint8List>? _mic;
  Timer? _noSpeech;

  _VoicePhase _phase = _VoicePhase.idle;
  int _turn = 0;
  VoicePending? _pending;
  bool _resumed = true;
  Map<String, String>? _maleVoice;
  bool? _maleVoiceEnglish;
  String _title = '';
  String _heard = '';
  bool _visible = false;
  bool _yesNo = false;

  /// El micrófono ya está abierto, pero «Dime» sigue sonando: se descarta ese audio.
  bool _holdMic = false;

  bool get _english {
    final code = ref.read(appLocaleProvider).languageCode;
    return VoiceLines.english(code);
  }

  bool get _allowed {
    final profile = ref.read(profileProvider).valueOrNull;
    final voiceOn = ref.read(voiceAssistantEnabledProvider).valueOrNull ?? false;
    return _resumed &&
        VoiceMicGate.holdCount.value == 0 &&
        (profile?.canUseVoiceAssistant ?? false) &&
        voiceOn;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    VoiceMicGate.holdCount.addListener(_onGate);
    unawaited(_tts.awaitSpeakCompletion(true));
    unawaited(_tts.setSpeechRate(0.46));
    unawaited(_tts.setPitch(0.92));
    unawaited(_tts.setVolume(1));
    unawaited(_playerReady);
  }

  @override
  void dispose() {
    VoiceMicGate.holdCount.removeListener(_onGate);
    WidgetsBinding.instance.removeObserver(this);
    _noSpeech?.cancel();
    unawaited(_closeMic());
    unawaited(_tts.stop());
    unawaited(_player.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // inactive llega con el permiso del micrófono; no corta el turno.
    if (state == AppLifecycleState.inactive) return;
    final resumed = state == AppLifecycleState.resumed;
    if (resumed == _resumed) return;
    _resumed = resumed;
    if (!resumed) _cancelTurn();
    if (mounted) setState(() {});
  }

  void _onGate() {
    if (!mounted) return;
    if (VoiceMicGate.holdCount.value > 0) _cancelTurn();
    setState(() {});
  }

  void _setPhase(_VoicePhase phase) {
    if (_phase == phase) return;
    if (!mounted) {
      _phase = phase;
      return;
    }
    setState(() => _phase = phase);
  }

  void _onButtonTap() {
    switch (_phase) {
      case _VoicePhase.idle:
        unawaited(_startTurn());
      case _VoicePhase.listening:
        unawaited(_stopListening());
      case _VoicePhase.busy:
        _cancelTurn();
    }
  }

  Future<void> _startTurn() async {
    if (!mounted || !_allowed) return;
    final turn = ++_turn;
    _pending = null;
    setState(() {
      _phase = _VoicePhase.listening;
      _visible = false;
      _yesNo = false;
      _heard = '';
    });
    final granted = await _recorder.hasPermission();
    if (!mounted || turn != _turn) return;
    if (!granted) {
      _setPhase(_VoicePhase.idle);
      _tellOnce(VoiceLines.micDenied(_english));
      return;
    }
    // Abrir antes de «Dime»: si el micrófono arranca después, se pierde
    // «hice dropsets» y solo queda el resto de la frase.
    final opened = await _openMic();
    if (!mounted || turn != _turn) {
      await _closeMic();
      return;
    }
    if (!opened) {
      _setPhase(_VoicePhase.idle);
      _tellOnce(VoiceLines.micUnavailable(_english));
      return;
    }
    _holdMic = true;
    await _playAck();
    if (!mounted || turn != _turn || !_allowed) {
      if (turn == _turn) {
        _holdMic = false;
        await _closeMic();
      }
      return;
    }
    _holdMic = false;
    _armEar(turn);
  }

  /// Abre el micrófono para una toma. También se usa para el sí/no.
  Future<void> _listen(int turn) async {
    _setPhase(_VoicePhase.listening);
    final opened = await _openMic();
    if (!mounted || turn != _turn) {
      await _closeMic();
      return;
    }
    if (!opened) {
      _pending = null;
      setState(() {
        _phase = _VoicePhase.idle;
        _visible = false;
      });
      _tellOnce(VoiceLines.micUnavailable(_english));
      return;
    }
    _armEar(turn);
  }

  void _armEar(int turn) {
    _ear.begin();
    _noSpeech?.cancel();
    _noSpeech = Timer(_noSpeechTimeout, () {
      if (turn != _turn || _phase != _VoicePhase.listening) return;
      if (_ear.heardSpeech) return;
      unawaited(_takeDone(null, timedOut: true));
    });
  }

  Future<bool> _openMic() async {
    await _closeMic();
    try {
      final stream = await _recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 16000,
          numChannels: 1,
          // El cancelador de eco y la ganancia automática se comen la primera
          // palabra justo después de que suena «Dime».
          echoCancel: false,
          noiseSuppress: false,
          autoGain: false,
          audioInterruption: AudioInterruptionMode.none,
        ),
      );
      _mic = stream.listen(
        _onPcm,
        onError: (_) => unawaited(_stopListening()),
        onDone: () => unawaited(_stopListening()),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _closeMic() async {
    final mic = _mic;
    _mic = null;
    await mic?.cancel();
    try {
      if (await _recorder.isRecording()) await _recorder.stop();
    } catch (_) {}
  }

  void _onPcm(Uint8List chunk) {
    if (_holdMic || _phase != _VoicePhase.listening || !_ear.listening) return;
    final pcm = _ear.add(chunk);
    if (pcm != null) {
      unawaited(_takeDone(pcm));
    } else if (!_ear.listening) {
      unawaited(_takeDone(null, timedOut: true));
    }
  }

  /// Segundo toque: cierra la toma con lo que alcanzó a oír.
  Future<void> _stopListening() async {
    if (_phase != _VoicePhase.listening) return;
    await _takeDone(_ear.finish());
  }

  Future<void> _takeDone(Uint8List? pcm, {bool timedOut = false}) async {
    if (_phase != _VoicePhase.listening) return;
    final turn = _turn;
    _noSpeech?.cancel();
    _ear.cancel();
    _setPhase(_VoicePhase.busy);
    await _closeMic();
    if (!mounted || turn != _turn) return;

    if (pcm == null) {
      _pending = null;
      if (timedOut) {
        await _finishTurn(VoiceLines.notHeard(_english), quiet: true);
      } else {
        _cancelTurn();
      }
      return;
    }

    String words;
    try {
      words = (await ref.read(aiCoachServiceProvider).transcribeUtterance(
                audioBytes: pcm16ToWav(pcm),
                profile: ref.read(profileProvider).valueOrNull,
              ))
              ?.trim() ??
          '';
    } catch (_) {
      words = '';
    }
    if (!mounted || turn != _turn) return;
    final command = VoiceWakePhrase.strip(words) ?? words;
    if (command.trim().isEmpty) {
      await _finishTurn(VoiceLines.didNotCatch(_english));
      return;
    }
    setState(() => _heard = words);
    await _guard(turn, () async {
      if (_pending != null) {
        final understood = await _understand(command, confirming: true);
        if (!mounted || turn != _turn) return;
        await _apply(understood.intent);
        return;
      }
      await _handleSpoken(command);
    });
  }

  /// Si una acción falla, el botón no se queda girando.
  Future<void> _guard(int turn, Future<void> Function() body) async {
    try {
      await body();
    } catch (_) {
      if (!mounted || turn != _turn) return;
      await _finishTurn(VoiceLines.failed(_english));
    }
  }

  /// Corta lo que esté pasando: toma, lectura en voz alta o tarjeta.
  void _cancelTurn() {
    _turn++;
    _pending = null;
    _holdMic = false;
    _noSpeech?.cancel();
    _ear.cancel();
    unawaited(_closeMic());
    unawaited(_tts.stop());
    unawaited(_player.stop());
    if (!mounted) {
      _phase = _VoicePhase.idle;
      _visible = false;
      return;
    }
    setState(() {
      _phase = _VoicePhase.idle;
      _visible = false;
      _yesNo = false;
      _heard = '';
    });
  }

  void _endTurn() {
    _pending = null;
    _setPhase(_VoicePhase.idle);
  }

  bool _onActiveWorkout() {
    final path = ref.read(routerProvider).state.uri.path;
    return path == '/workout/active' || path.startsWith('/workout/active/');
  }

  Future<Workout?> _liveWorkout() async {
    try {
      final loaded = await ref.read(activeWorkoutProvider.future);
      if (loaded != null) return loaded;
    } catch (_) {}
    final cached = ref.read(activeWorkoutProvider).valueOrNull;
    if (cached != null) return cached;
    if (!_onActiveWorkout()) return null;
    try {
      return await ref.read(workoutServiceProvider).getActiveWorkout();
    } catch (_) {
      return null;
    }
  }

  /// «Pecho superior» durante el entreno es un ejercicio, no una rutina.
  bool _namesOneExercise(String text) {
    final normalized = ExerciseTextSearch.normalize(text);
    if (normalized.isEmpty) return false;
    if (RegExp(r'^(como|how|why|por que|porque|que |cual |cuanto |what |which )')
        .hasMatch(normalized)) {
      return false;
    }
    final muscles = AiCoachService.parseTargetMuscles(text)
        .where(AppConstants.muscleGroups.contains)
        .toList();
    return muscles.length == 1 && normalized.split(' ').length <= 8;
  }

  Future<void> _handleSpoken(String words) async {
    final text = words.trim();
    if (text.isEmpty) {
      await _finishTurn(VoiceLines.didNotCatch(_english));
      return;
    }
    final turn = _turn;
    final understood = await _understand(text, confirming: false);
    if (!mounted || turn != _turn) return;
    await _dispatch(text, understood);
  }

  Future<VoiceUnderstanding> _understand(
    String words, {
    required bool confirming,
  }) async {
    try {
      final read = await ref.read(aiCoachServiceProvider).interpretVoiceUtterance(
            utterance: words,
            profile: ref.read(profileProvider).valueOrNull,
            inWorkout: _onActiveWorkout() ||
                ref.read(activeWorkoutProvider).valueOrNull != null,
            confirming: confirming,
            languageCode: ref.read(appLocaleProvider).languageCode,
          );
      if (read != null) return read.tunedToSpeech(words);
    } catch (_) {}
    final local = VoiceUnderstanding.local(words, confirming: confirming);
    final inWorkout = _onActiveWorkout() ||
        ref.read(activeWorkoutProvider).valueOrNull != null;
    if (local.askCoach &&
        inWorkout &&
        !voiceAsksForNewRoutine(words) &&
        _namesOneExercise(words)) {
      final query = voiceExerciseQuery(words);
      if (query.isNotEmpty) {
        return VoiceUnderstanding(VoiceAddExercise(query)).tunedToSpeech(words);
      }
    }
    return local.tunedToSpeech(words);
  }

  Future<void> _dispatch(String text, VoiceUnderstanding read) async {
    final intent = read.intent;
    if (intent is VoiceAddSets || intent is VoiceRemoveLastSet) {
      final count = intent is VoiceAddSets ? intent.count : (intent as VoiceRemoveLastSet).count;
      final say = await VoiceActionRunner(ref).adjustSets(
        english: _english,
        add: intent is VoiceAddSets,
        count: count,
        setType: intent is VoiceAddSets ? intent.setType : 'normal',
      );
      await _finishTurn(say);
      return;
    }
    if (intent is VoiceLogSets) {
      final say = await VoiceActionRunner(ref).logSpokenSets(
        english: _english,
        setType: intent.setType,
        entries: intent.entries,
      );
      await _finishTurn(say);
      return;
    }
    if (intent is VoiceLogSet) {
      final say = await VoiceActionRunner(ref).logFocusedSet(
        english: _english,
        weight: intent.weight,
        reps: intent.reps,
        unit: intent.unit,
      );
      await _finishTurn(say);
      return;
    }
    if (intent is VoiceSetRest) {
      final say = await VoiceActionRunner(ref).setRest(
        english: _english,
        seconds: intent.seconds,
      );
      await _finishTurn(say);
      return;
    }
    if (intent is VoiceAddExercise) {
      final workout = await _liveWorkout();
      if (workout == null) {
        await _finishTurn(VoiceLines.noWorkout(_english));
        return;
      }
      await _addSpokenExercise(intent.query, workout);
      return;
    }
    if (read.createRoutine) {
      await _offerRoutine(text);
      return;
    }
    if (intent is VoiceAskDay ||
        intent is VoiceAskWorkout ||
        intent is VoiceAskRecord) {
      await _apply(intent);
      return;
    }
    if (voiceCommandIsAction(intent)) {
      await _apply(intent);
      return;
    }
    await _answerWithCoach(text);
  }

  Future<void> _addSpokenExercise(String text, Workout workout) async {
    final query = voiceExerciseQuery(text);
    final muscles = AiCoachService.parseTargetMuscles(text)
        .where(AppConstants.muscleGroups.contains)
        .toList();
    final muscle = muscles.length == 1 ? muscles.first : null;
    final catalog = await _exercisesForVoice(query, muscle);
    final best = VoiceExerciseMatch.bestMatch(
      catalog,
      query,
      inMuscle: muscle == null
          ? null
          : (exercise) => MuscleInference.matchesMuscleGroup(
                exercise: exercise,
                muscleGroup: muscle,
              ),
    );
    if (best == null) {
      await _finishTurn(VoiceLines.couldNotAdd(_english));
      return;
    }
    final already = workout.exercises.any(
      (item) => item.exerciseId == best.exercise.id,
    );
    if (already) {
      await _finishTurn(
        _english
            ? '${best.spokenName} is already in this workout.'
            : '${best.spokenName} ya está en este entrenamiento.',
      );
      return;
    }
    await _commitExercise(workout, best.exercise, best.spokenName);
  }

  Future<void> _commitExercise(
    Workout workout,
    Exercise exercise,
    String spokenName,
  ) async {
    await ref.read(workoutServiceProvider).addExerciseToWorkout(
          workout.id,
          exerciseId: exercise.id,
          exerciseName: exercise.name,
          imageUrl: exercise.imageUrl,
          loggingType: exercise.loggingType,
        );
    ref.invalidate(activeWorkoutProvider);
    await _finishTurn(VoiceLines.added(_english, spokenName));
  }

  Future<void> _offerRoutine(String text) async {
    final turn = _turn;
    if (!mounted) return;
    final thinking = VoiceLines.thinking(_english);
    setState(() {
      _visible = true;
      _title = thinking;
      _heard = '';
      _yesNo = false;
    });
    final thinkingSpeech = _speak(thinking);
    Routine? routine;
    try {
      routine = await _generateRoutine(text);
    } catch (_) {
      routine = null;
    }
    await thinkingSpeech;
    if (!mounted || turn != _turn) return;
    if (routine == null || routine.exercises.length < 2) {
      final equipment = AiCoachRoutinePrompt.parseAvailableEquipment(text);
      final muscles = AiCoachService.parseTargetMuscles(text);
      final say = equipment.isNotEmpty || muscles.isNotEmpty
          ? (_english
              ? "I couldn't find enough exercises for that muscle and equipment."
              : 'No encontré suficientes ejercicios para ese músculo y ese equipo.')
          : context.l10n.coachRoutineFailed;
      await _finishTurn(say);
      return;
    }
    await _showRoutine(routine);
  }

  Future<Routine?> _generateRoutine(String text) async {
    final profile = await ref.read(profileProvider.future);
    final lang = ref.read(preferredLanguageProvider);
    final exerciseService = ref.read(exerciseServiceProvider);
    exerciseService.configure(language: lang);
    final muscles = AiCoachService.resolveTargetMuscles(
      currentMessage: text,
      history: const [],
    );
    final catalog = await _catalogForRoutine(exerciseService, text, muscles);
    final workouts = await ref.read(workoutsProvider.future);
    final routines = await ref.read(routinesProvider.future);
    final bodyMetrics = await ref.read(bodyMetricSnapshotsProvider.future);
    final weeklyStats = await ref.read(workoutWeeklyStatsProvider.future);
    final personalRecords = await ref.read(personalRecordsProvider.future);
    final nutrition = await ref.read(coachNutritionServiceProvider).load(
          profile: profile,
          bodyMetrics: bodyMetrics,
        );
    final routineLimit = await ref.read(routineLimitStatusProvider.future);
    return ref.read(aiCoachServiceProvider).generateRoutineFromMessage(
          userMessage: text,
          catalog: catalog,
          profile: profile,
          recentWorkouts: workouts,
          routines: routines,
          bodyMetrics: bodyMetrics,
          weeklyStats: weeklyStats,
          personalRecords: personalRecords,
          languageCode: ref.read(appLocaleProvider).languageCode,
          nutrition: nutrition,
          routineLimit: routineLimit,
        );
  }

  Future<void> _showRoutine(Routine routine) async {
    if (!mounted) return;
    final turn = _turn;
    setState(() => _visible = false);
    ref.read(pendingVoiceRoutineProvider.notifier).state = routine;
    ref.read(routerProvider).push('/routines/new?voice=1', extra: routine);
    await _speak(VoiceLines.routineReady(_english, routine.name));
    if (turn == _turn) _endTurn();
  }

  Future<List<Exercise>> _catalogForRoutine(
    ExerciseService exerciseService,
    String text,
    List<String> muscles,
  ) async {
    List<Exercise> base;
    try {
      base = await exerciseService.fetchAiCoachCatalog(targetMuscles: muscles);
    } catch (_) {
      base = ref.read(exercisesProvider).valueOrNull ?? const <Exercise>[];
    }
    final equipment = AiCoachRoutinePrompt.parseAvailableEquipment(text);
    if (equipment.isEmpty) return base;
    final gear = equipment.map(AiCoachRoutinePrompt.equipmentLabel).join(' ');
    final queries = <String>{
      if (muscles.isEmpty) ...VoiceExerciseMatch.cloudQueries(gear),
      for (final muscle in muscles)
        ...VoiceExerciseMatch.cloudQueries('$gear $muscle', muscleGroup: muscle),
    };
    final pages = await Future.wait(queries.map((item) async {
      try {
        return await exerciseService.searchCloudExercises(item, limit: 40);
      } catch (_) {
        return const <Exercise>[];
      }
    }));
    return mergeBundledAndCloudExercises(
      bundled: base,
      cloud: [for (final page in pages) ...page],
    );
  }

  Future<List<Exercise>> _exercisesForVoice(String query, String? muscle) async {
    final bundled = ref.read(exercisesProvider).valueOrNull ??
        await ref.read(exercisesProvider.future) ??
        const <Exercise>[];
    final service = ref.read(exerciseServiceProvider);
    service.configure(language: ref.read(preferredLanguageProvider));
    final queries = VoiceExerciseMatch.cloudQueries(query, muscleGroup: muscle);
    final pages = await Future.wait(queries.map((item) async {
      try {
        return await service.searchCloudExercises(item, limit: 40);
      } catch (_) {
        return const <Exercise>[];
      }
    }));
    return mergeBundledAndCloudExercises(
      bundled: bundled,
      cloud: [for (final page in pages) ...page],
    );
  }

  Future<void> _answerWithCoach(String words) async {
    final turn = _turn;
    if (!mounted) return;
    final thinking = VoiceLines.thinking(_english);
    setState(() {
      _visible = true;
      _title = thinking;
      _heard = '';
      _yesNo = false;
    });
    final thinkingSpeech = _speak(thinking);

    final clipped = words.length > AiCoachService.maxUserMessageLength
        ? words.substring(0, AiCoachService.maxUserMessageLength)
        : words;
    String answer;
    try {
      answer = await _coachAnswer(clipped);
    } catch (_) {
      answer = VoiceLines.didNotCatch(_english);
    }
    await thinkingSpeech;
    if (!mounted || turn != _turn) return;
    final failedLine = context.l10n.coachRoutineFailed;
    final inWorkout = ref.read(activeWorkoutProvider).valueOrNull != null ||
        _onActiveWorkout();
    final writtenRoutine = !inWorkout &&
        (AiCoachService.containsRoutineJson(answer) ||
            AiCoachService.looksLikeWrittenRoutine(answer) ||
            AiCoachService.voiceShouldBuildRoutine(words));
    if (writtenRoutine) {
      Routine? parsed;
      if (AiCoachService.containsRoutineJson(answer)) {
        parsed = await _routineFromCoachText(answer, words);
      }
      if (parsed == null || parsed.exercises.length < 2) {
        parsed = await _generateRoutine(words);
      }
      if (parsed != null && parsed.exercises.length >= 2) {
        await _showRoutine(parsed);
        return;
      }
      final equipment = AiCoachRoutinePrompt.parseAvailableEquipment(words);
      final muscles = AiCoachService.parseTargetMuscles(words);
      final say = equipment.isNotEmpty || muscles.isNotEmpty
          ? (_english
              ? "I couldn't find enough exercises for that muscle and equipment."
              : 'No encontré suficientes ejercicios para ese músculo y ese equipo.')
          : failedLine;
      await _finishTurn(say);
      return;
    }
    final spoken = _plainCoachText(answer);
    setState(() {
      _visible = true;
      _title = spoken;
      _heard = '';
      _yesNo = false;
    });
    await _speak(spoken);
    if (!mounted || turn != _turn) return;
    _endTurn();
  }

  Future<Routine?> _routineFromCoachText(String answer, String request) async {
    final lang = ref.read(preferredLanguageProvider);
    final exerciseService = ref.read(exerciseServiceProvider);
    exerciseService.configure(language: lang);
    final muscles = AiCoachService.resolveTargetMuscles(
      currentMessage: request,
      history: const [],
    );
    final catalog = await exerciseService.fetchAiCoachCatalog(
      targetMuscles: muscles,
    );
    return ref.read(aiCoachServiceProvider).tryParseRoutineFromResponse(
          answer,
          targetMuscles: muscles,
          profile: ref.read(profileProvider).valueOrNull,
          catalog: catalog,
        );
  }

  Future<String> _coachAnswer(String words) async {
    if (!mounted) return VoiceLines.didNotCatch(_english);
    final l10n = context.l10n;
    final profile = await ref.read(profileProvider.future);
    final usage = ref.read(coachUsageServiceProvider);
    final profileService = ref.read(profileServiceProvider);
    if (!await usage.canSendMessage(profile, profileService)) {
      final status = await usage.getStatus(profile, profileService);
      return PlanUpgrade.coachMessage(
        l10n,
        profile?.subscriptionTier ?? SubscriptionTier.free,
        status.limit ?? 0,
      );
    }

    final workouts = await ref.read(workoutsProvider.future);
    final routines = await ref.read(routinesProvider.future);
    final bodyMetrics = await ref.read(bodyMetricSnapshotsProvider.future);
    final weeklyStats = await ref.read(workoutWeeklyStatsProvider.future);
    final personalRecords = await ref.read(personalRecordsProvider.future);
    final nutrition = await ref.read(coachNutritionServiceProvider).load(
          profile: profile,
          bodyMetrics: bodyMetrics,
        );
    final routineLimit = await ref.read(routineLimitStatusProvider.future);
    final answer = await ref.read(aiCoachServiceProvider).getRecommendation(
          userMessage: words,
          recentWorkouts: workouts,
          routines: routines,
          profile: profile,
          bodyMetrics: bodyMetrics,
          weeklyStats: weeklyStats,
          personalRecords: personalRecords,
          languageCode: ref.read(appLocaleProvider).languageCode,
          nutrition: nutrition,
          routineLimit: routineLimit,
        );
    await usage.recordMessage();
    ref.invalidate(coachUsageStatusProvider);
    final trimmed = answer.trim();
    if (trimmed.isEmpty) return VoiceLines.didNotCatch(_english);
    return trimmed;
  }

  String _plainCoachText(String text) {
    return text
        .replaceAll(RegExp(r'[*_`#]'), '')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  Future<void> _apply(VoiceIntent intent) async {
    final english = _english;
    final turn = _turn;
    if (_pending != null) {
      if (intent is VoiceConfirmYes) {
        final pending = _pending!;
        _pending = null;
        final say = await VoiceActionRunner(ref).confirm(pending, english: english);
        if (!mounted || turn != _turn) return;
        await _finishTurn(say);
        return;
      }
      if (intent is VoiceConfirmNo) {
        _pending = null;
        await _finishTurn(VoiceLines.cancelled(english));
        return;
      }
      setState(() => _title = VoiceLines.sayYesOrNo(english));
      await _speak(VoiceLines.sayYesOrNo(english));
      if (!mounted || turn != _turn || !_allowed) return;
      await _listen(turn);
      return;
    }

    final proposal = await VoiceActionRunner(ref).propose(intent, english: english);
    if (!mounted || turn != _turn) return;
    _pending = proposal.pending;
    setState(() {
      _visible = true;
      _title = proposal.say;
      _yesNo = proposal.pending != null;
    });
    await _speak(proposal.say);
    if (!mounted || turn != _turn || !_allowed) return;
    if (proposal.pending != null) {
      await _listen(turn);
      return;
    }
    await _finishTurn(proposal.say, alreadySpoken: true);
  }

  Future<void> _finishTurn(
    String say, {
    bool alreadySpoken = false,
    bool quiet = false,
  }) async {
    final turn = _turn;
    _pending = null;
    if (!mounted) return;
    setState(() {
      _visible = true;
      _title = say;
      _yesNo = false;
    });
    if (!alreadySpoken && !quiet) await _speak(say);
    if (!mounted || turn != _turn) return;
    _endTurn();
    await Future<void>.delayed(
      Duration(milliseconds: quiet ? 1600 : 900),
    );
    if (!mounted || turn != _turn) return;
    setState(() => _visible = false);
  }

  Future<void> _preparePlayer() async {
    await _player.setVolume(1);
    await _player.setAudioContext(
      AudioContext(
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playback,
          options: {AVAudioSessionOptions.mixWithOthers},
        ),
        android: const AudioContextAndroid(
          contentType: AndroidContentType.speech,
          usageType: AndroidUsageType.media,
          audioFocus: AndroidAudioFocus.gainTransientMayDuck,
        ),
      ),
    );
  }

  Future<void> _playAck() async {
    final turn = _turn;
    try {
      await _playerReady;
      await _player.stop();
      final done = _player.onPlayerComplete.first;
      await _player.play(
        AssetSource(_english ? 'sounds/voice_tell_me.mp3' : 'sounds/voice_dime.mp3'),
      );
      await done.timeout(const Duration(seconds: 3));
    } catch (_) {
      if (turn == _turn) await _speak(VoiceLines.ack(_english));
    }
    await Future<void>.delayed(const Duration(milliseconds: 120));
  }

  Future<void> _speak(String text) async {
    final spoken = text.trim();
    if (spoken.isEmpty) return;
    try {
      await _preferMaleVoice();
      await _tts.stop();
      await _tts.speak(spoken);
    } catch (_) {}
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  Future<void> _preferMaleVoice() async {
    final english = _english;
    if (_maleVoice != null && _maleVoiceEnglish == english) {
      final stuck = await _applyMaleVoice(_maleVoice!);
      if (stuck) return;
      _maleVoice = null;
    }

    var voices = await _readVoices();
    var males = VoiceTts.maleVoices(voices, english: english);
    if (males.isEmpty && await _useGoogleEngine()) {
      voices = await _readVoices();
      males = VoiceTts.maleVoices(voices, english: english);
    }
    for (final voice in males) {
      if (await _applyMaleVoice(voice)) {
        _maleVoice = voice;
        _maleVoiceEnglish = english;
        return;
      }
    }
    await _tts.setPitch(0.85);
    await _tts.setSpeechRate(0.46);
    await _tts.setVolume(1);
  }

  Future<List<Map<dynamic, dynamic>>> _readVoices() async {
    try {
      final raw = await _tts.getVoices;
      if (raw is! List) return const [];
      return [for (final item in raw) if (item is Map) item];
    } catch (_) {
      return const [];
    }
  }

  Future<bool> _useGoogleEngine() async {
    try {
      const google = 'com.google.android.tts';
      final engines = await _tts.getEngines;
      if (engines is! List || !engines.any((item) => '$item' == google)) return false;
      final current = await _tts.getDefaultEngine;
      if (current == google) return false;
      final result = await _tts.setEngine(google);
      return result == 1 || result == true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _applyMaleVoice(Map<String, String> voice) async {
    final locale = voice['locale'] ?? '';
    final name = voice['name'] ?? '';
    if (locale.isEmpty || name.isEmpty) return false;
    try {
      await _tts.setLanguage(locale);
      final applied = await _tts.setVoice({'name': name, 'locale': locale});
      await _tts.setPitch(0.88);
      await _tts.setSpeechRate(0.46);
      await _tts.setVolume(1);
      return applied == 1 || applied == true;
    } catch (_) {
      return false;
    }
  }

  void _tellOnce(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _onYes() => unawaited(_answerFromCard(const VoiceConfirmYes()));

  void _onNo() => unawaited(_answerFromCard(const VoiceConfirmNo()));

  Future<void> _answerFromCard(VoiceIntent answer) async {
    if (_pending == null) return;
    _noSpeech?.cancel();
    _ear.cancel();
    _setPhase(_VoicePhase.busy);
    await _closeMic();
    if (!mounted) return;
    await _guard(_turn, () => _apply(answer));
  }

  @override
  Widget build(BuildContext context) {
    final voiceOn = ref.watch(voiceAssistantEnabledProvider).valueOrNull ?? false;
    final canUse =
        ref.watch(profileProvider).valueOrNull?.canUseVoiceAssistant ?? false;
    ref.listen(profileProvider, (previous, next) {
      if (!next.hasValue) return;
      if (!(next.valueOrNull?.canUseVoiceAssistant ?? false)) _cancelTurn();
    });
    ref.listen(voiceAssistantEnabledProvider, (previous, next) {
      if (next.hasValue && !next.requireValue) _cancelTurn();
    });

    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final showButton = voiceOn &&
        canUse &&
        _resumed &&
        VoiceMicGate.holdCount.value == 0 &&
        (!typing || _phase != _VoicePhase.idle);
    if (!_visible && !showButton) return const SizedBox.shrink();

    return Stack(
      fit: StackFit.expand,
      children: [
        if (_visible) ..._card(context),
        if (showButton)
          VoiceFloatingButton(
            label: context.l10n.voiceAssistant,
            mode: switch (_phase) {
              _VoicePhase.idle => VoiceButtonMode.idle,
              _VoicePhase.listening => VoiceButtonMode.listening,
              _VoicePhase.busy => VoiceButtonMode.working,
            },
            onTap: _onButtonTap,
          ),
      ],
    );
  }

  List<Widget> _card(BuildContext context) {
    return [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _cancelTurn,
          ),
        ),
        Positioned(
          top: MediaQuery.paddingOf(context).top + 8,
          left: 16,
          right: 16,
          child: Material(
            color: AppColors.card,
            elevation: 6,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cobalt),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * 0.45,
                    ),
                    child: SingleChildScrollView(
                      child: Text(
                        _title,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  if (_heard.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      _heard,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                    ),
                  ],
                  if (_yesNo)
                    Row(
                      children: [
                        TextButton(
                          onPressed: _onYes,
                          child: Text(_english ? 'Yes' : 'Sí'),
                        ),
                        TextButton(
                          onPressed: _onNo,
                          child: const Text('No'),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
    ];
  }
}
