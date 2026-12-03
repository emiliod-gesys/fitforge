import '../../models/exercise.dart';
import '../../models/exercise_logging.dart';
import '../../models/profile.dart';
import '../../models/workout.dart';
import 'exercise_load.dart';
import 'exercise_logging_resolver.dart';

/// Detecta récords personales que el entreno actual superaría respecto al historial.
abstract final class SessionPersonalRecords {
  static List<PersonalRecord> detect({
    required Workout workout,
    required List<PersonalRecord> existing,
    Iterable<Exercise> catalog = const [],
    double? bodyWeightKg,
  }) {
    final highlights = <PersonalRecord>[];

    for (final ex in workout.exercises) {
      final completedSets = ex.sets.where((s) => s.completed).toList();
      if (completedSets.isEmpty) continue;

      final loadMode = ExerciseLoad.loadModeForExerciseId(
        ex.exerciseId,
        catalog,
        exerciseName: ex.exerciseName,
      );
      final prevStrength = _find(
        existing,
        ex.exerciseId,
        PersonalRecordType.strength,
      );
      final previousOneRm = prevStrength?.oneRepMax ?? 0;
      PersonalRecord? bestStrength;
      var bestOneRm = 0.0;
      for (final set in completedSets.where((s) => !s.isCardio && !s.isWarmup)) {
        final effective = ExerciseLoad.effectiveWeightKg(
          set,
          exerciseName: ex.exerciseName,
          loadMode: loadMode,
          bodyWeightKg: bodyWeightKg,
        );
        if (effective == null || effective <= 0) continue;

        final oneRm = PersonalRecord.calculate1RM(effective, set.reps);
        if (prevStrength != null && previousOneRm >= oneRm) continue;

        final improvesSession = bestStrength == null ||
            oneRm > bestOneRm ||
            (oneRm == bestOneRm && effective > (bestStrength.weight ?? 0));
        if (!improvesSession) continue;

        bestOneRm = oneRm;
        bestStrength = PersonalRecord(
          id: '',
          exerciseId: ex.exerciseId,
          exerciseName: ex.exerciseName,
          weight: effective,
          reps: set.reps,
          oneRepMax: oneRm,
          achievedAt: DateTime.now(),
          recordType: PersonalRecordType.strength,
        );
      }
      if (bestStrength != null) {
        _replaceOrAdd(highlights, bestStrength);
      }

      final strengthSets = completedSets
          .where((s) => !s.isCardio && !s.isWarmup)
          .toList();
      if (strengthSets.isNotEmpty) {
        double? maxWeight;
        var maxWeightReps = 1;
        for (final set in strengthSets) {
          final effective = ExerciseLoad.effectiveWeightKg(
            set,
            exerciseName: ex.exerciseName,
            loadMode: loadMode,
            bodyWeightKg: bodyWeightKg,
          );
          if (effective == null || effective <= 0) continue;
          if (maxWeight == null || effective > maxWeight) {
            maxWeight = effective;
            maxWeightReps = set.reps;
          }
        }
        if (maxWeight != null) {
          final prevMax = _find(
            existing,
            ex.exerciseId,
            PersonalRecordType.strengthMaxWeight,
          );
          final previousMaxWeight = [
            prevMax?.weight,
            prevStrength?.weight,
          ].whereType<double>().fold<double?>(
                null,
                (best, weight) => best == null || weight > best ? weight : best,
              );
          if (previousMaxWeight == null || previousMaxWeight < maxWeight) {
            _replaceOrAdd(
              highlights,
              PersonalRecord(
                id: '',
                exerciseId: ex.exerciseId,
                exerciseName: ex.exerciseName,
                weight: maxWeight,
                reps: maxWeightReps,
                achievedAt: DateTime.now(),
                recordType: PersonalRecordType.strengthMaxWeight,
              ),
            );
          }
        }
      }

      final cardioSets = completedSets.where((s) => s.isCardio).toList();
      if (cardioSets.isEmpty) continue;

      final maxDistance = cardioSets
          .map((s) => s.distanceMeters)
          .whereType<double>()
          .fold<double?>(null, (best, v) => best == null || v > best ? v : best);
      if (maxDistance != null) {
        final prev = _find(existing, ex.exerciseId, PersonalRecordType.cardioDistance);
        if (prev == null ||
            prev.distanceMeters == null ||
            prev.distanceMeters! < maxDistance) {
          _replaceOrAdd(
            highlights,
            PersonalRecord(
              id: '',
              exerciseId: ex.exerciseId,
              exerciseName: ex.exerciseName,
              achievedAt: DateTime.now(),
              recordType: PersonalRecordType.cardioDistance,
              distanceMeters: maxDistance,
            ),
          );
        }
      }

      final maxDuration = cardioSets
          .map((s) => s.durationSeconds)
          .whereType<int>()
          .fold<int?>(null, (best, v) => best == null || v > best ? v : best);
      if (maxDuration != null) {
        final prev = _find(existing, ex.exerciseId, PersonalRecordType.cardioDuration);
        if (prev == null ||
            prev.durationSeconds == null ||
            prev.durationSeconds! < maxDuration) {
          _replaceOrAdd(
            highlights,
            PersonalRecord(
              id: '',
              exerciseId: ex.exerciseId,
              exerciseName: ex.exerciseName,
              achievedAt: DateTime.now(),
              recordType: PersonalRecordType.cardioDuration,
              durationSeconds: maxDuration,
            ),
          );
        }
      }

      final maxSteps = cardioSets
          .map((s) => s.steps)
          .whereType<int>()
          .fold<int?>(null, (best, v) => best == null || v > best ? v : best);
      if (maxSteps != null) {
        final prev = _find(existing, ex.exerciseId, PersonalRecordType.cardioSteps);
        if (prev == null || prev.steps == null || prev.steps! < maxSteps) {
          _replaceOrAdd(
            highlights,
            PersonalRecord(
              id: '',
              exerciseId: ex.exerciseId,
              exerciseName: ex.exerciseName,
              achievedAt: DateTime.now(),
              recordType: PersonalRecordType.cardioSteps,
              steps: maxSteps,
            ),
          );
        }
      }

      final maxIncline = cardioSets
          .map((s) => s.inclinePercent)
          .whereType<double>()
          .fold<double?>(null, (best, v) => best == null || v > best ? v : best);
      if (maxIncline != null) {
        final config = ExerciseLoggingResolver.cardioConfigFor(
          exerciseId: ex.exerciseId,
          exerciseName: ex.exerciseName,
        );
        final recordType = config.tracksDifficulty
            ? PersonalRecordType.cardioDifficulty
            : config.tracksIncline
                ? PersonalRecordType.cardioIncline
                : null;
        if (recordType != null) {
          final prev = _find(existing, ex.exerciseId, recordType);
          if (prev == null ||
              prev.inclinePercent == null ||
              prev.inclinePercent! < maxIncline) {
            _replaceOrAdd(
              highlights,
              PersonalRecord(
                id: '',
                exerciseId: ex.exerciseId,
                exerciseName: ex.exerciseName,
                achievedAt: DateTime.now(),
                recordType: recordType,
                inclinePercent: maxIncline,
              ),
            );
          }
        }
      }
    }

    return _consolidateStrengthHighlights(highlights);
  }

