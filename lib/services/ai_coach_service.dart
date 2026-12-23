import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/config/ai_secrets.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/ai_coach_context.dart';
import '../core/utils/ai_coach_routine_prompt.dart';
import '../core/utils/ai_routine_sanitizer.dart';
import '../core/utils/exercise_matcher.dart';
import '../core/utils/imported_exercise_alignment.dart';
import '../core/utils/exercise_smart_search.dart';
import '../core/utils/food_estimate_parser.dart';
import '../core/utils/food_query_hints.dart';
import '../core/utils/gym_weight.dart';
import '../core/utils/pantry_recipe_macros.dart';
import '../core/utils/proactive_workout_ai_rules.dart';
import '../core/utils/unit_converter.dart';
import '../core/utils/workout_streak.dart';
import '../core/voice/voice_command.dart';
import '../core/utils/workout_suggestion_context.dart';
import '../models/body_metric.dart';
import '../models/coach_chat_turn.dart';
import '../models/coach_nutrition_snapshot.dart';
import '../models/exercise.dart';
import '../models/exercise_logging.dart';
import '../models/food_entry.dart';
import '../models/profile.dart';
import '../models/routine.dart';
import '../models/workout.dart';
import 'profile_service.dart';
import 'routine_limit_service.dart';
import 'supabase_service.dart';

enum OpenAiTask {
  coachChat('coach_chat', model: 'gpt-4o'),
  routineGen('routine_gen', model: 'gpt-4o', jsonMode: true),
  programGen('program_gen', model: 'gpt-4o', jsonMode: true),
  weeklyReview('weekly_review', model: 'gpt-4o'),
  mealPlan('meal_plan', model: 'gpt-4o', jsonMode: true),
  pantryRecipe('pantry_recipe', model: 'gpt-4o', jsonMode: true),
  foodVision('food_vision', model: 'gpt-4.1', jsonMode: true),
  foodRevision('food_revision', model: 'gpt-4o', jsonMode: true),
  bodyVision('body_vision', model: 'gpt-4o', jsonMode: true),
  quickFoodText('quick_food_text', model: 'gpt-4o-mini', jsonMode: true),
  workoutSuggest('workout_suggest', model: 'gpt-4o-mini', jsonMode: true),
  exerciseSearch('exercise_search', model: 'gpt-4o-mini', jsonMode: true),
  exerciseImport('exercise_import', model: 'gpt-4o-mini', jsonMode: true);

  const OpenAiTask(this.code, {required this.model, this.jsonMode = false});
  final String code;
  final String model;
  final bool jsonMode;
}

class AiCoachService {
  static const _youthNutrition = 'El usuario es menor. Prioriza crecimiento, energía, '
      'variedad y recuperación. Las cantidades son orientativas, nunca límites. '
      'No aconsejes restricciones, déficit, superávit ni cambios de peso. '
      'Remite los objetivos individuales a un profesional de nutrición pediátrica.';

  AiCoachService(this._profileService);

  static const maxUserMessageLength = 250;
  static const maxChatHistoryTurns = 12;
  static const maxChatHistoryChars = 8000;
  static const maxPriorAdviceChars = 2500;

  /// Cachea en sesión si `ai-proxy` aún no tiene `OPENAI_API_KEY` en Supabase Secrets
  /// para evitar latencia adicional en cada llamada mientras usa respaldo transparente.
  static bool _proxyUnavailableInSession = false;

  final ProfileService _profileService;

  Future<bool> _usesUserOwnedOpenAiKey() async {
    final stored = await _profileService.getUserStoredApiKey(AiProvider.openai);
    return stored != null && stored.trim().isNotEmpty;
  }

