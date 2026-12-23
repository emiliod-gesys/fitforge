part of 'workout_calorie_estimator.dart';

enum _Mode {
  strength,
  carry,
  sledPush,
  sledPull,
  broadJump,
  sandbag,
  wallBall,
  run(true),
  walk(true),
  treadmill(true),
  bike(true),
  elliptical(true),
  stairs(true),
  row(true),
  ski(true),
  machine(true),
  otherCardio(true);

  const _Mode([this.isCardio = false]);
  final bool isCardio;

  bool get isOutdoor => this == run || this == walk;
  bool get isFoot => isOutdoor || this == treadmill;
}

_Mode? _modeById(String? id) => switch (id) {
      HyroxExerciseIds.run || 'ff_runner_outdoor' => _Mode.run,
      RunnerExerciseIds.outdoorWalking || 'ff_cardio_hiking' => _Mode.walk,
      RunnerExerciseIds.treadmill => _Mode.treadmill,
      'ff_cardio_air_bike' ||
      'ff_cardio_recumbent_bike' ||
      'ff_cardio_stationary_bike' ||
      'ff_cardio_outdoor_cycling' =>
        _Mode.bike,
      'ff_cardio_elliptical_trainer' ||
      'ff_cardio_arc_trainer' =>
        _Mode.elliptical,
      'ff_cardio_stair_climber' || 'ff_cardio_stepmill' => _Mode.stairs,
      HyroxExerciseIds.rowing => _Mode.row,
      HyroxExerciseIds.skiErg => _Mode.ski,
      HyroxExerciseIds.sledPush => _Mode.sledPush,
      HyroxExerciseIds.sledPull => _Mode.sledPull,
      HyroxExerciseIds.burpeeBroadJump => _Mode.broadJump,
      HyroxExerciseIds.farmers => _Mode.carry,
      HyroxExerciseIds.sandbagLunges => _Mode.sandbag,
      HyroxExerciseIds.wallBall => _Mode.wallBall,
      _ => null,
    };

_Mode? _modeByName(String label) {
  final n = CardioNameMatcher.normalize(label).replaceAll(RegExp('[-_/]'), ' ');
  bool has(List<String> terms) => terms.any(n.contains);
  if (has(['farmer', 'granjero', 'suitcase carry', 'acarreo']))
    return _Mode.carry;
  if (has(['sled push', 'prowler push', 'empuje de trineo']))
    return _Mode.sledPush;
  if (has(['sled pull', 'arrastre de trineo'])) return _Mode.sledPull;
  if (has(['burpee broad', 'burpee salto largo']) || n == 'bbj')
    return _Mode.broadJump;
  if (has(['sandbag lunge', 'sandbag walking lunge', 'zancadas con saco']))
    return _Mode.sandbag;
  if (has(['wall ball', 'wallball', 'lanzamiento al muro']))
    return _Mode.wallBall;
  if (has(['ski erg', 'skierg'])) return _Mode.ski;
  // «Remo con barra», «zancadas caminando» y «bicycle crunch» son fuerza.
  if (CardioNameMatcher.isClearlyStrength(n) || has(['crunch', 'abdominal'])) {
    return _Mode.strength;
  }
  if (has(['eliptica', 'elliptical', 'arc trainer', 'cross trainer']))
    return _Mode.elliptical;
  if (has(
      ['bici', 'bike', 'cycling', 'ciclismo', 'spinning', 'cicloergometro']))
    return _Mode.bike;
  if (has(['escaladora', 'escalera', 'stair', 'stepper', 'stepmill']))
    return _Mode.stairs;
  if (has(['rowing', 'rower', 'row erg', 'concept2', 'concept 2', 'remo']))
    return _Mode.row;
  if (has(['cinta', 'caminadora', 'treadmill'])) return _Mode.treadmill;
  if (has(['walk', 'camina', 'senderismo', 'hiking'])) return _Mode.walk;
  if (has([
        'carrera',
        'correr',
        'corriendo',
        'running',
        'runner',
        'jog',
        'trote'
      ]) ||
      n == 'run') {
    return _Mode.run;
  }
  return null;
}

