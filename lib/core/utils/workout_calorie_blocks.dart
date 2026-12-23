part of 'workout_calorie_estimator.dart';

typedef _Entry = ({
  WorkoutExercise exercise,
  Exercise? catalog,
  WorkoutSet set,
  _Mode mode,
  int members,
});

class _Effort {
  final double seconds;
  final double met;
  final int quality;
  final double normalRest;

  const _Effort(this.seconds, this.met, this.quality, {this.normalRest = 0});
}

typedef _Block = ({_Entry entry, _Effort effort});
typedef _Gap = ({double measured, double inferred, double transition});

/// Conserva las fases repetidas (p. ej., las ocho carreras de HYROX).
/// Dentro de una superserie se alternan los ejercicios por ronda, no por ID.
List<_Entry> _completedEntries(
  Workout workout,
  Iterable<Exercise> catalog,
  Map<String, double> wattsBySetId,
) {
  final items = catalog is List<Exercise> ? catalog : catalog.toList();
  final entries = <_Entry>[];
  for (final group in SupersetGroups.workoutBlocks(workout.exercises)) {
    final members = group.where((e) => e.sets.any((s) => s.completed));
    final rows = <_Entry>[];
    for (final ex in members) {
      final match =
          ExerciseLoggingResolver.findInCatalog(ex.exerciseId, items) ??
              ExerciseLoggingResolver.findByName(ex.exerciseName, items);
      final mode = _exerciseMode(ex, match);
      for (final set in ex.sets.where((s) => s.completed)) {
        final inferred = switch (set) {
          _ when (set.steps ?? 0) > 0 => _Mode.stairs,
          _ when _positive(wattsBySetId[set.id]) > 0 => _Mode.bike,
          _ when set.isCardio => _Mode.otherCardio,
          _ => _Mode.strength,
        };
        rows.add((
          exercise: ex,
          catalog: match,
          set: set,
          mode: mode ?? inferred,
          members: members.length,
        ));
      }
    }
    rows.sort((a, b) {
      final round = a.set.setNumber.compareTo(b.set.setNumber);
      if (round != 0) return round;
      return (a.exercise.supersetSlot ?? a.exercise.orderIndex)
          .compareTo(b.exercise.supersetSlot ?? b.exercise.orderIndex);
    });
    entries.addAll(rows);
  }
  return entries;
}

