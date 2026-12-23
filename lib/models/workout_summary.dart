import '../core/hyrox/hyrox_validation.dart';
import '../core/workout/workout_validation.dart';
import 'body_metric.dart';
import 'exercise.dart';
import 'profile.dart';
import 'workout.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/bmr_calculator.dart';
import '../core/utils/exercise_load.dart';
import '../core/utils/milestones.dart';
import '../core/utils/muscle_inference.dart';
import '../core/utils/player_level.dart';
import '../core/utils/workout_calorie_estimator.dart';

class ExerciseSummaryLine {
  final String exerciseId;
  final String exerciseName;
  final int completedSets;
  final int totalReps;
  final double? bestWeightKg;
  final double volumeKg;
  final double? previousBestWeightKg;
  final int? previousTotalReps;
  final double? previousVolumeKg;
  final bool isNewPersonalRecord;

  const ExerciseSummaryLine({
    required this.exerciseId,
    required this.exerciseName,
    required this.completedSets,
    required this.totalReps,
    this.bestWeightKg,
    this.volumeKg = 0,
    this.previousBestWeightKg,
    this.previousTotalReps,
    this.previousVolumeKg,
    this.isNewPersonalRecord = false,
  });

  bool get hasPreviousComparison =>
      previousBestWeightKg != null ||
      previousTotalReps != null ||
      previousVolumeKg != null;

  bool get improvedBestWeight =>
      bestWeightKg != null &&
      previousBestWeightKg != null &&
      bestWeightKg! > previousBestWeightKg!;

  bool get improvedVolume =>
      previousVolumeKg != null && volumeKg > previousVolumeKg!;
}

class HyroxSplit {
  final String exerciseName;
  final String exerciseId;
  final int seconds;

  const HyroxSplit({
    required this.exerciseName,
    required this.exerciseId,
    required this.seconds,
  });
}

class WorkoutSummaryData {
  final Workout workout;
  final int durationMinutes;
  final double totalVolumeKg;
  final int totalReps;
  final double? maxWeightKg;
  final List<ExerciseSummaryLine> exercises;
  final List<String> trainedMuscleGroups;
  final List<PersonalRecord> newPersonalRecords;
  final Workout? previousSameRoutine;
  final int? previousTotalReps;
  final double? previousTotalVolumeKg;
  final double? previousMaxWeightKg;
  final int? previousDurationMinutes;
  final bool isVolumeRecord;
  final bool isRepsRecord;
  final bool isMaxWeightRecord;
  final XpAwardResult? xpAward;
  final WorkoutCalorieEstimate calorieEstimate;
  final List<MilestoneUnlock> newMilestoneUnlocks;
  final bool isHyrox;
  final List<HyroxSplit> hyroxSplits;
  final bool isRunner;
  final HyroxValidationResult? hyroxValidation;
  final WorkoutValidationResult? validation;
  final String? finishPhotoLocalPath;
  final String? finishPhotoStoragePath;

  const WorkoutSummaryData({
    required this.workout,
    required this.durationMinutes,
    required this.totalVolumeKg,
    required this.totalReps,
    required this.maxWeightKg,
    required this.exercises,
    this.trainedMuscleGroups = const [],
    this.newPersonalRecords = const [],
    this.previousSameRoutine,
    this.previousTotalReps,
    this.previousTotalVolumeKg,
    this.previousMaxWeightKg,
    this.previousDurationMinutes,
    this.isVolumeRecord = false,
    this.isRepsRecord = false,
    this.isMaxWeightRecord = false,
    this.xpAward,
    this.calorieEstimate = const WorkoutCalorieEstimate.unavailable(),
    this.newMilestoneUnlocks = const [],
    this.isHyrox = false,
    this.hyroxSplits = const [],
    this.isRunner = false,
    this.hyroxValidation,
    this.validation,
    this.finishPhotoLocalPath,
    this.finishPhotoStoragePath,
  });

  bool get hasFinishPhoto =>
      (finishPhotoLocalPath != null && finishPhotoLocalPath!.isNotEmpty) ||
      (finishPhotoStoragePath != null && finishPhotoStoragePath!.isNotEmpty);

  bool get hasHyroxSplits => isHyrox && hyroxSplits.isNotEmpty;

  bool get hasRunnerSummary =>
      isRunner &&
      (workout.runnerRoute.isNotEmpty ||
          workout.runnerSplits.isNotEmpty ||
          workout.runnerAvgPaceSecPerKm != null ||
          workout.runnerElevationGainMeters != null ||
          workout.runnerElevationLossMeters != null);

  int get hyroxTotalSeconds =>
      hyroxSplits.fold<int>(0, (sum, s) => sum + s.seconds);

  bool get hasCalorieEstimate => calorieEstimate.isAvailable;

  bool get hasPreviousComparison => previousSameRoutine != null;

  bool get leveledUp => xpAward?.leveledUp ?? false;

  bool get rankTierIncreased => xpAward?.rankTierIncreased ?? false;

  bool get hasAchievements => rankTierIncreased || newMilestoneUnlocks.isNotEmpty;

  bool get hasNewPersonalRecords => newPersonalRecords.isNotEmpty;

