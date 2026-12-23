part of 'workout_calorie_estimator.dart';

Map<String, double> _historicalOneRms(
  Iterable<PersonalRecord> records,
  DateTime startedAt,
) {
  final best = <String, double>{};
  for (final pr in records) {
    if (pr.recordType != PersonalRecordType.strength ||
        !pr.achievedAt.isBefore(startedAt)) {
      continue;
    }
    var oneRm = _positive(pr.oneRepMax);
    if (oneRm == 0 && pr.reps >= 1 && pr.reps <= 12) {
      oneRm = PersonalRecord.calculate1RM(_positive(pr.weight), pr.reps);
    }
    if (oneRm > (best[pr.exerciseId] ?? 0)) best[pr.exerciseId] = oneRm;
  }
  return best;
}

/// MET del bloque, segundos por repetición y recuperación habitual máxima.
/// El Compendium 2024 sitúa las pesas generales en 3.5, sentadilla/peso
/// muerto en 5 y el trabajo vigoroso en 6. Las interpolaciones son heurísticas.
({double met, double tempo, double rest}) _pattern(String label) {
  final n = CardioNameMatcher.normalize(label).replaceAll(RegExp('[-_]'), ' ');
  bool has(List<String> terms) => terms.any(n.contains);
  if (has(
      ['sentadilla', 'squat', 'peso muerto', 'deadlift', 'dead lift', 'rdl'])) {
    return (met: 5, tempo: 3.8, rest: 120);
  }
  if (has([
    'burpee',
    'thruster',
    'snatch',
    'clean',
    'cargada',
    'swing',
    'box jump',
    'salto al cajon'
  ])) {
    return (met: 5.5, tempo: 3, rest: 60);
  }
  if (has([
    'zancada',
    'lunge',
    'prensa de pierna',
    'leg press',
    'hip thrust',
    'empuje de cadera',
    'step up'
  ])) {
    return (met: 4.4, tempo: 3.5, rest: 105);
  }
  if (has([
    'curl',
    'extension',
    'raise',
    'elevacion',
    'apertura',
    'fly',
    'pushdown',
    'kickback',
    'crunch',
    'shrug'
  ])) {
    return (met: 3.2, tempo: 2.5, rest: 65);
  }
  if (has([
    'press',
    'remo',
    'row',
    'jalon',
    'pulldown',
    'dominada',
    'pull up',
    'pullup',
    'chin up',
    'fondos',
    'dip',
    'flexion',
    'push up',
    'pushup'
  ])) {
    return (met: 3.9, tempo: 3, rest: 90);
  }
  return (met: 3.5, tempo: 3, rest: 75);
}

/// Índice relativo de masa movilizada, no porcentajes anatómicos. El primer
/// músculo es el primario; los secundarios distintos pesan menos y se limitan.
double _muscleAdjustment(Exercise? exercise) {
  if (exercise == null) return 0;
  final muscles =
      exercise.muscles.isEmpty ? [exercise.category] : exercise.muscles;
  final keys =
      muscles.map(MuscleSubcategory.canonical).whereType<String>().toSet();
  if (keys.isEmpty) return 0;
  double mass(String key) => switch (key) {
        'full body' ||
        'cuerpo completo' ||
        'piernas' ||
        'legs' ||
        'cuadriceps' ||
        'gluteos' ||
        'isquios' ||
        'femorales' =>
          1.0,
        'espalda' ||
        'espalda_alta' ||
        'dorsales' ||
        'pecho' ||
        'pecho_superior' ||
        'pecho_inferior' =>
          0.8,
        'biceps' ||
        'triceps' ||
        'antebrazos' ||
        'pantorrillas' ||
        'braquial' ||
        'gemelos' =>
          0.3,
        _ => 0.6,
      };
  final secondary = keys.skip(1).fold<double>(0, (sum, key) => sum + mass(key));
  return (mass(keys.first) - 0.6) * 0.45 + math.min(0.25, secondary * 0.15);
}

