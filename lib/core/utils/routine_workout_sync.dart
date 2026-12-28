import '../../models/exercise.dart';
import '../../models/routine.dart';
import '../../models/workout.dart';
import '../constants/app_constants.dart';
import 'exercise_load.dart';

/// Convierte un entrenamiento completado en ejercicios de plantilla de rutina.
abstract final class RoutineWorkoutSync {
  static bool hasSavableExercises(Workout workout) {
    return workout.exercises.any((ex) => ex.sets.any((s) => s.completed));
  }

  static List<RoutineExercise> routineExercisesFromWorkout(
    Workout workout, {
    Iterable<Exercise> catalog = const [],
  }) {
    final result = <RoutineExercise>[];
    var order = 0;

    final sorted = [...workout.exercises]..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

    for (final ex in sorted) {
      final completedSets = ex.sets.where((s) => s.completed).toList();
      if (completedSets.isEmpty) continue;

      final isCardio = completedSets.every((s) => s.isCardio);
      final lastSet = completedSets.last;

      if (isCardio) {
        result.add(
          RoutineExercise(
            id: '',
            exerciseId: ex.exerciseId,
            exerciseName: ex.exerciseName,
            orderIndex: order++,
            imageUrl: ex.imageUrl,
            loggingType: lastSet.loggingType,
            targetDurationSeconds: lastSet.durationSeconds,
            targetDistanceMeters: lastSet.distanceMeters,
            targetInclinePercent: lastSet.inclinePercent,
            targetSteps: lastSet.steps,
            targetSetDetails: List.generate(
              completedSets.length,
              (_) => const RoutineSetTarget(reps: 0),
            ),
            restSeconds: AppConstants.defaultRestSeconds,
            supersetGroupId: ex.supersetGroupId,
            supersetSlot: ex.supersetSlot,
          ).withSyncedLegacyFields(),
        );
        continue;
      }

      final setDetails = completedSets
          .map(
            (s) => RoutineSetTarget(
              reps: s.reps > 0 ? s.reps : AppConstants.defaultReps,
              weight: s.weight,
            ),
          )
          .toList();

      result.add(
        RoutineExercise(
          id: '',
          exerciseId: ex.exerciseId,
          exerciseName: ex.exerciseName,
          orderIndex: order++,
          imageUrl: ex.imageUrl,
          loggingType: lastSet.loggingType,
          perArmWeight: ExerciseLoad.resolvePerArmWeight(
            exerciseId: ex.exerciseId,
            catalog: catalog,
            exerciseName: ex.exerciseName,
          ),
          targetSetDetails: setDetails,
          targetDistanceMeters: lastSet.distanceMeters,
          restSeconds: AppConstants.defaultRestSeconds,
          supersetGroupId: ex.supersetGroupId,
          supersetSlot: ex.supersetSlot,
        ).withSyncedLegacyFields(),
      );
    }

    return result;
  }

  /// Deja la rutina como la sesión: sustituye, agrega, quita y reordena.
  /// Pesos, series, reps y descanso de los ejercicios que siguen se conservan.
  /// Un ejercicio de la rutina que no se hizo, pero sigue en la sesión, se queda.
  /// Devuelve null si la rutina no cambia.
  static List<RoutineExercise>? applyStructuralEdits({
    required List<RoutineExercise> routineExercises,
    required Workout workout,
    Iterable<Exercise> catalog = const [],
  }) {
    final routine = [...routineExercises]
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    final session = [...workout.exercises]
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    final sessionIds = session.map((exercise) => exercise.exerciseId).toSet();

    final unused = [...routine];
    final dropped = routine
        .where((exercise) => !sessionIds.contains(exercise.exerciseId))
        .toList();
    final result = <RoutineExercise>[];

    for (final performed in session) {
      final keptIndex = unused.indexWhere(
        (exercise) => exercise.exerciseId == performed.exerciseId,
      );
      if (keptIndex >= 0) {
        final kept = unused.removeAt(keptIndex);
        result.add(
          kept.copyWith(
            orderIndex: result.length,
            supersetGroupId: performed.supersetGroupId,
            supersetSlot: performed.supersetSlot,
            clearSuperset: performed.supersetGroupId == null,
          ),
        );
        continue;
      }

      if (!performed.sets.any((set) => set.completed)) continue;

      final slot = _takeReplacementSlot(dropped, performed);
      result.add(
        _exerciseFromSession(
          performed,
          slot: slot,
          catalog: catalog,
        ).copyWith(orderIndex: result.length),
      );
    }

    final unchanged = result.length == routine.length &&
        [
          for (var i = 0; i < result.length; i++)
            result[i].exerciseId == routine[i].exerciseId &&
                result[i].supersetGroupId == routine[i].supersetGroupId &&
                result[i].supersetSlot == routine[i].supersetSlot,
        ].every((same) => same);
    if (unchanged) return null;
    return result;
  }

  static RoutineExercise? _takeReplacementSlot(
    List<RoutineExercise> dropped,
    WorkoutExercise performed,
  ) {
    if (dropped.isEmpty) return null;
    final samePlace = dropped.indexWhere(
      (exercise) => exercise.orderIndex == performed.orderIndex,
    );
    final index = samePlace >= 0 ? samePlace : 0;
    return dropped.removeAt(index);
  }

  static RoutineExercise _exerciseFromSession(
    WorkoutExercise session, {
    RoutineExercise? slot,
    required Iterable<Exercise> catalog,
  }) {
    final built = routineExercisesFromWorkout(
      Workout(
        id: '',
        userId: '',
        name: '',
        startedAt: DateTime.now(),
        exercises: [session],
      ),
      catalog: catalog,
    ).first;
    if (slot == null) return built;
    return built.copyWith(
      restSeconds: slot.restSeconds,
      supersetGroupId: slot.supersetGroupId,
      supersetSlot: slot.supersetSlot,
      clearSuperset: slot.supersetGroupId == null,
    );
  }

  static Routine routineFromWorkout(
    Workout workout, {
    Iterable<Exercise> catalog = const [],
    String? name,
    List<String>? targetMuscles,
  }) {
    return Routine(
      id: '',
      userId: '',
      name: name ?? workout.name,
      targetMuscles: targetMuscles ?? const [],
      exercises: routineExercisesFromWorkout(workout, catalog: catalog),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
}