  bool get hasTrainedMuscles => trainedMuscleGroups.isNotEmpty;

  double? get volumeImprovementPercent {
    final previous = previousTotalVolumeKg;
    if (previous == null || previous <= 0 || !isVolumeRecord) return null;
    return ((totalVolumeKg - previous) / previous) * 100;
  }

  List<String> get brokenRecords {
    final records = <String>[];
    if (isVolumeRecord) records.add('Volumen');
    if (isRepsRecord) records.add('Repeticiones');
    if (isMaxWeightRecord) records.add('Peso máximo');
    return records;
  }
}

abstract final class WorkoutSummaryBuilder {
  static WorkoutSummaryData build({
    required Workout workout,
    required int durationMinutes,
    Workout? previousSameRoutine,
    XpAwardResult? xpAward,
    List<Exercise>? exerciseCatalog,
    UserProfile? profile,
    Map<String, BodyMetricSnapshot>? bodyMetrics,
    WorkoutCalorieEstimate? sessionEstimate,
    List<MilestoneUnlock> newMilestoneUnlocks = const [],
    List<PersonalRecord> newPersonalRecords = const [],
    bool isHyrox = false,
    bool isRunner = false,
    HyroxValidationResult? hyroxValidation,
    WorkoutValidationResult? validation,
    String? finishPhotoLocalPath,
    String? finishPhotoStoragePath,
  }) {
    final catalog = exerciseCatalog ?? const [];
    final bodyWeightKg = BmrCalculator.resolveWeightKg(profile, bodyMetrics);
    final totalVolumeKg = workout.exercises.fold<double>(
      0,
      (sum, ex) =>
          sum +
          ExerciseLoad.exerciseTotalVolumeKg(
            ex,
            catalog: catalog,
            bodyWeightKg: bodyWeightKg,
          ),
    );
    final totalReps = _totalReps(workout);
    final maxWeightKg = _maxWeightKg(workout, catalog, bodyWeightKg);
    final prExerciseIds = newPersonalRecords.map((r) => r.exerciseId).toSet();
    final exercises = _exerciseLines(
      workout: workout,
      previousSameRoutine: previousSameRoutine,
      exerciseCatalog: catalog,
      prExerciseIds: prExerciseIds,
      bodyWeightKg: bodyWeightKg,
    );
    final trainedMuscleGroups = _trainedMuscleGroups(workout, catalog);

    final prevReps = previousSameRoutine != null ? _totalReps(previousSameRoutine) : null;
    final prevVolume = previousSameRoutine?.exercises.fold<double>(
      0,
      (s, e) =>
          s +
          ExerciseLoad.exerciseTotalVolumeKg(
            e,
            catalog: catalog,
            bodyWeightKg: bodyWeightKg,
          ),
    );
    final prevMax = previousSameRoutine != null
        ? _maxWeightKg(previousSameRoutine, catalog, bodyWeightKg)
        : null;
    final prevDuration = previousSameRoutine?.durationMinutes;

    // Al cerrar, el objeto activo aún no contiene los totales recién guardados.
    // Al reabrir, los cambios de peso, catálogo o récords no deben alterarlos.
    final calorieEstimate = sessionEstimate ??
        WorkoutCalorieEstimator.resolvedEstimate(
          workout: workout.durationMinutes <= 0 && durationMinutes > 0
              ? workout.copyWith(durationMinutes: durationMinutes)
              : workout,
          catalog: catalog,
          profile: profile,
          bodyMetrics: bodyMetrics,
        );

    final hyroxSplits = isHyrox ? _hyroxSplits(workout) : const <HyroxSplit>[];

    return WorkoutSummaryData(
      workout: workout,
      durationMinutes: durationMinutes,
      totalVolumeKg: totalVolumeKg,
      totalReps: totalReps,
      maxWeightKg: maxWeightKg,
      exercises: exercises,
      trainedMuscleGroups: trainedMuscleGroups,
      newPersonalRecords: newPersonalRecords,
      previousSameRoutine: previousSameRoutine,
      previousTotalReps: prevReps,
      previousTotalVolumeKg: prevVolume,
      previousMaxWeightKg: prevMax,
      previousDurationMinutes: prevDuration,
      isVolumeRecord: prevVolume != null && totalVolumeKg > prevVolume,
      isRepsRecord: prevReps != null && totalReps > prevReps,
      isMaxWeightRecord: prevMax != null && maxWeightKg != null && maxWeightKg > prevMax,
      xpAward: xpAward,
      calorieEstimate: calorieEstimate,
      newMilestoneUnlocks: newMilestoneUnlocks,
      isHyrox: isHyrox,
      hyroxSplits: hyroxSplits,
      isRunner: isRunner,
      hyroxValidation: hyroxValidation,
      validation: validation,
      finishPhotoLocalPath: finishPhotoLocalPath,
      finishPhotoStoragePath: finishPhotoStoragePath ?? workout.finishPhotoPath,
    );
  }

