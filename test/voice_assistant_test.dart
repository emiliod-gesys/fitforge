import 'package:fitforge/core/subscription/subscription_features.dart';
import 'dart:typed_data';

import 'package:fitforge/core/voice/voice_command.dart';
import 'package:fitforge/core/voice/voice_ear.dart';
import 'package:fitforge/core/voice/voice_exercise_match.dart';
import 'package:fitforge/core/voice/voice_set_plan.dart';
import 'package:fitforge/core/voice/voice_tts.dart';
import 'package:fitforge/core/voice/voice_wake_phrase.dart';
import 'package:fitforge/models/exercise.dart';
import 'package:fitforge/models/profile.dart';
import 'package:fitforge/models/workout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reading voice is always male', () {
    final voices = [
      {'name': 'es-mx-x-sfb-local', 'locale': 'es-MX', 'network_required': '0'},
      {'name': 'es-es-x-eef-local', 'locale': 'es-ES', 'gender': 'female'},
      {'name': 'es-us-x-esc-local', 'locale': 'es-US', 'network_required': '0'},
      {'name': 'es-es-x-eed-network', 'locale': 'es-ES', 'network_required': '1'},
      {'name': 'en-us-x-sfg-local', 'locale': 'en-US', 'features': 'female'},
      {'name': 'en-us-x-iom-local', 'locale': 'en-US', 'gender': 'male'},
      {'name': 'en-US-GuyNeural', 'locale': 'en-US', 'network_required': '1'},
    ];

    final spanish = VoiceTts.maleVoices(voices, english: false);
    expect(spanish.map((voice) => voice['name']), [
      'es-us-x-esc-local',
      'es-es-x-eed-network',
    ]);

    final english = VoiceTts.maleVoices(voices, english: true);
    expect(english.first['name'], 'en-US-GuyNeural');
    expect(english.map((voice) => voice['name']), isNot(contains('en-us-x-sfg-local')));

    expect(
      VoiceTts.maleVoices(
        [
          {'name': 'es-mx-x-sfb-local', 'locale': 'es-MX'},
        ],
        english: false,
      ),
      isEmpty,
    );
  });

  test('wake phrase accepts pronunciation variants', () {
    expect(VoiceWakePhrase.strip('Hey Forgen'), '');
    expect(VoiceWakePhrase.strip('hey forjen'), '');
    expect(VoiceWakePhrase.strip('ey foryen'), '');
    expect(VoiceWakePhrase.strip('forguen'), '');
    expect(VoiceWakePhrase.strip('Hey Forgen agrega press'), 'agrega press');
    expect(VoiceWakePhrase.strip('agrega forgen'), isNull);
    expect(VoiceWakePhrase.strip('forget it'), isNull);
  });

  test('add exercise command keeps the muscle and equipment', () {
    final intent = parseVoiceCommand(
      'Agrega un ejercicio para pecho superior con mancuernas',
      confirming: false,
    );
    expect(intent, isA<VoiceAddExercise>());
    expect(
      (intent as VoiceAddExercise).query,
      'pecho superior con mancuernas',
    );
  });

  test('log, day, record and confirmation commands', () {
    final log = parseVoiceCommand('anota 80 kilos por 8', confirming: false);
    expect(log, isA<VoiceLogSet>());
    final logged = log as VoiceLogSet;
    expect(logged.weight, 80);
    expect(logged.reps, 8);
    expect(logged.unit, 'kg');

    expect(
      parseVoiceCommand('cómo voy de proteína', confirming: false),
      isA<VoiceAskDay>(),
    );
    expect(
      parseVoiceCommand('cuál es mi récord de press banca', confirming: false),
      isA<VoiceAskRecord>(),
    );
    expect(
      parseVoiceCommand('quita la última serie', confirming: false),
      isA<VoiceRemoveLastSet>(),
    );
    expect(
      (parseVoiceCommand('quita dos series', confirming: false) as VoiceRemoveLastSet)
          .count,
      2,
    );
    final addedSets = parseVoiceCommand('agrega una serie', confirming: false);
    expect(addedSets, isA<VoiceAddSets>());
    expect((addedSets as VoiceAddSets).count, 1);
    expect(
      (parseVoiceCommand('añade 3 series', confirming: false) as VoiceAddSets)
          .count,
      3,
    );
    expect(parseVoiceCommand('otra serie', confirming: false), isA<VoiceAddSets>());
    expect(parseVoiceCommand('add two sets', confirming: false), isA<VoiceAddSets>());
    expect(
      (parseVoiceCommand('remove a set', confirming: false) as VoiceRemoveLastSet)
          .count,
      1,
    );
    final pounds = parseVoiceCommand(
      'registra una serie, 60lb y 12 reps',
      confirming: false,
    );
    expect(pounds, isA<VoiceLogSet>());
    final spokenSet = pounds as VoiceLogSet;
    expect(spokenSet.weight, 60);
    expect(spokenSet.reps, 12);
    expect(spokenSet.unit, 'lb');
    expect(
      parseVoiceCommand('12 repeticiones con 60 libras', confirming: false),
      isA<VoiceLogSet>(),
    );
    expect(
      (parseVoiceCommand('descanso de 90 segundos', confirming: false) as VoiceSetRest)
          .seconds,
      90,
    );
    expect(
      (parseVoiceCommand('pon el descanso en 2 minutos', confirming: false)
              as VoiceSetRest)
          .seconds,
      120,
    );
    expect(voiceWantsExerciseAdded('agrega una serie'), isFalse);
    expect(voiceWantsExerciseAdded('agrega biceps con mancuernas'), isTrue);
    expect(parseVoiceCommand('sí', confirming: true), isA<VoiceConfirmYes>());
    expect(parseVoiceCommand('no', confirming: true), isA<VoiceConfirmNo>());
  });

  test('upper chest with dumbbells ranks the incline press first', () {
    final incline = _exercise(
      'Dumbbell Incline Bench Press',
      equipment: const ['Dumbbell'],
      muscles: const ['Chest'],
      aliases: const ['press inclinado con mancuernas'],
    );
    final flat = _exercise(
      'Dumbbell Bench Press',
      equipment: const ['Dumbbell'],
      muscles: const ['Chest'],
    );
    final barbell = _exercise(
      'Barbell Bench Press',
      equipment: const ['Barbell'],
      muscles: const ['Chest'],
    );

    final best = VoiceExerciseMatch.best(
      [barbell, flat, incline],
      'pecho superior con mancuernas',
    );
    expect(best?.exercise.name, incline.name);
    expect(best?.spokenName, 'press inclinado con mancuernas');
  });

  test('biceps with dumbbells keeps only that muscle and gear', () {
    final curl = _exercise(
      'Dumbbell Curl',
      equipment: const ['Dumbbell'],
      muscles: const ['Biceps'],
      aliases: const ['curl con mancuernas'],
    );
    final hammer = _exercise(
      'Dumbbell Hammer Curl',
      equipment: const ['Dumbbell'],
      muscles: const ['Biceps'],
      aliases: const ['curl martillo'],
    );
    final barbell = _exercise(
      'Barbell Curl',
      equipment: const ['Barbell'],
      muscles: const ['Biceps'],
    );
    final bench = _exercise(
      'Dumbbell Bench Press',
      equipment: const ['Dumbbell'],
      muscles: const ['Chest'],
    );
    bool biceps(Exercise exercise) {
      return exercise.muscles.any((muscle) => muscle.toLowerCase().contains('bicep'));
    }

    final broad = VoiceExerciseMatch.specificMatches(
      [curl, hammer, barbell, bench],
      'biceps mancuernas',
      inMuscle: biceps,
    );
    expect(broad.map((exercise) => exercise.name), [
      'Dumbbell Curl',
      'Dumbbell Hammer Curl',
    ]);

    final hammerOnly = VoiceExerciseMatch.specificMatches(
      [curl, hammer, barbell, bench],
      'martillo biceps mancuernas',
      inMuscle: biceps,
    );
    expect(hammerOnly.map((exercise) => exercise.name), ['Dumbbell Hammer Curl']);

    final plain = VoiceExerciseMatch.bestMatch(
      [curl, hammer, barbell, bench],
      'biceps mancuernas',
      inMuscle: biceps,
    );
    expect(plain?.exercise.name, 'Dumbbell Curl');

    final hammerPick = VoiceExerciseMatch.bestMatch(
      [curl, hammer, barbell, bench],
      'martillo biceps mancuernas',
      inMuscle: biceps,
    );
    expect(hammerPick?.exercise.name, 'Dumbbell Hammer Curl');
    expect(
      VoiceExerciseMatch.cloudQueries('biceps mancuernas', muscleGroup: 'Bíceps'),
      contains('dumbbell biceps'),
    );
  });

  test('the ear ignores audio until the button opens a take', () {
    final ear = VoiceEar();
    expect(ear.add(_pcm(const Duration(seconds: 2), 8000)), isNull);
    expect(ear.listening, isFalse);
  });

  test('silence does not produce an utterance', () {
    final ear = VoiceEar()..begin();
    expect(ear.add(Uint8List(3200)), isNull);
    expect(ear.add(_pcm(const Duration(seconds: 2), 0)), isNull);
    expect(ear.finish(), isNull);
  });

  test('a take ends even if the sound never drops', () {
    final ear = VoiceEar(maxTake: const Duration(seconds: 5))..begin();
    expect(ear.add(_pcm(const Duration(milliseconds: 4800), 8000)), isNull);
    expect(ear.add(_pcm(const Duration(milliseconds: 200), 8000)), isNotNull);
    expect(ear.listening, isFalse);
  });

  test('a short pause between numbers does not cut the phrase', () {
    final ear = VoiceEar()..begin();
    expect(ear.add(_pcm(const Duration(milliseconds: 600), 8000)), isNull);
    expect(ear.add(_pcm(const Duration(milliseconds: 800), 0)), isNull);
    expect(ear.add(_pcm(const Duration(milliseconds: 600), 8000)), isNull);
    final phrase = ear.add(_pcm(const Duration(milliseconds: 1400), 0));
    expect(phrase, isNotNull);
    expect(phrase!.length, greaterThan(16000 * 2));
  });

  test('a second tap hands over what was said', () {
    final ear = VoiceEar()..begin();
    expect(ear.add(_pcm(const Duration(milliseconds: 700), 8000)), isNull);
    expect(ear.finish(), isNotNull);
    expect(ear.listening, isFalse);
  });

  test('pcm becomes a wav', () {
    final wav = pcm16ToWav(Uint8List(8));
    expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
    expect(wav.length, 44 + 8);
  });

  test('a biceps dumbbell exercise is an add, a routine is not', () {
    expect(
      voiceWantsExerciseAdded('agrega un ejercicio de biceps con mancuernas'),
      isTrue,
    );
    expect(
      voiceWantsExerciseAdded('add a dumbbell biceps exercise'),
      isTrue,
    );
    expect(voiceWantsExerciseAdded('crea una rutina de biceps'), isFalse);
    expect(
      voiceWantsExerciseAdded('agrega un ejercicio de pecho superior'),
      isTrue,
    );
    expect(
      voiceWantsExerciseAdded(
        'agrega un ejercicio de pecho superior al entrenamiento',
      ),
      isTrue,
    );
    expect(
      voiceAsksForNewRoutine('agrega un ejercicio de pecho superior'),
      isFalse,
    );
    expect(
      voiceAsksForNewRoutine(
        'agrega un ejercicio de pecho superior al entrenamiento',
      ),
      isFalse,
    );
    expect(voiceAsksForNewRoutine('crea una rutina de pecho'), isTrue);
    expect(
      voiceExerciseQuery('agrega un ejercicio de pecho superior al entrenamiento'),
      'pecho superior',
    );
    expect(
      voiceExerciseQuery('agrega un ejercicio de biceps con mancuernas'),
      'biceps mancuernas',
    );
  });

  test('adding and logging are actions, questions are not', () {
    expect(
      voiceCommandIsAction(
        parseVoiceCommand('agrega press inclinado', confirming: false),
      ),
      isTrue,
    );
    expect(
      voiceCommandIsAction(
        parseVoiceCommand('como voy de proteina', confirming: false),
      ),
      isFalse,
    );
  });

  test('voice assistant is Gymrat Pro only', () {
    UserProfile profile(SubscriptionTier tier, {bool hasKey = false}) {
      return UserProfile(
        id: 'u',
        createdAt: DateTime.utc(2026, 1, 1),
        subscriptionTier: tier,
        aiProvider: hasKey ? AiProvider.openai : AiProvider.none,
        hasAiKey: hasKey,
      );
    }

    expect(profile(SubscriptionTier.gymratPro).canUseVoiceAssistant, isTrue);
    expect(profile(SubscriptionTier.gymrat).canUseVoiceAssistant, isFalse);
    expect(
      profile(SubscriptionTier.free, hasKey: true).canUseVoiceAssistant,
      isFalse,
    );
    expect(
      profile(SubscriptionTier.free, hasKey: true).canUseFoodPhotoAi,
      isTrue,
    );
  });

  test('gpt-4o elige agregar, anotar o informar', () {
    final add = VoiceUnderstanding.fromModel({
      'intent': 'add_exercise',
      'query': 'press de banca con barra',
    });
    expect(add?.intent, isA<VoiceAddExercise>());
    expect((add!.intent as VoiceAddExercise).query, 'press de banca con barra');

    final logged = VoiceUnderstanding.fromModel({
      'intent': 'log_set',
      'weight': 80,
      'reps': 8,
      'unit': 'kg',
    });
    final set = logged!.intent as VoiceLogSet;
    expect(set.weight, 80);
    expect(set.reps, 8);
    expect(set.unit, 'kg');

    final day = VoiceUnderstanding.fromModel({'intent': 'ask_day'});
    expect(day?.intent, isA<VoiceAskDay>());

    final routine = VoiceUnderstanding.fromModel({'intent': 'create_routine'});
    expect(routine?.createRoutine, isTrue);

    final info = VoiceUnderstanding.fromModel({'intent': 'answer'});
    expect(info?.askCoach, isTrue);

    expect(VoiceUnderstanding.fromModel({'intent': 'log_set', 'reps': 8}), isNull);
    expect(VoiceUnderstanding.fromModel({'intent': 'unknown'}), isNull);
  });

  test('varios dropsets llenan los huecos abiertos y crean el resto', () {
    final read = VoiceUnderstanding.fromModel({
      'intent': 'log_sets',
      'set_type': 'dropset',
      'sets': [
        {'reps': 8, 'weight': 150},
        {'reps': 6, 'weight': 100},
        {'reps': 7, 'weight': 80},
      ],
    });
    final batch = read!.intent as VoiceLogSets;
    expect(batch.setType, 'dropset');
    expect(batch.entries.map((entry) => entry.reps).toList(), [8, 6, 7]);

    WorkoutSet slot(int number, WorkoutSetType type, {bool done = false, String? id}) {
      return WorkoutSet(
        id: id ?? 'set-$number',
        setNumber: number,
        reps: 0,
        completed: done,
        setType: type,
      );
    }

    final planned = VoiceSetPlan.apply(
      existing: [
        slot(1, WorkoutSetType.normal, done: true),
        slot(2, WorkoutSetType.dropset, id: 'open-1'),
        slot(3, WorkoutSetType.normal),
        slot(4, WorkoutSetType.dropset, id: 'open-2', done: true),
        slot(5, WorkoutSetType.dropset, id: 'open-3'),
      ],
      type: WorkoutSetType.dropset,
      spoken: const [
        VoicePlannedLoad(weightKg: 150, reps: 8),
        VoicePlannedLoad(weightKg: 100, reps: 6),
        VoicePlannedLoad(weightKg: 80, reps: 7),
      ],
    );

    expect(planned.logged.map((set) => set.id).toList(), ['open-1', 'open-3', '']);
    expect(planned.logged.map((set) => set.reps).toList(), [8, 6, 7]);
    expect(planned.logged.map((set) => set.weight).toList(), [150, 100, 80]);
    expect(planned.logged.every((set) => set.setType == WorkoutSetType.dropset && set.completed), isTrue);
    expect(planned.logged.last.setNumber, 6);
  });

  test('si dijo dropset, no se queda como serie normal', () {
    const said = 'hice dropsets, 8 reps con 150, 6 reps con 100 y 7 reps con 80';
    final missed = VoiceUnderstanding.fromModel({
      'intent': 'log_sets',
      'set_type': 'normal',
      'sets': [
        {'reps': 8, 'weight': 150},
        {'reps': 6, 'weight': 100},
        {'reps': 7, 'weight': 80},
      ],
    })!.tunedToSpeech(said);
    final batch = missed.intent as VoiceLogSets;
    expect(batch.setType, 'dropset');
    expect(batch.entries.map((entry) => entry.weight).toList(), [150, 100, 80]);

    final single = VoiceUnderstanding.fromModel({
      'intent': 'log_set',
      'weight': 150,
      'reps': 8,
    })!.tunedToSpeech(said);
    final recovered = single.intent as VoiceLogSets;
    expect(recovered.setType, 'dropset');
    expect(recovered.entries.map((entry) => entry.reps).toList(), [8, 6, 7]);

    const opening =
        'hice dropsets, la primera con 75lbs 12 reps, la segunda con 55lbs 10 reps';
    final atStart = VoiceUnderstanding.fromModel({
      'intent': 'log_set',
      'weight': 75,
      'reps': 12,
      'unit': 'lb',
    })!.tunedToSpeech(opening);
    final opened = atStart.intent as VoiceLogSets;
    expect(opened.setType, 'dropset');
    expect(opened.entries.map((entry) => entry.weight).toList(), [75, 55]);
    expect(opened.entries.map((entry) => entry.reps).toList(), [12, 10]);
    expect(opened.entries.every((entry) => entry.unit == 'lb'), isTrue);

    expect(voiceSetTypeMention('drop set'), 'dropset');
    expect(voiceSetTypeMention('hice un troset'), 'dropset');
    expect(voiceSetTypeMention('hice un drope set'), 'dropset');
    expect(voiceSetTypeMention('series de calentamiento'), 'warmup');
    expect(voiceSetTypeMention('al fallo'), 'failure');

    const pounds =
        'hice un dropset, primero 150 libras con 8 reps, luego con 100 libras y 6 reps';
    final asNormal = VoiceUnderstanding.fromModel({
      'intent': 'log_sets',
      'set_type': 'normal',
      'sets': [
        {'reps': 8, 'weight': 150, 'unit': 'lb'},
        {'reps': 6, 'weight': 100, 'unit': 'lb'},
      ],
    })!.tunedToSpeech(pounds);
    final drop = asNormal.intent as VoiceLogSets;
    expect(drop.setType, 'dropset');
    expect(drop.entries.map((entry) => entry.weight).toList(), [150, 100]);
    expect(drop.entries.map((entry) => entry.unit).toList(), ['lb', 'lb']);

    const backoff =
        'primero 150 libras con 8 reps, luego con 140 libras y 8 reps';
    final several = VoiceUnderstanding.fromModel({
      'intent': 'log_sets',
      'set_type': 'normal',
      'sets': [
        {'reps': 8, 'weight': 150, 'unit': 'lb'},
        {'reps': 8, 'weight': 140, 'unit': 'lb'},
      ],
    })!.tunedToSpeech(backoff);
    expect((several.intent as VoiceLogSets).setType, 'normal');

    const withRir =
        'primero 150 libras con 8 rir 2, luego con 140 libras y 8 rir 2';
    final veto = VoiceUnderstanding.fromModel({
      'intent': 'log_sets',
      'set_type': 'dropset',
      'sets': [
        {'reps': 8, 'weight': 150, 'unit': 'lb'},
        {'reps': 8, 'weight': 140, 'unit': 'lb'},
      ],
    })!.tunedToSpeech(withRir);
    final normals = veto.intent as VoiceLogSets;
    expect(normals.setType, 'normal');
    expect(normals.entries.every((entry) => entry.rir == 2), isTrue);

    const namedAndRir =
        'hice un dropset, primero 150 libras con 8 rir 2, luego con 100 libras y 6';
    final stillNormal = VoiceUnderstanding.fromModel({
      'intent': 'log_sets',
      'set_type': 'dropset',
      'sets': [
        {'reps': 8, 'weight': 150, 'unit': 'lb'},
        {'reps': 6, 'weight': 100, 'unit': 'lb'},
      ],
    })!.tunedToSpeech(namedAndRir);
    expect((stillNormal.intent as VoiceLogSets).setType, 'normal');

    final inventedRir = VoiceUnderstanding.fromModel({
      'intent': 'log_sets',
      'set_type': 'dropset',
      'sets': [
        {'reps': 8, 'weight': 150, 'unit': 'lb', 'rir': 2},
        {'reps': 6, 'weight': 100, 'unit': 'lb', 'rir': 1},
      ],
    })!.tunedToSpeech(pounds);
    expect((inventedRir.intent as VoiceLogSets).setType, 'dropset');
  });

  test('el rir se anota en la serie normal', () {
    final read = VoiceUnderstanding.fromModel({
      'intent': 'log_set',
      'weight': 80,
      'reps': 8,
      'unit': 'kg',
      'rir': 2,
    })!.tunedToSpeech('anota 80 kilos por 8 con rir 2');
    final set = read.intent as VoiceLogSet;
    expect(set.rir, 2);
    expect(set.weight, 80);

    final fromWords = VoiceUnderstanding.fromModel({
      'intent': 'log_set',
      'weight': 80,
      'reps': 8,
      'unit': 'kg',
    })!.tunedToSpeech('anota 80 kilos por 8, me quedaron 2');
    expect((fromWords.intent as VoiceLogSet).rir, 2);

    final planned = VoiceSetPlan.apply(
      existing: const [],
      type: WorkoutSetType.normal,
      spoken: const [VoicePlannedLoad(weightKg: 80, reps: 8, rir: 2)],
    );
    expect(planned.logged.single.rir, 2);
    expect(planned.logged.single.setType, WorkoutSetType.normal);
  });

  test('las aproximaciones quedan arriba de las series que ya existen', () {
    WorkoutSet slot(int number, WorkoutSetType type, {String? id, bool done = false}) {
      return WorkoutSet(
        id: id ?? 'set-$number',
        setNumber: number,
        reps: done ? 8 : 0,
        completed: done,
        setType: type,
      );
    }

    final logged = VoiceSetPlan.apply(
      existing: [
        slot(1, WorkoutSetType.normal, id: 'work-1', done: true),
        slot(2, WorkoutSetType.normal, id: 'work-2'),
      ],
      type: WorkoutSetType.warmup,
      spoken: const [
        VoicePlannedLoad(weightKg: 60, reps: 10),
        VoicePlannedLoad(weightKg: 80, reps: 8),
      ],
    );
    expect(logged.logged.map((set) => set.setNumber).toList(), [1, 2]);
    expect(logged.logged.every((set) => set.setType == WorkoutSetType.warmup), isTrue);
    expect(logged.renumbered.map((set) => set.id).toList(), ['work-1', 'work-2']);
    expect(logged.renumbered.map((set) => set.setNumber).toList(), [3, 4]);
    expect(logged.saves.map((set) => set.id).toList(), ['work-2', 'work-1', '', '']);

    final blanks = VoiceSetPlan.addBlankWarmups(
      existing: [slot(1, WorkoutSetType.normal, id: 'work-1', done: true)],
      count: 1,
    );
    expect(blanks.logged.single.setNumber, 1);
    expect(blanks.logged.single.completed, isFalse);
    expect(blanks.renumbered.single.id, 'work-1');
    expect(blanks.renumbered.single.setNumber, 2);

    final moved = VoiceSetPlan.apply(
      existing: [
        slot(1, WorkoutSetType.normal, id: 'work-1'),
        slot(2, WorkoutSetType.warmup, id: 'warm-open'),
      ],
      type: WorkoutSetType.warmup,
      spoken: const [VoicePlannedLoad(weightKg: 40, reps: 12)],
    );
    expect(moved.logged.single.id, 'warm-open');
    expect(moved.logged.single.setNumber, 1);
    expect(moved.logged.single.reps, 12);
    expect(moved.renumbered.single.id, 'work-1');
    expect(moved.renumbered.single.setNumber, 2);
  });

  test('la comida por voz guarda desayuno, almuerzo o cena', () {
    final dinner = VoiceUnderstanding.fromModel({
      'intent': 'log_food',
      'query': 'hamburguesa',
      'meal': null,
    })!.tunedToSpeech('anota en la cena una hamburguesa');
    expect((dinner.intent as VoiceLogFood).meal, 'dinner');
    expect((dinner.intent as VoiceLogFood).query, 'hamburguesa');

    final spoken = parseVoiceCommand(
      'comí 200 gramos de pollo con arroz',
      confirming: false,
    );
    expect(spoken, isA<VoiceLogFood>());
    expect((spoken as VoiceLogFood).meal, isNull);
    expect(spoken.query, contains('pollo'));

    expect(
      parseVoiceCommand('cómo voy de comida', confirming: false),
      isA<VoiceAskDay>(),
    );
    expect(voiceMealMention('desayuné avena'), 'breakfast');
    expect(voiceMealMention('en el almuerzo'), 'lunch');
  });
}

Uint8List _pcm(Duration duration, int amplitude) {
  final samples = 16000 * duration.inMilliseconds ~/ 1000;
  final out = Uint8List(samples * 2);
  final data = ByteData.sublistView(out);
  for (var i = 0; i < samples; i++) {
    data.setInt16(i * 2, amplitude, Endian.little);
  }
  return out;
}

Exercise _exercise(
  String name, {
  required List<String> equipment,
  required List<String> muscles,
  List<String> aliases = const [],
}) {
  return Exercise(
    catalogId: name,
    name: name,
    equipment: equipment,
    muscles: muscles,
    aliases: aliases,
  );
}
