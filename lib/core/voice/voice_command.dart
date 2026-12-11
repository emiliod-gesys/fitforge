import '../utils/exercise_text_search.dart';

sealed class VoiceIntent {
  const VoiceIntent();
}

class VoiceAskDay extends VoiceIntent {
  const VoiceAskDay();
}

class VoiceAskWorkout extends VoiceIntent {
  const VoiceAskWorkout();
}

class VoiceAskRecord extends VoiceIntent {
  const VoiceAskRecord(this.query);
  final String query;
}

class VoiceAddExercise extends VoiceIntent {
  const VoiceAddExercise(this.query);
  final String query;
}

class VoiceAddSets extends VoiceIntent {
  const VoiceAddSets({this.count = 1, this.setType = 'normal'});
  final int count;

  /// `normal`, `warmup`, `dropset` o `failure`.
  final String setType;
}

class VoiceLoggedEntry {
  const VoiceLoggedEntry({this.weight, required this.reps, this.unit, this.rir});

  final double? weight;
  final int reps;
  final String? unit;

  /// Repeticiones en reserva. Solo cuando la persona lo dijo.
  final int? rir;

  VoiceLoggedEntry withRir(int? value) =>
      VoiceLoggedEntry(weight: weight, reps: reps, unit: unit, rir: value ?? rir);
}

class VoiceLogSets extends VoiceIntent {
  const VoiceLogSets({required this.setType, required this.entries});

  /// `normal`, `warmup`, `dropset` o `failure`.
  final String setType;
  final List<VoiceLoggedEntry> entries;
}

class VoiceSetRest extends VoiceIntent {
  const VoiceSetRest(this.seconds);
  final int seconds;
}

class VoiceLogSet extends VoiceIntent {
  const VoiceLogSet({
    required this.weight,
    required this.reps,
    this.unit,
    this.rir,
  });

  final double weight;
  final int reps;

  /// `kg` o `lb` si lo dijo. `null` usa la unidad del perfil.
  final String? unit;

  /// Repeticiones en reserva, de 0 a 10.
  final int? rir;
}

class VoiceLogFood extends VoiceIntent {
  const VoiceLogFood({required this.query, this.meal});

  /// Lo que comió, sin el verbo ni el nombre de la comida del día.
  final String query;

  /// `breakfast`, `lunch`, `dinner`, `snack`, o null para usar la hora.
  final String? meal;
}

class VoiceRemoveLastSet extends VoiceIntent {
  const VoiceRemoveLastSet({this.count = 1});
  final int count;
}

class VoiceConfirmYes extends VoiceIntent {
  const VoiceConfirmYes();
}

class VoiceConfirmNo extends VoiceIntent {
  const VoiceConfirmNo();
}

class VoiceUnknown extends VoiceIntent {
  const VoiceUnknown();
}

/// Durante un entrenamiento, la frase pide sumar un ejercicio y no armar una rutina.
bool voiceWantsExerciseAdded(String raw) {
  final text = ExerciseTextSearch.normalize(raw);
  if (text.contains('rutina') || text.contains('routine')) return false;
  final intent = parseVoiceCommand(raw, confirming: false);
  if (intent is VoiceLogSet ||
      intent is VoiceAddSets ||
      intent is VoiceRemoveLastSet ||
      intent is VoiceConfirmYes ||
      intent is VoiceConfirmNo) {
    return false;
  }
  if (intent is VoiceAddExercise) return true;
  final add = RegExp(
    r'\b(agrega|agregar|anade|anadir|add|include|pon|poner|mete|meter|suma|sumar)\b',
  ).hasMatch(text);
  return add || text.contains('ejercicio') || text.contains('exercise');
}

/// Pide armar una rutina nueva. «Al entrenamiento» no cuenta: es el entreno abierto.
bool voiceAsksForNewRoutine(String raw) {
  final text = ExerciseTextSearch.normalize(raw);
  if (RegExp(r'\b(rutina|rutinas|routine|routines)\b').hasMatch(text)) {
    return true;
  }
  if (voiceWantsExerciseAdded(raw)) return false;
  if (RegExp(r'\b(dia de|toca|recomiend|recomend|sugier)\b').hasMatch(text)) {
    return true;
  }
  final creates = RegExp(
    r'\b(crea|crear|haz|hazme|genera|generar|arma|armar|disena|create|make|build|design)\b',
  ).hasMatch(text);
  final plan = RegExp(r'\b(entrenamiento|workout|programa|plan)\b').hasMatch(text);
  return creates && plan;
}

