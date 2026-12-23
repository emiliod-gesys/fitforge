import 'package:uuid/uuid.dart';

import '../../core/utils/connection_error.dart';
import '../../models/workout.dart';
import '../supabase_service.dart';
import 'connectivity_service.dart';
import 'local_workout_store.dart';
import 'routine_cache_store.dart';
import 'sync_outbox.dart';
import 'workout_local_serializer.dart';
import 'workout_sync_service.dart';

/// Coordina persistencia local y cola de sync para entrenamientos.
class OfflineWorkoutSupport {
  OfflineWorkoutSupport({
    required LocalWorkoutStore localStore,
    required SyncOutbox outbox,
    required ConnectivityService connectivity,
    required WorkoutSyncService syncService,
    required PreviousSetsCache previousSetsCache,
  })  : _localStore = localStore,
        _outbox = outbox,
        _connectivity = connectivity,
        _syncService = syncService,
        _previousSetsCache = previousSetsCache;

  final LocalWorkoutStore _localStore;
  final SyncOutbox _outbox;
  final ConnectivityService _connectivity;
  final WorkoutSyncService _syncService;
  final PreviousSetsCache _previousSetsCache;
  final _uuid = const Uuid();

  PreviousSetsCache get previousSetsCache => _previousSetsCache;

  bool get isOnline => _connectivity.isOnline;

  Future<void> triggerSync() => _syncService.syncPending();

  Future<int> pendingSyncCount() async {
    final userId = SupabaseService.currentUser?.id;
    final local = userId == null
        ? 0
        : (await _localStore.pendingCompletedWorkouts(userId: userId)).length;
    final activeId = await _localStore.activeWorkoutId();
    final outbox = await _outbox.pendingWorkoutCount(excludeWorkoutId: activeId);
    return local > outbox ? local : outbox;
  }

  /// Deja de intentar subir entrenos atascados y oculta el aviso.
  Future<void> discardPendingUploads() async {
    final activeId = await _localStore.activeWorkoutId();
    final pending = await _localStore.pendingCompletedWorkouts(
      userId: SupabaseService.currentUser?.id,
    );
    for (final workout in pending) {
      await _outbox.clearWorkout(workout.id);
      await _localStore.markSynced(workout.id);
    }

    final ops = await _outbox.loadAll();
    final leftoverIds = ops
        .where((o) => o.type != SyncOperationType.cancelWorkout)
        .map((o) => o.workoutId)
        .where((id) => id != activeId)
        .toSet();
    for (final workoutId in leftoverIds) {
      await _outbox.clearWorkout(workoutId);
      final local = await _localStore.getWorkout(workoutId);
      if (local != null && local.completedAt != null) {
        await _localStore.markSynced(workoutId);
      }
    }
  }

  Workout assignClientIds(Workout workout) {
    final exercises = workout.exercises.map((ex) {
      return ex.copyWith(
        id: ex.id.isEmpty ? _uuid.v4() : ex.id,
        sets: [
          for (final set in ex.sets)
            set.id.isEmpty ? set.copyWith(id: _uuid.v4()) : set,
        ],
      );
    }).toList();

    return workout.copyWith(
      id: workout.id.isEmpty ? _uuid.v4() : workout.id,
      exercises: exercises,
    );
  }

  Future<void> markWorkoutSynced(String workoutId) =>
      _localStore.markSynced(workoutId);

  Future<void> persistActiveWorkout(
    Workout workout, {
    bool pendingSync = false,
  }) async {
    await _localStore.saveWorkout(
      workout,
      pendingSync: pendingSync,
      syncedToServer: !pendingSync,
    );
    if (workout.isActive) {
      await _localStore.setActiveWorkoutId(workout.userId, workout.id);
    }
  }

  Future<bool> wasWorkoutSyncedToServer(String workoutId) =>
      _localStore.wasSyncedToServer(workoutId);

  Future<void> enqueueCancelWorkout(String workoutId) async {
    await _outbox.enqueue(
      type: SyncOperationType.cancelWorkout,
      workoutId: workoutId,
      payload: const {},
    );
  }

  Future<void> enqueueStartWorkout(Workout workout) async {
    await _outbox.enqueue(
      type: SyncOperationType.startWorkout,
      workoutId: workout.id,
      payload: {
        'workout': WorkoutLocalSerializer.toJson(workout, pendingSync: true),
      },
      occurredAt: workout.startedAt,
    );
  }