WorkoutCalorieEstimate _estimateBlocks({
  required Workout workout,
  required int durationMinutes,
  required _Energy energy,
  required Iterable<Exercise> catalog,
  required Map<String, bool> perArmOverrides,
  required Iterable<PersonalRecord> personalRecords,
  required Map<String, double> wattsBySetId,
}) {
  final entries = _completedEntries(workout, catalog, wattsBySetId);
  if (entries.isEmpty) return const WorkoutCalorieEstimate.unavailable();
  final oneRms = _historicalOneRms(personalRecords, workout.startedAt);
  final pace = _runnerPace(workout);
  var outdoorMeters = 0.0;
  for (final row in entries.where((e) => e.mode.isOutdoor)) {
    final meters = _positive(row.set.distanceMeters);
    outdoorMeters += meters > 0 || pace == 0
        ? meters
        : math.max(0, row.set.durationSeconds ?? 0) * 1000 / pace;
  }
  final grade = _outdoorGrade(workout, outdoorMeters);
  final blocks = <_Block>[];
  var workSeconds = 0.0;
  for (final row in entries) {
    final id = row.exercise.exerciseId;
    final effort = row.mode.isCardio
        ? _cardioEffort(
            row,
            kg: energy.kg,
            watts: _positive(wattsBySetId[row.set.id]),
            runnerPace: pace,
            outdoorGrade: grade,
            singleBlockSeconds: entries.length == 1 ? durationMinutes * 60 : 0,
          )
        : _strengthEffort(
            row,
            kg: energy.kg,
            perArm: perArmOverrides[id],
            oneRm: oneRms[id],
          );
    if (effort.seconds <= 0) continue;
    blocks.add((entry: row, effort: effort));
    workSeconds += effort.seconds;
  }
  if (blocks.isEmpty) return const WorkoutCalorieEstimate.unavailable();

  final endurance = blocks.any((b) => b.entry.mode.isCardio);
  final maxMinutes = endurance
      ? WorkoutDurationGuard.maxEnduranceMinutes
      : WorkoutDurationGuard.maxStrengthMinutes;
  final minutes = durationMinutes > 0
      ? WorkoutDurationGuard.resolve(
          wallClockMinutes: durationMinutes,
          startedAt: workout.startedAt,
          lastActivityAt: workout.lastActivityAt,
          skipIdleTrim: endurance,
        ).minutes
      : maxMinutes;

  // El reloj es un techo, no un objetivo. Si no cabe ni el trabajo, se
  // comprime proporcionalmente sin cambiar los ritmos originales. Nadie
  // pierde su bloque por aparecer después del cardio en la lista.
  final budget = minutes * 60.0;
  final workScale = math.min(1.0, budget / workSeconds);
  var measured = 0.0;
  final gaps = <_Gap>[];
  for (var i = 0; i < blocks.length; i++) {
    final gap = _gapAfter(
      blocks[i],
      i + 1 < blocks.length ? blocks[i + 1] : null,
      hasClock: durationMinutes > 0,
    );
    gaps.add(gap);
    measured += gap.measured;
  }
  final remaining = math.max(0.0, budget - workSeconds);
  final openCount =
      gaps.where((gap) => gap.measured <= 0 && gap.inferred > 0).length;
  // Sin descanso guardado, el reloj que queda tras las series se reparte
  // entre huecos. Un tope evita inflar un entreno que se dejó abierto.
  final inferredEach = openCount == 0
      ? 0.0
      : durationMinutes > 0
          ? math.min(
              _maxGapSeconds, math.max(0.0, remaining - measured) / openCount)
          : 0.0;
  final realScale = measured > 0 ? math.min(1.0, remaining / measured) : 0.0;
  var accounted = workSeconds * workScale;

  for (var i = 0; i < blocks.length; i++) {
    final effort = blocks[i].effort;
    final gap = gaps[i];
    final rest = gap.measured > 0
        ? gap.measured * realScale
        : gap.inferred > 0
            ? (durationMinutes > 0 ? inferredEach : gap.inferred)
            : 0.0;
    // Hasta 3 min el hueco sigue siendo recuperación del bloque de fuerza.
    // Lo que pase de ahí (acomodar peso, preparar la serie) es actividad ligera.
    final included = math.min(rest, _recoveryCapSeconds);
    energy.add(effort.seconds * workScale, effort.met, effort.quality);
    energy.add(included, effort.met, gap.measured > 0 ? effort.quality : 50);
    energy.add(rest - included, 1.8, gap.measured > 0 ? 55 : 45);
    energy.add(gap.transition, 2, 40);
    accounted += rest + gap.transition;
  }
  // Si el descanso guardado no cubre todo el reloj, el resto sigue siendo
  // tiempo de sesión: preparación, cambios de peso o un descanso más largo.
  final slack = math.max(0.0, budget - accounted);
  if (durationMinutes > 0 && slack > 0) {
    energy.add(math.min(slack, _maxGapSeconds * blocks.length), 1.8, 40);
  }
  return energy.finish(compressed: workScale < 1);
}

const _recoveryCapSeconds = 180.0;
const _maxGapSeconds = 480.0;

_Gap _gapAfter(_Block block, _Block? next, {required bool hasClock}) {
  final current = block.entry;
  final recorded = current.set.restTaken;
  if (recorded != null && !recorded.isNegative) {
    // Un descanso registrado (también 0) ya incluye el cambio de equipo.
    return (
      measured: recorded.inSeconds.clamp(0, _maxGapSeconds.round()).toDouble(),
      inferred: 0,
      transition: 0,
    );
  }
  if (next == null) return (measured: 0, inferred: 0, transition: 0);
  final following = next.entry;
  final change = current.exercise != following.exercise;
  final sameRound = change &&
      current.members > 1 &&
      current.exercise.supersetGroupId == following.exercise.supersetGroupId &&
      current.set.setNumber == following.set.setNumber;
  final drop = !change && following.set.setType == WorkoutSetType.dropset;
  if (sameRound || drop) {
    return (measured: 0, inferred: 0, transition: hasClock ? 8.0 : 0.0);
  }
  // Marca el hueco para repartir el reloj. El valor concreto se calcula después.
  return (
    measured: 0,
    inferred: hasClock ? 1.0 : block.effort.normalRest,
    transition: 0,
  );
}