/// Lo que queda de la frase para buscar el ejercicio.
String voiceExerciseQuery(String raw) {
  final intent = parseVoiceCommand(raw, confirming: false);
  var text = intent is VoiceAddExercise
      ? intent.query
      : ExerciseTextSearch.normalize(raw);
  text = text.replaceAll(
    RegExp(
      r'\b(agrega|agregar|anade|anadir|add|include|pon|poner|mete|meter|suma|sumar|un|una|el|la|los|las|ejercicio|exercise|para|for|de|del|con|with|al|en|este|esta|durante|entrenamiento|workout|activo)\b',
    ),
    ' ',
  );
  return text.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Una acción se ejecuta en la app. El resto es una consulta para el Coach.
bool voiceCommandIsAction(VoiceIntent intent) {
  return intent is VoiceAddExercise ||
      intent is VoiceAddSets ||
      intent is VoiceLogSet ||
      intent is VoiceLogSets ||
      intent is VoiceLogFood ||
      intent is VoiceSetRest ||
      intent is VoiceRemoveLastSet;
}

/// Interpreta lo que el usuario dice al tocar el botón de voz.
VoiceIntent parseVoiceCommand(String raw, {required bool confirming}) {
  final text = ExerciseTextSearch.normalize(raw);
  if (text.isEmpty) return const VoiceUnknown();

  if (confirming) {
    if (_isYes(text)) return const VoiceConfirmYes();
    if (_isNo(text)) return const VoiceConfirmNo();
    return const VoiceUnknown();
  }

  if (_isNo(text) && text.split(' ').length == 1) return const VoiceConfirmNo();

  final sets = _parseSetAdjustment(text);
  if (sets != null) return sets;

  final rest = _parseRest(text);
  if (rest != null) return rest;

  final food = _parseFood(text);
  if (food != null) return food;

  final added = _parseAdd(text);
  if (added != null) return added;

  if (_isRemove(text)) return const VoiceRemoveLastSet();

  final logged = _parseLog(text);
  if (logged != null) return logged;

  if (_containsAny(text, ['record', 'mi mejor', 'my pr', 'personal record'])) {
    return VoiceAskRecord(_recordQuery(text));
  }

  if (_containsAny(text, [
    'macros',
    'proteina',
    'protein',
    'caloria',
    'calorie',
    'como voy',
    'how am i',
    'mi dia',
    'my day',
    'comida',
  ])) {
    return const VoiceAskDay();
  }

  if (_containsAny(text, [
    'entrenamiento',
    'entreno',
    'workout',
    'ejercicio actual',
    'current exercise',
    'como va',
  ])) {
    return const VoiceAskWorkout();
  }

  return const VoiceUnknown();
}

bool _isYes(String text) {
  const words = {
    'si',
    'yes',
    'yeah',
    'yep',
    'dale',
    'ok',
    'okay',
    'confirmo',
    'confirm',
    'listo',
    'agrega',
    'anotalo',
    'hazlo',
  };
  final tokens = text.split(' ');
  return tokens.isNotEmpty && words.contains(tokens.first);
}

bool _isNo(String text) {
  const words = {'no', 'nope', 'cancela', 'cancel', 'cancelar'};
  final tokens = text.split(' ');
  return tokens.isNotEmpty && words.contains(tokens.first);
}

VoiceIntent? _parseSetAdjustment(String text) {
  if (!_isOnlySetWords(text)) return null;
  final count = _setCount(text);
  final remove = RegExp(
    r'\b(quita|quitar|borra|borrar|elimina|eliminar|remove|delete)\b',
  ).hasMatch(text);
  final add = RegExp(
    r'\b(agrega|agregar|anade|anadir|suma|sumar|pon|poner|mete|meter|add|include)\b',
  ).hasMatch(text);
  if (remove && !add) return VoiceRemoveLastSet(count: count);
  if (add || RegExp(r'\b(otra|another|mas|more)\b').hasMatch(text)) {
    return VoiceAddSets(count: count);
  }
  return null;
}

bool _isOnlySetWords(String text) {
  final rest = text
      .replaceAll(
        RegExp(
          r'\b(agrega|agregar|anade|anadir|suma|sumar|pon|poner|mete|meter|add|include|quita|quitar|borra|borrar|elimina|eliminar|remove|delete|una|un|dos|tres|cuatro|cinco|seis|siete|ocho|one|two|three|four|five|six|seven|eight|la|el|the|a|ultima|last|mas|more|otra|another|\d+)\b',
        ),
        ' ',
      )
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return rest == 'serie' || rest == 'series' || rest == 'set' || rest == 'sets';
}

int _setCount(String text) {
  final digit = RegExp(r'\b(\d+)\b').firstMatch(text);
  if (digit != null) {
    final parsed = int.tryParse(digit.group(1)!);
    if (parsed != null && parsed >= 1 && parsed <= 8) return parsed;
  }
  const named = {
    'dos': 2,
    'two': 2,
    'tres': 3,
    'three': 3,
    'cuatro': 4,
    'four': 4,
    'cinco': 5,
    'five': 5,
    'seis': 6,
    'six': 6,
    'siete': 7,
    'seven': 7,
    'ocho': 8,
    'eight': 8,
  };
  for (final entry in named.entries) {
    if (RegExp('\\b${entry.key}\\b').hasMatch(text)) return entry.value;
  }
  return 1;
}

VoiceAddExercise? _parseAdd(String text) {
  final match = RegExp(
    r'^(agrega|agregar|anade|anadir|mete|meter|pon|poner|suma|sumar|incluye|incluir|add|include)\b\s*(.*)$',
  ).firstMatch(text);
  if (match == null) return null;
  var query = match.group(2) ?? '';
  final filler = RegExp(
    r'^(un|una|el|la|ejercicio|exercise|para|for|de|del)\b\s*',
  );
  while (filler.hasMatch(query)) {
    query = query.replaceFirst(filler, '');
  }
  query = query.trim();
  if (query.isEmpty) return null;
  return VoiceAddExercise(query);
}

bool _isRemove(String text) {
  final verb = RegExp(r'\b(quita|quitar|borra|borrar|elimina|eliminar|remove|delete)\b')
      .hasMatch(text);
  final target = RegExp(r'\b(serie|set|ultima|last)\b').hasMatch(text);
  return verb && target;
}

VoiceSetRest? _parseRest(String text) {
  if (!RegExp(r'\b(descanso|rest|reposo)\b').hasMatch(text)) return null;
  final minutes = RegExp(
    r'(\d+)\s*(minutos|minuto|min|minutes|minute)\b',
  ).firstMatch(text);
  if (minutes != null) {
    final count = int.tryParse(minutes.group(1)!);
    if (count != null && count >= 1 && count <= 10) {
      return VoiceSetRest(count * 60);
    }
  }
  final seconds = RegExp(r'(\d+)').firstMatch(text);
  if (seconds == null) return null;
  final count = int.tryParse(seconds.group(1)!);
  if (count == null || count < 10 || count > 600) return null;
  return VoiceSetRest(count);
}

VoiceLogFood? _parseFood(String text) {
  if (_isFoodQuestion(text)) return null;
  final ate = RegExp(
    r'\b(comi|comimos|desayune|almorce|cene|meriende)\b',
  ).hasMatch(text);
  final meal = voiceMealMention(text);
  final asksToLog = RegExp(
    r'\b(anota|anotar|registra|registrar|agrega|agregar|suma|sumar|pon|poner)\b',
  ).hasMatch(text);
  final mentionsAmount = RegExp(
    r'\b(gramos|gramo|grs|ml|porcion|porciones)\b',
  ).hasMatch(text);
  final setTalk = RegExp(
    r'\b(serie|series|set|sets|reps|rep|repeticion|repeticiones|dropset|dropsets|rir|kilo|kilos|libra|libras)\b',
  ).hasMatch(text);
  if (setTalk && !ate) return null;
  if (!ate && !(asksToLog && (meal != null || mentionsAmount))) return null;

  var query = text;
  for (final word in [
    'anota', 'anotar', 'registra', 'registrar', 'agrega', 'agregar',
    'suma', 'sumar', 'pon', 'poner', 'comi', 'comimos', 'me',
    'desayune', 'almorce', 'cene', 'meriende', 'un', 'una', 'el', 'la',
    'los', 'las', 'de', 'del', 'en', 'para', 'al', 'mi', 'hoy',
    'desayuno', 'breakfast', 'almuerzo', 'lunch', 'cena', 'dinner',
    'snack', 'merienda', 'colacion', 'comida',
  ]) {
    query = query.replaceAll(RegExp('\\b$word\\b'), ' ');
  }
  query = query.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (query.length < 2) return null;
  return VoiceLogFood(query: query, meal: meal);
}

bool _isFoodQuestion(String text) {
  return RegExp(
    r'\b(como voy|como va|how am i|cuanto|cuanta|cuantas|cuantos|what|which|why|por que)\b',
  ).hasMatch(text);
}

VoiceLogSet? _parseLog(String text) {
  final weightFirst = RegExp(
    r'(\d+(?:[.,]\d+)?)\s*(kilos|kilo|kg|libras|libra|lb|lbs)?\s*(?:por|x|de|for|y|and|con|with)?\s*(\d+)\s*(?:reps|rep|repeticiones|repeticion)?',
  ).firstMatch(text);
  if (weightFirst != null) {
    final parsed = _logFrom(weightFirst.group(1), weightFirst.group(3), weightFirst.group(2), text);
    if (parsed != null) return parsed;
  }

  final repsFirst = RegExp(
    r'(\d+)\s*(?:reps|rep|repeticiones|repeticion)\s*(?:con|with|a|de|y|and|por|x)?\s*(\d+(?:[.,]\d+)?)\s*(kilos|kilo|kg|libras|libra|lb|lbs)?',
  ).firstMatch(text);
  if (repsFirst == null) return null;
  return _logFrom(repsFirst.group(2), repsFirst.group(1), repsFirst.group(3), text);
}

VoiceLogSet? _logFrom(String? weightText, String? repsText, String? unitWord, String text) {
  final hasBridge = RegExp(
    r'\b(por|x|y|and|con|with|reps|rep|repeticiones|repeticion|kilo|kg|libra|lb)\b',
  ).hasMatch(text);
  final onlyNumbers = RegExp(r'^\d+(?:[.,]\d+)? \d+$').hasMatch(text.trim());
  if (!hasBridge && !onlyNumbers && unitWord == null) return null;

  final weight = double.tryParse((weightText ?? '').replaceAll(',', '.'));
  final reps = int.tryParse(repsText ?? '');
  if (weight == null || reps == null || weight <= 0 || reps <= 0 || reps > 100) {
    return null;
  }

  String? unit;
  if (unitWord == 'kilos' || unitWord == 'kilo' || unitWord == 'kg') {
    unit = 'kg';
  } else if (unitWord == 'libras' ||
      unitWord == 'libra' ||
      unitWord == 'lb' ||
      unitWord == 'lbs') {
    unit = 'lb';
  }
  return VoiceLogSet(weight: weight, reps: reps, unit: unit);
}

String _recordQuery(String text) {
  var query = text;
  for (final word in [
    'cual es',
    'cuanto es',
    'what is',
    'whats',
    'mi record',
    'my record',
    'personal record',
    'mi mejor',
    'record',
    'de',
    'en',
    'the',
    'my',
    'pr',
  ]) {
    query = query.replaceAll(RegExp('\\b$word\\b'), ' ');
  }
  return query.replaceAll(RegExp(r'\s+'), ' ').trim();
}

bool _containsAny(String text, List<String> needles) {
  for (final needle in needles) {
    if (text.contains(needle)) return true;
  }
  return false;
}

/// Lo que gpt-4o entendió de una frase del asistente.
class VoiceUnderstanding {
  const VoiceUnderstanding(
    this.intent, {
    this.createRoutine = false,
    this.askCoach = false,
  });

  final VoiceIntent intent;
  final bool createRoutine;
  final bool askCoach;

  /// El parser local cubre la frase si el modelo no responde.
  factory VoiceUnderstanding.local(String raw, {required bool confirming}) {
    final intent = parseVoiceCommand(raw, confirming: confirming);
    if (confirming || intent is! VoiceUnknown) {
      return VoiceUnderstanding(intent);
    }
    if (voiceAsksForNewRoutine(raw)) {
      return const VoiceUnderstanding(VoiceUnknown(), createRoutine: true);
    }
    final query = voiceExerciseQuery(raw);
    if (voiceWantsExerciseAdded(raw) && query.isNotEmpty) {
      return VoiceUnderstanding(VoiceAddExercise(query));
    }
    return const VoiceUnderstanding(VoiceUnknown(), askCoach: true);
  }

  static VoiceUnderstanding? fromModel(Map<String, dynamic>? json) {
    if (json == null) return null;
    final kind = '${json['intent'] ?? ''}'.trim();
    switch (kind) {
      case 'add_exercise':
        final query = '${json['query'] ?? ''}'.trim();
        if (query.isEmpty) return null;
        return VoiceUnderstanding(VoiceAddExercise(query));
      case 'add_sets':
        return VoiceUnderstanding(
          VoiceAddSets(
            count: _voiceCount(json['count']),
            setType: _voiceSetType(json['set_type']),
          ),
        );
      case 'remove_sets':
        return VoiceUnderstanding(VoiceRemoveLastSet(count: _voiceCount(json['count'])));
      case 'log_sets':
        final entries = _voiceEntries(json['sets']);
        if (entries.isEmpty) return null;
        return VoiceUnderstanding(
          VoiceLogSets(
            setType: _voiceSetType(json['set_type']),
            entries: entries,
          ),
        );
      case 'log_set':
        final weight = _voiceDouble(json['weight']);
        final reps = _voiceInt(json['reps']);
        if (weight == null || reps == null || weight <= 0 || reps <= 0 || reps > 100) {
          return null;
        }
        final unit = '${json['unit'] ?? ''}'.trim().toLowerCase();
        final spokenType = voiceSetTypeMention('${json['set_type'] ?? ''}');
        final entry = VoiceLoggedEntry(
          weight: weight,
          reps: reps,
          unit: unit == 'kg' || unit == 'lb' ? unit : null,
          rir: _voiceRir(json['rir']),
        );
        if (spokenType != null) {
          return VoiceUnderstanding(
            VoiceLogSets(setType: spokenType, entries: [entry]),
          );
        }
        return VoiceUnderstanding(
          VoiceLogSet(
            weight: weight,
            reps: reps,
            unit: entry.unit,
            rir: entry.rir,
          ),
        );
      case 'log_food':
        final query = '${json['query'] ?? ''}'.trim();
        if (query.length < 2) return null;
        return VoiceUnderstanding(
          VoiceLogFood(query: query, meal: voiceMealCode(json['meal'])),
        );
      case 'set_rest':
        final seconds = _voiceInt(json['seconds']);
        if (seconds == null || seconds < 10 || seconds > 600) return null;
        return VoiceUnderstanding(VoiceSetRest(seconds));
      case 'ask_day':
        return const VoiceUnderstanding(VoiceAskDay());
      case 'ask_workout':
        return const VoiceUnderstanding(VoiceAskWorkout());
      case 'ask_record':
        return VoiceUnderstanding(VoiceAskRecord('${json['query'] ?? ''}'.trim()));
      case 'create_routine':
        return const VoiceUnderstanding(VoiceUnknown(), createRoutine: true);
      case 'answer':
        return const VoiceUnderstanding(VoiceUnknown(), askCoach: true);
      case 'confirm_yes':
        return const VoiceUnderstanding(VoiceConfirmYes());
      case 'confirm_no':
        return const VoiceUnderstanding(VoiceConfirmNo());
      default:
        return null;
    }
  }

  /// La frase manda sobre el modelo: si dijo dropset, no se queda en normal.
  VoiceUnderstanding tunedToSpeech(String raw) {
    final current = intent;
    if (current is VoiceConfirmYes || current is VoiceConfirmNo) return this;
    final mentioned = voiceSetTypeMention(raw);
    final rir = voiceRirMention(raw);
    if (current is VoiceLogSets) {
      var type = mentioned ?? current.setType;
      if (rir != null && type == 'dropset') type = 'normal';
      final reserve = type == 'normal' ? rir : null;
      return VoiceUnderstanding(
        VoiceLogSets(
          setType: type,
          entries: [
            for (final entry in current.entries)
              entry.withRir(entry.rir ?? reserve),
          ],
        ),
      );
    }
    if (current is VoiceLogSet) {
      final reserve = current.rir ?? rir;
      final namedType = reserve != null && mentioned == 'dropset' ? null : mentioned;
      if (namedType != null) {
        final pairs = voiceLoadPairs(raw);
        final entries = pairs.length >= 2
            ? pairs
            : [
                VoiceLoggedEntry(
                  weight: current.weight,
                  reps: current.reps,
                  unit: current.unit,
                ),
              ];
        return VoiceUnderstanding(
          VoiceLogSets(
            setType: namedType,
            entries: [
              for (final entry in entries)
                entry.withRir(namedType == 'normal' ? reserve : null),
            ],
          ),
        );
      }
      if (reserve == current.rir) return this;
      return VoiceUnderstanding(
        VoiceLogSet(
          weight: current.weight,
          reps: current.reps,
          unit: current.unit,
          rir: reserve,
        ),
      );
    }
    if (current is VoiceAddSets &&
        mentioned != null &&
        current.setType == 'normal') {
      return VoiceUnderstanding(
        VoiceAddSets(count: current.count, setType: mentioned),
      );
    }
    if (current is VoiceLogFood) {
      final meal = current.meal ?? voiceMealMention(raw);
      if (meal == current.meal) return this;
      return VoiceUnderstanding(VoiceLogFood(query: current.query, meal: meal));
    }
    return this;
  }
}

int _voiceCount(Object? value) {
  final parsed = _voiceInt(value) ?? 1;
  if (parsed < 1) return 1;
  if (parsed > 8) return 8;
  return parsed;
}

int? _voiceInt(Object? value) {
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

String _voiceSetType(Object? value) {
  return voiceSetTypeMention('$value') ?? 'normal';
}

/// `warmup`, `dropset` o `failure` si la frase lo nombra. Null si no.
String? voiceSetTypeMention(String raw) {
  final text = ExerciseTextSearch.normalize(raw);
  if (text.isEmpty) return null;
  const phrases = <(String, String)>[
    ('drop sets', 'dropset'),
    ('drop set', 'dropset'),
    ('dropsets', 'dropset'),
    ('dropset', 'dropset'),
    ('drops', 'dropset'),
    ('series descendentes', 'dropset'),
    ('serie descendente', 'dropset'),
    ('descendentes', 'dropset'),
    ('descendente', 'dropset'),
    ('bajar el peso', 'dropset'),
    ('bajadas', 'dropset'),
    ('bajada', 'dropset'),
    ('series de calentamiento', 'warmup'),
    ('serie de calentamiento', 'warmup'),
    ('calentamientos', 'warmup'),
    ('calentamiento', 'warmup'),
    ('series de aproximacion', 'warmup'),
    ('serie de aproximacion', 'warmup'),
    ('aproximaciones', 'warmup'),
    ('aproximacion', 'warmup'),
    ('warm ups', 'warmup'),
    ('warm up', 'warmup'),
    ('warmups', 'warmup'),
    ('warmup', 'warmup'),
    ('series de entrada', 'warmup'),
    ('series preparatorias', 'warmup'),
    ('para calentar', 'warmup'),
    ('al fallo muscular', 'failure'),
    ('hasta el fallo', 'failure'),
    ('al fallo', 'failure'),
    ('to failure', 'failure'),
    ('failure set', 'failure'),
    ('failure', 'failure'),
    ('sin reserva', 'failure'),
  ];
  String? best;
  var bestAt = text.length + 1;
  for (final phrase in phrases) {
    final at = text.indexOf(phrase.$1);
    if (at < 0 || at >= bestAt) continue;
    if (!_phraseBounded(text, at, phrase.$1)) continue;
    bestAt = at;
    best = phrase.$2;
  }
  if (best != null) return best;
  if (_fuzzyDrop(text)) return 'dropset';
  return null;
}

/// «droset», «troset» o «drope set»: el transcriptor deforma la palabra.
bool _fuzzyDrop(String text) {
  final tokens = text.split(' ');
  for (var i = 0; i < tokens.length; i++) {
    final token = tokens[i];
    if (_isDropToken(token)) return true;
    final next = i + 1 < tokens.length ? tokens[i + 1] : '';
    if (next == 'set' || next == 'sets' || next == 'sete' || next == 'cit' || next == 'cet') {
      if (_isDropToken('$token set') || _isDropToken('${token}set')) return true;
    }
  }
  return false;
}

bool _isDropToken(String token) {
  const exact = {
    'drop',
    'drops',
    'dro',
    'droset',
    'dropse',
    'drose',
    'drope',
    'dropee',
    'droppee',
    'troset',
    'troce',
    'trocet',
    'dropcet',
    'dropcito',
  };
  if (exact.contains(token)) return true;
  if (token.startsWith('dro') && token.contains('set')) return true;
  if (token.length < 6 || token.length > 9) return false;
  return _editDistance(token, 'dropset') <= 2 || _editDistance(token, 'dropsets') <= 2;
}

int _editDistance(String a, String b) {
  final rows = a.length + 1;
  final cols = b.length + 1;
  final grid = List.generate(rows, (_) => List<int>.filled(cols, 0));
  for (var i = 0; i < rows; i++) {
    grid[i][0] = i;
  }
  for (var j = 0; j < cols; j++) {
    grid[0][j] = j;
  }
  for (var i = 1; i < rows; i++) {
    for (var j = 1; j < cols; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      final insert = grid[i][j - 1] + 1;
      final delete = grid[i - 1][j] + 1;
      final replace = grid[i - 1][j - 1] + cost;
      var best = insert < delete ? insert : delete;
      if (replace < best) best = replace;
      grid[i][j] = best;
    }
  }
  return grid[a.length][b.length];
}

bool _phraseBounded(String text, int start, String phrase) {
  final end = start + phrase.length;
  final before = start == 0 || !_isWordChar(text[start - 1]);
  final after = end >= text.length || !_isWordChar(text[end]);
  return before && after;
}

bool _isWordChar(String char) {
  final code = char.codeUnitAt(0);
  return (code >= 48 && code <= 57) || (code >= 97 && code <= 122);
}

/// RIR dicho en la frase: «rir 2», «2 en reserva», «me quedaron 2».
int? voiceRirMention(String raw) {
  final text = ExerciseTextSearch.normalize(raw);
  final patterns = [
    RegExp(
      r'\brir\s*(?:de|of)?\s*(10|[0-9]|cero|zero|uno|una|dos|tres|cuatro|cinco|seis|siete|ocho|nueve|diez|one|two|three|four|five|six|seven|eight|nine|ten)\b',
    ),
    RegExp(
      r'\b(10|[0-9]|cero|zero|uno|una|dos|tres|cuatro|cinco|seis|siete|ocho|nueve|diez|one|two|three|four|five|six|seven|eight|nine|ten)\s*(?:de\s+)?rir\b',
    ),
    RegExp(
      r'\b(?:en reserva|in reserve|in the tank|reps en reserva)\s*(?:de\s+)?(10|[0-9]|cero|zero|uno|dos|tres|cuatro|cinco|one|two|three|four|five)\b',
    ),
    RegExp(
      r'\b(?:me quedaron|me quede con|quedaron)\s+(10|[0-9]|cero|uno|dos|tres|cuatro|cinco|one|two|three|four|five)\b',
    ),
  ];
  for (final pattern in patterns) {
    final match = pattern.firstMatch(text);
    if (match == null) continue;
    final value = _rirWord(match.group(1)!);
    if (value != null) return value;
  }
  return null;
}

int? _rirWord(String raw) {
  const named = {
    'cero': 0,
    'zero': 0,
    'uno': 1,
    'una': 1,
    'one': 1,
    'dos': 2,
    'two': 2,
    'tres': 3,
    'three': 3,
    'cuatro': 4,
    'four': 4,
    'cinco': 5,
    'five': 5,
    'seis': 6,
    'six': 6,
    'siete': 7,
    'seven': 7,
    'ocho': 8,
    'eight': 8,
    'nueve': 9,
    'nine': 9,
    'diez': 10,
    'ten': 10,
  };
  return _voiceRir(named[raw] ?? int.tryParse(raw));
}

int? _voiceRir(Object? value) {
  final parsed = _voiceInt(value);
  if (parsed == null || parsed < 0 || parsed > 10) return null;
  return parsed;
}

/// `breakfast`, `lunch`, `dinner` o `snack` si nombró esa comida.
String? voiceMealMention(String raw) {
  final text = ExerciseTextSearch.normalize(raw);
  if (RegExp(r'\b(desayuno|desayune|desayunado|breakfast)\b').hasMatch(text)) {
    return 'breakfast';
  }
  if (RegExp(r'\b(almuerzo|almorce|almorzado|lunch)\b').hasMatch(text)) {
    return 'lunch';
  }
  if (RegExp(r'\b(cena|cene|cenado|dinner)\b').hasMatch(text)) {
    return 'dinner';
  }
  if (RegExp(r'\b(snack|merienda|meriende|colacion)\b').hasMatch(text)) {
    return 'snack';
  }
  if (RegExp(r'\b(en la comida|para la comida|de la comida)\b').hasMatch(text)) {
    return 'lunch';
  }
  return null;
}

String? voiceMealCode(Object? value) {
  switch (ExerciseTextSearch.normalize('$value')) {
    case 'breakfast':
    case 'desayuno':
      return 'breakfast';
    case 'lunch':
    case 'almuerzo':
      return 'lunch';
    case 'dinner':
    case 'cena':
      return 'dinner';
    case 'snack':
    case 'merienda':
      return 'snack';
    default:
      return null;
  }
}

/// Varios pares «8 con 150» dichos de corrido.
List<VoiceLoggedEntry> voiceLoadPairs(String raw) {
  final text = ExerciseTextSearch.normalize(raw);
  final withUnit = RegExp(
    r'(\d+(?:[.,]\d+)?)\s*(libras|libra|lbs|lb|kilos|kilo|kg)\s*(?:con|y|por|x|de|and|with)\s*(\d+)\s*(?:reps|rep|repeticiones|repeticion)?',
  ).allMatches(text);
  final fromUnit = _pairsFrom(withUnit, weightGroup: 1, repsGroup: 3, unitGroup: 2);
  if (fromUnit.length >= 2) return fromUnit;
  // «75lbs 12 reps»: el peso y las reps van juntos, sin «con» en medio.
  final bare = RegExp(
    r'(\d+(?:[.,]\d+)?)\s*(libras|libra|lbs|lb|kilos|kilo|kg)\s+(\d+)\s*(?:reps|rep|repeticiones|repeticion)',
  ).allMatches(text);
  final fromBare = _pairsFrom(bare, weightGroup: 1, repsGroup: 3, unitGroup: 2);
  if (fromBare.length >= 2) return fromBare;
  final repsFirst = RegExp(
    r'(\d+)\s*(?:reps|rep|repeticiones|repeticion)?\s*(?:con|with|a)\s*(\d+(?:[.,]\d+)?)\s*(kilos|kilo|kg|libras|libra|lb|lbs)?',
  ).allMatches(text);
  final fromReps = _pairsFrom(repsFirst, weightGroup: 2, repsGroup: 1, unitGroup: 3);
  if (fromReps.length >= 2) return fromReps;
  final weightFirst = RegExp(
    r'(\d+(?:[.,]\d+)?)\s*(kilos|kilo|kg|libras|libra|lb|lbs)?\s*(?:por|x|con|with|de|y|and)\s*(\d+)\s*(?:reps|rep|repeticiones|repeticion)?',
  ).allMatches(text);
  final fromWeight = _pairsFrom(weightFirst, weightGroup: 1, repsGroup: 3, unitGroup: 2);
  if (fromWeight.length >= 2) return fromWeight;
  return fromReps.length >= fromWeight.length ? fromReps : fromWeight;
}

List<VoiceLoggedEntry> _pairsFrom(
  Iterable<RegExpMatch> matches, {
  required int weightGroup,
  required int repsGroup,
  required int unitGroup,
}) {
  final entries = <VoiceLoggedEntry>[];
  for (final match in matches) {
    final weight = double.tryParse((match.group(weightGroup) ?? '').replaceAll(',', '.'));
    final reps = int.tryParse(match.group(repsGroup) ?? '');
    if (weight == null || reps == null || weight <= 0 || reps <= 0 || reps > 100) {
      continue;
    }
    entries.add(
      VoiceLoggedEntry(weight: weight, reps: reps, unit: _unitWord(match.group(unitGroup))),
    );
  }
  return entries;
}

String? _unitWord(String? unitWord) {
  switch (unitWord) {
    case 'kilos':
    case 'kilo':
    case 'kg':
      return 'kg';
    case 'libras':
    case 'libra':
    case 'lb':
    case 'lbs':
      return 'lb';
    default:
      return null;
  }
}

List<VoiceLoggedEntry> _voiceEntries(Object? raw) {
  if (raw is! List) return const [];
  final entries = <VoiceLoggedEntry>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final reps = _voiceInt(item['reps']);
    if (reps == null || reps <= 0 || reps > 100) continue;
    final weight = _voiceDouble(item['weight']);
    if (weight != null && weight <= 0) continue;
    final unit = '${item['unit'] ?? ''}'.trim().toLowerCase();
    entries.add(
      VoiceLoggedEntry(
        weight: weight,
        reps: reps,
        unit: unit == 'kg' || unit == 'lb' ? unit : null,
        rir: _voiceRir(item['rir']),
      ),
    );
  }
  return entries;
}

double? _voiceDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim().replaceAll(',', '.'));
  return null;
}