  Future<bool> runRemoteOrQueue(Future<void> Function() remote, {
    required SyncOperationType fallbackType,
    required String workoutId,
    required Map<String, dynamic> payload,
    DateTime? occurredAt,
  }) async {
    if (!_connectivity.isOnline) {
      await _outbox.enqueue(
        type: fallbackType,
        workoutId: workoutId,
        payload: payload,
        occurredAt: occurredAt,
      );
      return false;
    }

    try {
      await remote().timeout(const Duration(seconds: 12));
      return true;
    } catch (e) {
      if (!isConnectionError(e)) rethrow;
      _connectivity.refresh();
    }

    await _outbox.enqueue(
      type: fallbackType,
      workoutId: workoutId,
      payload: payload,
      occurredAt: occurredAt,
    );
    return false;
  }

  Future<Workout?> localActiveWorkout(String userId) =>
      _localStore.getActiveWorkout(userId);

  Future<List<Workout>> localWorkoutSummaries(
    String userId, {
    int limit = 20,
    bool completedOnly = false,
  }) =>
      _localStore.listForUser(userId, limit: limit, completedOnly: completedOnly);

  Future<Workout?> localWorkout(String workoutId) => _localStore.getWorkout(workoutId);

  Future<void> updateLocalSet({
    required String workoutId,
    required String workoutExerciseId,
    required WorkoutSet set,
  }) =>
      _localStore.upsertSet(
        workoutId: workoutId,
        workoutExerciseId: workoutExerciseId,
        set: set,
      );

  Future<void> updateLocalExercise({
    required String workoutId,
    required WorkoutExercise exercise,
  }) =>
      _localStore.upsertExercise(workoutId: workoutId, exercise: exercise);

  Future<void> updateLocalExerciseNotes({
    required String workoutId,
    required String workoutExerciseId,
    required String? notes,
  }) =>
      _localStore.updateExerciseNotes(
        workoutId: workoutId,
        workoutExerciseId: workoutExerciseId,
        notes: notes,
      );

  Future<void> completeLocal({
    required Workout workout,
    required DateTime completedAt,
    required int durationMinutes,
    required double totalVolume,
    int? activeCaloriesKcal,
    int? calorieConfidencePct,
  }) async {
    final completed = workout.copyWith(
      completedAt: completedAt,
      durationMinutes: durationMinutes,
      activeCaloriesKcal: activeCaloriesKcal,
      calorieConfidencePct: calorieConfidencePct,
      totalVolume: totalVolume,
    );
    await _localStore.saveWorkout(completed, pendingSync: true);
    await _localStore.setActiveWorkoutId(workout.userId, null);
  }

  Future<void> enqueueComplete({
    required String workoutId,
    required DateTime completedAt,
    required int durationMinutes,
    required double totalVolume,
    int? activeCaloriesKcal,
    int? calorieConfidencePct,
  }) async {
    // El fin se redondea a minutos o se retrodata. En la cola debe ir tras
    // las últimas series: al procesarlo se eliminan las demás operaciones.
    final now = DateTime.now().toUtc();
    await _outbox.enqueue(
      type: SyncOperationType.completeWorkout,
      workoutId: workoutId,
      payload: {
        'completed_at': completedAt.toUtc().toIso8601String(),
        'duration_minutes': durationMinutes,
        'total_volume': totalVolume,
        if (activeCaloriesKcal != null) 'active_calories_kcal': activeCaloriesKcal,
        if (calorieConfidencePct != null) 'calorie_confidence_pct': calorieConfidencePct,
      },
      occurredAt: completedAt.isAfter(now) ? completedAt : now,
    );
  }

  Future<void> cancelLocal(String workoutId, String userId) async {
    await _localStore.removeWorkout(workoutId);
    await _localStore.setActiveWorkoutId(userId, null);
    await _outbox.clearWorkout(workoutId);
  }

  /// Cierra la sesión en pantalla sin borrar el entreno ya guardado en el teléfono.
  Future<void> releaseLocalActiveWorkout(String userId) =>
      _localStore.setActiveWorkoutId(userId, null);

  Future<void> clearQueuedOps(String workoutId) => _outbox.clearWorkout(workoutId);
}