_Mode? _exerciseMode(WorkoutExercise ex, Exercise? match) {
  final known = _modeById(ex.exerciseId) ?? _modeById(match?.id);
  if (known != null) return known;
  if (match?.loadMode == ExerciseLoadMode.loadedDistance) return _Mode.carry;
  for (final label in [
    if (match != null) match.name,
    ex.exerciseName,
    ...?match?.aliases,
    ...?match?.equipment,
    ex.exerciseId,
  ]) {
    final mode = _modeByName(label);
    if (mode != null) return mode;
  }
  // El modelo guarda las métricas del preset, no su nombre. Bici y elíptica
  // comparten configuración: sin otra pista no se interpreta su velocidad.
  final config = match?.cardioConfig;
  if (config != null) {
    if (config.tracksSteps) return _Mode.stairs;
    if (config.tracksDifficulty) return _Mode.machine;
    if (config.tracksIncline) return _Mode.treadmill;
    if (config.tracksDistance && config.tracksDuration) return _Mode.row;
    return _Mode.otherCardio;
  }
  if (match?.isCardio == true ||
      match?.loadMode == ExerciseLoadMode.cardioMachine ||
      match?.loadMode == ExerciseLoadMode.cardioOutdoor ||
      match?.category.toLowerCase().contains('cardio') == true ||
      ex.exerciseId.startsWith('ff_cardio_') ||
      CardioNameMatcher.matches(ex.exerciseName)) {
    return _Mode.otherCardio;
  }
  return null;
}

double _runnerPace(Workout workout) {
  final pace = _positive(workout.runnerAvgPaceSecPerKm);
  if (pace > 0) return pace;
  // RunnerTracking guarda los segundos acumulados, no el tiempo de cada km.
  for (final split in workout.runnerSplits.reversed) {
    if (split.km > 0 && split.seconds > 0) return split.seconds / split.km;
  }
  return 0;
}

double _outdoorGrade(Workout workout, double meters) {
  if (meters <= 0) return 0;
  var gain = workout.runnerElevationGainMeters;
  var loss = workout.runnerElevationLossMeters;
  if (gain == null && workout.runnerRoute.isNotEmpty) {
    final elevation = RunnerTracking.elevationFromRoute(workout.runnerRoute);
    gain = elevation.gain;
    loss ??= elevation.loss;
  }
  // Una pendiente equivalente para TODA la distancia a pie. Descontamos
  // ruido GPS y parte de las bajadas; no se anula la subida en rutas circulares.
  return ((0.7 * _positive(gain) - 0.2 * _positive(loss)) / meters)
      .clamp(-0.02, 0.10);
}

WorkoutCalorieEstimate _runnerSummary(Workout workout, _Energy energy) {
  final pace = _runnerPace(workout);
  final seconds = workout.durationMinutes > 0
      ? workout.durationMinutes * 60.0
      : (workout.runnerSplits.lastOrNull?.seconds ?? 0).toDouble();
  if (seconds <= 0) return const WorkoutCalorieEstimate.unavailable();
  final kmh = pace > 0 ? 3600 / pace : 5.0;
  final grade = _outdoorGrade(workout, kmh * seconds / 3.6);
  energy.add(
    math.min(seconds, WorkoutDurationGuard.maxEnduranceMinutes * 60.0),
    _footMet(kmh, grade),
    pace > 0 ? 70 : 35,
  );
  return energy.finish();
}