  /// Una sola fila de fuerza por ejercicio en el resumen de sesión.
  /// Si mejoró 1RM y peso máximo, prioriza el PR de 1RM (evita duplicados visuales).
  static List<PersonalRecord> _consolidateStrengthHighlights(List<PersonalRecord> list) {
    final hasStrengthPr = <String>{
      for (final pr in list)
        if (pr.recordType == PersonalRecordType.strength) pr.exerciseId,
    };

    final result = <PersonalRecord>[];
    final emittedStrengthExercise = <String>{};

    for (final pr in list) {
      switch (pr.recordType) {
        case PersonalRecordType.strength:
          if (emittedStrengthExercise.add(pr.exerciseId)) {
            result.add(pr);
          }
        case PersonalRecordType.strengthMaxWeight:
          if (hasStrengthPr.contains(pr.exerciseId)) continue;
          if (emittedStrengthExercise.add(pr.exerciseId)) {
            result.add(pr);
          }
        default:
          result.add(pr);
      }
    }
    return result;
  }

  static PersonalRecord? _find(
    List<PersonalRecord> existing,
    String exerciseId,
    PersonalRecordType type,
  ) {
    for (final record in existing) {
      if (record.exerciseId == exerciseId && record.recordType == type) {
        return record;
      }
    }
    return null;
  }

  static void _replaceOrAdd(List<PersonalRecord> list, PersonalRecord candidate) {
    final index = list.indexWhere(
      (r) =>
          r.exerciseId == candidate.exerciseId && r.recordType == candidate.recordType,
    );
    if (index >= 0) {
      list[index] = candidate;
    } else {
      list.add(candidate);
    }
  }
}