  Future<({AiProvider provider, String apiKey})> _resolveCredentials(
    UserProfile? profile,
  ) async {
    final provider = _profileService.resolveAiProvider(profile);
    if (provider == AiProvider.none) {
      throw Exception('Configura un proveedor de IA en tu perfil');
    }
    final apiKey = await _profileService.getApiKey(provider);
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('Configura tu API key en el perfil');
    }
    return (provider: provider, apiKey: apiKey);
  }

  static bool isRoutineSaveIntent(String message) {
    final m = message.toLowerCase().trim();
    final hasCreateVerb = _hasRoutineCreateVerb(m);
    if (hasCreateVerb) return false;

    const savePhrases = [
      'guarda la rutina',
      'guardar rutina',
      'guárdala como rutina',
      'guardala como rutina',
      'guárdala',
      'guardala',
      'save the routine',
      'save routine',
    ];
    if (savePhrases.any(m.contains)) return true;

    return m == 'guarda' || m == 'guardar' || m == 'save';
  }

  static bool requestsRoutineAutoSave(String message) {
    final m = message.toLowerCase();
    return _hasRoutineCreateVerb(m) &&
        (m.contains('guarda') || m.contains('save'));
  }

  static bool _hasRoutineCreateVerb(String m) {
    return m.contains('crea') ||
        m.contains('haz') ||
        m.contains('genera') ||
        m.contains('arma') ||
        m.contains('diseña') ||
        m.contains('disena') ||
        m.contains('muéstrame') ||
        m.contains('muestrame') ||
        m.contains('necesito') ||
        m.contains('quiero') ||
        m.contains('dame') ||
        m.contains('prepara') ||
        m.contains('monta') ||
        m.contains('elabora') ||
        m.contains('create') ||
        m.contains('make') ||
        m.contains('build') ||
        m.contains('design') ||
        m.contains('give me');
  }

  static bool isMultiRoutineProgramRequest(String message) {
    final m = _normalizeRoutineTypos(message);
    const keywords = [
      'toda la semana',
      'toda semana',
      'semana completa',
      'semanal',
      'weekly',
      'whole week',
      'for the week',
      'per week',
      'each day',
      'cada día',
      'cada dia',
      'ulppl',
      'ppl',
      'push pull leg',
      'push/pull',
      'upper lower',
      'upper/lower',
      'varias rutinas',
      'multiple routines',
      'split semanal',
      'plan semanal',
      'programa semanal',
      'rutina semanal',
      'weekly split',
      'weekly program',
      'training split',
      'workout split',
      'week plan',
      'plan de la semana',
    ];
    if (keywords.any(m.contains)) return true;

    if (RegExp(r'\b[3-7]\s*d[ií]as').hasMatch(m) && _mentionsRoutineOrPlan(m)) {
      return true;
    }
    if (RegExp(r'\b[3-7]\s*day').hasMatch(m) && _mentionsRoutineOrPlan(m)) {
      return true;
    }

    return false;
  }

  static int expectedProgramRoutineCount(String message) {
    final m = _normalizeRoutineTypos(message);
    if (m.contains('ulppl')) return 5;
    if (RegExp(r'\bppl\b').hasMatch(m) && !m.contains('ulppl')) return 6;
    if (m.contains('upper lower') || m.contains('upper/lower')) return 4;

    final esDays = RegExp(r'(\d+)\s*d[ií]as').firstMatch(m);
    if (esDays != null) {
      final n = int.tryParse(esDays.group(1)!);
      if (n != null && n >= 2 && n <= 7) return n;
    }
    final enDays = RegExp(r'(\d+)\s*day').firstMatch(m);
    if (enDays != null) {
      final n = int.tryParse(enDays.group(1)!);
      if (n != null && n >= 2 && n <= 7) return n;
    }

    if (isMultiRoutineProgramRequest(message)) return 5;
    return 3;
  }

  static bool _mentionsRoutineOrPlan(String m) {
    return RegExp(r'rutin\w*').hasMatch(m) ||
        m.contains('entrenamiento') ||
        m.contains('workout') ||
        m.contains('plan de') ||
        m.contains('programa de');
  }

  static bool _mentionsBodyRegionOrSplit(String m) {
    const regions = [
      'tren superior',
      'tren inferior',
      'parte superior',
      'parte inferior',
      'upper body',
      'lower body',
      'push pull',
      'push day',
      'pull day',
      'leg day',
      'día de piernas',
      'dia de piernas',
    ];
    return regions.any(m.contains);
  }

  static bool userSpecifiedDuration(String message) {
    final m = message.toLowerCase();
    return RegExp(r'(\d+)\s*(min|minutos|mins?)\b').hasMatch(m) ||
        RegExp(r'\b1\s*h(ora|oras)?\b').hasMatch(m) ||
        RegExp(r'\b90\b').hasMatch(m);
  }

  static String _normalizeRoutineTypos(String message) {
    return message
        .toLowerCase()
        .replaceAll(RegExp(r'\bretina\b'), 'rutina')
        .replaceAll(RegExp(r'\brutna\b'), 'rutina');
  }

  static bool isTrainingStatusQuestion(String message) {
    final m = _fold(_normalizeRoutineTypos(message));
    return RegExp(
      r'\b(como va|como voy|como me fue|how am i|how did|que tal (mi|el|la)|how is my)\b',
    ).hasMatch(m);
  }

  /// La voz debe abrir el editor, no leer una rutina escrita.
  static bool voiceShouldBuildRoutine(String message) {
    if (isRoutineSaveIntent(message)) return false;
    if (isTrainingStatusQuestion(message)) return false;
    if (voiceWantsExerciseAdded(message)) return false;
    final folded = _fold(_normalizeRoutineTypos(message));
    if (RegExp(r'\b(duele|dolor|lesion|lesionado|injury|hurt|pain)\b')
        .hasMatch(folded)) {
      return false;
    }
    if (RegExp(r'\b(record|mi mejor|personal record)\b').hasMatch(folded))
      return false;
    final aboutFood = RegExp(
      r'\b(almuerzo|desayuno|cena|snack|proteina|protein|caloria|calorie|macros?|comida)\b',
    ).hasMatch(folded);
    final aboutRoutine =
        RegExp(r'rutin|workout|routine|entrenamiento').hasMatch(folded);
    if (aboutFood && !aboutRoutine) return false;
    if (isRoutineCreationRequest(message) ||
        shouldGenerateStructuredRoutine(message)) {
      return true;
    }
    final asksHow =
        RegExp(r'^(como|how|why|por que|porque)\b').hasMatch(folded.trim());
    if (asksHow && !aboutRoutine) return false;
    if (RegExp(r'\b(tecnica|technique)\b').hasMatch(folded)) return false;
    return parseTargetMuscles(message).isNotEmpty;
  }

  /// Respuesta del modelo que ya es una rutina escrita (series, reps, listas).
  static bool looksLikeWrittenRoutine(String text) {
    final folded = _fold(text);
    final dose = RegExp(r'\b\d+\s*[x×]\s*\d+\b').allMatches(folded).length;
    final series =
        RegExp(r'\b\d+\s*(series|serie|sets)\b').allMatches(folded).length;
    final reps = RegExp(r'\b\d+\s*(reps|repeticiones|repeticion|rep)\b')
        .allMatches(folded)
        .length;
    if (dose >= 2 || series >= 2) return true;
    final numbered =
        RegExp(r'(^|\n)\s*(\d+[\.\)]|[-•])\s+\S').allMatches(text).length;
    return numbered >= 3 &&
        (series >= 1 || dose >= 1 || reps >= 1 || folded.contains('ejercicio'));
  }

  static String _fold(String message) {
    return message
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n');
  }

  static bool isRoutineCreationRequest(String message) {
    if (isRoutineSaveIntent(message)) return false;
    if (isTrainingStatusQuestion(message)) return false;

    final m = _normalizeRoutineTypos(message);
    const triggers = [
      'crea una rutina',
      'crear rutina',
      'créame una rutina',
      'hazme una rutina',
      'haz una rutina',
      'genera una rutina',
      'generar rutina',
      'arma una rutina',
      'arma me una rutina',
      'diseña una rutina',
      'disena una rutina',
      'muéstrame una rutina',
      'muestrame una rutina',
      'necesito una rutina',
      'quiero una rutina',
      'crea un entrenamiento',
      'crear entrenamiento',
      'hazme un entrenamiento',
      'haz un entrenamiento',
      'genera un entrenamiento',
      'plan de entrenamiento',
      'programa de entrenamiento',
      'create a workout',
      'create a routine',
      'make me a workout',
      'make a routine',
    ];

    if (triggers.any(m.contains)) return true;

    final fullLegs =
        (m.contains('pierna') || RegExp(r'\blegs?\b').hasMatch(m)) &&
            (m.contains('completa') ||
                m.contains('completo') ||
                m.contains('full'));
    if (fullLegs ||
        m.contains('dia de piernas') ||
        m.contains('día de piernas') ||
        m.contains('leg day')) {
      return true;
    }

    final folded = _fold(m);
    if (RegExp(r'\bdia de\b').hasMatch(folded) &&
        parseTargetMuscles(message).isNotEmpty) {
      return true;
    }
    if (RegExp(r'\btoca\b').hasMatch(folded) &&
        parseTargetMuscles(message).isNotEmpty) {
      return true;
    }
    if (RegExp(r'\b(recomiend\w*|recomend\w*|sugier\w*|aconsej\w*|pasame)\b')
            .hasMatch(folded) &&
        (parseTargetMuscles(message).isNotEmpty ||
            RegExp(r'rutin').hasMatch(folded))) {
      return true;
    }

    if (RegExp(r'rutin\w*\s+(de|para|completa|completo)\b').hasMatch(m))
      return true;

    if (RegExp(r'entrenamiento\s+(de|para)\b').hasMatch(m)) return true;

    if ((m.contains('editable') ||
            m.contains('editar') ||
            m.contains('revisar')) &&
        (m.contains('rutin') ||
            m.contains('plan') ||
            m.contains('entrenamiento'))) {
      return true;
    }

    final muscles = parseTargetMuscles(message);
    if (muscles.isNotEmpty && _hasTrainingPlanIntent(m)) return true;

    if (_hasRoutineCreateVerb(m) && _mentionsRoutineOrPlan(m)) return true;

    if (_hasRoutineCreateVerb(m) && _mentionsBodyRegionOrSplit(m)) return true;

    if (_hasRoutineCreateVerb(m) &&
        (m.contains('enfocad') || m.contains('orientad')) &&
        (m.contains('fuerza') ||
            m.contains('hipertrof') ||
            m.contains('resistencia') ||
            muscles.isNotEmpty ||
            _mentionsBodyRegionOrSplit(m))) {
      return true;
    }

    if (isMultiRoutineProgramRequest(message) && _hasRoutineCreateVerb(m))
      return true;

    if (isMultiRoutineProgramRequest(message) &&
        RegExp(r'\b(create|make|build|design|give me|crea|haz|genera|dame)\b')
            .hasMatch(m)) {
      return true;
    }

    if (RegExp(r'creat\w*').hasMatch(m) && RegExp(r'routin\w*').hasMatch(m))
      return true;

    return RegExp(r'rutin\w*').hasMatch(m) && _hasRoutineCreateVerb(m);
  }

  static bool _hasTrainingPlanIntent(String m) {
    return _hasRoutineCreateVerb(m) ||
        m.contains('entren') ||
        m.contains('ejercicios para') ||
        m.contains('qué hago') ||
        m.contains('que hago') ||
        m.contains('rutina') ||
        m.contains('plan');
  }

  /// Petición de rutina que debe resolverse con JSON estructurado (preview guardable).
  static bool shouldGenerateStructuredRoutine(String message) {
    if (isRoutineSaveIntent(message)) return false;
    if (isTrainingStatusQuestion(message)) return false;
    if (isRoutineCreationRequest(message)) return true;

    final m = _normalizeRoutineTypos(message);
    if (!_hasTrainingPlanIntent(m)) return false;

    return _mentionsRoutineOrPlan(m) ||
        isMultiRoutineProgramRequest(message) ||
        parseTargetMuscles(message).isNotEmpty;
  }

  static const _routineRules = '''
REGLAS OBLIGATORIAS:
- Cuando el usuario pida una rutina o plan de entrenamiento para FORGEN, responde SOLO con JSON válido de rutina(s). La app lo convierte en rutina editable para guardar; no des solo consejos en prosa.
- Entre 4 y 8 ejercicios DIFERENTES por rutina; nunca repitas el mismo ejercicio.
- Usa SOLO nombres EXACTOS copiados de la lista proporcionada (todos tienen imagen ilustrativa).
- No uses nombres genéricos de músculo (ej. "bíceps", "tríceps", "pecho") ni inventados.
- No inventes nombres como "ejercicio de prueba" o "ejercicio 1".
- Si el objetivo incluye varios músculos, incluye ejercicios variados para cada uno.
- Para bíceps y tríceps: mínimo 2 ejercicios de bíceps y 2 de tríceps, todos distintos.
- Si el usuario indica equipamiento disponible, cada ejercicio debe poder hacerse solo con ese equipamiento.
- Respeta el límite de rutinas guardadas del usuario e infórmale si no puede guardar más o le quedan pocos espacios.
''';

  /// Intenta extraer una rutina JSON embebida en una respuesta de chat libre.
  Routine? tryParseRoutineFromResponse(
    String response, {
    required List<String> targetMuscles,
    UserProfile? profile,
    List<Exercise>? catalog,
  }) {
    final routine = _parseRoutineJson(
      response,
      targetMuscles: targetMuscles,
      profile: profile,
    );
    if (routine == null || catalog == null) return routine;
    return ExerciseMatcher.enrich(routine, catalog);
  }

  static int parseDurationMinutes(String message) {
    final minMatch =
        RegExp(r'(\d+)\s*(min|minutos|mins?)', caseSensitive: false)
            .firstMatch(message);
    if (minMatch != null) {
      return int.tryParse(minMatch.group(1)!) ?? 45;
    }
    if (RegExp(r'1\s*h(ora|oras)?', caseSensitive: false).hasMatch(message))
      return 60;
    if (RegExp(r'\b90\b', caseSensitive: false).hasMatch(message)) return 90;
    return 45;
  }

  static List<String> parseTargetMuscles(String message) {
    final m = _normalizeRoutineTypos(message);
    final found = <String>{};

    if (m.contains('tren superior') ||
        m.contains('parte superior') ||
        m.contains('upper body')) {
      found.addAll(['Pecho', 'Espalda', 'Hombros', 'Bíceps', 'Tríceps']);
    }
    if (m.contains('tren inferior') ||
        m.contains('parte inferior') ||
        m.contains('lower body') ||
        m.contains('leg day') ||
        m.contains('día de piernas') ||
        m.contains('dia de piernas')) {
      found.addAll(['Piernas', 'Glúteos']);
    }
    final fullLegs = (m.contains('pierna') || m.contains('leg')) &&
        (m.contains('completa') ||
            m.contains('completo') ||
            m.contains('full'));
    if (fullLegs) found.addAll(['Piernas', 'Glúteos']);
    if (m.contains('push day') || (m.contains('push') && !m.contains('pull'))) {
      found.addAll(['Pecho', 'Hombros', 'Tríceps']);
    }
    if (m.contains('pull day') || (m.contains('pull') && !m.contains('push'))) {
      found.addAll(['Espalda', 'Bíceps']);
    }

    const keywords = <String, String>{
      'pierna': 'Piernas',
      'piernas': 'Piernas',
      'leg': 'Piernas',
      'cuadriceps': 'Piernas',
      'cuádriceps': 'Piernas',
      'pecho': 'Pecho',
      'chest': 'Pecho',
      'espalda': 'Espalda',
      'back': 'Espalda',
      'hombro': 'Hombros',
      'hombros': 'Hombros',
      'shoulder': 'Hombros',
      'biceps': 'Bíceps',
      'bíceps': 'Bíceps',
      'triceps': 'Tríceps',
      'tríceps': 'Tríceps',
      'gluteo': 'Glúteos',
      'glúteo': 'Glúteos',
      'gluteos': 'Glúteos',
      'abdominal': 'Abdominales',
      'abdominales': 'Abdominales',
      'core': 'Abdominales',
      'antebrazo': 'Antebrazos',
      'abdomen': 'Abdominales',
      'abs': 'Abdominales',
      'cardio': 'Cardio',
      'full body': 'Pecho',
      'cuerpo completo': 'Pecho',
    };

    for (final entry in keywords.entries) {
      if (m.contains(entry.key)) found.add(entry.value);
    }

    final folded = _fold(m);
    if (RegExp(r'\b(brazos|brazo|arms|arm)\b').hasMatch(folded)) {
      found.addAll(['Bíceps', 'Tríceps']);
    }

    return found.toList();
  }

  /// Keeps recent chat turns within turn/char budgets for provider calls.
  static List<CoachChatTurn> trimChatHistory(
    List<CoachChatTurn> history, {
    int maxTurns = maxChatHistoryTurns,
    int maxChars = maxChatHistoryChars,
  }) {
    if (history.isEmpty) return const [];
    final kept = <CoachChatTurn>[];
    var chars = 0;
    for (var i = history.length - 1; i >= 0; i--) {
      final turn = history[i];
      final content = turn.content.trim();
      if (content.isEmpty) continue;
      if (kept.length >= maxTurns) break;
      if (chars + content.length > maxChars && kept.isNotEmpty) break;
      kept.add(CoachChatTurn(isUser: turn.isUser, content: content));
      chars += content.length;
    }
    return kept.reversed.toList();
  }

  /// Prefer muscles from the current message; otherwise inherit from recent chat.
  static List<String> resolveTargetMuscles({
    required String currentMessage,
    List<CoachChatTurn>? history,
  }) {
    final fromCurrent = parseTargetMuscles(currentMessage);
    if (fromCurrent.isNotEmpty) return fromCurrent;
    if (history == null || history.isEmpty) return const [];

    for (var i = history.length - 1; i >= 0; i--) {
      final found = parseTargetMuscles(history[i].content);
      if (found.isNotEmpty) return found;
    }
    return const [];
  }

  /// Latest coach prose useful when the user says "create that routine".
  static String? priorCoachAdvice(List<CoachChatTurn>? history) {
    if (history == null || history.isEmpty) return null;
    for (var i = history.length - 1; i >= 0; i--) {
      final turn = history[i];
      if (turn.isUser) continue;
      final text = turn.content.trim();
      if (text.isEmpty) continue;
      if (text.length <= maxPriorAdviceChars) return text;
      return text.substring(text.length - maxPriorAdviceChars);
    }
    return null;
  }

  static String languageInstruction(String languageCode) {
    final normalized = languageCode == 'en' ? 'en' : 'es';
    if (normalized == 'en') {
      return 'Respond in the same language the user writes in. '
          'Default to English when the language is unclear. '
          'If the user asks about languages, confirm you can communicate in English and Spanish.';
    }
    return 'Responde en el mismo idioma en que escribe el usuario. '
        'Por defecto usa español si no está claro. '
        'Si preguntan por idiomas, confirma que puedes comunicarte en español e inglés.';
  }

  static String fitnessScopeInstruction(String languageCode) {
    final normalized = languageCode == 'en' ? 'en' : 'es';
    if (normalized == 'en') {
      return 'ONLY answer questions related to fitness: training, exercise technique, '
          'workout programming, sports nutrition, recovery, physical health tied to exercise, '
          'and using FORGEN. Meals are fitness: breakfast, lunch, dinner, snacks, and what '
          'they can eat today must be answered from their calories, protein, goal, and '
          "today's intake. Never decline those or say you cannot help. Politely decline "
          'off-topic requests (general knowledge, coding, politics, homework, etc.) and '
          'offer to help with fitness instead.';
    }
    return 'Responde ÚNICAMENTE preguntas relacionadas con fitness: entrenamiento, técnica de '
        'ejercicios, programación de rutinas, nutrición deportiva, recuperación, salud física '
        'vinculada al ejercicio y uso de FORGEN. Las comidas son fitness: desayuno, almuerzo, '
        'comida, cena, snacks y qué puede comer hoy se responden con sus calorías, proteína, '
        'objetivo e ingesta de hoy. Nunca las rechaces ni digas que no puedes ayudar. Rechaza '
        'amablemente temas ajenos (cultura general, programación, política, deberes, etc.) y '
        'ofrece ayuda con fitness.';
  }

  static String _resolveLanguageCode({
    String? languageCode,
    UserProfile? profile,
  }) {
    final fromProfile = profile?.preferredLanguage;
    if (fromProfile != null && fromProfile.isNotEmpty) return fromProfile;
    if (languageCode != null && languageCode.isNotEmpty) return languageCode;
    return 'es';
  }

  Future<String> getRecommendation({
    required String userMessage,
    List<CoachChatTurn>? conversationHistory,
    List<Workout>? recentWorkouts,
    List<Routine>? routines,
    UserProfile? profile,
    Map<String, BodyMetricSnapshot>? bodyMetrics,
    WorkoutWeeklyStats? weeklyStats,
    List<PersonalRecord>? personalRecords,
    String? languageCode,
    CoachNutritionSnapshot? nutrition,
    RoutineLimitStatus? routineLimit,
  }) async {
    final credentials = await _resolveCredentials(profile);
    final aiProvider = credentials.provider;
    final apiKey = credentials.apiKey;
    final metrics =
        bodyMetrics ?? await _profileService.getBodyMetricSnapshots();
    final context = AiCoachContextBuilder.build(
      profile: profile,
      bodyMetrics: metrics,
      weeklyStats: weeklyStats,
      personalRecords: personalRecords,
      recentWorkouts: recentWorkouts,
      routines: routines,
      nutrition: nutrition,
      routineLimit: routineLimit,
    );
    final usesLb = profile != null && UnitConverter.isLb(profile.unitSystem);
    final weightUnit = usesLb ? 'libras (lb)' : 'kilogramos (kg)';
    final progressionHint = usesLb ? '+5 lb o +5%' : '+2.5 kg o +5%';
    final lang =
        _resolveLanguageCode(languageCode: languageCode, profile: profile);
    final history = trimChatHistory(conversationHistory ?? const []);
    final systemPrompt = '''
Eres FORGEN Coach, un entrenador personal experto en fuerza e hipertrofia.
${languageInstruction(lang)} Sé conciso pero útil.
${fitnessScopeInstruction(lang)}
Tienes acceso al perfil completo del usuario: datos personales, objetivo, métricas corporales, nivel, racha, records, historial de entrenos y nutrición.
El bloque ANCLAJE OBLIGATORIO al inicio del contexto es la fuente de verdad del último entreno (series, pesos, RIR) y de la comida de hoy (kcal vs meta, proteína, última comida).
Si el usuario pregunta cómo le fue, qué hacer hoy o cómo va de nutrición, ancla la respuesta ahí. Si no hay último entreno o no hay comidas hoy, dilo explícitamente; nunca inventes series, RIR, kcal ni macros.
La ingesta del día se actualiza en tiempo real; también tienes el historial nutricional de los últimos 7 días.
Usa esa información para personalizar ejercicios, volumen, series, reps y progresión. No sumes otra vez las calorías del ejercicio al presupuesto.
${profile?.isMinor == true ? _youthNutrition : 'Para ideas de comidas ten en cuenta el presupuesto y la proteína de hoy. Respeta los ajustes elegidos; fuerza no obliga a un superávit.'}
Basándote en el historial del usuario y en el hilo de esta conversación, recomienda ejercicios, rutinas, pesos, series y reps.
Mantén coherencia con lo que ya recomendaste en mensajes anteriores de este chat.
El usuario usa $weightUnit para pesos. Si sugieres pesos, exprésalos en $weightUnit con progresión gradual ($progressionHint).
Formato: usa listas y secciones claras.
${AiCoachRoutinePrompt.routineGenerationInstruction(lang)}
Si el usuario pide crear o generar en la app la rutina que acabas de sugerir, la app usará ese consejo previo; no inventes otro enfoque distinto.

Contexto del usuario:
$context
''';

    switch (aiProvider) {
      case AiProvider.openai:
        return _callOpenAI(
          apiKey,
          systemPrompt,
          userMessage,
          history: history,
          task: OpenAiTask.coachChat,
        );
      case AiProvider.gemini:
        return _callGemini(apiKey, systemPrompt, userMessage, history: history);
      case AiProvider.anthropic:
        return _callAnthropic(apiKey, systemPrompt, userMessage,
            history: history);
      case AiProvider.none:
        throw Exception('Proveedor no configurado');
    }
  }

  Future<Routine?> generateRoutineFromMessage({
    required String userMessage,
    required List<Exercise> catalog,
    List<CoachChatTurn>? conversationHistory,
    UserProfile? profile,
    List<Workout>? recentWorkouts,
    Map<String, BodyMetricSnapshot>? bodyMetrics,
    WorkoutWeeklyStats? weeklyStats,
    List<PersonalRecord>? personalRecords,
    List<Routine>? routines,
    String? languageCode,
    CoachNutritionSnapshot? nutrition,
    RoutineLimitStatus? routineLimit,
  }) async {
    final history = trimChatHistory(conversationHistory ?? const []);
    final targetMuscles = resolveTargetMuscles(
      currentMessage: userMessage,
      history: history,
    );
    final priorAdvice = priorCoachAdvice(history);
    final duration = parseDurationMinutes(userMessage);
    final durationLine = userSpecifiedDuration(userMessage)
        ? 'Duración solicitada: $duration minutos.'
        : 'El usuario no indicó duración; diseña una rutina de aproximadamente $duration minutos.';
    final lang =
        _resolveLanguageCode(languageCode: languageCode, profile: profile);
    final routineLanguageHint = lang == 'en'
        ? 'Write the routine name and description in English.'
        : 'Escribe el nombre y la descripción de la rutina en español.';
    final preparedCatalog = _prepareRoutineCatalog(
      catalog: catalog,
      userMessage: userMessage,
    );
    final equipment = AiCoachRoutinePrompt.parseAvailableEquipment(userMessage);
    final focused = AiCoachRoutinePrompt.matchingExercises(
      catalog: preparedCatalog,
      equipment: equipment,
      muscles: targetMuscles,
    );
    if (focused.length >= 2) {
      return AiCoachRoutinePrompt.routineFromExercises(
        exercises: focused,
        muscles: targetMuscles,
        equipment: equipment,
        languageCode: lang,
        userId: profile?.id ?? '',
        frequent:
            AiCoachRoutinePrompt.exerciseFrequency(recentWorkouts ?? const []),
      );
    }
    final aiCatalog = AiRoutineSanitizer.catalogForAi(preparedCatalog);
    final names = AiRoutineSanitizer.namesForMuscles(aiCatalog, targetMuscles);
    final equipmentSection = AiCoachRoutinePrompt.buildEquipmentSection(
      availableEquipment:
          AiCoachRoutinePrompt.parseAvailableEquipment(userMessage),
      languageCode: lang,
    );
    final userContext = await _loadUserContext(
      profile: profile,
      bodyMetrics: bodyMetrics,
      weeklyStats: weeklyStats,
      personalRecords: personalRecords,
      recentWorkouts: recentWorkouts,
      routines: routines,
      nutrition: nutrition,
      routineLimit: routineLimit,
    );
    final muscleLine = targetMuscles.isEmpty
        ? (priorAdvice == null
            ? 'equilibrada según el mensaje y el perfil'
            : 'según el consejo previo del chat (no inventes una full-body genérica si ese consejo era de un grupo concreto)')
        : targetMuscles.join(', ');
    final priorBlock = priorAdvice == null
        ? ''
        : '''
Consejo previo del coach en este chat (si el usuario pide crear/montar ESA rutina, basate en esto):
"""
$priorAdvice
"""
''';

    final prompt = '''
El usuario pidió lo siguiente:
"$userMessage"
$priorBlock
Genera una rutina de gimnasio lista para guardar en FORGEN (JSON obligatorio).
$durationLine
Músculos objetivo: $muscleLine.

Perfil y contexto del usuario (úsalo para adaptar ejercicios, volumen y dificultad):
$userContext

$routineLanguageHint
${equipmentSection.isEmpty ? '' : '\n$equipmentSection\n'}

$_routineRules

IMPORTANTE: usa SOLO nombres de ejercicio de esta lista (copia el nombre exacto):
${names.take(100).join('\n')}

Responde SOLO con JSON válido (sin markdown ni texto extra):
{
  "name": "nombre corto de la rutina",
  "description": "breve descripción",
  "target_muscles": ["Piernas"],
  "exercises": [
    {"name": "nombre exacto de la lista", "sets": 3, "reps": 10, "weight_kg": null, "rest_seconds": 90}
  ]
}
''';

    final response = await _complete(
      profile: profile,
      task: OpenAiTask.routineGen,
      temperature: 0.4,
      systemPrompt: '''
Eres un generador de rutinas de gimnasio para FORGEN.
Responde ÚNICAMENTE con JSON válido. Sin markdown, sin texto adicional.
${fitnessScopeInstruction(lang)}
$_routineRules
Si hay un consejo previo en el mensaje del usuario, conviértelo en la rutina JSON; no cambies el enfoque muscular.
''',
      userPrompt: prompt,
    );

    final routine = _parseRoutineJson(
      response,
      targetMuscles: targetMuscles,
      profile: profile,
    );
    if (routine == null) return null;

    return ExerciseMatcher.enrich(routine, preparedCatalog);
  }

  Future<List<Routine>> generateRoutineProgramFromMessage({
    required String userMessage,
    required List<Exercise> catalog,
    List<CoachChatTurn>? conversationHistory,
    UserProfile? profile,
    List<Workout>? recentWorkouts,
    Map<String, BodyMetricSnapshot>? bodyMetrics,
    WorkoutWeeklyStats? weeklyStats,
    List<PersonalRecord>? personalRecords,
    List<Routine>? routines,
    String? languageCode,
    CoachNutritionSnapshot? nutrition,
    RoutineLimitStatus? routineLimit,
  }) async {
    final history = trimChatHistory(conversationHistory ?? const []);
    final targetMuscles = resolveTargetMuscles(
      currentMessage: userMessage,
      history: history,
    );
    final priorAdvice = priorCoachAdvice(history);
    final duration = parseDurationMinutes(userMessage);
    final durationLine = userSpecifiedDuration(userMessage)
        ? 'Duración por sesión: $duration minutos.'
        : 'El usuario no indicó duración; cada sesión debe durar aproximadamente $duration minutos.';
    final routineCount = expectedProgramRoutineCount(userMessage);
    final lang =
        _resolveLanguageCode(languageCode: languageCode, profile: profile);
    final routineLanguageHint = lang == 'en'
        ? 'Write routine names and descriptions in English.'
        : 'Escribe nombres y descripciones en español.';
    final preparedCatalog = _prepareRoutineCatalog(
      catalog: catalog,
      userMessage: userMessage,
    );
    final aiCatalog = AiRoutineSanitizer.catalogForAi(preparedCatalog);
    final names = AiRoutineSanitizer.namesForMuscles(aiCatalog, targetMuscles);
    final equipmentSection = AiCoachRoutinePrompt.buildEquipmentSection(
      availableEquipment:
          AiCoachRoutinePrompt.parseAvailableEquipment(userMessage),
      languageCode: lang,
    );
    final userContext = await _loadUserContext(
      profile: profile,
      bodyMetrics: bodyMetrics,
      weeklyStats: weeklyStats,
      personalRecords: personalRecords,
      recentWorkouts: recentWorkouts,
      routines: routines,
      nutrition: nutrition,
      routineLimit: routineLimit,
    );
    final muscleLine = targetMuscles.isEmpty
        ? (priorAdvice == null
            ? 'según el split y el perfil'
            : 'según el consejo previo del chat')
        : targetMuscles.join(', ');
    final priorBlock = priorAdvice == null
        ? ''
        : '''
Consejo previo del coach en este chat:
"""
$priorAdvice
"""
''';

    final prompt = '''
El usuario pidió lo siguiente:
"$userMessage"
$priorBlock
Genera un programa con EXACTAMENTE $routineCount rutinas distintas (una por día de entrenamiento), listas para guardar en FORGEN.
$durationLine
Músculos objetivo globales: $muscleLine.

Perfil y contexto del usuario:
$userContext

$routineLanguageHint
${equipmentSection.isEmpty ? '' : '\n$equipmentSection\n'}

$_routineRules
- Cada rutina es un día de entrenamiento independiente con nombre claro (ej. "Upper (Fuerza)", "Push hipertrofia").
- Varía ejercicios entre días; no repitas la misma rutina.

IMPORTANTE: usa SOLO nombres de ejercicio de esta lista (copia el nombre exacto):
${names.take(120).join('\n')}

Responde SOLO con JSON válido (sin markdown ni texto extra):
{
  "routines": [
    {
      "name": "nombre del día",
      "description": "breve descripción",
      "target_muscles": ["Pecho"],
      "exercises": [
        {"name": "nombre exacto de la lista", "sets": 3, "reps": 10, "weight_kg": null, "rest_seconds": 90}
      ]
    }
  ]
}
''';

    final response = await _complete(
      profile: profile,
      systemPrompt: '''
Eres un generador de programas de entrenamiento para FORGEN.
Responde ÚNICAMENTE con JSON válido. Sin markdown, sin texto adicional.
${fitnessScopeInstruction(lang)}
$_routineRules
Si hay un consejo previo, respétalo al diseñar el programa.
''',
      userPrompt: prompt,
      task: OpenAiTask.programGen,
      temperature: 0.4,
    );

    final parsed = _parseRoutineProgramJson(
      response,
      targetMuscles: targetMuscles,
      profile: profile,
    );
    if (parsed.isEmpty) return const [];

    return parsed
        .map((routine) => ExerciseMatcher.enrich(routine, preparedCatalog))
        .where((routine) => routine.exercises.length >= 2)
        .toList();
  }

  Future<Routine?> generateRoutine({
    required List<String> targetMuscles,
    required int durationMinutes,
    UserProfile? profile,
    List<Workout>? recentWorkouts,
    List<Exercise>? catalog,
    Map<String, BodyMetricSnapshot>? bodyMetrics,
    WorkoutWeeklyStats? weeklyStats,
    List<PersonalRecord>? personalRecords,
    List<Routine>? routines,
    CoachNutritionSnapshot? nutrition,
    String? userMessage,
    RoutineLimitStatus? routineLimit,
  }) async {
    final promptText = userMessage ?? targetMuscles.join(', ');
    final preparedCatalog = catalog == null
        ? null
        : _prepareRoutineCatalog(catalog: catalog, userMessage: promptText);
    final names = preparedCatalog != null
        ? AiRoutineSanitizer.namesForMuscles(
            AiRoutineSanitizer.catalogForAi(preparedCatalog),
            targetMuscles,
          )
        : <String>[];
    final lang = _resolveLanguageCode(profile: profile);
    final equipmentSection = AiCoachRoutinePrompt.buildEquipmentSection(
      availableEquipment:
          AiCoachRoutinePrompt.parseAvailableEquipment(promptText),
      languageCode: lang,
    );
    final userContext = await _loadUserContext(
      profile: profile,
      bodyMetrics: bodyMetrics,
      weeklyStats: weeklyStats,
      personalRecords: personalRecords,
      recentWorkouts: recentWorkouts,
      routines: routines,
      nutrition: nutrition,
      routineLimit: routineLimit,
    );

    final catalogHint = names.isEmpty
        ? ''
        : '\nUsa SOLO nombres de esta lista:\n${names.take(80).join(', ')}';

    final prompt = '''
Genera una rutina de gimnasio de $durationMinutes minutos enfocada en: ${targetMuscles.join(', ')}.
La rutina debe estar en JSON listo para guardar en FORGEN.

Perfil y contexto del usuario (úsalo para adaptar ejercicios, volumen y dificultad):
$userContext
$catalogHint
${equipmentSection.isEmpty ? '' : '\n$equipmentSection\n'}

$_routineRules

Responde SOLO con JSON válido (sin markdown):
{
  "name": "nombre de la rutina",
  "description": "breve descripción",
  "target_muscles": ${jsonEncode(targetMuscles)},
  "exercises": [
    {"name": "nombre ejercicio", "sets": 3, "reps": 10, "weight_kg": null, "rest_seconds": 90, "logging_type": "strength"},
    {"name": "cinta", "sets": 1, "logging_type": "cardio", "duration_seconds": 1200, "distance_meters": 3000, "incline_percent": 5, "rest_seconds": 0}
  ]
}
''';

    final response = await _complete(
      profile: profile,
      task: OpenAiTask.routineGen,
      temperature: 0.4,
      systemPrompt: '''
Eres un generador de rutinas de gimnasio para FORGEN.
Responde ÚNICAMENTE con JSON válido. Sin markdown, sin texto adicional.
${fitnessScopeInstruction(lang)}
$_routineRules
''',
      userPrompt: prompt,
    );

    final routine = _parseRoutineJson(
      response,
      targetMuscles: targetMuscles,
      profile: profile,
    );
    if (routine == null || preparedCatalog == null) return routine;

    return ExerciseMatcher.enrich(routine, preparedCatalog);
  }

  List<Exercise> _prepareRoutineCatalog({
    required List<Exercise> catalog,
    required String userMessage,
  }) {
    final equipment = AiCoachRoutinePrompt.parseAvailableEquipment(userMessage);
    final filtered =
        AiCoachRoutinePrompt.filterCatalogByEquipment(catalog, equipment);
    return filtered.isEmpty ? catalog : filtered;
  }

  /// Elige ejercicios del catálogo a partir de una frase libre.
  Future<ExerciseSmartAiPick> searchExercises({
    required String query,
    required List<Exercise> catalog,
  }) async {
    final phrase = query.trim();
    if (phrase.isEmpty) return ExerciseSmartAiPick.empty;
    final clipped = phrase.length > 200 ? phrase.substring(0, 200) : phrase;
    final apiKey = await _profileService.getApiKey(AiProvider.openai);
    if (apiKey == null || apiKey.isEmpty) return ExerciseSmartAiPick.empty;

    final content = await _callOpenAI(
      apiKey,
      '''
Eres el buscador de ejercicios de FORGEN. La persona describe lo que quiere entrenar en español o en inglés, con sus palabras, sin el nombre exacto del ejercicio.
Elige solo ids que aparecen en el catálogo. No inventes ids ni nombres.
Responde únicamente JSON con esta forma:
{"ids":["id1","id2"],"cloud_query":"english keywords"}
ids: hasta 12 ejercicios que de verdad encajan, del más acertado al menos. Si no hay ninguno, lista vacía.
cloud_query: de 2 a 6 palabras en inglés (músculo, gesto y equipo) para buscar ejercicios parecidos. Vacío si la frase no pide un ejercicio.
''',
      'Frase: $clipped\n\nCatálogo (id | nombre | músculo | equipo):\n${ExerciseSmartSearch.catalogBrief(catalog)}',
      temperature: 0.1,
      task: OpenAiTask.exerciseSearch,
      maxTokens: 400,
    );
    return ExerciseSmartAiPick.parse(content);
  }

  /// Acerca nombres de Hevy o Strong a ids reales del catálogo.
  /// Si el modelo duda o no hay conexión, esos nombres se quedan como llegaron.
  Future<Map<String, String>> alignImportedExercises({
    required List<String> names,
    required List<Exercise> catalog,
  }) async {
    if (names.isEmpty || catalog.isEmpty) return const {};
    final apiKey = await _profileService.getApiKey(AiProvider.openai);
    if (apiKey == null || apiKey.isEmpty) return const {};

    final aligned = <String, String>{};
    const chunkSize = 30;
    for (var start = 0; start < names.length; start += chunkSize) {
      final end =
          start + chunkSize > names.length ? names.length : start + chunkSize;
      final chunk = names.sublist(start, end);
      final request = ImportedExerciseAlignment.prompt(
        names: chunk,
        catalog: catalog,
      );
      try {
        final content = await _callOpenAI(
          apiKey,
          '''
Encaja cada nombre exportado por Hevy o Strong con un ejercicio del catálogo de FORGEN.
El nombre puede venir en español o en inglés, con el equipo entre paréntesis, abreviado (DB, BB, EZ) o en otro orden.
Elige un id solo cuando el movimiento y el equipo son el mismo. Si hay duda, usa null.
No inventes ids. Responde únicamente JSON:
{"matches":[{"n":1,"id":"id-del-catalogo"}]}
''',
          request.text,
          temperature: 0.1,
          task: OpenAiTask.exerciseImport,
          maxTokens: 1200,
        );
        aligned.addAll(
          ImportedExerciseAlignment.parse(
            content,
            names: chunk,
            allowedIds: request.allowedIds,
          ),
        );
      } catch (_) {}
    }
    return aligned;
  }

  Future<String> _complete({
    required UserProfile? profile,
    required String systemPrompt,
    required String userPrompt,
    List<CoachChatTurn>? history,
    double temperature = 0.7,
    OpenAiTask task = OpenAiTask.coachChat,
    int? maxTokens,
    Duration? proxyTimeout,
    bool? jsonMode,
  }) async {
    final credentials = await _resolveCredentials(profile);
    final aiProvider = credentials.provider;
    final apiKey = credentials.apiKey;
    final turns = trimChatHistory(history ?? const []);

    switch (aiProvider) {
      case AiProvider.openai:
        return _callOpenAI(
          apiKey,
          systemPrompt,
          userPrompt,
          history: turns,
          temperature: temperature,
          task: task,
          maxTokens: maxTokens ?? 2400,
          proxyTimeout: proxyTimeout ?? const Duration(seconds: 35),
          jsonMode: jsonMode,
        );
      case AiProvider.gemini:
        return _callGemini(
          apiKey,
          systemPrompt,
          userPrompt,
          history: turns,
          temperature: temperature,
          maxTokens: maxTokens ?? 2000,
        );
      case AiProvider.anthropic:
        return _callAnthropic(
          apiKey,
          systemPrompt,
          userPrompt,
          history: turns,
          temperature: temperature,
          maxTokens: maxTokens ?? 2000,
        );
      case AiProvider.none:
        throw Exception('Proveedor no configurado');
    }
  }

  /// Builds provider chat turns, merging consecutive same-role messages.
  List<Map<String, String>> _providerChatMessages(
    List<CoachChatTurn> history,
    String userPrompt, {
    required String assistantRole,
  }) {
    final messages = <Map<String, String>>[];
    for (final turn in history) {
      final role = turn.isUser ? 'user' : assistantRole;
      if (messages.isNotEmpty && messages.last['role'] == role) {
        messages.last = {
          'role': role,
          'content': '${messages.last['content']}\n\n${turn.content}',
        };
      } else {
        messages.add({'role': role, 'content': turn.content});
      }
    }
    // Providers require the conversation to start with a user turn.
    if (messages.isNotEmpty && messages.first['role'] != 'user') {
      messages.insert(
          0, {'role': 'user', 'content': '(contexto previo del coach)'});
    }
    if (messages.isNotEmpty && messages.last['role'] == 'user') {
      messages.last = {
        'role': 'user',
        'content': '${messages.last['content']}\n\n$userPrompt',
      };
    } else {
      messages.add({'role': 'user', 'content': userPrompt});
    }
    return messages;
  }

  Future<String> _callOpenAI(
    String apiKey,
    String system,
    String user, {
    List<CoachChatTurn> history = const [],
    double temperature = 0.7,
    OpenAiTask task = OpenAiTask.coachChat,
    int maxTokens = 2400,
    Duration proxyTimeout = const Duration(seconds: 35),
    bool? jsonMode,
  }) async {
    final structured = jsonMode ?? task.jsonMode;
    final messages = [
      {'role': 'system', 'content': system},
      ..._providerChatMessages(history, user, assistantRole: 'assistant'),
    ];

    final isByok = await _usesUserOwnedOpenAiKey();
    if (!isByok &&
        !_proxyUnavailableInSession &&
        SupabaseService.isAuthenticated) {
      try {
        final proxyResp = await SupabaseService.client.functions.invoke(
          'ai-proxy',
          body: {
            'kind': 'chat',
            'task': task.code,
            'messages': messages,
            'temperature': temperature,
            'max_tokens': maxTokens,
            'json_mode': structured,
          },
        ).timeout(proxyTimeout);
        if (proxyResp.status == 200 && proxyResp.data is Map) {
          final content = (proxyResp.data as Map)['content'] as String?;
          if (content != null && content.trim().isNotEmpty) {
            return content;
          }
        }
        if (proxyResp.status == 503) {
          _proxyUnavailableInSession = true;
        }
      } catch (_) {
        _proxyUnavailableInSession = true;
      }
    }

    final payload = <String, dynamic>{
      'model': task.model,
      'messages': messages,
      'max_tokens': maxTokens,
      'temperature': temperature,
      if (structured) 'response_format': {'type': 'json_object'},
    };

    final response = await http.post(
      Uri.parse('https://api.openai.com/v1/chat/completions'),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(payload),
    );

    if (response.statusCode != 200) {
      throw Exception('Error OpenAI: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['choices'][0]['message']['content'] as String;
  }

  Future<String> _callGemini(
    String apiKey,
    String system,
    String user, {
    List<CoachChatTurn> history = const [],
    double temperature = 0.7,
    int maxTokens = 2000,
  }) async {
    final turns = _providerChatMessages(history, user, assistantRole: 'model');
    final response = await http.post(
      Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$apiKey',
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'system_instruction': {
          'parts': [
            {'text': system},
          ],
        },
        'contents': turns
            .map(
              (turn) => {
                'role': turn['role'],
                'parts': [
                  {'text': turn['content']},
                ],
              },
            )
            .toList(),
        'generationConfig': {
          'maxOutputTokens': maxTokens,
          'temperature': temperature,
        },
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
          'Error Gemini: ${response.statusCode} - ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['candidates'][0]['content']['parts'][0]['text'] as String;
  }

  Future<String> _callAnthropic(
    String apiKey,
    String system,
    String user, {
    List<CoachChatTurn> history = const [],
    double temperature = 0.7,
    int maxTokens = 2000,
  }) async {
    final response = await http.post(
      Uri.parse('https://api.anthropic.com/v1/messages'),
      headers: {
        'x-api-key': apiKey,
        'anthropic-version': '2023-06-01',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': 'claude-3-5-haiku-latest',
        'max_tokens': maxTokens,
        'system': system,
        'messages':
            _providerChatMessages(history, user, assistantRole: 'assistant'),
        'temperature': temperature,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Error Anthropic: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final content = data['content'] as List<dynamic>;
    return content.first['text'] as String;
  }

  static Routine? parseSpokenRoutine(
    String response, {
    List<String> targetMuscles = const [],
    UserProfile? profile,
  }) {
    return _parseRoutineJson(response,
        targetMuscles: targetMuscles, profile: profile);
  }

  static bool containsRoutineJson(String response) {
    final lower = response.toLowerCase();
    return lower.contains('{') &&
        (lower.contains('"exercises"') ||
            lower.contains('"ejercicios"') ||
            lower.contains('"nombre"'));
  }

  static String withoutRoutineJson(String response) {
    final withoutFence =
        response.replaceAll(RegExp(r'```json|```', caseSensitive: false), '');
    final start = withoutFence.indexOf('{');
    final head = (start < 0 ? withoutFence : withoutFence.substring(0, start))
        .replaceAll(RegExp(r'\bjson\b', caseSensitive: false), '')
        .trim();
    return head;
  }

  static Routine? _parseRoutineJson(
    String response, {
    required List<String> targetMuscles,
    UserProfile? profile,
  }) {
    try {
      final cleaned = response.replaceAll(RegExp(r'```json|```'), '').trim();
      final start = cleaned.indexOf('{');
      final end = cleaned.lastIndexOf('}');
      if (start < 0 || end <= start) return null;

      final decoded = jsonDecode(cleaned.substring(start, end + 1));
      if (decoded is! Map) return null;
      return _parseRoutineFromMap(
        Map<String, dynamic>.from(decoded),
        targetMuscles: targetMuscles,
        profile: profile,
      );
    } catch (_) {
      return null;
    }
  }

  List<Routine> _parseRoutineProgramJson(
    String response, {
    required List<String> targetMuscles,
    UserProfile? profile,
  }) {
    try {
      final cleaned = response.replaceAll(RegExp(r'```json|```'), '').trim();
      final start = cleaned.indexOf('{');
      final arrayStart = cleaned.indexOf('[');
      final useObject = start >= 0 && (arrayStart < 0 || start < arrayStart);

      if (useObject) {
        final end = cleaned.lastIndexOf('}');
        if (end <= start) return const [];
        final json = jsonDecode(cleaned.substring(start, end + 1));
        if (json is Map<String, dynamic>) {
          final routines = json['routines'];
          if (routines is List) {
            return _parseRoutineList(routines,
                targetMuscles: targetMuscles, profile: profile);
          }
          final single = _parseRoutineFromMap(json,
              targetMuscles: targetMuscles, profile: profile);
          return single == null ? const [] : [single];
        }
      }

      if (arrayStart >= 0) {
        final end = cleaned.lastIndexOf(']');
        if (end <= arrayStart) return const [];
        final json = jsonDecode(cleaned.substring(arrayStart, end + 1));
        if (json is List) {
          return _parseRoutineList(json,
              targetMuscles: targetMuscles, profile: profile);
        }
      }
    } catch (_) {
      return const [];
    }
    return const [];
  }

  List<Routine> _parseRoutineList(
    List<dynamic> items, {
    required List<String> targetMuscles,
    UserProfile? profile,
  }) {
    final routines = <Routine>[];
    for (final item in items) {
      if (item is! Map<String, dynamic>) continue;
      final routine = _parseRoutineFromMap(item,
          targetMuscles: targetMuscles, profile: profile);
      if (routine != null) routines.add(routine);
    }
    return routines;
  }

  static Routine? _parseRoutineFromMap(
    Map<String, dynamic> json, {
    required List<String> targetMuscles,
    UserProfile? profile,
  }) {
    try {
      final muscleValue =
          _jsonValue(json, const ['target_muscles', 'musculos', 'músculos']);
      final parsedMuscles = muscleValue is List
          ? muscleValue
              .map((muscle) => muscle.toString())
              .where((muscle) => muscle.isNotEmpty)
              .toList()
          : targetMuscles;
      final rawExercises = _jsonValue(json, const ['exercises', 'ejercicios']);
      if (rawExercises is! List) return null;

      final exercises = <RoutineExercise>[];
      for (var i = 0; i < rawExercises.length; i++) {
        final item = rawExercises[i];
        if (item is! Map) continue;
        final ex = Map<String, dynamic>.from(item);
        final name = _jsonValue(ex, const ['name', 'nombre', 'ejercicio'])
                ?.toString()
                .trim() ??
            '';
        if (name.isEmpty) continue;
        final loggingType = ExerciseLoggingType.fromJson(
          _jsonValue(ex, const ['logging_type'])?.toString(),
        );
        final isCardio = loggingType == ExerciseLoggingType.cardio;
        final weight = _jsonValue(ex, const ['weight_kg', 'peso']);
        exercises.add(
          RoutineExercise(
            id: '',
            exerciseId: name,
            exerciseName: name,
            orderIndex: exercises.length,
            targetSets: _jsonInt(_jsonValue(ex, const ['sets', 'series']),
                AppConstants.defaultSets),
            targetReps: isCardio
                ? 0
                : _jsonInt(_jsonValue(ex, const ['reps', 'repeticiones']),
                    AppConstants.defaultReps),
            targetWeight: isCardio
                ? null
                : GymWeight.snapKgOrNull(
                    weight is num
                        ? weight.toDouble()
                        : double.tryParse('$weight'),
                    profile?.unitSystem ?? 'kg',
                  ),
            restSeconds: isCardio
                ? 0
                : _jsonInt(
                    _jsonValue(ex, const [
                      'rest_seconds',
                      'descanso',
                      'descanso_segundos'
                    ]),
                    AppConstants.defaultRestSeconds,
                  ),
            loggingType: loggingType,
            targetDurationSeconds:
                _jsonInt(_jsonValue(ex, const ['duration_seconds']), 0) == 0
                    ? null
                    : _jsonInt(_jsonValue(ex, const ['duration_seconds']), 0),
          ),
        );
      }

      if (exercises.isEmpty) return null;
      final rawName =
          _jsonValue(json, const ['name', 'nombre'])?.toString().trim();

      return Routine(
        id: '',
        userId: profile?.id ?? '',
        name: rawName == null || rawName.isEmpty ? 'Rutina IA' : rawName,
        description: _jsonValue(
                json, const ['description', 'descripcion', 'descripción'])
            ?.toString(),
        targetMuscles: parsedMuscles,
        exercises: exercises,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isAiGenerated: true,
      );
    } catch (_) {
      return null;
    }
  }

  static Object? _jsonValue(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      if (json.containsKey(key) && json[key] != null) return json[key];
    }
    return null;
  }

  static int _jsonInt(Object? value, int fallback) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  List<String> _catalogNamesForMuscles(
      List<Exercise> catalog, List<String> targetMuscles) {
    return AiRoutineSanitizer.namesForMuscles(
      AiRoutineSanitizer.catalogForAi(catalog),
      targetMuscles,
    );
  }

  Future<String> _loadUserContext({
    UserProfile? profile,
    Map<String, BodyMetricSnapshot>? bodyMetrics,
    WorkoutWeeklyStats? weeklyStats,
    List<PersonalRecord>? personalRecords,
    List<Workout>? recentWorkouts,
    List<Routine>? routines,
    CoachNutritionSnapshot? nutrition,
    RoutineLimitStatus? routineLimit,
  }) async {
    final metrics =
        bodyMetrics ?? await _profileService.getBodyMetricSnapshots();
    return AiCoachContextBuilder.build(
      profile: profile,
      bodyMetrics: metrics,
      weeklyStats: weeklyStats,
      personalRecords: personalRecords,
      recentWorkouts: recentWorkouts,
      routines: routines,
      nutrition: nutrition,
      routineLimit: routineLimit,
    );
  }

  /// Sugiere peso/reps (o cardio) para todos los ejercicios de un entreno en una sola llamada.
  Future<AiWorkoutSuggestions?> suggestWorkoutSets({
    required UserProfile profile,
    required String payloadJson,
  }) async {
    if (!profile.hasAiKey) return null;

    final lang = _resolveLanguageCode(profile: profile);
    final usesLb = UnitConverter.isLb(profile.unitSystem);
    final weightNote = usesLb
        ? 'El usuario ve libras ENTERAS en entrenos (sin decimales). Responde pesos en weight_kg, pero elige valores que convertidos a lb sean números enteros (ej. 55 lb, no 55.3 lb).'
        : 'Express strength weights as weight_kg. The user only sees kg in .0 or .5 steps (10, 10.5, 20 kg). Never suggest odd decimals like 20.3 kg.';

    final goalBlock = ProactiveWorkoutAiRules.goalProgrammingBlock(profile);

    final systemPrompt = '''
Eres un programador de entrenamiento de FORGEN.
${languageInstruction(lang)}
Responde ÚNICAMENTE con JSON válido. Sin markdown ni texto extra.
$weightNote

$goalBlock

Reglas generales:
- Usa el historial (máx. 5 sesiones), objetivo y experiencia del usuario.
- recovery_pct indica recuperación muscular (100 = totalmente recuperado). Si recovery_pct < 60, no subas peso; mantén o reduce; reduce series de trabajo.
- days_since_last: días desde la última sesión de ese ejercicio.
- last_set_rirs es el RIR de cada serie de la sesión MÁS RECIENTE (set_number + rir). Ese es el que debes usar para decidir progresión, serie por serie.
- latest_session_summary resume la sesión de referencia de pesos (no siempre la más reciente si hay una sesión ligera fantasma); incluye working_weight_kg, weight_pattern, set_weights_kg en orden y su propio last_set_rirs. Si no coincide con el campo last_set_rirs del ejercicio, prioriza el del ejercicio.
- recent_top_set resume la mejor serie reciente.
- Si existe latest_session_summary o recent_top_set, ancla el peso de TRABAJO en working_weight_kg o recent_top_set, no en series de aproximación ni en sesiones con peso claramente inferior al historial reciente.
- current_working_weight_kg / current_set_weights_kg son los pesos YA prellenados del último entreno. Trátalos como el mínimo de las series de TRABAJO.
- Si recovery_pct ≥ 60: el peso de TRABAJO debe ser ≥ current_working_weight_kg y ≥ working_weight_kg. Micro-progresión opcional. PROHIBIDO bajar el peso de trabajo.
- Si recovery_pct < 60: puedes reducir como máximo ~10% el peso de trabajo. Nunca vuelvas a pesos de principiante.
- Las series de aproximación SÍ pueden ser más ligeras. Las de trabajo NO.
- Si weight_pattern es warmup_then_work, pyramid o varied: las series ligeras del inicio NO definen el peso de trabajo; usa working_weight_kg y las reps de las series al ≥85% del máximo.
- Si el usuario ya hizo por ejemplo 30 kg x 10 recientemente con buena recuperación, no sugieras 20 kg x 10 por defecto. Mantén o micro-progresa.
- set_count es la plantilla de la rutina; history_avg_set_count es el promedio histórico. NO estás obligado a mantener set_count: ajusta series según objetivo (incluidas aproximaciones).
- warmup_sets_allowed (por ejercicio): si es true, incluye 1-3 series de aproximación progresivas ANTES del trabajo; si es false, solo series de trabajo directas.
- Puedes devolver MÁS series que set_count cuando añades aproximaciones (hasta 10 totales en fuerza).
- Para cardio (is_cardio true): usa duration_seconds, distance_meters, incline_percent o steps; no uses peso/reps ni aproximaciones.
- Si no hay historial, usa valores conservadores según objetivo y experiencia.
- Devuelve TODOS los ejercicios del payload con su exercise_id exacto.
- En el historial (campo rir de cada set) y en last_set_rirs, rir = repeticiones en reserva de ESA serie (0 = al fallo, 1 = casi al fallo, 2 = margen moderado, 3 = +3, fácil). Úsalo serie por serie, no solo la última.
- Si una serie de trabajo tuvo RIR 0 o 1, no subas su peso salvo objetivo Fuerza y recovery_pct ≥ 60.
- Si tuvo RIR 2, mantén el peso o haz una micro-progresión.
- Si tuvo RIR 3 o más, la serie estuvo fácil: puedes progresar ese peso de trabajo si recovery_pct ≥ 60.
- No inventes RIR. Si no hay last_set_rirs ni rir en el historial, no asumas que la serie fue fácil ni difícil.
''';

    final userPrompt = '''
Datos del entrenamiento a iniciar:
$payloadJson

Responde SOLO con este JSON (ejemplo: compuesto con aproximaciones + aislamiento directo):
{
  "exercises": [
    {
      "exercise_id": "id_compuesto",
      "sets": [
        {"set_number": 1, "weight_kg": 40, "reps": 10},
        {"set_number": 2, "weight_kg": 60, "reps": 5},
        {"set_number": 3, "weight_kg": 80, "reps": 5},
        {"set_number": 4, "weight_kg": 80, "reps": 5},
        {"set_number": 5, "weight_kg": 80, "reps": 5}
      ]
    },
    {
      "exercise_id": "id_aislamiento",
      "sets": [
        {"set_number": 1, "weight_kg": 12, "reps": 12},
        {"set_number": 2, "weight_kg": 12, "reps": 12},
        {"set_number": 3, "weight_kg": 12, "reps": 12}
      ]
    }
  ]
}
''';

    try {
      final response = await _complete(
        profile: profile,
        systemPrompt: systemPrompt,
        userPrompt: userPrompt,
        task: OpenAiTask.workoutSuggest,
        temperature: 0.2,
      );
      return AiWorkoutSuggestionsParser.parse(
        response,
        unitSystem: profile.unitSystem,
      );
    } catch (_) {
      return null;
    }
  }

  /// Estima macros de un alimento por texto (búsqueda / descripción).
  Future<FoodNutritionEstimate?> estimateFoodFromText({
    required String query,
    UserProfile? profile,
    String? catalogFacts,
  }) async {
    final lang = _resolveLanguageCode(profile: profile);
    final system = '''
Eres un nutricionista de FORGEN. ${languageInstruction(lang)}
Responde SOLO JSON válido sin markdown.

Reglas:
- Si el usuario lista varios alimentos, SUMA cada uno por separado. calories_kcal y macros deben ser el TOTAL del plato, nunca solo del ingrediente principal.
- Si hay 2+ ítems en ingredient_portions, calories_kcal DEBE reflejar la suma nutricional de TODOS (ej. huevos + avena, no solo huevos).
- Medidas de volumen: 1 cup avena/oatmeal cruda ≈ 80 g (~300 kcal, ~54 g carbs). 1 large egg ≈ 50 g (~78 kcal).
- Si da calorías explícitas (ej. "56 kcal cada una"), usa ese valor exacto para ese ítem.
- "Sin aceite" en huevos = sin grasa añadida, pero conserva la grasa natural del huevo (~5 g grasa por huevo grande).
- serving_description: describe SOLO lo que el usuario escribió (ej. "3 huevos revueltos"), no uses 100 g por defecto.
- reference_amount_g: peso total estimado en gramos de TODO lo descrito, y nada más.
- NO agregues acompañamientos que el usuario no pidió. Si pide solo huevos revueltos, el plato es solo huevos: sin tortilla, pan, queso, arroz ni aceite.
- SÍ incluye la base que el nombre del plato ya implica: pizza incluye masa de pizza; pupusa incluye masa de maíz; taco incluye tortilla de maíz; burrito y quesadilla incluyen tortilla de harina. El relleno no reemplaza esa base.
- Si no hay gramos, estima UNA pieza comible y no 100 g de puro relleno: 1 pupusa ~150 g (masa ~110 g, relleno ~40 g); 1 rebanada de pizza ~140 g (masa ~80 g, el resto relleno). Varias piezas si el usuario lo dice (2 pupusas, 3 tacos).
- calories_kcal debe ser el TOTAL para reference_amount_g (no confundir con kcal/100g).
- Si el usuario indica gramos (ej. "300 g espagueti", "14g de mantequilla de maní"), usa EXACTAMENTE esos gramos. NUNCA dupliques ni uses porción estándar (ej. 2 cucharadas ~28g) si el usuario dijo otro peso.
- Adjetivos de tamaño modifican el peso estimado: pequeña/chica ~65% de porción típica, grande/gran ~175%. Ej. "gran pechuga de pollo" ≈ 200–220 g, no 100 g genérico.
- Si escribe "Ng de [plato] con [extra]" (ej. "315g de tacos al pastor con costra de queso"), los N gramos son el PESO TOTAL del plato completo, NO del extra. Reparte entre componentes (tacos ~85–90%, extra ~10–15%).
- NUNCA asignes todos los gramos solo al ingrediente después de "con" (ej. NO "queso 315g" para ese ejemplo).
- NUNCA pongas reference_amount_g=300 con calories_kcal de solo 100 g de comida.
- Frutas por peso: manzana ~52 kcal/100g, plátano ~89 kcal/100g.
- Los macros deben ser coherentes con las calorías (proteína/carbs ~4 kcal/g, grasa ~9 kcal/g).
- name: repite el plato que el usuario describió, con preparación si la dio (máx. ~70 caracteres). No inventes acompañamientos.
  Buenos: "3 huevos revueltos", "Avena con plátano" solo si el usuario mencionó ambos.
  Malos: "Comida", "Desayuno", "Huevos revueltos con tortilla" cuando no pidió tortilla.
- ingredients: lo que el usuario mencionó, más la base implícita del plato (masa o tortilla). Nada más.
- ingredient_portions: OBLIGATORIO si hay uno o más componentes. Array con name y grams_g (peso estimado de CADA uno).
  La suma de grams_g debe aproximar reference_amount_g.
  Si el usuario indica gramos explícitos (ej. "300 g espagueti"), usa EXACTAMENTE esos gramos para ese ítem.
  Ejemplo: [{"name": "espagueti cocido", "grams_g": 300}, {"name": "salsa boloñesa", "grams_g": 120}]
''';
    final hints = FoodQueryHints.labeledKcalTotal(query);
    final eggs = FoodQueryHints.eggCount(query);
    final volumePortions = FoodQueryHints.parseVolumePortionsFromQuery(query);
    final hintsBlock = (hints > 0 || eggs > 0 || volumePortions.isNotEmpty)
        ? '''

DATOS OBLIGATORIOS del usuario (debes respetarlos en el total):
${eggs > 0 ? '- $eggs huevo(s) grande(s) sin aceite añadido: ~${eggs * FoodQueryHints.eggKcal} kcal' : ''}
${hints > 0 ? '- Ítems con kcal explícitas en el texto: mínimo $hints kcal (suma exacta de lo indicado)' : ''}
${volumePortions.isNotEmpty ? volumePortions.map((p) => '- ${p.name}: ${p.gramsG.round()} g (respeta este peso en ingredient_portions)').join('\n') : ''}
- calories_kcal DEBE ser >= ${(hints + eggs * FoodQueryHints.eggKcal)} kcal
- Si hay varios alimentos, suma las kcal de CADA ingrediente; no subestimes carbohidratos de cereales (avena, arroz, pasta).
'''
        : '';

    final totalPlate = FoodQueryHints.parseTotalPlateGrams(query);
    final userGrams = FoodQueryHints.parseIngredientGramsFromQuery(query);
    final userGramsBlock = userGrams.isNotEmpty
        ? '''

GRAMOS EXPLÍCITOS del usuario (respétalos en ingredient_portions):
${totalPlate != null ? '- Peso total del plato: ${totalPlate.grams.toStringAsFixed(0)} g (NO asignar todo a un solo complemento)' : ''}
${userGrams.map((p) => '- ${p.name}: ${p.gramsG.toStringAsFixed(0)} g').join('\n')}
'''
        : '';

    final sizeHint = FoodQueryHints.parsePortionSizeMultiplier(query);
    final sizeBlock = sizeHint != 1.0
        ? '''

TAMAÑO indicado en el texto: aplica ~${(sizeHint * 100).round()}% de la porción típica del alimento (no uses 100 g por defecto).
'''
        : '';

    final catalogBlock = catalogFacts == null || catalogFacts.trim().isEmpty
        ? ''
        : '''

DATOS NUTRICIONALES VERIFICADOS DEL CATÁLOGO:
${catalogFacts.trim()}
- Estos valores son autoritativos. No los sustituyas por estimaciones propias.
- Suma estos componentes al total y estima únicamente los ingredientes no cubiertos.
''';

    final user = '''
Comida descrita: "$query"
$hintsBlock$userGramsBlock$sizeBlock$catalogBlock
JSON:
{
  "name": "3 huevos revueltos",
  "brand": null,
  "calories_kcal": 234,
  "protein_g": 19.5,
  "carbs_g": 1.7,
  "fat_g": 16.5,
  "fiber_g": 0,
  "serving_description": "3 huevos revueltos",
  "reference_amount_g": 150,
  "ingredients": ["huevos revueltos"],
  "ingredient_portions": [
    {"name": "huevos revueltos", "grams_g": 150}
  ]
}
''';
    try {
      final response = await _complete(
        profile: profile,
        systemPrompt: system,
        userPrompt: user,
        temperature: 0,
        task: OpenAiTask.quickFoodText,
      );
      final parsed = _parseFoodEstimate(response);
      if (parsed == null) return null;
      return FoodQueryHints.reconcile(query, parsed);
    } catch (_) {
      return null;
    }
  }

  /// Transcribe una nota de voz corta (Quick Add) con Whisper o Gemini.
  Future<String?> transcribeFoodVoiceNote({
    required List<int> audioBytes,
    required String mimeType,
    required String fileExtension,
    UserProfile? profile,
  }) async {
    if (audioBytes.isEmpty) return null;

    final lang = _resolveLanguageCode(profile: profile);
    final provider = _profileService.resolveAiProvider(profile);

    try {
      switch (provider) {
        case AiProvider.openai:
          final apiKey = await _profileService.getApiKey(AiProvider.openai);
          if (apiKey == null || apiKey.isEmpty) return null;
          return _callOpenAIWhisper(
            apiKey: apiKey,
            audioBytes: audioBytes,
            fileExtension: fileExtension,
            language: lang,
            prompt: _foodWhisperPrompt(lang),
          );
        case AiProvider.gemini:
          final apiKey = await _profileService.getApiKey(AiProvider.gemini);
          if (apiKey == null || apiKey.isEmpty) return null;
          return _callGeminiTranscribe(
            apiKey: apiKey,
            audioBytes: audioBytes,
            mimeType: mimeType,
            language: lang,
            prompt: _foodGeminiPrompt(lang),
          );
        case AiProvider.anthropic:
          final openAiKey =
              await _profileService.getApiKey(AiProvider.openai) ??
                  AiSecrets.openAiDefaultKey;
          if (openAiKey == null || openAiKey.isEmpty) return null;
          return _callOpenAIWhisper(
            apiKey: openAiKey,
            audioBytes: audioBytes,
            fileExtension: fileExtension,
            language: lang,
            prompt: _foodWhisperPrompt(lang),
          );
        case AiProvider.none:
          return null;
      }
    } catch (_) {
      return null;
    }
  }

  /// Transcribe audio y estima nutrición (Quick Add por nota de voz).
  Future<FoodNutritionEstimate?> estimateFoodFromVoiceNote({
    required List<int> audioBytes,
    required String mimeType,
    required String fileExtension,
    UserProfile? profile,
  }) async {
    final transcript = await transcribeFoodVoiceNote(
      audioBytes: audioBytes,
      mimeType: mimeType,
      fileExtension: fileExtension,
      profile: profile,
    );
    final query = transcript?.trim();
    if (query == null || query.isEmpty) return null;
    return estimateFoodFromText(query: query, profile: profile);
  }

  /// Transcribe una frase corta del asistente, sin el sesgo de comida.
  Future<String?> transcribeUtterance({
    required List<int> audioBytes,
    required UserProfile? profile,
  }) {
    final lang = _resolveLanguageCode(profile: profile);
    // Lista de vocabulario, no una frase de ejemplo. Whisper trata el prompt
    // como texto ya dicho y se come el inicio si se parece a «hice un dropset».
    final prompt = lang == 'en'
        ? 'drop set, dropset, dropsets, warm-up, to failure, RIR, pounds, kilos, reps, breakfast, lunch, dinner.'
        : 'dropset, dropsets, droset, calentamiento, aproximacion, al fallo, rir, libras, kilos, reps, desayuno, almuerzo, cena.';
    return _transcribeWithPrompt(
      audioBytes: audioBytes,
      mimeType: 'audio/wav',
      fileExtension: 'wav',
      profile: profile,
      prompt: prompt,
      lockLanguage: false,
    );
  }

  /// gpt-4o decide la acción. El parser local solo entra si esta llamada falla.
  Future<VoiceUnderstanding?> interpretVoiceUtterance({
    required String utterance,
    required UserProfile? profile,
    required bool inWorkout,
    required bool confirming,
    String? languageCode,
  }) async {
    final spoken = utterance.trim();
    if (spoken.isEmpty) return null;
    final lang =
        _resolveLanguageCode(languageCode: languageCode, profile: profile);
    final workoutLine = inWorkout
        ? 'Hay un entrenamiento abierto. Agregar un ejercicio es add_exercise, no create_routine.'
        : 'No hay un entrenamiento abierto. No uses log_set, log_sets, add_sets, remove_sets ni set_rest.';
    final confirmLine = confirming
        ? 'Hay una acción esperando sí o no. Usa confirm_yes o confirm_no.'
        : 'No uses confirm_yes ni confirm_no.';
    final system = '''
Eres el intérprete del asistente de voz de FORGEN. ${languageInstruction(lang)}
Responde ÚNICAMENTE con JSON.
$workoutLine
$confirmLine
intent:
- add_exercise: sumar un ejercicio al entrenamiento. query es el ejercicio, músculo o equipo, sin el verbo.
- add_sets: más series del ejercicio actual, sin peso ni reps dichas. count de 1 a 8. set_type es normal, warmup, dropset o failure.
- log_sets: anotó una o varias series, con reps y peso. sets lleva cada serie en el orden en que la dijo. set_type sale de las palabras de la frase y NUNCA es normal si esas palabras están:
  warmup: aproximación, aproximaciones, serie de aproximación, calentamiento, calentamientos, series de calentamiento, warm up, warm-up, series de entrada, series preparatorias, para calentar.
  dropset: drop set, dropsets, drops, serie descendente, descendentes, bajada, bajadas, bajar el peso. Si lo dice una sola vez al inicio, TODAS las series de esa frase son dropset.
  failure: al fallo, hasta el fallo, al fallo muscular, failure, sin reserva.
  normal: varias series dichas de una vez, aunque el peso baje y aunque diga primero y luego. Si la persona dijo RIR, «en reserva» o «me quedaron N», el tipo es normal. Si no lo dijo, no inventes rir. «dropset», «droset», «troset» o «drop set» en el texto es set_type dropset.
  Aunque sea una sola serie, si nombró el tipo usa log_sets y no log_set. Cada serie puede traer rir (0 a 10) si dijo RIR, «en reserva», «me quedaron N» o «reps en reserva». El rir va solo en series normales. Si no lo dijo, omite rir.
- remove_sets: quitar series. count de 1 a 8.
- log_set: una sola serie normal, con un solo peso y unas reps. weight, reps, unit (kg, lb o null) y rir si lo dijo.
- log_food: comió algo o pide anotarlo. query es la comida, sin el verbo y sin el nombre de la comida del día. meal es breakfast, lunch, dinner, snack, o null si no dijo cuál. «Comí pollo» no dice la comida del día: meal null. «En la cena una hamburguesa» es dinner. «Cómo voy de comida» es ask_day, no log_food.
- set_rest: cambiar el descanso. seconds entre 10 y 600.
- ask_day: cómo va el día, la comida, las calorías o la proteína.
- ask_workout: cómo va el entrenamiento abierto.
- ask_record: su récord. query es el ejercicio.
- create_routine: armar una rutina nueva, no un ejercicio suelto.
- answer: una pregunta u otra información que no es una acción de la lista.
- unknown: no se entiende.
Si dice varios pares de reps y peso, van todos en sets y no los juntes en un solo log_set.
«Agrega series de calentamiento, 10 con 60 y 8 con 80» es log_sets con set_type warmup.
«Hice dropsets, 8 con 150, 6 con 100 y 7 con 80» es log_sets con set_type dropset, aunque suene a series normales.
«Hice dropsets, la primera con 75 libras 12 reps, la segunda con 55 libras 10 reps» es log_sets set_type dropset, unit lb. El tipo vale aunque vaya al inicio y aunque diga la primera y la segunda.
«Hice un dropset, primero 150 libras con 8 reps, luego con 100 libras y 6 reps» es log_sets set_type dropset, unit lb, en ese orden. No es log_set ni set_type normal.
«Primero 150 libras con 8 y RIR 2, luego 140 libras con 8 y RIR 2» es log_sets set_type normal, con rir en cada serie. No es dropset.
«Anota 80 kilos por 8 con rir 2» es log_set con rir 2.
{"intent":"log_food","query":"200 gramos de pollo con arroz","meal":"dinner"}
No inventes peso, repeticiones ni segundos si no los dijo.
{"intent":"log_sets","set_type":"dropset","sets":[{"reps":8,"weight":150,"unit":null},{"reps":6,"weight":100,"unit":null},{"reps":7,"weight":80,"unit":null}]}
''';
    final raw = await _complete(
      profile: profile,
      systemPrompt: system,
      userPrompt: spoken,
      task: OpenAiTask.coachChat,
      temperature: 0.1,
      maxTokens: 600,
      jsonMode: true,
    );
    return VoiceUnderstanding.fromModel(_extractJsonMap(raw));
  }

  Future<String?> _transcribeWithPrompt({
    required List<int> audioBytes,
    required String mimeType,
    required String fileExtension,
    required UserProfile? profile,
    required String prompt,
    bool lockLanguage = true,
  }) async {
    if (audioBytes.isEmpty) return null;
    final lang = lockLanguage ? _resolveLanguageCode(profile: profile) : '';
    final provider = _profileService.resolveAiProvider(profile);
    try {
      switch (provider) {
        case AiProvider.openai:
          final apiKey = await _profileService.getApiKey(AiProvider.openai);
          if (apiKey == null || apiKey.isEmpty) return null;
          return _callOpenAIWhisper(
            apiKey: apiKey,
            audioBytes: audioBytes,
            fileExtension: fileExtension,
            language: lang,
            prompt: prompt,
          );
        case AiProvider.gemini:
          final apiKey = await _profileService.getApiKey(AiProvider.gemini);
          if (apiKey == null || apiKey.isEmpty) return null;
          return _callGeminiTranscribe(
            apiKey: apiKey,
            audioBytes: audioBytes,
            mimeType: mimeType,
            language: lang,
            prompt: prompt,
          );
        case AiProvider.anthropic:
          final openAiKey =
              await _profileService.getApiKey(AiProvider.openai) ??
                  AiSecrets.openAiDefaultKey;
          if (openAiKey == null || openAiKey.isEmpty) return null;
          return _callOpenAIWhisper(
            apiKey: openAiKey,
            audioBytes: audioBytes,
            fileExtension: fileExtension,
            language: lang,
            prompt: prompt,
          );
        case AiProvider.none:
          return null;
      }
    } catch (_) {
      return null;
    }
  }

  String _foodWhisperPrompt(String language) => language == 'en'
      ? 'Food description with portions, grams, and ingredients.'
      : 'Descripción de comida con porciones, gramos e ingredientes.';

  String _foodGeminiPrompt(String language) => language == 'en'
      ? 'Transcribe exactly what the speaker says about food they are eating, '
          'including portions and grams if mentioned. Return ONLY the transcription.'
      : 'Transcribe exactamente lo que dice sobre la comida que está comiendo, '
          'incluyendo porciones y gramos si los menciona. Devuelve SOLO la transcripción.';

  Future<String?> _callOpenAIWhisper({
    required String apiKey,
    required List<int> audioBytes,
    required String fileExtension,
    required String language,
    required String prompt,
  }) async {
    final normalizedLang = language == 'en'
        ? 'en'
        : language == 'es'
            ? 'es'
            : '';
    final isByok = await _usesUserOwnedOpenAiKey();
    if (!isByok &&
        !_proxyUnavailableInSession &&
        SupabaseService.isAuthenticated) {
      try {
        final proxyResp = await SupabaseService.client.functions.invoke(
          'ai-proxy',
          body: {
            'kind': 'transcribe',
            'audio_base64': base64Encode(audioBytes),
            'extension': fileExtension,
            if (normalizedLang.isNotEmpty) 'language': normalizedLang,
            'prompt': prompt,
          },
        ).timeout(const Duration(seconds: 40));
        if (proxyResp.status == 200 && proxyResp.data is Map) {
          final text = ((proxyResp.data as Map)['text'] as String?)?.trim();
          if (text != null && text.isNotEmpty) return text;
        }
        if (proxyResp.status == 503) {
          _proxyUnavailableInSession = true;
        }
      } catch (_) {
        _proxyUnavailableInSession = true;
      }
    }

    for (final model in const ['gpt-4o-mini-transcribe', 'whisper-1']) {
      try {
        final request = http.MultipartRequest(
          'POST',
          Uri.parse('https://api.openai.com/v1/audio/transcriptions'),
        );
        request.headers['Authorization'] = 'Bearer $apiKey';
        request.fields['model'] = model;
        if (normalizedLang.isNotEmpty) {
          request.fields['language'] = normalizedLang;
        }
        request.fields['prompt'] = prompt;
        request.files.add(
          http.MultipartFile.fromBytes(
            'file',
            audioBytes,
            filename: 'voice_note.$fileExtension',
          ),
        );

        final streamed =
            await request.send().timeout(const Duration(seconds: 45));
        final response = await http.Response.fromStream(streamed)
            .timeout(const Duration(seconds: 45));
        if (response.statusCode != 200) continue;

        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          final text = (data['text'] as String?)?.trim();
          if (text != null && text.isNotEmpty) return text;
        }
      } catch (_) {
        continue;
      }
    }
    throw Exception('Audio transcription failed');
  }

  Future<String?> _callGeminiTranscribe({
    required String apiKey,
    required List<int> audioBytes,
    required String mimeType,
    required String language,
    required String prompt,
  }) async {
    if (language.isEmpty && prompt.isEmpty) return null;

    final response = await http
        .post(
          Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$apiKey',
          ),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {'text': prompt},
                  {
                    'inline_data': {
                      'mime_type': mimeType,
                      'data': base64Encode(audioBytes),
                    },
                  },
                ],
              },
            ],
            'generationConfig': {'maxOutputTokens': 500, 'temperature': 0},
          }),
        )
        .timeout(const Duration(seconds: 45));

    if (response.statusCode != 200) {
      throw Exception('Gemini transcribe error: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return _readGeminiText(data)?.trim();
  }

  String? _readGeminiText(Map<String, dynamic> data) {
    final candidates = data['candidates'];
    if (candidates is! List || candidates.isEmpty) return null;
    final first = candidates.first;
    if (first is! Map<String, dynamic>) return null;
    final content = first['content'];
    if (content is! Map<String, dynamic>) return null;
    final parts = content['parts'];
    if (parts is! List || parts.isEmpty) return null;
    final part = parts.first;
    if (part is! Map<String, dynamic>) return null;
    final text = part['text'];
    return text is String ? text : null;
  }

  /// Lee una foto y devuelve el JSON del modelo. La imagen no se guarda.
  Future<String?> readImageJson({
    required List<int> imageBytes,
    required String prompt,
    UserProfile? profile,
  }) async {
    if (imageBytes.isEmpty) return null;
    if (!await _profileService.hasUsableAiKey(profile)) return null;
    final creds = await _resolveCredentials(profile);
    try {
      switch (creds.provider) {
        case AiProvider.openai:
          return await _callOpenAIVision(
            creds.apiKey,
            prompt,
            imageBytes,
            jsonMode: true,
            task: OpenAiTask.foodVision,
            maxTokens: 700,
          );
        case AiProvider.gemini:
          return await _callGeminiVision(
            creds.apiKey,
            prompt,
            imageBytes,
            maxTokens: 700,
          );
        case AiProvider.anthropic:
          return await _callAnthropicVision(
            creds.apiKey,
            prompt,
            imageBytes,
            maxTokens: 700,
          );
        case AiProvider.none:
          return null;
      }
    } catch (_) {
      return null;
    }
  }

  /// Estima macros desde foto (OpenAI vision o Gemini).
  Future<FoodNutritionEstimate?> estimateFoodFromImage({
    required List<int> imageBytes,
    UserProfile? profile,
    String? userContext,
  }) async {
    if (!await _profileService.hasUsableAiKey(profile)) return null;

    final aiProvider = _profileService.resolveAiProvider(profile);
    final apiKey = await _profileService.getApiKey(aiProvider);
    if (apiKey == null || apiKey.isEmpty) return null;

    final lang = _resolveLanguageCode(profile: profile);
    final extra = userContext?.trim() ?? '';
    final contextBlock = extra.isEmpty
        ? ''
        : '''

Contexto adicional del usuario (prioriza esto si contradice o aclara la foto; no ignores ingredientes, cantidades, aceite, salsas o método de cocción que mencione):
"$extra"
''';
    final prompt = '''
Identifica la comida en la imagen y estima nutrición de la porción visible en el plato.$contextBlock
${languageInstruction(lang)}
Responde SOLO JSON válido sin markdown.

Reglas:
- Si aparece una balanza de cocina con display numérico legible, usa ESE peso en gramos como reference_amount_g (prioridad sobre estimación visual del plato).
- Lee dígitos de la pantalla (g, kg, oz, lb) y convierte todo a gramos totales del alimento pesado.
- Si la foto muestra comida en un plato/bowl Y una balanza en la misma imagen, el número de la balanza es el peso de referencia.
- reference_amount_g: peso total estimado en gramos de TODO lo visible (no uses 100 por defecto).
- calories_kcal, protein_g, carbs_g, fat_g: TOTALES reales para esa porción (NUNCA dejes 0 si hay comida visible; no uses valores por 100 g).
- Calcula calories_kcal como suma de la densidad típica de cada ingrediente × sus grams_g.
- serving_description: describe la porción real (ej. "1 plato ~280 g", "2 tacos ~180 g").
- Si hay varios ítems, inclúyelos en ingredients y suma todo en reference_amount_g.
- name: identifica el plato con DETALLE: proteína principal, guarnición, salsa o método de cocción si se ven (máx. ~70 caracteres).
  Buenos: "Pechuga de pollo a la plancha con arroz blanco y brócoli", "Tacos de bistec con cebolla y cilantro", "Ensalada César con pollo empanizado".
  Malos: "Comida", "Plato", "Almuerzo", "Pollo", "Arroz con algo".
- ingredients: lista cada componente visible, incluida la base. Pizza incluye masa; pupusa incluye masa de maíz; taco, burrito y quesadilla incluyen su tortilla; incluye arroz, salsa o guarnición si se ven. No describas solo el relleno.
- En una pizza o una pupusa, la masa suele ser la mayor parte del peso. Una rebanada de pizza delgada ronda 140 g; una pupusa ronda 150 g. No uses 100 g de puro pepperoni o puro chicharrón.
- calories_kcal es la suma de la densidad típica de cada componente por sus grams_g.
- ingredient_portions: OBLIGATORIO si hay varios componentes. Array de objetos con name y grams_g (peso estimado de cada uno).
  La suma de grams_g debe aproximar reference_amount_g.
  Ejemplo: [{"name": "pechuga de pollo", "grams_g": 150}, {"name": "arroz blanco", "grams_g": 120}, {"name": "brócoli", "grams_g": 50}]

JSON:
{
  "name": "Pechuga de pollo a la plancha con arroz blanco y brócoli",
  "brand": null,
  "calories_kcal": 464,
  "protein_g": 51,
  "carbs_g": 37,
  "fat_g": 6,
  "fiber_g": 2,
  "serving_description": "1 plato ~320 g",
  "reference_amount_g": 320,
  "ingredients": ["pechuga de pollo", "arroz blanco", "brócoli"],
  "ingredient_portions": [
    {"name": "pechuga de pollo", "grams_g": 150},
    {"name": "arroz blanco", "grams_g": 120},
    {"name": "brócoli", "grams_g": 50}
  ]
}
''';

    try {
      final String response;
      switch (aiProvider) {
        case AiProvider.openai:
          response = await _callOpenAIVision(apiKey, prompt, imageBytes);
        case AiProvider.gemini:
          response = await _callGeminiVision(apiKey, prompt, imageBytes);
        case AiProvider.anthropic:
          response = await _callAnthropicVision(apiKey, prompt, imageBytes);
        case AiProvider.none:
          return null;
      }
      final parsed = _parseFoodEstimate(response);
      if (parsed == null) return null;
      return FoodQueryHints.reconcilePhotoEstimate(parsed, query: extra);
    } catch (_) {
      return null;
    }
  }

  /// Aplica una corrección del usuario sin rehacer el plato desde cero.
  Future<FoodNutritionEstimate?> reviseFoodEstimate({
    required FoodNutritionEstimate previous,
    required String correction,
    List<int>? imageBytes,
    UserProfile? profile,
  }) async {
    final trimmed = correction.trim();
    if (trimmed.isEmpty) return null;

    final lang = _resolveLanguageCode(profile: profile);
    final system = _foodRevisionSystemPrompt(lang);
    final user = _foodRevisionUserPrompt(previous, trimmed);

    try {
      final aiProvider = _profileService.resolveAiProvider(profile);
      final canUseVision = imageBytes != null &&
          imageBytes.isNotEmpty &&
          await _profileService.hasUsableAiKey(profile);

      final String response;
      if (canUseVision) {
        final apiKey = await _profileService.getApiKey(aiProvider);
        if (apiKey == null || apiKey.isEmpty) return null;
        final visionPrompt = '$system\n\n$user';
        switch (aiProvider) {
          case AiProvider.openai:
            response =
                await _callOpenAIVision(apiKey, visionPrompt, imageBytes);
          case AiProvider.gemini:
            response =
                await _callGeminiVision(apiKey, visionPrompt, imageBytes);
          case AiProvider.anthropic:
            response =
                await _callAnthropicVision(apiKey, visionPrompt, imageBytes);
          case AiProvider.none:
            return null;
        }
      } else {
        response = await _complete(
          profile: profile,
          systemPrompt: system,
          userPrompt: user,
          task: OpenAiTask.foodRevision,
          temperature: 0.1,
        );
      }

      final parsed = _parseFoodEstimate(response);
      if (parsed == null) return null;
      final stabilized = FoodEstimateParser.stabilizeRevision(
        previous: previous,
        revised: parsed,
        correction: trimmed,
      );
      return FoodQueryHints.reconcilePhotoEstimate(
        stabilized,
        query: '${previous.name} $trimmed',
      );
    } catch (_) {
      return null;
    }
  }

  String _foodRevisionSystemPrompt(String lang) {
    return '''
Eres un nutricionista de FORGEN. ${languageInstruction(lang)}
El usuario ya tiene una estimación y pide un AJUSTE puntual, no un plato nuevo.
Responde SOLO JSON válido sin markdown.

Reglas obligatorias:
- Conserva TODOS los ingredientes y componentes de la estimación anterior salvo que la corrección pida explícitamente quitar algo.
- Si corrige un ingrediente (ej. cerdo→pollo, arroz frito→arroz blanco), cambia SOLO ese ítem y recalcula macros totales del plato completo.
- NO elimines otros alimentos del plato (arroz, brócoli, verduras, etc.) al corregir un solo ítem.
- Si la corrección menciona peso en gramos o hay balanza visible en la imagen, actualiza reference_amount_g con ese peso.
- ingredients debe listar TODOS los componentes finales del plato, no solo el corregido.
- ingredient_portions: si hay varios componentes, incluye name y grams_g de cada uno; la suma debe aproximar reference_amount_g.
- Si actualizas ingredientes o preparación, actualiza también name para que siga siendo específico y descriptivo.
- calories_kcal y macros son TOTALES para reference_amount_g del plato completo.
- Los macros deben ser coherentes con las calorías.
''';
  }

  String _foodRevisionUserPrompt(
      FoodNutritionEstimate previous, String correction) {
    final contextJson =
        jsonEncode(FoodEstimateParser.toRevisionContext(previous));
    return '''
ESTIMACIÓN ANTERIOR (base obligatoria):
$contextJson

CORRECCIÓN DEL USUARIO:
"$correction"

Devuelve la estimación ACTUALIZADA del plato completo aplicando solo la corrección.
Nunca dejes calories_kcal en 0 si hay comida; recalcula macros totales de la porción.
JSON:
{
  "name": "nombre específico del plato con ingredientes visibles",
  "brand": null,
  "calories_kcal": 420,
  "protein_g": 32,
  "carbs_g": 40,
  "fat_g": 12,
  "fiber_g": 4,
  "serving_description": "1 plato ~280 g",
  "reference_amount_g": 280,
  "ingredients": ["todos los ingredientes del plato"],
  "ingredient_portions": [
    {"name": "ingrediente 1", "grams_g": 120},
    {"name": "ingrediente 2", "grams_g": 80}
  ]
}
''';
  }

  FoodNutritionEstimate? _parseFoodEstimate(String response) {
    return FoodEstimateParser.parse(response);
  }

  Future<String> _callOpenAIVision(
    String apiKey,
    String prompt,
    List<int> imageBytes, {
    bool jsonMode = true,
    OpenAiTask task = OpenAiTask.foodVision,
    int maxTokens = 1500,
    double temperature = 0.1,
  }) async {
    final b64 = base64Encode(imageBytes);
    final isByok = await _usesUserOwnedOpenAiKey();
    if (!isByok &&
        !_proxyUnavailableInSession &&
        SupabaseService.isAuthenticated) {
      try {
        final proxyResp = await SupabaseService.client.functions.invoke(
          'ai-proxy',
          body: {
            'kind': 'vision',
            'task': task.code,
            'prompt': prompt,
            'image_base64': b64,
            'json_mode': jsonMode,
            'max_tokens': maxTokens,
            'temperature': temperature,
          },
        ).timeout(const Duration(seconds: 50));
        if (proxyResp.status == 200 && proxyResp.data is Map) {
          final content = (proxyResp.data as Map)['content'] as String?;
          if (content != null && content.trim().isNotEmpty) return content;
        }
        if (proxyResp.status == 503) {
          _proxyUnavailableInSession = true;
        }
      } catch (_) {
        _proxyUnavailableInSession = true;
      }
    }

    final response = await http.post(
      Uri.parse('https://api.openai.com/v1/chat/completions'),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': task.model,
        'messages': [
          {
            'role': 'user',
            'content': [
              {'type': 'text', 'text': prompt},
              {
                'type': 'image_url',
                'image_url': {'url': 'data:image/jpeg;base64,$b64'},
              },
            ],
          },
        ],
        'max_tokens': maxTokens,
        'temperature': temperature,
        if (jsonMode) 'response_format': {'type': 'json_object'},
      }),
    );
    if (response.statusCode != 200) {
      throw Exception('Error OpenAI vision: ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['choices'][0]['message']['content'] as String;
  }

  /// Revisión ejecutiva semanal (GPT-4o) cruzando entrenos, nutrición y peso.
  Future<String> generateSmartWeeklyReview({
    required UserProfile? profile,
    List<Workout>? recentWorkouts,
    Map<String, BodyMetricSnapshot>? bodyMetrics,
    WorkoutWeeklyStats? weeklyStats,
    List<PersonalRecord>? personalRecords,
    List<Routine>? routines,
    CoachNutritionSnapshot? nutrition,
    String? languageCode,
  }) async {
    final lang =
        _resolveLanguageCode(languageCode: languageCode, profile: profile);
    final context = await _loadUserContext(
      profile: profile,
      bodyMetrics: bodyMetrics,
      weeklyStats: weeklyStats,
      personalRecords: personalRecords,
      recentWorkouts: recentWorkouts,
      routines: routines,
      nutrition: nutrition,
    );
    final isEn = lang == 'en';
    final system = isEn
        ? 'You are FORGEN Head Coach. Write a crisp, motivating, evidence-based weekly audit with 3 sections: 1) Wins & Consistency, 2) Nutrition & Recovery Balance, 3) Exact 3 Adjustments for Next Week. Never invent unlogged data.'
        : 'Eres el Head Coach de FORGEN. Escribe una auditoría semanal ejecutiva, directa y basada en evidencia con 3 secciones breves: 1) Logros y constancia real, 2) Balance nutrición y recuperación, 3) Tus 3 ajustes exactos para la próxima semana. Nunca inventes datos no registrados.';
    final user = isEn
        ? 'Analyze my past 7 days and give me my concrete weekly review:\n\n$context'
        : 'Analiza mis últimos 7 días y dame mi revisión semanal accionable:\n\n$context';
    return _complete(
      profile: profile,
      systemPrompt: profile?.isMinor == true ? '$system\n$_youthNutrition' : system,
      userPrompt: user,
      task: OpenAiTask.weeklyReview,
      temperature: 0.45,
    );
  }

  /// Genera un plan nutricional estructurado de 7 días + lista del súper (GPT-4o).
  Future<Map<String, dynamic>?> generateMealPlan({
    required int dailyCalories,
    required int dailyProteinG,
    required String preferences,
    UserProfile? profile,
    String? languageCode,
  }) async {
    final lang =
        _resolveLanguageCode(languageCode: languageCode, profile: profile);
    final isEn = lang == 'en';
    final dayWord = isEn ? 'Day' : 'Día';
    final system = '''
Eres el nutricionista deportivo principal de FORGEN. ${languageInstruction(lang)}
${profile?.isMinor == true ? _youthNutrition : ''}
Responde ÚNICAMENTE con JSON válido.
El array "days" tiene EXACTAMENTE 7 objetos: $dayWord 1, $dayWord 2, $dayWord 3, $dayWord 4, $dayWord 5, $dayWord 6 y $dayWord 7.
Cada día tiene 4 comidas (breakfast, lunch, dinner, snack) que suman cerca de $dailyCalories kcal y ${dailyProteinG}g de proteína.
Un plan de 1 o 2 días está incompleto: no cierres el JSON antes del $dayWord 7.
Nombres de una sola línea. Incluye la lista de compras consolidada de toda la semana.
Forma de cada día (repite esta forma siete veces):
{
  "title": "${isEn ? '7-Day Plan' : 'Menú de 7 días'}",
  "days": [
    {
      "day_label": "$dayWord 1",
      "total_kcal": $dailyCalories,
      "total_protein_g": $dailyProteinG,
      "meals": [
        {"meal_type": "breakfast", "name": "nombre corto", "serving": "gramos", "calories_kcal": 480, "protein_g": 38, "carbs_g": 45, "fat_g": 14},
        {"meal_type": "lunch", "name": "nombre corto", "serving": "gramos", "calories_kcal": 620, "protein_g": 45, "carbs_g": 55, "fat_g": 18},
        {"meal_type": "dinner", "name": "nombre corto", "serving": "gramos", "calories_kcal": 580, "protein_g": 42, "carbs_g": 50, "fat_g": 16},
        {"meal_type": "snack", "name": "nombre corto", "serving": "gramos", "calories_kcal": 220, "protein_g": 20, "carbs_g": 18, "fat_g": 6}
      ]
    }
  ],
  "shopping_list": [
    {"category": "${isEn ? 'Proteins' : 'Proteínas'}", "items": ["pechuga de pollo", "huevos"]}
  ]
}
''';
    final user = preferences.trim().isEmpty
        ? (isEn
            ? 'Build all 7 days for $dailyCalories kcal and ${dailyProteinG}g protein. Do not stop at day 2.'
            : 'Arma los 7 días completos para $dailyCalories kcal y ${dailyProteinG}g de proteína. No te detengas en el día 2.')
        : 'Meta: $dailyCalories kcal, ${dailyProteinG}g proteína. Los 7 días, sin cortar en el día 2. Preferencias/ingredientes/restricciones: $preferences';

    final raw = await _complete(
      profile: profile,
      systemPrompt: system,
      userPrompt: user,
      task: OpenAiTask.mealPlan,
      temperature: 0.4,
      // 7 días × 4 comidas no caben en el tope corto: el modelo cerraba el JSON en el día 2.
      maxTokens: 8000,
      proxyTimeout: const Duration(seconds: 90),
    );
    final plan = _extractJsonMap(raw);
    if (plan == null) return null;
    return _fillMealPlanDays(
      plan,
      profile: profile,
      dailyCalories: dailyCalories,
      dailyProteinG: dailyProteinG,
      preferences: preferences,
      isEn: isEn,
      dayWord: dayWord,
    );
  }

  Future<Map<String, dynamic>> _fillMealPlanDays(
    Map<String, dynamic> plan, {
    required UserProfile? profile,
    required int dailyCalories,
    required int dailyProteinG,
    required String preferences,
    required bool isEn,
    required String dayWord,
  }) async {
    final days = plan['days'];
    if (days is! List || days.length >= 7) return plan;

    final have = days.length;
    final raw = await _complete(
      profile: profile,
      systemPrompt: '''
Eres el nutricionista de FORGEN. Responde ÚNICAMENTE con JSON válido.
${profile?.isMinor == true ? _youthNutrition : ''}
Faltan los días ${have + 1} a 7. Devuelve solo esos días, del $dayWord ${have + 1} al $dayWord 7.
Cada día tiene 4 comidas y suma cerca de $dailyCalories kcal y ${dailyProteinG}g de proteína.
Incluye shopping_list de la semana completa.
{"days":[{"day_label":"$dayWord ${have + 1}","total_kcal":$dailyCalories,"total_protein_g":$dailyProteinG,"meals":[{"meal_type":"breakfast","name":"nombre","serving":"gramos","calories_kcal":480,"protein_g":38,"carbs_g":45,"fat_g":14}]}],"shopping_list":[{"category":"${isEn ? 'Proteins' : 'Proteínas'}","items":["pollo"]}]}
''',
      userPrompt: preferences.trim().isEmpty
          ? (isEn
              ? 'Continue the week from day ${have + 1} through day 7.'
              : 'Sigue la semana desde el $dayWord ${have + 1} hasta el $dayWord 7.')
          : 'Preferencias: ${preferences.trim()}. Días ${have + 1} a 7.',
      task: OpenAiTask.mealPlan,
      temperature: 0.4,
      maxTokens: 8000,
      proxyTimeout: const Duration(seconds: 90),
    );
    final extra = _extractJsonMap(raw);
    final more = extra?['days'];
    if (more is List && more.isNotEmpty) {
      final seen = <String>{
        for (final day in days)
          if (day is Map) '${day['day_label']}'.trim().toLowerCase(),
      };
      final merged = [...days];
      for (final day in more) {
        if (day is! Map) continue;
        final label = '${day['day_label']}'.trim().toLowerCase();
        if (label.isNotEmpty && seen.contains(label)) continue;
        if (label.isNotEmpty) seen.add(label);
        merged.add(day);
        if (merged.length >= 7) break;
      }
      plan['days'] = merged;
    }
    final shopping = extra?['shopping_list'];
    if (shopping is List && shopping.isNotEmpty) {
      plan['shopping_list'] = shopping;
    }
    return plan;
  }

  /// Receta de una sola comida del menú: gramos pesables y pasos, cuadrada a sus macros.
  Future<Map<String, dynamic>?> generateMealRecipeDetail({
    required String mealName,
    required int caloriesKcal,
    required int proteinG,
    double? carbsG,
    double? fatG,
    String? serving,
    String? preferences,
    UserProfile? profile,
    String? languageCode,
  }) async {
    final lang =
        _resolveLanguageCode(languageCode: languageCode, profile: profile);
    final limits = <String>[
      if ((preferences ?? '').trim().isNotEmpty) preferences!.trim(),
      if ((serving ?? '').trim().isNotEmpty)
        'Porción ya indicada: ${serving!.trim()}',
    ].join('\n');
    final carbClause =
        carbsG == null ? '' : ', ${carbsG.round()}g de carbohidratos';
    final fatClause = fatG == null ? '' : ' y ${fatG.round()}g de grasa';
    final system = '''
Eres chef deportivo y nutricionista de FORGEN. ${languageInstruction(lang)}
Escribe la receta en el mismo idioma del nombre del plato.
Responde ÚNICAMENTE con JSON válido.
El plato es UNA porción que debe quedar cerca de $caloriesKcal kcal y ${proteinG}g de proteína$carbClause$fatClause.
Cada ingrediente lleva gramos que la persona puede pesar en una báscula de cocina. Si es una unidad (huevo, rebanada, tortilla), igual indica su peso en gramos.
No uses ingredientes que la persona haya rechazado. Cocina de casa, sin técnicas de restaurante.
Estructura JSON exacta:
{
  "prep_minutes": 15,
  "ingredients": [
    {"name": "claras de huevo", "grams": 180},
    {"name": "pan integral", "grams": 40}
  ],
  "steps": ["Paso concreto y corto.", "Siguiente paso."]
}
Entre 4 y 8 ingredientes y entre 3 y 6 pasos.
''';
    final user = '''
Plato: $mealName
${limits.isEmpty ? '' : '\n$limits'}
''';
    final raw = await _complete(
      profile: profile,
      systemPrompt: system,
      userPrompt: user,
      task: OpenAiTask.pantryRecipe,
      temperature: 0.4,
    );
    return _extractJsonMap(raw);
  }

  /// Genera al instante una receta macro-amigable con lo que el usuario tiene en casa (GPT-4o).
  Future<Map<String, dynamic>?> generatePantryRecipe({
    required String ingredientsOnHand,
    required int targetCalories,
    required int targetProteinG,
    UserProfile? profile,
    String? languageCode,
    String? mealLabel,
  }) async {
    final lang =
        _resolveLanguageCode(languageCode: languageCode, profile: profile);
    final system = '''
Eres chef deportivo y nutricionista de FORGEN. ${languageInstruction(lang)}
Responde ÚNICAMENTE con JSON válido.
Crea UNA comida del día con los ingredientes que la persona tiene. No armes el resto del día.
${profile?.isMinor == true ? _youthNutrition : 'No pases de la meta de esta comida. Porciones de casa: pechuga hasta 220 g, arroz o pasta cocidos hasta 250 g, aceite hasta 15 g. Si te pasas, baja los gramos.'}
Cada kcal sale de los gramos por la densidad. No escribas la meta como si fuera el total del plato.

Densidad por 100 g, para calcular cada kcal:
- pechuga de pollo cocida ~165 kcal, ~31 g proteína
- arroz cocido ~130 kcal
- verdura mixta ~35 kcal
- aceite de oliva ~900 kcal (15 g ≈ 135 kcal)
- huevo entero ~140 kcal por 100 g (~70 kcal la unidad de 50 g)
- pasta cocida ~130 kcal

Cada ingrediente lleva sus gramos y sus propios kcal y macros. El total del plato es la suma.
El ejemplo solo enseña el formato. El plato tiene que salir de los ingredientes de la petición; no copies este ejemplo.
{
  "name": "Avena con huevo",
  "prep_minutes": 10,
  "servings": 1,
  "ingredients": [
    {"name": "huevo", "grams": 100, "kcal": 140, "protein_g": 13, "carbs_g": 1, "fat_g": 10, "fiber_g": 0},
    {"name": "avena", "grams": 40, "kcal": 152, "protein_g": 5, "carbs_g": 27, "fat_g": 3, "fiber_g": 4}
  ],
  "steps": ["Cocina la avena.", "Haz el huevo y sírvelo encima."]
}
''';
    final raw = await _complete(
      profile: profile,
      systemPrompt: system,
      userPrompt: '''
Ingredientes que tengo: $ingredientsOnHand
Comida: ${mealLabel ?? 'plato'}. Cerca de $targetCalories kcal y cerca de $targetProteinG g de proteína.
Es una comida del día. No cubras el presupuesto que queda para las otras.
''',
      task: OpenAiTask.pantryRecipe,
      temperature: 0.4,
    );
    final parsed = _extractJsonMap(raw);
    if (parsed == null) return null;
    return PantryRecipeMacros.tally(
      parsed,
      targetCalories: profile?.isMinor == true ? null : targetCalories,
    );
  }

  /// Diagnóstico visual deportivo de progreso/simetría corporal (GPT-4o visión).
  Future<Map<String, dynamic>?> analyzeBodyProgressPhoto({
    required List<int> imageBytes,
    UserProfile? profile,
    String? languageCode,
  }) async {
    final credentials = await _resolveCredentials(profile);
    final lang =
        _resolveLanguageCode(languageCode: languageCode, profile: profile);
    final prompt = '''
Eres coach de FORGEN, especialista en estética y simetría de culturismo natural. ${languageInstruction(lang)}
No eres médico. No diagnostiques lesiones, porcentaje de grasa ni salud. No uses lenguaje que avergüence el cuerpo.
Describe solo lo que la foto muestra. Si un grupo no se ve, dilo en ese apartado en vez de inventarlo.
Sé concreto: nombra músculos, el desbalance que se aprecia y qué harías en el gimnasio esta semana.
Responde ÚNICAMENTE con JSON válido:
{
  "summary": "3 o 4 frases: estructura, desarrollo general y lo que más llama la atención",
  "posture": "hombros, cadera, brazos y torso. Si la pose no deja verlo, dilo",
  "symmetry": "izquierda contra derecha y tren superior contra inferior, solo con lo visible",
  "strong_points": [
    {"area": "Hombros", "detail": "qué se ve desarrollado y por qué destaca"}
  ],
  "priority_focus": [
    {"area": "Espalda", "detail": "qué se ve menos desarrollado", "why": "qué cambiaría en el físico"}
  ],
  "training_plan": [
    {"focus": "Espalda", "weekly_sets": "12-16 series efectivas", "exercises": ["jalón al pecho", "remo con barra"]}
  ],
  "training_tip": "un ajuste concreto para la próxima semana de entreno"
}
Incluye 2 o 3 puntos fuertes, 2 o 3 prioridades y un bloque de plan por cada prioridad.
''';
    final String raw;
    switch (credentials.provider) {
      case AiProvider.openai:
        raw = await _callOpenAIVision(
          credentials.apiKey,
          prompt,
          imageBytes,
          task: OpenAiTask.bodyVision,
          maxTokens: 1800,
          temperature: 0.35,
        );
      case AiProvider.gemini:
        raw = await _callGeminiVision(
          credentials.apiKey,
          prompt,
          imageBytes,
          maxTokens: 1800,
        );
      case AiProvider.anthropic:
        raw = await _callAnthropicVision(
          credentials.apiKey,
          prompt,
          imageBytes,
          maxTokens: 1800,
        );
      case AiProvider.none:
        return null;
    }
    return _extractJsonMap(raw);
  }

  Map<String, dynamic>? _extractJsonMap(String raw) {
    final trimmed = raw.trim();
    try {
      final direct = jsonDecode(trimmed);
      if (direct is Map<String, dynamic>) return direct;
    } catch (_) {}
    final start = trimmed.indexOf('{');
    final end = trimmed.lastIndexOf('}');
    if (start >= 0 && end > start) {
      try {
        final sub = jsonDecode(trimmed.substring(start, end + 1));
        if (sub is Map<String, dynamic>) return sub;
      } catch (_) {}
    }
    return null;
  }

  Future<String> _callGeminiVision(
    String apiKey,
    String prompt,
    List<int> imageBytes, {
    int maxTokens = 800,
  }) async {
    final b64 = base64Encode(imageBytes);
    final response = await http.post(
      Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$apiKey',
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt},
              {
                'inline_data': {'mime_type': 'image/jpeg', 'data': b64}
              },
            ],
          },
        ],
        'generationConfig': {'maxOutputTokens': maxTokens, 'temperature': 0.3},
      }),
    );
    if (response.statusCode != 200) {
      throw Exception('Error Gemini vision: ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['candidates'][0]['content']['parts'][0]['text'] as String;
  }

  Future<String> _callAnthropicVision(
    String apiKey,
    String prompt,
    List<int> imageBytes, {
    int maxTokens = 800,
  }) async {
    final b64 = base64Encode(imageBytes);
    final response = await http.post(
      Uri.parse('https://api.anthropic.com/v1/messages'),
      headers: {
        'x-api-key': apiKey,
        'anthropic-version': '2023-06-01',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': 'claude-3-5-haiku-latest',
        'max_tokens': maxTokens,
        'messages': [
          {
            'role': 'user',
            'content': [
              {
                'type': 'image',
                'source': {
                  'type': 'base64',
                  'media_type': 'image/jpeg',
                  'data': b64,
                },
              },
              {'type': 'text', 'text': prompt},
            ],
          },
        ],
        'temperature': 0.3,
      }),
    );
    if (response.statusCode != 200) {
      throw Exception('Error Anthropic vision: ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final content = data['content'] as List<dynamic>;
    return content.first['text'] as String;
  }
}