_Effort _cardioEffort(
  _Entry row, {
  required double kg,
  required double watts,
  required double runnerPace,
  required double outdoorGrade,
  required int singleBlockSeconds,
}) {
  final set = row.set;
  final mode = row.mode;
  final meters = _positive(set.distanceMeters);
  final steps = math.max(0, set.steps ?? 0);
  final level = _positive(set.inclinePercent);
  final timed = (set.durationSeconds ?? 0) > 0;
  final defaultSpeed = switch (mode) {
    _ when mode.isFoot && runnerPace > 0 => 3600 / runnerPace,
    _Mode.run => 8.0,
    _Mode.walk || _Mode.treadmill => 5.0,
    _Mode.bike => 15.0,
    _Mode.row || _Mode.ski => 12.0,
    _ => 0.0,
  };
  var seconds = (set.durationSeconds ?? 0).toDouble();
  if (!timed) {
    // Sin tiempo, usar una cadencia moderada. El reloj solo sirve como
    // aproximación de una serie única y si concuerda con el trabajo anotado.
    seconds = mode == _Mode.stairs && steps > 0
        ? steps.toDouble()
        : defaultSpeed > 0
            ? 3.6 * meters / defaultSpeed
            : 0.0;
    if (singleBlockSeconds > 0) {
      if (seconds > 0 &&
          singleBlockSeconds >= 0.5 * seconds &&
          singleBlockSeconds <= 1.6 * seconds) {
        seconds = singleBlockSeconds.toDouble();
      } else if (seconds == 0 &&
          (level > 0 ||
              watts > 0 ||
              meters > 0 ||
              mode.isFoot && runnerPace > 0)) {
        seconds = math.min(singleBlockSeconds, 1800).toDouble();
      }
    }
    if (seconds <= 0) return const _Effort(0, 0, 0);
  }
  final kmh = meters > 0 ? meters * 3.6 / seconds : defaultSpeed;
  _Effort effort(double met, int quality) =>
      _Effort(seconds, met, timed ? quality : 35);

  if (mode.isFoot) {
    final incline = set.inclinePercent;
    final grade = incline != null && incline.isFinite && incline != 0
        ? (incline / 100).clamp(-0.05, 0.15)
        : mode.isOutdoor
            ? outdoorGrade
            : 0.0;
    return effort(
        _footMet(kmh, grade),
        meters > 0
            ? 85
            : runnerPace > 0
                ? 70
                : 45);
  }
  if ((mode == _Mode.bike || mode == _Mode.machine) && watts > 0) {
    // Ecuación de cicloergómetro ACSM, VO₂ bruto ≈ 7 + 1.8 × kgm/min / kg.
    // No se suma energía mecánica ni se vuelve a usar velocidad o resistencia.
    final met = (7 + 1.8 * 6.12 * watts / kg) / 3.5;
    return effort(met.clamp(2.0, 14.0), 90);
  }
  // En bici y elíptica inclinePercent representa un nivel NO estandarizado.
  final resistance = level > 0 ? ((level - 5) * 0.25).clamp(-1.0, 2.5) : 0.0;
  if (mode == _Mode.bike) {
    final base = meters > 0
        ? _interpolate(
            kmh, const [(8, 3.5), (15, 5), (18, 6.8), (24, 8), (30, 9)])
        : 5.0;
    return effort((base + resistance).clamp(3.0, 9.5), meters > 0 ? 65 : 50);
  }
  if (mode == _Mode.elliptical || mode == _Mode.machine) {
    return effort(5.0 + resistance, mode == _Mode.machine ? 40 : 55);
  }
  if (mode == _Mode.stairs) {
    if (steps == 0) return effort(6.0, 45);
    final spm = steps * 60.0 / seconds;
    return effort(
        _interpolate(spm, const [(20, 3.5), (60, 7), (80, 8.8), (110, 10)]),
        75);
  }
  if (mode == _Mode.row || mode == _Mode.ski) {
    // Ritmo por 500 m en ergómetro. SkiErg usa el remo como proxy acotado.
    if (meters == 0) return effort(5.0, 45);
    final split = seconds * 500 / meters;
    final met = _interpolate(
        split, const [(90, 12), (105, 10), (120, 8), (150, 5.5), (210, 3.5)]);
    return mode == _Mode.ski
        ? effort(math.min(met, 10.0), 60)
        : effort(met, 75);
  }
  return effort(4.5, 40);
}

/// Anclas llanas del Compendium 2024, con interpolación para no dar saltos
/// al pasar de caminar a trotar. Solo el término de pendiente procede de ACSM.
double _footMet(double kmh, double grade) {
  final speed = kmh.clamp(0.0, 16.0);
  final flat = _interpolate(speed, const [
    (1, 2),
    (3, 2.8),
    (4, 3),
    (5, 3.8),
    (6, 4.8),
    (6.5, 5.5),
    (8, 8.5),
    (10, 9.3),
    (12, 11.8),
    (16, 14.8),
  ]);
  final running = ((speed - 6) / 2).clamp(0.0, 1.0);
  final extra = (1.8 - 0.9 * running) * (speed * 1000 / 60) * grade / 3.5;
  return (flat + extra.clamp(-0.6, 5.0)).clamp(1.5, 16.0);
}

double _interpolate(double x, List<(double, double)> points) {
  if (x <= points.first.$1) return points.first.$2;
  for (var i = 1; i < points.length; i++) {
    final (x1, y1) = points[i];
    if (x > x1) continue;
    final (x0, y0) = points[i - 1];
    return y0 + (y1 - y0) * (x - x0) / (x1 - x0);
  }
  return points.last.$2;
}