  static List<HyroxSplit> _hyroxSplits(Workout workout) {
    final splits = <HyroxSplit>[];
    for (final ex in workout.exercises) {
      final completed = ex.sets.where((s) => s.completed).toList();
      if (completed.isEmpty) continue;
      final seconds = completed
          .map((s) => s.durationSeconds ?? 0)
          .fold<int>(0, (a, b) => a > b ? a : b);
      if (seconds <= 0) continue;
      splits.add(HyroxSplit(
        exerciseName: ex.exerciseName,
        exerciseId: ex.exerciseId,
        seconds: seconds,
      ));
    }
    return splits;
  }

  static List<String> _trainedMuscleGroups(Workout workout, List<Exercise> catalog) {
    final groups = <String>{};
    for (final ex in workout.exercises) {
      if (!ex.sets.any((s) => s.completed)) continue;
      groups.addAll(
        MuscleInference.resolve(
          exerciseName: ex.exerciseName,
          exerciseId: ex.exerciseId,
          catalog: catalog,
        ),
      );
    }

    final order = AppConstants.muscleGroups;
    final sorted = groups.toList()
      ..sort((a, b) {
        final ai = order.indexOf(a);
        final bi = order.indexOf(b);
        return (ai == -1 ? 999 : ai).compareTo(bi == -1 ? 999 : bi);
      });
    return sorted;
  }

  static int _totalReps(Workout workout) {
    return workout.exercises.fold<int>(0, (sum, ex) {
      return sum +
          ex.sets
              .where((s) => s.completed)
              .fold<int>(0, (setSum, s) => setSum + s.reps);
    });
  }

  static double? _maxWeightKg(
    Workout workout,
    List<Exercise> catalog,
    double? bodyWeightKg,
  ) {
    double? max;
    for (final ex in workout.exercises) {
      final loadMode = ExerciseLoad.loadModeForExerciseId(
        ex.exerciseId,
        catalog,
        exerciseName: ex.exerciseName,
      );
      for (final set in ex.sets.where((s) => s.completed)) {
        final w = ExerciseLoad.effectiveWeightKg(
          set,
          exerciseName: ex.exerciseName,
          loadMode: loadMode,
          bodyWeightKg: bodyWeightKg,
        );
        if (w != null && (max == null || w > max)) max = w;
      }
    }
    return max;
  }

  static List<ExerciseSummaryLine> _exerciseLines({
    required Workout workout,
    Workout? previousSameRoutine,
    required List<Exercise> exerciseCatalog,
    required Set<String> prExerciseIds,
    double? bodyWeightKg,
  }) {
    final lines = <ExerciseSummaryLine>[];
    for (final ex in workout.exercises) {
      final completed = ex.sets.where((s) => s.completed).toList();
      if (completed.isEmpty) continue;

      double? best;
      var reps = 0;
      final loadMode = ExerciseLoad.loadModeForExerciseId(
        ex.exerciseId,
        exerciseCatalog,
        exerciseName: ex.exerciseName,
      );
      for (final set in completed) {
        reps += set.reps;
        final w = ExerciseLoad.effectiveWeightKg(
          set,
          exerciseName: ex.exerciseName,
          loadMode: loadMode,
          bodyWeightKg: bodyWeightKg,
        );
        if (w != null && (best == null || w > best)) best = w;
      }

      final volume = ExerciseLoad.exerciseTotalVolumeKg(
        ex,
        catalog: exerciseCatalog,
        bodyWeightKg: bodyWeightKg,
      );

      final prevEx = _findPreviousExercise(previousSameRoutine, ex.exerciseId);
      double? prevBest;
      int? prevReps;
      double? prevVolume;
      if (prevEx != null) {
        final prevCompleted = prevEx.sets.where((s) => s.completed).toList();
        prevReps = prevCompleted.fold<int>(0, (sum, s) => sum + s.reps);
        final prevLoadMode = ExerciseLoad.loadModeForExerciseId(
          prevEx.exerciseId,
          exerciseCatalog,
          exerciseName: prevEx.exerciseName,
        );
        for (final set in prevCompleted) {
          final w = ExerciseLoad.effectiveWeightKg(
            set,
            exerciseName: prevEx.exerciseName,
            loadMode: prevLoadMode,
            bodyWeightKg: bodyWeightKg,
          );
          if (w != null && (prevBest == null || w > prevBest)) prevBest = w;
        }
        prevVolume = ExerciseLoad.exerciseTotalVolumeKg(
          prevEx,
          catalog: exerciseCatalog,
          bodyWeightKg: bodyWeightKg,
        );
      }

      lines.add(ExerciseSummaryLine(
        exerciseId: ex.exerciseId,
        exerciseName: ex.exerciseName,
        completedSets: completed.length,
        totalReps: reps,
        bestWeightKg: best,
        volumeKg: volume,
        previousBestWeightKg: prevBest,
        previousTotalReps: prevReps,
        previousVolumeKg: prevVolume,
        isNewPersonalRecord: prExerciseIds.contains(ex.exerciseId),
      ));
    }
    return lines;
  }

  static WorkoutExercise? _findPreviousExercise(Workout? previous, String exerciseId) {
    if (previous == null) return null;
    for (final ex in previous.exercises) {
      if (ex.exerciseId == exerciseId) return ex;
    }
    return null;
  }
}