_Effort _strengthEffort(
  _Entry row, {
  required double kg,
  required bool? perArm,
  required double? oneRm,
}) {
  final set = row.set;
  final ex = row.exercise;
  final match = row.catalog;
  final name = match?.name ?? ex.exerciseName;
  final id = match?.id ?? ex.exerciseId;
  final catalog = [if (match != null) match];
  final assisted =
      ExerciseLoad.isAssistedExercise(name, loadMode: match?.loadMode);
  final bodyweight = match?.loadMode == ExerciseLoadMode.bodyweight ||
      ExerciseLoad.isBodyweightLoad(id, catalog, name);
  final farmer = id == HyroxExerciseIds.farmers ||
      CardioNameMatcher.normalize(name).contains('farmer') ||
      CardioNameMatcher.normalize(name).contains('granjero');
  final bySide = ExerciseLoad.resolvePerArmWeight(
    exerciseId: id,
    catalog: catalog,
    exerciseName: name,
    sessionOverride:
        perArm ?? (farmer || match?.perArmWeight == true ? true : null),
  );
  final multiplier = bodyweight || assisted
      ? 1.0
      : ExerciseLoad.volumeMultiplier(name,
          perArmWeight: bySide, unilateral: match?.unilateral);
  final added = _positive(set.weight);
  final bodyLoad = kg * ExerciseLoad.bodyweightFractionForExercise(name);
  // En asistidas el contrapeso resta. No duplicar el peso corporal por lado.
  final effective = assisted
      ? math.max(0.0, bodyLoad - added)
      : (bodyweight ? bodyLoad : 0.0) + added;
  if (row.mode != _Mode.strength) {
    return _stationEffort(row, kg, added * multiplier);
  }

  final pattern = _pattern('${ex.exerciseName} $name $id');
  final reps = set.reps.clamp(0, 300);
  final timed = (set.durationSeconds ?? 0) > 0;
  final seconds = timed
      ? set.durationSeconds!.clamp(1, 300).toDouble()
      : reps > 0
          ? math.min(300.0, 6 + reps * pattern.tempo)
          : 0.0;
  final totalLoad = effective * multiplier;
  final kgReps = totalLoad * reps;
  var met = pattern.met + _muscleAdjustment(match);
  // Carga y volumen adimensionales, con influencia pequeña y saturada.
  // Los récords usan la carga registrada, no el volumen bilateral.
  if (totalLoad > 0 || assisted) {
    final relativeLoad = totalLoad / kg;
    final relativeVolume = kgReps / (10 * kg);
    met += (0.25 * (relativeLoad - 0.7) + 0.25 * (relativeVolume - 0.6))
        .clamp(-0.3, 0.4);
  }
  if (oneRm != null && !assisted && effective > 0) {
    met += ((effective / oneRm - 0.65) * 1.2).clamp(-0.4, 0.35);
  }
  if (SupersetGroups.isCircuit(row.members)) {
    met = 5.8 + (met - 4.2) * 0.15;
  } else if (row.members == 2) {
    met += (5.8 - met) * 0.45;
  }
  // No se añade dos veces el esfuerzo de fallo + RIR 0.
  final rir = set.rir;
  switch (set.setType) {
    case WorkoutSetType.warmup:
      met = 1.5 + (met - 1.5) * 0.6;
    case WorkoutSetType.failure:
      met += 0.4;
    case WorkoutSetType.dropset:
    case WorkoutSetType.normal:
      if (rir != null && rir >= 0) met += (2 - rir.clamp(0, 5)) * 0.13;
      if (set.setType == WorkoutSetType.dropset) met += 0.25;
  }
  final rest = set.isWarmup
      ? 40.0
      : row.members > 1
          ? 75.0
          : pattern.rest;
  return _Effort(
    seconds,
    met.clamp(2.0, 6.0),
    (timed ? 65 : 50) + (match != null ? 5 : 0) + (oneRm != null ? 5 : 0),
    normalRest: math.min(rest, seconds * 3),
  );
}

/// Estaciones continuas: el cronómetro de fase ya incluye las pausas. Solo
/// sin cronómetro se supone una cadencia (s/m o, en wall balls, s/rep).
_Effort _stationEffort(_Entry row, double kg, double load) {
  final (base, tempo) = switch (row.mode) {
    _Mode.sledPush => (5.2, 2.0),
    _Mode.sledPull => (5.1, 2.5),
    _Mode.broadJump => (5.8, 2.5),
    _Mode.sandbag => (5.5, 1.8),
    _Mode.wallBall => (5.4, 2.5),
    _ => (4.5, 0.8), // Acarreos.
  };
  final set = row.set;
  final meters = _positive(set.distanceMeters);
  final byReps = row.mode == _Mode.wallBall;
  final units = byReps ? math.max(0, set.reps).toDouble() : meters;
  final timed = (set.durationSeconds ?? 0) > 0;
  final seconds = timed
      ? set.durationSeconds!.clamp(1, 900).toDouble()
      : math.min(900.0, units * tempo);
  if (seconds <= 0) return const _Effort(0, 0, 0);
  // kg·m relativos al peso y al tiempo (referencia 1 m/s). Nunca se usan
  // los «reps = 1» de HYROX como distancia, ni los metros como repeticiones.
  final kgMeters = load * meters;
  final relative =
      byReps ? load * units / (kg * 10) : kgMeters / (kg * seconds);
  final speed =
      units > 0 ? (units * tempo / seconds - 1).clamp(-0.8, 0.8) : 0.0;
  final met = base + 0.55 * relative.clamp(0.0, 1.5) + 0.5 * speed;
  return _Effort(seconds, met.clamp(3.0, 6.0), timed ? 65 : 40);
}
