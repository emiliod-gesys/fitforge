import '../../models/workout.dart';
import 'offline_json_file.dart';
import 'workout_local_serializer.dart';

/// Almacén local de entrenamientos activos y completados pendientes de sync.
class LocalWorkoutStore {
  static const _fileName = 'local_workouts.json';

  /// Las lecturas y escrituras del archivo se encadenan. Si se cruzan, una
  /// copia vieja del entreno (todavía activa) puede pisar la que ya se terminó.
  Future<void> _tail = Future<void>.value();

  Future<T> _sync<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then((_) {}, onError: (Object error, StackTrace stack) {});
    return result;
  }

  Future<Map<String, dynamic>> _readState() => OfflineJsonFile.readMap(_fileName);

  Future<void> _writeState(Map<String, dynamic> state) =>
      OfflineJsonFile.writeMap(_fileName, state);

  Future<void> clearForUser(String userId) {
    return _sync(() async {
      final state = await _readState();
      if (state['user_id'] != userId) return;
      await _writeState({});
    });
  }

  Future<void> saveWorkout(Workout workout, {required bool pendingSync, bool? syncedToServer}) {
    return _sync(() => _saveWorkout(workout, pendingSync: pendingSync, syncedToServer: syncedToServer));
  }

  Future<void> _saveWorkout(Workout workout, {required bool pendingSync, bool? syncedToServer}) async {
    final state = await _readState();
    final sameUser = state['user_id'] == null || state['user_id'] == workout.userId;
    final workouts = sameUser
        ? Map<String, dynamic>.from(state['workouts'] as Map? ?? {})
        : <String, dynamic>{};
    final existing = workouts[workout.id];
    // Una serie que se guardó tarde no debe reabrir un entreno ya terminado.
    if (existing is Map &&
        existing['completed_at'] != null &&
        workout.completedAt == null) {
      return;
    }
    final preserveSynced = syncedToServer ??
        (existing is Map ? existing['synced_to_server'] as bool? : null) ??
        false;
    final json = WorkoutLocalSerializer.toJson(
      workout,
      pendingSync: pendingSync,
    );
    if (preserveSynced) {
      json['synced_to_server'] = true;
    }
    workouts[workout.id] = json;

    final previousActiveId = sameUser ? state['active_workout_id'] as String? : null;
    await _writeState({
      'user_id': workout.userId,
      'active_workout_id': workout.isActive
          ? workout.id
          : (previousActiveId == workout.id ? null : previousActiveId),
      'workouts': workouts,
    });
  }

  Future<void> setActiveWorkoutId(String userId, String? workoutId) {
    return _sync(() async {
      final state = await _readState();
      var nextId = workoutId;
      if (nextId != null) {
        final raw = (state['workouts'] as Map?)?[nextId];
        if (raw is Map && raw['completed_at'] != null) nextId = null;
      }
      await _writeActiveId(state, userId, nextId);
    });
  }

  Future<void> _writeActiveId(Map<String, dynamic> state, String userId, String? workoutId) async {
    if (state['user_id'] != null && state['user_id'] != userId) {
      await _writeState({
        'user_id': userId,
        'active_workout_id': workoutId,
        'workouts': {},
      });
      return;
    }
    state['user_id'] = userId;
    state['active_workout_id'] = workoutId;
    await _writeState(state);
  }

  Future<Workout?> getActiveWorkout(String userId) async {
    final state = await _readState();
    if (state['user_id'] != userId) return null;
    final activeId = state['active_workout_id'] as String?;
    if (activeId == null) return null;
    final workout = await getWorkout(activeId);
    if (workout == null || !workout.isActive) {
      await setActiveWorkoutId(userId, null);
      return null;
    }
    return workout;
  }

  Future<Workout?> getWorkout(String workoutId) async {
    final state = await _readState();
    final workouts = state['workouts'] as Map?;
    final raw = workouts?[workoutId];
    if (raw is! Map) return null;
    return WorkoutLocalSerializer.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<bool> isPendingSync(String workoutId) async {
    final state = await _readState();
    final workouts = state['workouts'] as Map?;
    final raw = workouts?[workoutId];
    if (raw is! Map) return false;
    return raw['pending_sync'] as bool? ?? false;
  }

  Future<bool> wasSyncedToServer(String workoutId) async {
    final state = await _readState();
    final workouts = state['workouts'] as Map?;
    final raw = workouts?[workoutId];
    if (raw is! Map) return false;
    return raw['synced_to_server'] as bool? ?? false;
  }

  Future<void> markCompleted(
    String workoutId, {
    required DateTime completedAt,
    int? durationMinutes,
    double? totalVolume,
    int? activeCaloriesKcal,
  }) {
    return _sync(() async {
      final state = await _readState();
      final workouts = Map<String, dynamic>.from(state['workouts'] as Map? ?? {});
      final raw = workouts[workoutId];
      if (raw is Map) {
        final copy = Map<String, dynamic>.from(raw);
        copy['completed_at'] = completedAt.toUtc().toIso8601String();
        if (durationMinutes != null) copy['duration_minutes'] = durationMinutes;
        if (totalVolume != null) copy['total_volume'] = totalVolume;
        if (activeCaloriesKcal != null) {
          copy['active_calories_kcal'] = activeCaloriesKcal;
        }
        copy['pending_sync'] = false;
        copy['synced_to_server'] = true;
        workouts[workoutId] = copy;
        state['workouts'] = workouts;
      }
      if (state['active_workout_id'] == workoutId) {
        state['active_workout_id'] = null;
      }
      await _writeState(state);
    });
  }

  Future<void> markSynced(String workoutId) {
    return _sync(() async {
      final state = await _readState();
      final workouts = Map<String, dynamic>.from(state['workouts'] as Map? ?? {});
      final raw = workouts[workoutId];
      if (raw is! Map) return;
      final copy = Map<String, dynamic>.from(raw);
      copy['pending_sync'] = false;
      copy['synced_to_server'] = true;
      workouts[workoutId] = copy;
      state['workouts'] = workouts;
      await _writeState(state);
    });
  }

  Future<void> removeWorkout(String workoutId) {
    return _sync(() async {
      final state = await _readState();
      final workouts = Map<String, dynamic>.from(state['workouts'] as Map? ?? {});
      workouts.remove(workoutId);
      state['workouts'] = workouts;
      if (state['active_workout_id'] == workoutId) {
        state['active_workout_id'] = null;
      }
      await _writeState(state);
    });
  }

  Future<List<Workout>> pendingWorkouts() async {
    final state = await _readState();
    final workouts = state['workouts'] as Map? ?? {};
    return workouts.values
        .whereType<Map>()
        .map((raw) => WorkoutLocalSerializer.fromJson(Map<String, dynamic>.from(raw)))
        .where((w) => w.completedAt != null)
        .toList();
  }

  Future<List<Workout>> listForUser(
    String userId, {
    int? limit,
    bool completedOnly = false,
  }) async {
    final state = await _readState();
    if (state['user_id'] != userId) return [];

    final workouts = state['workouts'] as Map? ?? {};
    var list = workouts.values
        .whereType<Map>()
        .map((raw) => WorkoutLocalSerializer.fromJson(Map<String, dynamic>.from(raw)))
        .where((workout) => workout.userId == userId)
        .toList();

    if (completedOnly) {
      list = list.where((w) => w.completedAt != null).toList();
    }

    list.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    if (limit != null && list.length > limit) {
      list = list.sublist(0, limit);
    }
    return list;
  }

  Future<String?> activeWorkoutId() async {
    final state = await _readState();
    return state['active_workout_id'] as String?;
  }

  Future<List<Workout>> pendingCompletedWorkouts({String? userId}) async {
    final state = await _readState();
    if (userId != null && state['user_id'] != userId) return [];
    final workouts = state['workouts'] as Map? ?? {};
    return workouts.values
        .whereType<Map>()
        .where((raw) =>
            (raw['pending_sync'] as bool? ?? false) && raw['completed_at'] != null)
        .map((raw) => WorkoutLocalSerializer.fromJson(Map<String, dynamic>.from(raw)))
        .where((workout) => userId == null || workout.userId == userId)
        .toList();
  }

  Future<int> pendingSyncCount() async {
    return (await pendingCompletedWorkouts()).length;
  }

  Future<void> upsertSet({
    required String workoutId,
    required String workoutExerciseId,
    required WorkoutSet set,
  }) async {
    final workout = await getWorkout(workoutId);
    if (workout == null) return;

    final exercises = workout.exercises.map((ex) {
      if (ex.id != workoutExerciseId) return ex;
      final sets = [...ex.sets];
      final index = sets.indexWhere((s) => s.id == set.id);
      if (index >= 0) {
        sets[index] = set;
      } else {
        sets.add(set);
        sets.sort((a, b) => a.setNumber.compareTo(b.setNumber));
      }
      return ex.copyWith(sets: sets);
    }).toList();

    await saveWorkout(
      Workout(
        id: workout.id,
        userId: workout.userId,
        routineId: workout.routineId,
        routineName: workout.routineName,
        name: workout.name,
        startedAt: workout.startedAt,
        completedAt: workout.completedAt,
        lastActivityAt: set.completed ? DateTime.now() : workout.lastActivityAt,
        durationMinutes: workout.durationMinutes,
        activeCaloriesKcal: workout.activeCaloriesKcal,
        exercises: exercises,
        notes: workout.notes,
        totalVolume: workout.totalVolume,
        runnerSurface: workout.runnerSurface,
        runnerRoute: workout.runnerRoute,
        runnerSplits: workout.runnerSplits,
        runnerAvgPaceSecPerKm: workout.runnerAvgPaceSecPerKm,
        runnerElevationGainMeters: workout.runnerElevationGainMeters,
        runnerElevationLossMeters: workout.runnerElevationLossMeters,
      ),
      pendingSync: true,
    );
  }

  Future<void> updateExerciseNotes({
    required String workoutId,
    required String workoutExerciseId,
    required String? notes,
  }) async {
    final workout = await getWorkout(workoutId);
    if (workout == null) return;

    final cleaned = notes?.trim();
    final value = (cleaned == null || cleaned.isEmpty) ? null : cleaned;
    final exercises = workout.exercises.map((ex) {
      if (ex.id != workoutExerciseId) return ex;
      return ex.copyWith(notes: value, clearNotes: value == null);
    }).toList();

    await saveWorkout(
      Workout(
        id: workout.id,
        userId: workout.userId,
        routineId: workout.routineId,
        routineName: workout.routineName,
        name: workout.name,
        startedAt: workout.startedAt,
        completedAt: workout.completedAt,
        lastActivityAt: workout.lastActivityAt,
        durationMinutes: workout.durationMinutes,
        activeCaloriesKcal: workout.activeCaloriesKcal,
        exercises: exercises,
        notes: workout.notes,
        totalVolume: workout.totalVolume,
        runnerSurface: workout.runnerSurface,
        runnerRoute: workout.runnerRoute,
        runnerSplits: workout.runnerSplits,
        runnerAvgPaceSecPerKm: workout.runnerAvgPaceSecPerKm,
        runnerElevationGainMeters: workout.runnerElevationGainMeters,
        runnerElevationLossMeters: workout.runnerElevationLossMeters,
      ),
      pendingSync: true,
    );
  }

  Future<void> upsertExercise({
    required String workoutId,
    required WorkoutExercise exercise,
  }) async {
    final workout = await getWorkout(workoutId);
    if (workout == null) return;

    final exercises = [...workout.exercises];
    final index = exercises.indexWhere((e) => e.id == exercise.id);
    if (index >= 0) {
      exercises[index] = exercise;
    } else {
      exercises.add(exercise);
    }
    exercises.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

    await saveWorkout(
      Workout(
        id: workout.id,
        userId: workout.userId,
        routineId: workout.routineId,
        routineName: workout.routineName,
        name: workout.name,
        startedAt: workout.startedAt,
        completedAt: workout.completedAt,
        lastActivityAt: workout.lastActivityAt,
        durationMinutes: workout.durationMinutes,
        activeCaloriesKcal: workout.activeCaloriesKcal,
        exercises: exercises,
        notes: workout.notes,
        totalVolume: workout.totalVolume,
        runnerSurface: workout.runnerSurface,
        runnerRoute: workout.runnerRoute,
        runnerSplits: workout.runnerSplits,
        runnerAvgPaceSecPerKm: workout.runnerAvgPaceSecPerKm,
        runnerElevationGainMeters: workout.runnerElevationGainMeters,
        runnerElevationLossMeters: workout.runnerElevationLossMeters,
      ),
      pendingSync: true,
    );
  }
}
