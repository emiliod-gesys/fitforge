import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/exercise_load.dart';
import '../core/utils/exercise_logging_resolver.dart';
import '../core/utils/muscle_inference.dart';
import '../core/utils/milestones.dart';
import '../core/runner/runner_models.dart';
import '../core/runner/runner_standards.dart';
import '../core/runner/runner_tracking.dart';
import '../core/utils/exercise_history_utils.dart';
import '../core/utils/previous_set_utils.dart';
import '../core/utils/progress_exercise_curve.dart';
import '../core/utils/superset_groups.dart';
import '../models/exercise.dart';
import '../models/exercise_history.dart';
import '../models/exercise_logging.dart';
import '../models/profile.dart';
import '../core/hyrox/hyrox_validation.dart';
import '../core/workout/workout_validation.dart';
import '../core/utils/connection_error.dart';
import '../core/utils/supabase_datetime.dart';
import '../core/utils/user_exercise_note_text.dart';
import '../models/workout.dart';
import 'supabase_service.dart';
import 'offline/offline_workout_support.dart';
import 'offline/routine_cache_store.dart';
import 'offline/sync_outbox.dart';
import 'offline/user_exercise_note_store.dart';
import 'offline/workout_local_serializer.dart';
import 'user_exercise_note_remote.dart';

class WorkoutService {
  final _client = SupabaseService.client;
  final _uuid = const Uuid();
  final _userNotes = UserExerciseNoteStore();
  final OfflineWorkoutSupport? _offline;
  final PreviousSetsCache? _previousSetsCache;
  Future<void>? _restoreTask;

  WorkoutService({
    OfflineWorkoutSupport? offline,
    PreviousSetsCache? previousSetsCache,
  })  : _offline = offline,
        _previousSetsCache = previousSetsCache ?? offline?.previousSetsCache;

  Future<List<Workout>> getWorkoutSummaries({int limit = 20}) {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return Future.value([]);
    return getWorkoutSummariesForUser(userId, limit: limit);
  }

  Future<List<Workout>> getWorkoutSummariesForUser(
    String userId, {
    int limit = 20,
    bool completedOnly = false,
  }) async {
    final offline = _offline;
    if (offline != null && !offline.isOnline) {
      return offline.localWorkoutSummaries(
        userId,
        limit: limit,
        completedOnly: completedOnly,
      );
    }

    try {
      await _maybeRestoreLocalCompleted(userId);
      var query = _client
          .from('workouts')
          .select('*, routines(name)')
          .eq('user_id', userId);

      if (completedOnly) {
        query = query.not('completed_at', 'is', null);
      }

      final workoutsData =
          await withNetworkTimeout(query.order('started_at', ascending: false).limit(limit));

      return (workoutsData as List).map((w) {
        final map = Map<String, dynamic>.from(w as Map);
        if (map['routines'] != null) {
          map['routine_name'] = (map['routines'] as Map)['name'];
        }
        return Workout.fromJson(map, exercises: const []);
      }).toList();
    } catch (e) {
      if (offline != null && isConnectionError(e)) {
        return offline.localWorkoutSummaries(
          userId,
          limit: limit,
          completedOnly: completedOnly,
        );
      }
      rethrow;
    }
  }

  /// Entrenos completados en un día (sin ejercicios/series — para presupuesto calórico de Comida).
  Future<List<Workout>> getCompletedWorkoutsOnDay(DateTime day, {String? userId}) async {
    final uid = userId ?? SupabaseService.currentUser?.id;
    if (uid == null) return [];

    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));
    await _maybeRestoreLocalCompleted(uid);

    final workoutsData = await _client
        .from('workouts')
        .select(
          'id, user_id, name, started_at, completed_at, duration_minutes, total_volume, active_calories_kcal, notes, runner_avg_pace_sec_per_km, runner_route, runner_splits',
        )
        .eq('user_id', uid)
        .gte('completed_at', start.toUtc().toIso8601String())
        .lt('completed_at', end.toUtc().toIso8601String())
        .order('completed_at', ascending: true);

    return (workoutsData as List)
        .map(
          (w) => Workout.fromJson(
            Map<String, dynamic>.from(w as Map),
            exercises: const [],
          ),
        )
        .toList();
  }

  /// Entrenos completados desde una fecha (sin ejercicios/series).
  Future<List<Workout>> getCompletedWorkoutsSince(
    DateTime startInclusive, {
    String? userId,
  }) async {
    final uid = userId ?? SupabaseService.currentUser?.id;
    if (uid == null) return [];

    final workoutsData = await _client
        .from('workouts')
        .select(
          'id, user_id, name, started_at, completed_at, duration_minutes, total_volume, active_calories_kcal, notes, runner_avg_pace_sec_per_km, runner_route, runner_splits',
        )
        .eq('user_id', uid)
        .gte('completed_at', startInclusive.toUtc().toIso8601String())
        .order('completed_at', ascending: true);

    return (workoutsData as List)
        .map(
          (w) => Workout.fromJson(
            Map<String, dynamic>.from(w as Map),
            exercises: const [],
          ),
        )
        .toList();
  }

  /// Totales acumulados para milestones (incluye reps y distancia de todas las series).
  Future<MilestoneTotals> getMilestoneTotals({UserProfile? profile}) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return MilestoneTotals.empty;

    final workoutsData = await _client
        .from('workouts')
        .select('id, duration_minutes, total_volume, completed_at')
        .eq('user_id', userId)
        .not('completed_at', 'is', null);

    final workoutRows = (workoutsData as List).cast<Map<String, dynamic>>();
    if (workoutRows.isEmpty) return MilestoneTotals.empty;

    final workoutIds = workoutRows.map((w) => w['id'] as String).toList();
    var totalReps = 0;
    var totalDistance = 0.0;

    for (final workoutChunk in _chunkIds(workoutIds)) {
      final exercisesData = await _client
          .from('workout_exercises')
          .select('id')
          .inFilter('workout_id', workoutChunk);

      final exerciseIds = (exercisesData as List)
          .map((row) => (row as Map<String, dynamic>)['id'] as String)
          .toList();
      if (exerciseIds.isEmpty) continue;

      for (final exerciseChunk in _chunkIds(exerciseIds, size: 200)) {
        final setsData = await _client
            .from('workout_sets')
            .select('reps, distance_meters, logging_type, completed')
            .inFilter('workout_exercise_id', exerciseChunk);

        for (final row in setsData as List) {
          final map = row as Map<String, dynamic>;
          if (map['completed'] != true) continue;
          final loggingType = ExerciseLoggingType.fromJson(map['logging_type'] as String?);
          if (loggingType == ExerciseLoggingType.strength) {
            totalReps += map['reps'] as int? ?? 0;
          } else {
            final distance = (map['distance_meters'] as num?)?.toDouble();
            if (distance != null && distance > 0) {
              totalDistance += distance;
            }
          }
        }
      }
    }

    return MilestonesCalculator.fromFriendData(
      {
        'workouts': workoutRows
            .map(
              (w) => {
                'duration_minutes': w['duration_minutes'],
                'total_volume': w['total_volume'],
                'completed_at': w['completed_at'],
              },
            )
            .toList(),
        'total_reps': totalReps,
        'total_distance_meters': totalDistance,
      },
      profile: profile,
    );
  }

  static List<List<String>> _chunkIds(List<String> ids, {int size = 100}) {
    if (ids.isEmpty) return const [];
    final chunks = <List<String>>[];
    for (var i = 0; i < ids.length; i += size) {
      chunks.add(ids.sublist(i, i + size > ids.length ? ids.length : i + size));
    }
    return chunks;
  }

  Future<List<Workout>> getWorkouts({int limit = 20}) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return [];

    final workoutsData = await _client
        .from('workouts')
        .select('*, routines(name)')
        .eq('user_id', userId)
        .order('started_at', ascending: false)
        .limit(limit);

    final workouts = <Workout>[];
    for (final w in workoutsData as List) {
      final map = Map<String, dynamic>.from(w as Map);
      if (map['routines'] != null) {
        map['routine_name'] = (map['routines'] as Map)['name'];
      }
      final exercises = await _getWorkoutExercises(map['id'] as String);
      workouts.add(Workout.fromJson(map, exercises: exercises));
    }
    return workouts;
  }

  /// Solo entrenos completados recientes, con consultas en lote (para recuperación muscular).
  Future<List<Workout>> getWorkoutsForMuscleRecovery({int limit = 10}) {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return Future.value([]);
    return getWorkoutsForMuscleRecoveryForUser(userId, limit: limit);
  }

  Future<List<Workout>> getWorkoutsForMuscleRecoveryForUser(String userId, {int limit = 10}) async {
    final offline = _offline;
    if (offline != null && !offline.isOnline) {
      return offline.localWorkoutSummaries(
        userId,
        limit: limit,
        completedOnly: true,
      );
    }

    try {
      await _maybeRestoreLocalCompleted(userId);
      final workoutsData = await withNetworkTimeout(
        _client
            .from('workouts')
            .select(
              'id, user_id, routine_id, name, started_at, completed_at, duration_minutes, total_volume, notes',
            )
            .eq('user_id', userId)
            .not('completed_at', 'is', null)
            .order('completed_at', ascending: false)
            .limit(limit),
      );

      final workoutRows = workoutsData as List;
      if (workoutRows.isEmpty) return [];

      final workoutIds = workoutRows.map((w) => (w as Map)['id'] as String).toList();

      final exercisesData = await withNetworkTimeout(
        _client
            .from('workout_exercises')
            .select('id, workout_id, exercise_id, exercise_name, order_index')
            .inFilter('workout_id', workoutIds),
      );

      final exerciseRows = exercisesData as List;
      if (exerciseRows.isEmpty) {
        return workoutRows
            .map((w) => Workout.fromJson(Map<String, dynamic>.from(w as Map), exercises: const []))
            .toList();
      }

      final exerciseIds = exerciseRows.map((e) => (e as Map)['id'] as String).toList();

      final setsData = await withNetworkTimeout(
        _client
            .from('workout_sets')
            .select('workout_exercise_id, set_number, completed')
            .inFilter('workout_exercise_id', exerciseIds),
      );

      final setsByExercise = <String, List<WorkoutSet>>{};
      for (final row in setsData as List) {
        final map = row as Map<String, dynamic>;
        final exId = map['workout_exercise_id'] as String;
        setsByExercise.putIfAbsent(exId, () => []).add(
              WorkoutSet(
                id: '',
                setNumber: map['set_number'] as int? ?? 1,
                completed: map['completed'] as bool? ?? false,
              ),
            );
      }

      final exercisesByWorkout = <String, List<WorkoutExercise>>{};
      for (final row in exerciseRows) {
        final map = row as Map<String, dynamic>;
        final workoutId = map['workout_id'] as String;
        final exRowId = map['id'] as String;
        exercisesByWorkout.putIfAbsent(workoutId, () => []).add(
              WorkoutExercise(
                id: exRowId,
                exerciseId: map['exercise_id'] as String,
                exerciseName: map['exercise_name'] as String? ?? '',
                orderIndex: map['order_index'] as int? ?? 0,
                sets: setsByExercise[exRowId] ?? const [],
              ),
            );
      }

      for (final list in exercisesByWorkout.values) {
        list.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
      }

      return workoutRows.map((w) {
        final map = Map<String, dynamic>.from(w as Map);
        final id = map['id'] as String;
        return Workout.fromJson(map, exercises: exercisesByWorkout[id] ?? const []);
      }).toList();
    } catch (e) {
      if (offline != null && isConnectionError(e)) {
        return offline.localWorkoutSummaries(
          userId,
          limit: limit,
          completedOnly: true,
        );
      }
      rethrow;
    }
  }

  /// Entrenos completados de la última semana, con ejercicios y series.
  /// El historial resumido no trae series, y sin ellas el volumen semanal sale en cero.
  Future<List<Workout>> getRecentCompletedWorkoutsWithSets({
    int days = 8,
    int limit = 40,
  }) {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return Future.value([]);
    return getRecentCompletedWorkoutsWithSetsForUser(
      userId,
      days: days,
      limit: limit,
    );
  }

  Future<List<Workout>> getRecentCompletedWorkoutsWithSetsForUser(
    String userId, {
    int days = 8,
    int limit = 40,
  }) async {
    final since = DateTime.now().subtract(Duration(days: days));
    final offline = _offline;
    if (offline != null && !offline.isOnline) {
      final local = await offline.localWorkoutSummaries(
        userId,
        limit: limit,
        completedOnly: true,
      );
      return local
          .where((w) => w.completedAt != null && !w.completedAt!.isBefore(since))
          .toList();
    }

    try {
      final workoutsData = await withNetworkTimeout(
        _client
            .from('workouts')
            .select(
              'id, user_id, routine_id, name, started_at, completed_at, duration_minutes, total_volume, notes',
            )
            .eq('user_id', userId)
            .not('completed_at', 'is', null)
            .order('completed_at', ascending: false)
            .limit(limit),
      );

      final workoutRows = (workoutsData as List).where((row) {
        final raw = (row as Map)['completed_at'];
        if (raw is! String) return false;
        return !SupabaseDateTime.parse(raw).isBefore(since);
      }).toList();
      if (workoutRows.isEmpty) return [];

      final workoutIds = workoutRows.map((w) => (w as Map)['id'] as String).toList();
      final exercisesData = await withNetworkTimeout(
        _client
            .from('workout_exercises')
            .select('id, workout_id, exercise_id, exercise_name, order_index')
            .inFilter('workout_id', workoutIds),
      );
      final exerciseRows = exercisesData as List;
      if (exerciseRows.isEmpty) {
        return workoutRows
            .map((w) => Workout.fromJson(Map<String, dynamic>.from(w as Map), exercises: const []))
            .toList();
      }

      final exerciseIds = exerciseRows.map((e) => (e as Map)['id'] as String).toList();
      final setsData = await withNetworkTimeout(
        _client
            .from('workout_sets')
            .select(
              'workout_exercise_id, set_number, weight, reps, completed, set_type, logging_type',
            )
            .inFilter('workout_exercise_id', exerciseIds),
      );

      final setsByExercise = <String, List<WorkoutSet>>{};
      for (final row in setsData as List) {
        final map = Map<String, dynamic>.from(row as Map);
        final exId = map['workout_exercise_id'] as String;
        setsByExercise.putIfAbsent(exId, () => []).add(WorkoutSet.fromJson({
          ...map,
          'id': '',
        }));
      }

      final exercisesByWorkout = <String, List<WorkoutExercise>>{};
      for (final row in exerciseRows) {
        final map = row as Map<String, dynamic>;
        final workoutId = map['workout_id'] as String;
        final exRowId = map['id'] as String;
        exercisesByWorkout.putIfAbsent(workoutId, () => []).add(
              WorkoutExercise(
                id: exRowId,
                exerciseId: map['exercise_id'] as String,
                exerciseName: map['exercise_name'] as String? ?? '',
                orderIndex: map['order_index'] as int? ?? 0,
                sets: setsByExercise[exRowId] ?? const [],
              ),
            );
      }
      for (final list in exercisesByWorkout.values) {
        list.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
      }

      return workoutRows.map((w) {
        final map = Map<String, dynamic>.from(w as Map);
        final id = map['id'] as String;
        return Workout.fromJson(map, exercises: exercisesByWorkout[id] ?? const []);
      }).toList();
    } catch (e) {
      if (offline != null && isConnectionError(e)) {
        final local = await offline.localWorkoutSummaries(
          userId,
          limit: limit,
          completedOnly: true,
        );
        return local
            .where((w) => w.completedAt != null && !w.completedAt!.isBefore(since))
            .toList();
      }
      rethrow;
    }
  }

  Future<Workout?> getCompletedWorkoutById(String workoutId) async {
    final rows = await _client
        .from('workouts')
        .select('*, routines(name)')
        .eq('id', workoutId)
        .not('completed_at', 'is', null)
        .maybeSingle();

    if (rows == null) return null;

    final map = Map<String, dynamic>.from(rows);
    if (map['routines'] != null) {
      map['routine_name'] = (map['routines'] as Map)['name'];
    }
    final exercises = await _getWorkoutExercises(workoutId);
    return Workout.fromJson(map, exercises: exercises);
  }

  Future<List<DateTime>> getCompletedWorkoutTimestamps() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return [];

    final offline = _offline;
    if (offline != null && !offline.isOnline) {
      final local = await offline.localWorkoutSummaries(userId, completedOnly: true);
      return local
          .where((w) => w.completedAt != null)
          .map((w) => w.completedAt!)
          .toList();
    }

    try {
      final data = await withNetworkTimeout(
        _client
            .from('workouts')
            .select('completed_at')
            .eq('user_id', userId)
            .not('completed_at', 'is', null)
            .order('completed_at', ascending: false),
      );

      return (data as List)
          .map((row) => SupabaseDateTime.parse((row as Map<String, dynamic>)['completed_at'] as String))
          .toList();
    } catch (e) {
      if (offline != null && isConnectionError(e)) {
        final local = await offline.localWorkoutSummaries(userId, completedOnly: true);
        return local
            .where((w) => w.completedAt != null)
            .map((w) => w.completedAt!)
            .toList();
      }
      rethrow;
    }
  }

  Future<Workout?> getActiveWorkout() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return null;

    final offline = _offline;
    Workout? localActive;
    if (offline != null) {
      localActive = await offline.localActiveWorkout(userId);
      if (!offline.isOnline) {
        return localActive;
      }
    }

    try {
      final rows = await withNetworkTimeout(
        _client
            .from('workouts')
            .select()
            .eq('user_id', userId)
            .filter('completed_at', 'is', null)
            .order('started_at', ascending: false),
      );

      final list = rows as List;
      if (list.isEmpty) {
        if (await _releaseLocalIfAlreadyFinished(userId, localActive)) {
          return null;
        }
        return localActive;
      }

      final active = Map<String, dynamic>.from(list.first as Map);
      final activeId = active['id'] as String;

      if (list.length > 1) {
        await _closeStaleActiveWorkouts(userId, keepWorkoutId: activeId);
      }

      final exercises = await _getWorkoutExercises(activeId);
      final remote = Workout.fromJson(active, exercises: exercises);
      if (offline != null) {
        final local = await offline.localWorkout(activeId);
        if (local != null && !local.isActive) {
          await offline.releaseLocalActiveWorkout(userId);
          return null;
        }
        final kept = _keepUnsyncedExerciseNotes(local, remote);
        await offline.persistActiveWorkout(kept, pendingSync: false);
        return kept;
      }
      return remote;
    } catch (e) {
      if (isConnectionError(e) || localActive != null) return localActive;
      rethrow;
    }
  }

  /// El resumen ya se guardó, pero el teléfono puede seguir con esa sesión
  /// marcada como activa. Si el servidor ya tiene fecha de fin, se cierra.
  Future<bool> _releaseLocalIfAlreadyFinished(String userId, Workout? localActive) async {
    final offline = _offline;
    if (offline == null || localActive == null || !localActive.isActive) {
      return false;
    }
    try {
      final row = await withNetworkTimeout(
        _client
            .from('workouts')
            .select('completed_at, duration_minutes, total_volume, active_calories_kcal')
            .eq('id', localActive.id)
            .maybeSingle(),
      );
      if (row == null || row['completed_at'] == null) return false;
      await offline.completeLocal(
        workout: localActive,
        completedAt: SupabaseDateTime.parse(row['completed_at'] as String),
        durationMinutes: (row['duration_minutes'] as num?)?.toInt() ?? localActive.durationMinutes,
        totalVolume: (row['total_volume'] as num?)?.toDouble() ?? localActive.totalVolume,
        activeCaloriesKcal: (row['active_calories_kcal'] as num?)?.toInt(),
      );
      await offline.markWorkoutSynced(localActive.id);
      await offline.clearQueuedOps(localActive.id);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _closeStaleActiveWorkouts(String userId, {String? keepWorkoutId}) async {
    var query = _client
        .from('workouts')
        .delete()
        .eq('user_id', userId)
        .filter('completed_at', 'is', null);

    if (keepWorkoutId != null) {
      query = query.neq('id', keepWorkoutId);
    }

    await withNetworkTimeout(query);
  }

  /// Crea el entreno nuevo antes de borrar los que quedaron abiertos.
  /// Si la red se corta a mitad de camino, la sesión ya existe y las series
  /// pueden volver a colgarse de ella. Borrar primero dejaba la pantalla
  /// abierta sobre un entreno que el servidor ya no tenía.
  Future<void> _publishStartedWorkout({
    required String workoutId,
    required String userId,
    required String? routineId,
    required String name,
    required DateTime startedAt,
    required List<WorkoutExercise> exercises,
  }) async {
    final started = startedAt.toUtc().toIso8601String();
    await _client.from('workouts').insert({
      'id': workoutId,
      'user_id': userId,
      'routine_id': routineId,
      'name': name,
      'started_at': started,
      'last_activity_at': started,
    });
    try {
      await _closeStaleActiveWorkouts(userId, keepWorkoutId: workoutId);
    } catch (_) {}
    for (final ex in exercises) {
      await _addExerciseToWorkout(workoutId, ex);
    }
  }

  Future<List<WorkoutExercise>> _getWorkoutExercises(String workoutId) async {
    final exercisesData = await withNetworkTimeout(
      _client
          .from('workout_exercises')
          .select('*, workout_sets(*)')
          .eq('workout_id', workoutId)
          .order('order_index', ascending: true),
    );

    final exercises = <WorkoutExercise>[];
    for (final ex in exercisesData as List) {
      final exMap = Map<String, dynamic>.from(ex as Map);
      final setsRaw = exMap.remove('workout_sets') as List? ?? [];
      final sets = setsRaw
          .map((s) => WorkoutSet.fromJson(Map<String, dynamic>.from(s as Map)))
          .toList()
        ..sort((a, b) => a.setNumber.compareTo(b.setNumber));

      exercises.add(WorkoutExercise.fromJson(exMap, sets: sets));
    }
    exercises.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    return exercises;
  }

  Future<Workout> startWorkout({
    required String name,
    String? routineId,
    List<WorkoutExercise>? exercises,
    Future<List<WorkoutExercise>> Function(
      List<WorkoutExercise> locallyEnriched,
      String workoutId,
    )? applyProactiveSuggestions,
  }) async {
    final userId = SupabaseService.currentUser!.id;
    final offline = _offline;
    final workoutId = _uuid.v4();
    final startedAt = SupabaseDateTime.nowUtc;

    var workoutExercises = exercises;
    if (workoutExercises != null) {
      final fromRoutine = routineId != null && routineId.isNotEmpty;
      var enriched = await _applyPreviousSetSuggestions(
        workoutExercises,
        excludeWorkoutId: workoutId,
      );
      // El último entreno define series, reps y pesos. Sin historial, manda la rutina.
      if (applyProactiveSuggestions != null && !fromRoutine) {
        try {
          enriched = await applyProactiveSuggestions(enriched, workoutId);
        } catch (_) {
          // Mantiene sugerencias locales si la IA falla o no hay red.
        }
      }
      workoutExercises = SupersetGroups.alignWorkoutGroupSetCounts(enriched);
    }

    if (offline == null) {
      await _publishStartedWorkout(
        workoutId: workoutId,
        userId: userId,
        routineId: routineId,
        name: name,
        startedAt: startedAt,
        exercises: workoutExercises ?? const [],
      );
      return Workout(
        id: workoutId,
        userId: userId,
        routineId: routineId,
        name: name,
        startedAt: startedAt,
        lastActivityAt: startedAt,
        exercises: workoutExercises ?? [],
      );
    }

    var workout = offline.assignClientIds(
      Workout(
        id: workoutId,
        userId: userId,
        routineId: routineId,
        name: name,
        startedAt: startedAt,
        lastActivityAt: startedAt,
        exercises: workoutExercises ?? [],
      ),
    );
    await offline.persistActiveWorkout(workout, pendingSync: true);

    final synced = await offline.runRemoteOrQueue(
      () => _publishStartedWorkout(
        workoutId: workout.id,
        userId: userId,
        routineId: routineId,
        name: name,
        startedAt: startedAt,
        exercises: workout.exercises,
      ),
      fallbackType: SyncOperationType.startWorkout,
      workoutId: workout.id,
      payload: {
        'workout': WorkoutLocalSerializer.toJson(workout, pendingSync: true),
      },
      occurredAt: startedAt,
    );
    if (synced) {
      await offline.markWorkoutSynced(workout.id);
    }
    unawaited(offline.triggerSync());
    return workout;
  }

  /// Registers a workout already done (sets + duration), without a live session.
  ///
  /// Refuses if there is an active workout. Inserts exercises/sets then completes
  /// with backdated [startedAt]/[completedAt] so validation triggers run.
  Future<Workout> logPastWorkout({
    required String name,
    String? routineId,
    required DateTime completedAt,
    required int durationMinutes,
    required List<WorkoutExercise> exercises,
    required double totalVolume,
    int? activeCaloriesKcal,
  }) async {
    if (durationMinutes < WorkoutValidator.minDurationMinutesReject ||
        durationMinutes > WorkoutValidator.maxDurationMinutesReject) {
      throw ArgumentError.value(
        durationMinutes,
        'durationMinutes',
        'must be between ${WorkoutValidator.minDurationMinutesReject} and ${WorkoutValidator.maxDurationMinutesReject}',
      );
    }

    final completedSets = exercises.expand((e) => e.sets).where((s) => s.completed);
    if (completedSets.isEmpty) {
      throw StateError('no_completed_sets');
    }

    final active = await getActiveWorkout();
    if (active != null) {
      throw StateError('active_workout_exists');
    }

    final userId = SupabaseService.currentUser!.id;
    final workoutId = _uuid.v4();
    final completedAtUtc = completedAt.toUtc();
    final startedAt = completedAtUtc.subtract(Duration(minutes: durationMinutes));
    final prepared = _withClientIds(exercises);

    final offline = _offline;
    if (offline != null) {
      final withIds = offline.assignClientIds(
        Workout(
          id: workoutId,
          userId: userId,
          routineId: routineId,
          name: name,
          startedAt: startedAt,
          exercises: prepared,
        ),
      );
      await offline.persistActiveWorkout(withIds, pendingSync: true);
      await offline.runRemoteOrQueue(
        () async {
          await _insertPastWorkoutRemote(
            workoutId: withIds.id,
            userId: userId,
            routineId: routineId,
            name: name,
            startedAt: startedAt,
            exercises: withIds.exercises,
          );
        },
        fallbackType: SyncOperationType.startWorkout,
        workoutId: withIds.id,
        payload: {
          'workout': WorkoutLocalSerializer.toJson(withIds, pendingSync: true),
        },
        occurredAt: startedAt,
      );

      try {
        final validation = await completeWorkout(
          withIds.id,
          durationMinutes: durationMinutes,
          totalVolume: totalVolume,
          activeCaloriesKcal: activeCaloriesKcal,
          completedAt: completedAtUtc,
          startedAt: startedAt,
        );
        return Workout(
          id: withIds.id,
          userId: userId,
          routineId: routineId,
          name: name,
          startedAt: startedAt,
          completedAt: completedAtUtc,
          durationMinutes: durationMinutes,
          totalVolume: totalVolume,
          activeCaloriesKcal: activeCaloriesKcal,
          exercises: withIds.exercises,
          validationStatus: validation?.validation.status,
          validationReasons: validation?.validation.reasons ?? const [],
        );
      } catch (e) {
        await cancelWorkout(withIds.id);
        rethrow;
      }
    }

    try {
      await _insertPastWorkoutRemote(
        workoutId: workoutId,
        userId: userId,
        routineId: routineId,
        name: name,
        startedAt: startedAt,
        exercises: prepared,
      );
      final validation = await _remoteCompleteWorkout(
        workoutId,
        completedAt: completedAtUtc,
        durationMinutes: durationMinutes,
        totalVolume: totalVolume,
        activeCaloriesKcal: activeCaloriesKcal,
        startedAt: startedAt,
      );
      return Workout(
        id: workoutId,
        userId: userId,
        routineId: routineId,
        name: name,
        startedAt: startedAt,
        completedAt: completedAtUtc,
        durationMinutes: durationMinutes,
        totalVolume: totalVolume,
        activeCaloriesKcal: activeCaloriesKcal,
        exercises: prepared,
        validationStatus: validation?.validation.status,
        validationReasons: validation?.validation.reasons ?? const [],
      );
    } catch (e) {
      try {
        await _client.from('workouts').delete().eq('id', workoutId);
      } catch (_) {}
      rethrow;
    }
  }

  Future<void> _insertPastWorkoutRemote({
    required String workoutId,
    required String userId,
    String? routineId,
    required String name,
    required DateTime startedAt,
    required List<WorkoutExercise> exercises,
  }) async {
    await _client.from('workouts').insert({
      'id': workoutId,
      'user_id': userId,
      'routine_id': routineId,
      'name': name,
      'started_at': startedAt.toIso8601String(),
    });
    for (final ex in exercises) {
      await _addExerciseToWorkout(workoutId, ex);
    }
  }

  List<WorkoutExercise> _withClientIds(List<WorkoutExercise> exercises) {
    return exercises
        .map(
          (ex) => ex.copyWith(
            id: ex.id.isEmpty ? _uuid.v4() : ex.id,
            sets: ex.sets
                .map(
                  (s) => WorkoutSet(
                    id: s.id.isEmpty ? _uuid.v4() : s.id,
                    setNumber: s.setNumber,
                    weight: s.weight,
                    reps: s.reps,
                    rir: s.rir,
                    completed: s.completed,
                    restTaken: s.restTaken,
                    durationSeconds: s.durationSeconds,
                    distanceMeters: s.distanceMeters,
                    inclinePercent: s.inclinePercent,
                    steps: s.steps,
                    loggingType: s.loggingType,
                  ),
                )
                .toList(),
          ),
        )
        .toList();
  }

  /// Seeds client IDs and previous-set suggestions for the past-log UI.
  Future<List<WorkoutExercise>> preparePastLogExercises(
    List<WorkoutExercise> exercises,
  ) {
    return _applyPreviousSetSuggestions(_withClientIds(exercises));
  }

  Future<List<WorkoutExercise>> _applyPreviousSetSuggestions(
    List<WorkoutExercise> exercises, {
    String? excludeWorkoutId,
  }) async {
    final result = <WorkoutExercise>[];
    for (final ex in exercises) {
      final session = await _loadPreviousSession(
        ex.exerciseId,
        excludeWorkoutId: excludeWorkoutId,
      );
      final previous = session?.sets;
      if (previous == null || previous.isEmpty) {
        result.add(ex);
        continue;
      }
      final isCardio = ExerciseLoggingResolver.isCardioExercise(
        exerciseId: ex.exerciseId,
        exerciseName: ex.exerciseName,
        sets: ex.sets,
      );
      final isLoadedDistance = ExerciseLoad.isLoadedDistance(
        ex.exerciseId,
        const [],
        exerciseName: ex.exerciseName,
      );

      final sets = PreviousSetUtils.mergeTemplateWithHistory(
        template: ex.sets,
        previous: previous,
        isCardio: isCardio,
        isLoadedDistance: isLoadedDistance,
        preserveTemplate: false,
      );

      result.add(ex.copyWith(sets: sets));
    }
    return result;
  }

  Future<List<ExerciseSessionHistory>> getExerciseHistory(
    String exerciseId, {
    int limit = 5,
    String? excludeWorkoutId,
  }) async {
    final entries = await _completedExerciseEntries(
      exerciseId,
      excludeWorkoutId: excludeWorkoutId,
    );
    if (entries.isEmpty) return [];

    final groups = _groupEntriesByWorkoutNewestFirst(entries);
    final history = <ExerciseSessionHistory>[];
    const batch = 6;
    for (var i = 0; i < groups.length && history.length < limit; i += batch) {
      final end = i + batch > groups.length ? groups.length : i + batch;
      final slice = groups.sublist(i, end);
      final setsByWeId = await _loadSetsByWeIds([
        for (final group in slice) ...group.map((entry) => entry.weId),
      ]);
      for (final group in slice) {
        if (history.length >= limit) break;
        final deduped = ExerciseHistoryUtils.dedupeEntriesByWorkout(group, setsByWeId);
        if (deduped.isEmpty) continue;
        final entry = deduped.first;
        final sets = setsByWeId[entry.weId] ?? const [];
        final meaningful = PreviousSetUtils.sortedMeaningfulSets(sets);
        if (meaningful.isEmpty) continue;

        history.add(ExerciseSessionHistory(
          workoutId: entry.workout['id'] as String,
          workoutName: entry.workout['name'] as String? ?? 'Entrenamiento',
          date: SupabaseDateTime.parse(entry.workout['completed_at'] as String),
          sets: meaningful,
          loggedExerciseName: entry.exerciseName,
          notes: entry.notes,
        ));
      }
    }
    return history;
  }

  /// Ejercicios ya registrados, del más reciente al más antiguo.
  Future<List<LoggedExerciseRef>> listLoggedExercises({int limit = 24}) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return [];

    final data = await _client
        .from('workout_exercises')
        .select(
          'exercise_id, exercise_name, workouts!inner(completed_at, duration_minutes, total_volume, user_id)',
        )
        .eq('workouts.user_id', userId)
        .not('workouts.completed_at', 'is', null)
        .order('completed_at', referencedTable: 'workouts', ascending: false)
        .limit(400);

    final seen = <String, LoggedExerciseRef>{};
    for (final row in data as List) {
      final map = Map<String, dynamic>.from(row as Map);
      final workout = Map<String, dynamic>.from(map['workouts'] as Map);
      if (ExerciseHistoryUtils.isStaleGhostWorkout(workout)) continue;
      final id = map['exercise_id'] as String?;
      if (id == null || id.isEmpty || seen.containsKey(id)) continue;
      final name = (map['exercise_name'] as String?)?.trim();
      if (name == null || name.isEmpty) continue;
      seen[id] = LoggedExerciseRef(id: id, name: name);
      if (seen.length >= limit) break;
    }
    return seen.values.toList();
  }

  Future<List<WorkoutSet>?> getPreviousSetsForExercise(
    String exerciseId, {
    String? excludeWorkoutId,
  }) async {
    final session = await _loadPreviousSession(
      exerciseId,
      excludeWorkoutId: excludeWorkoutId,
    );
    if (session == null || session.sets.isEmpty) return null;
    return session.sets;
  }

  Future<({List<WorkoutSet> sets, DateTime? completedAt})?> _loadPreviousSession(
    String exerciseId, {
    String? excludeWorkoutId,
  }) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return null;

    if (_offline != null && !_offline.isOnline) {
      return _previousSetsCache?.loadSession(userId, exerciseId);
    }

    try {
      final latest = await withNetworkTimeout(
        _latestCompletedSession(
          exerciseId,
          excludeWorkoutId: excludeWorkoutId,
        ),
      );
      if (latest == null) {
        return _previousSetsCache?.loadSession(userId, exerciseId);
      }

      final completedRaw = latest.entry.workout['completed_at'] as String?;
      final completedAt =
          completedRaw == null ? null : SupabaseDateTime.parse(completedRaw);
      final sets = latest.sets;
      if (sets.isEmpty) return _previousSetsCache?.loadSession(userId, exerciseId);
      final suggestion = ExerciseHistoryUtils.setsForNextWorkoutSuggestion(sets);
      if (suggestion.isEmpty) {
        return _previousSetsCache?.loadSession(userId, exerciseId);
      }
      unawaited(
        _previousSetsCache?.save(
          userId,
          exerciseId,
          suggestion,
          completedAt: completedAt,
        ),
      );
      return (sets: suggestion, completedAt: completedAt);
    } catch (e) {
      return _previousSetsCache?.loadSession(userId, exerciseId);
    }
  }

  /// La sesión más reciente y sus series. Solo pide las series de ese entreno,
  /// no las de todo el historial.
  Future<({WorkoutExerciseEntry entry, List<WorkoutSet> sets})?> _latestCompletedSession(
    String exerciseId, {
    String? excludeWorkoutId,
  }) async {
    final entries = await _completedExerciseEntries(
      exerciseId,
      excludeWorkoutId: excludeWorkoutId,
    );
    final groups = _groupEntriesByWorkoutNewestFirst(entries);
    if (groups.isEmpty) return null;

    final setsByWeId = await _loadSetsByWeIds(groups.first.map((e) => e.weId).toList());
    final deduped = ExerciseHistoryUtils.dedupeEntriesByWorkout(groups.first, setsByWeId);
    if (deduped.isEmpty) return null;
    final entry = deduped.first;
    return (entry: entry, sets: setsByWeId[entry.weId] ?? const []);
  }

  List<List<WorkoutExerciseEntry>> _groupEntriesByWorkoutNewestFirst(
    List<WorkoutExerciseEntry> entries,
  ) {
    final sorted = [...entries]..sort((a, b) {
        final aDate = SupabaseDateTime.parse(a.workout['completed_at'] as String);
        final bDate = SupabaseDateTime.parse(b.workout['completed_at'] as String);
        return bDate.compareTo(aDate);
      });
    final groups = <String, List<WorkoutExerciseEntry>>{};
    final order = <String>[];
    for (final entry in sorted) {
      final id = entry.workout['id'] as String;
      if (!groups.containsKey(id)) order.add(id);
      groups.putIfAbsent(id, () => []).add(entry);
    }
    return [for (final id in order) groups[id]!];
  }

  Future<List<WorkoutExerciseEntry>> _completedExerciseEntries(
    String exerciseId, {
    String? excludeWorkoutId,
  }) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return [];

    final data = await _client
        .from('workout_exercises')
        .select(
          'id, exercise_name, notes, workouts!inner(id, name, completed_at, duration_minutes, total_volume, user_id)',
        )
        .eq('exercise_id', exerciseId)
        .eq('workouts.user_id', userId)
        .not('workouts.completed_at', 'is', null);

    final entries = <WorkoutExerciseEntry>[];
    for (final row in data as List) {
      final map = Map<String, dynamic>.from(row as Map);
      final workout = Map<String, dynamic>.from(map['workouts'] as Map);
      final wId = workout['id'] as String;
      if (excludeWorkoutId != null && wId == excludeWorkoutId) continue;
      if (ExerciseHistoryUtils.isStaleGhostWorkout(workout)) continue;
      entries.add((
        weId: map['id'] as String,
        exerciseName: map['exercise_name'] as String? ?? '',
        notes: map['notes'] as String?,
        workout: workout,
      ));
    }
    return entries;
  }

  Future<Map<String, List<WorkoutSet>>> _loadSetsByWeIds(List<String> weIds) async {
    final result = <String, List<WorkoutSet>>{};
    if (weIds.isEmpty) return result;

    final chunks = _chunkIds(weIds, size: 80);
    final responses = await Future.wait([
      for (final chunk in chunks)
        _client
            .from('workout_sets')
            .select()
            .inFilter('workout_exercise_id', chunk)
            .order('set_number', ascending: true),
    ]);

    for (final setsData in responses) {
      for (final row in setsData as List) {
        final map = Map<String, dynamic>.from(row as Map);
        final weId = map['workout_exercise_id'] as String?;
        if (weId == null) continue;
        result.putIfAbsent(weId, () => []).add(WorkoutSet.fromJson(map));
      }
    }
    return result;
  }

  /// Expuesto para pantallas que añaden series durante el entreno.
  WorkoutSet? previousSetForNumber(List<WorkoutSet> previous, int setNumber) {
    return PreviousSetUtils.forSetNumber(previous, setNumber);
  }

  Future<WorkoutExercise> addExerciseToWorkout(
    String workoutId, {
    required String exerciseId,
    required String exerciseName,
    String? imageUrl,
    int defaultSets = 3,
    int defaultReps = 10,
    ExerciseLoggingType loggingType = ExerciseLoggingType.strength,
  }) async {
    final resolvedType = ExerciseLoggingResolver.resolveLoggingType(
      exerciseId: exerciseId,
      exerciseName: exerciseName,
      explicit: loggingType,
    );
    final isCardio = resolvedType == ExerciseLoggingType.cardio;
    final isLoadedDistance = ExerciseLoad.isLoadedDistance(
      exerciseId,
      const [],
      exerciseName: exerciseName,
    );
    final existing = await _getWorkoutExercises(workoutId);
    final nextOrder = existing.isEmpty
        ? 0
        : existing.map((e) => e.orderIndex).reduce((a, b) => a > b ? a : b) + 1;

    final previous = await getPreviousSetsForExercise(exerciseId, excludeWorkoutId: workoutId);
    final setCount = PreviousSetUtils.resolveSetCount(
      templateCount: defaultSets,
      previous: previous,
    );
    final sets = List.generate(setCount, (i) {
      final setNumber = i + 1;
      final prev = previous != null
          ? PreviousSetUtils.forSetNumber(previous, setNumber)
          : null;
      return WorkoutSet(
        id: '',
        setNumber: i + 1,
        weight: isCardio ? null : prev?.weight,
        reps: isCardio || isLoadedDistance ? 0 : ((prev?.reps ?? 0) > 0 ? prev!.reps : defaultReps),
        durationSeconds: isCardio ? prev?.durationSeconds : null,
        distanceMeters: isCardio || isLoadedDistance ? prev?.distanceMeters : null,
        inclinePercent: isCardio ? prev?.inclinePercent : null,
        steps: isCardio ? prev?.steps : null,
        loggingType: resolvedType,
      );
    });

    final exercise = WorkoutExercise(
      id: _uuid.v4(),
      exerciseId: exerciseId,
      exerciseName: exerciseName,
      imageUrl: imageUrl,
      orderIndex: nextOrder,
      sets: sets,
    );

    await _addExerciseToWorkout(workoutId, exercise);
    return exercise;
  }

  Future<void> swapExerciseInWorkout(
    String workoutExerciseId,
    String workoutId, {
    required String newExerciseId,
    required String newExerciseName,
    String? newImageUrl,
  }) async {
    final exercises = await _getWorkoutExercises(workoutId);
    final current = exercises.firstWhere((e) => e.id == workoutExerciseId);
    final templateSetCount = current.sets.isEmpty ? 3 : current.sets.length;
    // La nota es del ejercicio de catálogo de este usuario, no de la fila del entreno.
    final ownNote = newExerciseId == current.exerciseId
        ? current.notes
        : await getUserExerciseNote(newExerciseId);

    await _client.from('workout_exercises').update({
      'exercise_id': newExerciseId,
      'exercise_name': newExerciseName,
      'image_url': newImageUrl,
      'notes': ownNote,
    }).eq('id', workoutExerciseId);

    await _client.from('workout_sets').delete().eq('workout_exercise_id', workoutExerciseId);

    final previous = await getPreviousSetsForExercise(newExerciseId, excludeWorkoutId: workoutId);
    final isCardio = ExerciseLoggingResolver.isCardioExercise(
      exerciseId: newExerciseId,
      exerciseName: newExerciseName,
    );
    final isLoadedDistance = ExerciseLoad.isLoadedDistance(
      newExerciseId,
      const [],
      exerciseName: newExerciseName,
    );
    final resolvedSetCount = PreviousSetUtils.resolveSetCount(
      templateCount: templateSetCount,
      previous: previous,
    );
    const defaultReps = 10;
    final sets = List.generate(resolvedSetCount, (i) {
      final setNumber = i + 1;
      final prev = previous != null
          ? PreviousSetUtils.forSetNumber(previous, setNumber)
          : null;
      return WorkoutSet(
        id: _uuid.v4(),
        setNumber: i + 1,
        weight: isCardio ? null : prev?.weight,
        reps: isCardio || isLoadedDistance
            ? 0
            : ((prev?.reps ?? 0) > 0 ? prev!.reps : defaultReps),
        durationSeconds: isCardio ? prev?.durationSeconds : null,
        distanceMeters: isCardio || isLoadedDistance ? prev?.distanceMeters : null,
        inclinePercent: isCardio ? prev?.inclinePercent : null,
        steps: isCardio ? prev?.steps : null,
        loggingType: isCardio ? ExerciseLoggingType.cardio : ExerciseLoggingType.strength,
      );
    });

    for (final set in sets) {
      await _client.from('workout_sets').insert({
        'id': set.id,
        'workout_exercise_id': workoutExerciseId,
        ...set.toJson(),
      });
    }

    final offline = _offline;
    if (offline != null) {
      await offline.updateLocalExercise(
        workoutId: workoutId,
        exercise: current.copyWith(
          exerciseId: newExerciseId,
          exerciseName: newExerciseName,
          imageUrl: newImageUrl,
          sets: sets,
          notes: ownNote,
          clearNotes: ownNote == null,
        ),
      );
    }
  }

  Future<void> updateExerciseGrouping({
    required String workoutId,
    required List<WorkoutExercise> exercises,
  }) async {
    final byId = {for (final ex in exercises) ex.id: ex};
    final offline = _offline;
    if (offline != null) {
      final local = await offline.localWorkout(workoutId);
      if (local != null) {
        final merged = [
          for (final ex in local.exercises)
            if (byId[ex.id] case final next?)
              ex.copyWith(
                orderIndex: next.orderIndex,
                sets: next.sets,
                supersetGroupId: next.supersetGroupId,
                supersetSlot: next.supersetSlot,
                clearSuperset: next.supersetGroupId == null,
              )
            else
              ex,
        ]..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
        await offline.persistActiveWorkout(
          Workout(
            id: local.id,
            userId: local.userId,
            routineId: local.routineId,
            routineName: local.routineName,
            name: local.name,
            startedAt: local.startedAt,
            completedAt: local.completedAt,
            lastActivityAt: local.lastActivityAt,
            durationMinutes: local.durationMinutes,
            activeCaloriesKcal: local.activeCaloriesKcal,
            exercises: merged,
            notes: local.notes,
            totalVolume: local.totalVolume,
            runnerSurface: local.runnerSurface,
            runnerRoute: local.runnerRoute,
            runnerSplits: local.runnerSplits,
            runnerAvgPaceSecPerKm: local.runnerAvgPaceSecPerKm,
            runnerElevationGainMeters: local.runnerElevationGainMeters,
            runnerElevationLossMeters: local.runnerElevationLossMeters,
            hyroxValidationStatus: local.hyroxValidationStatus,
            hyroxValidationReasons: local.hyroxValidationReasons,
            validationStatus: local.validationStatus,
            validationReasons: local.validationReasons,
          ),
        );
      }
    }

    try {
      await Future.wait([
        for (final ex in exercises)
          _client.from('workout_exercises').update({
            'order_index': ex.orderIndex,
            'superset_group_id': ex.supersetGroupId,
            'superset_slot': ex.supersetSlot,
          }).eq('id', ex.id).eq('workout_id', workoutId),
      ]);
    } catch (e) {
      if (offline == null || !isConnectionError(e)) rethrow;
    }
  }

  Future<void> reorderWorkoutExercises(
    String workoutId,
    List<String> orderedExerciseIds,
  ) async {
    await Future.wait([
      for (var i = 0; i < orderedExerciseIds.length; i++)
        _client
            .from('workout_exercises')
            .update({'order_index': i})
            .eq('id', orderedExerciseIds[i])
            .eq('workout_id', workoutId),
    ]);
  }

  Future<void> removeExerciseFromWorkout(String workoutExerciseId) async {
    final row = await _client
        .from('workout_exercises')
        .select('workout_id')
        .eq('id', workoutExerciseId)
        .maybeSingle();
    if (row == null) return;

    final workoutId = row['workout_id'] as String;
    await _client.from('workout_exercises').delete().eq('id', workoutExerciseId);

    final remaining = await _client
        .from('workout_exercises')
        .select('id')
        .eq('workout_id', workoutId)
        .order('order_index', ascending: true);

    final rows = remaining as List;
    for (var i = 0; i < rows.length; i++) {
      await _client
          .from('workout_exercises')
          .update({'order_index': i})
          .eq('id', (rows[i] as Map<String, dynamic>)['id'] as String);
    }
  }

  Future<void> _addExerciseToWorkout(String workoutId, WorkoutExercise exercise) async {
    final exId = exercise.id.isEmpty ? _uuid.v4() : exercise.id;
    await _client.from('workout_exercises').insert({
      'id': exId,
      'workout_id': workoutId,
      'exercise_id': exercise.exerciseId,
      'exercise_name': exercise.exerciseName,
      'image_url': exercise.imageUrl,
      'order_index': exercise.orderIndex,
      'notes': exercise.notes,
      'superset_group_id': exercise.supersetGroupId,
      'superset_slot': exercise.supersetSlot,
    });

    if (exercise.sets.isNotEmpty) {
      final setRows = exercise.sets
          .map(
            (set) => {
              'id': set.id.isEmpty ? _uuid.v4() : set.id,
              'workout_exercise_id': exId,
              ...set.toJson(),
            },
          )
          .toList();
      await _client.from('workout_sets').insert(setRows);
    }
  }

  Future<void> beginWorkoutTimer(String workoutId) async {
    final now = SupabaseDateTime.nowUtc.toIso8601String();
    await _client.from('workouts').update({
      'started_at': now,
      'last_activity_at': now,
    }).eq('id', workoutId);
  }

  Future<void> saveRunnerSession({
    required String workoutId,
    RunningSurface? surface,
    required List<RunnerRoutePoint> route,
    required List<RunnerKmSplit> splits,
    double? avgPaceSecPerKm,
    double? elevationGainMeters,
    double? elevationLossMeters,
  }) async {
    final elevation = (elevationGainMeters != null && elevationLossMeters != null)
        ? (gain: elevationGainMeters, loss: elevationLossMeters)
        : RunnerTracking.elevationFromRoute(route, sessionFinalize: true);
    final simplified = RunnerTracking.simplifyRoute(route);
    await _client.from('workouts').update({
      if (surface != null) 'runner_surface': surface.code,
      'runner_route': simplified.map((p) => p.toJson()).toList(),
      'runner_splits': splits.map((s) => s.toJson()).toList(),
      if (avgPaceSecPerKm != null) 'runner_avg_pace_sec_per_km': avgPaceSecPerKm,
      'runner_elevation_gain_m': elevation.gain,
      'runner_elevation_loss_m': elevation.loss,
    }).eq('id', workoutId);
  }

  Future<WorkoutCompletionValidation?> completeWorkout(
    String workoutId, {
    int durationMinutes = 0,
    double totalVolume = 0,
    int? activeCaloriesKcal,
    DateTime? completedAt,
    DateTime? startedAt,
  }) async {
    final resolvedCompletedAt = (completedAt ?? SupabaseDateTime.nowUtc).toUtc();
    final offline = _offline;

    if (offline != null) {
      final local = await offline.localWorkout(workoutId);
      if (local != null) {
        final withStart = startedAt == null
            ? local
            : Workout(
                id: local.id,
                userId: local.userId,
                routineId: local.routineId,
                routineName: local.routineName,
                name: local.name,
                startedAt: startedAt.toUtc(),
                completedAt: local.completedAt,
                lastActivityAt: local.lastActivityAt,
                durationMinutes: local.durationMinutes,
                activeCaloriesKcal: local.activeCaloriesKcal,
                exercises: local.exercises,
                notes: local.notes,
                totalVolume: local.totalVolume,
                runnerSurface: local.runnerSurface,
                runnerRoute: local.runnerRoute,
                runnerSplits: local.runnerSplits,
                runnerAvgPaceSecPerKm: local.runnerAvgPaceSecPerKm,
                runnerElevationGainMeters: local.runnerElevationGainMeters,
                runnerElevationLossMeters: local.runnerElevationLossMeters,
              );
        await offline.completeLocal(
          workout: withStart,
          completedAt: resolvedCompletedAt,
          durationMinutes: durationMinutes,
          totalVolume: totalVolume,
          activeCaloriesKcal: activeCaloriesKcal,
        );
      }
    }

    try {
      final result = await _remoteCompleteWorkout(
        workoutId,
        completedAt: resolvedCompletedAt,
        durationMinutes: durationMinutes,
        totalVolume: totalVolume,
        activeCaloriesKcal: activeCaloriesKcal,
        startedAt: startedAt?.toUtc(),
      );
      if (offline != null) {
        await _pushStoredExerciseNotes(workoutId);
        await offline.markWorkoutSynced(workoutId);
        await offline.clearQueuedOps(workoutId);
        unawaited(offline.triggerSync());
      }
      return result;
    } catch (e) {
      if (offline != null && isConnectionError(e)) {
        await offline.enqueueComplete(
          workoutId: workoutId,
          completedAt: resolvedCompletedAt,
          durationMinutes: durationMinutes,
          totalVolume: totalVolume,
          activeCaloriesKcal: activeCaloriesKcal,
        );
        unawaited(offline.triggerSync());
        return null;
      }
      rethrow;
    }
  }

  Future<WorkoutCompletionValidation?> _remoteCompleteWorkout(
    String workoutId, {
    required DateTime completedAt,
    int durationMinutes = 0,
    double totalVolume = 0,
    int? activeCaloriesKcal,
    DateTime? startedAt,
  }) async {
    final row = await withNetworkTimeout(
      _client
          .from('workouts')
          .update({
            if (startedAt != null) 'started_at': startedAt.toIso8601String(),
            'completed_at': completedAt.toIso8601String(),
            'duration_minutes': durationMinutes,
            'total_volume': totalVolume,
            if (activeCaloriesKcal != null)
              'active_calories_kcal': activeCaloriesKcal,
          })
          .eq('id', workoutId)
          .select(
            'validation_status, validation_reasons, hyrox_validation_status, hyrox_validation_reasons',
          )
          .maybeSingle(),
    );

    try {
      await withNetworkTimeout(_updatePersonalRecords(workoutId));
    } catch (_) {}

    if (row == null) return null;
    final map = Map<String, dynamic>.from(row);

    final validationReasonsRaw = map['validation_reasons'];
    final validationReasons = validationReasonsRaw is List
        ? validationReasonsRaw.map((e) => e.toString()).toList()
        : const <String>[];

    final hyroxReasonsRaw = map['hyrox_validation_reasons'];
    final hyroxReasons = hyroxReasonsRaw is List
        ? hyroxReasonsRaw.map((e) => e.toString()).toList()
        : const <String>[];

    final hyroxStatus = HyroxValidationStatus.fromCode(map['hyrox_validation_status'] as String?);

    return WorkoutCompletionValidation(
      validation: WorkoutValidationResult(
        status: WorkoutValidationStatus.fromCode(map['validation_status'] as String?),
        reasons: validationReasons,
      ),
      hyroxValidation: hyroxStatus == null
          ? null
          : HyroxValidationResult(status: hyroxStatus, reasons: hyroxReasons),
    );
  }

  /// El celular guarda el entreno terminado. Si otro dispositivo lo borró al
  /// cancelar una sesión vieja, esta copia lo vuelve a subir con el mismo id.
  Future<void> _maybeRestoreLocalCompleted(String userId) {
    if (userId != SupabaseService.currentUser?.id) return Future.value();
    final offline = _offline;
    if (offline == null || !offline.isOnline) return Future.value();
    final current = _restoreTask;
    if (current != null) return current;
    final created = _restoreLocalCompleted(userId);
    _restoreTask = created;
    return created.whenComplete(() {
      if (identical(_restoreTask, created)) _restoreTask = null;
    });
  }

  Future<void> _restoreLocalCompleted(String userId) async {
    final offline = _offline;
    if (offline == null) return;
    final local = await offline.localWorkoutSummaries(
      userId,
      limit: 40,
      completedOnly: true,
    );
    if (local.isEmpty) return;

    final ids = local.map((workout) => workout.id).toList();
    final existing = await _client
        .from('workouts')
        .select('id, validation_reasons')
        .inFilter('id', ids);
    final present = <String>{};
    final placeholders = <String>{};
    for (final row in existing as List) {
      final map = Map<String, dynamic>.from(row as Map);
      final id = map['id'] as String;
      present.add(id);
      final reasons = map['validation_reasons'];
      if (reasons is List &&
          reasons.any((reason) => reason.toString() == 'fatigue_rebuild')) {
        placeholders.add(id);
      }
    }

    for (final summary in local) {
      if (summary.completedAt == null) continue;
      final replacePlaceholder = placeholders.contains(summary.id);
      if (present.contains(summary.id) && !replacePlaceholder) continue;
      if (replacePlaceholder) {
        await _client.from('workouts').delete().eq('id', summary.id);
      }
      final full = await offline.localWorkout(summary.id);
      if (full == null) continue;
      final hasCompletedSet = full.exercises
          .expand((exercise) => exercise.sets)
          .any((set) => set.completed);
      if (!hasCompletedSet) continue;
      await _reinsertCompletedWorkout(full);
    }
  }

  Future<void> _reinsertCompletedWorkout(Workout workout) async {
    final completedAt = workout.completedAt;
    if (completedAt == null) return;
    var inserted = false;
    try {
      await _client.from('workouts').insert({
        'id': workout.id,
        'user_id': workout.userId,
        'routine_id': workout.routineId,
        'name': workout.name,
        'started_at': workout.startedAt.toUtc().toIso8601String(),
        'completed_at': completedAt.toUtc().toIso8601String(),
        'duration_minutes': workout.durationMinutes,
        'total_volume': workout.totalVolume,
        if (workout.activeCaloriesKcal != null)
          'active_calories_kcal': workout.activeCaloriesKcal,
        if (workout.notes != null && workout.notes!.isNotEmpty) 'notes': workout.notes,
        'validation_status': 'valid',
        'validation_reasons': <String>[],
      });
      inserted = true;
      for (final exercise in workout.exercises) {
        await _addExerciseToWorkout(workout.id, exercise);
      }
    } catch (_) {
      if (inserted) {
        try {
          await _client.from('workouts').delete().eq('id', workout.id);
        } catch (_) {}
      }
    }
  }

  Future<bool> _isWorkoutAlreadyCompleted(String workoutId) async {
    try {
      final row = await _client
          .from('workouts')
          .select('completed_at')
          .eq('id', workoutId)
          .maybeSingle();
      return row != null && row['completed_at'] != null;
    } catch (_) {
      return false;
    }
  }

  /// Elimina un entrenamiento en curso sin guardarlo en el historial.
  /// Si otro dispositivo ya lo terminó, solo cierra la pantalla local.
  Future<void> cancelWorkout(String workoutId) async {
    final userId = SupabaseService.currentUser?.id;
    final offline = _offline;

    final local = offline == null ? null : await offline.localWorkout(workoutId);
    if (local?.completedAt != null) {
      if (userId != null && offline != null) {
        await offline.releaseLocalActiveWorkout(userId);
      }
      return;
    }
    if (await _isWorkoutAlreadyCompleted(workoutId)) {
      if (userId != null && offline != null) {
        await offline.releaseLocalActiveWorkout(userId);
      }
      return;
    }

    final needsRemoteDelete =
        offline != null && await offline.wasWorkoutSyncedToServer(workoutId);

    if (offline != null && userId != null) {
      await offline.cancelLocal(workoutId, userId);
    }

    if (offline != null && !offline.isOnline) {
      if (needsRemoteDelete) {
        await offline.enqueueCancelWorkout(workoutId);
      }
      return;
    }

    try {
      await _client.from('workouts').delete().eq('id', workoutId);
    } catch (e) {
      if (offline == null || !isConnectionError(e)) rethrow;
      await offline.runRemoteOrQueue(
        () => _client.from('workouts').delete().eq('id', workoutId),
        fallbackType: SyncOperationType.cancelWorkout,
        workoutId: workoutId,
        payload: const {},
      );
    }
  }

  /// Último entrenamiento completado de la misma rutina (excluye el actual).
  Future<Workout?> getPreviousRoutineWorkout({
    required String? routineId,
    required String excludeWorkoutId,
  }) async {
    if (routineId == null || routineId.isEmpty) return null;

    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return null;

    final rows = await _client
        .from('workouts')
        .select('*, routines(name)')
        .eq('user_id', userId)
        .eq('routine_id', routineId)
        .not('completed_at', 'is', null)
        .neq('id', excludeWorkoutId)
        .order('completed_at', ascending: false)
        .limit(1);

    final list = rows as List;
    if (list.isEmpty) return null;

    final map = Map<String, dynamic>.from(list.first as Map);
    if (map['routines'] != null) {
      map['routine_name'] = (map['routines'] as Map)['name'];
    }
    final exercises = await _getWorkoutExercises(map['id'] as String);
    return Workout.fromJson(map, exercises: exercises);
  }

  Future<void> _updatePersonalRecords(String workoutId) async {
    final userId = SupabaseService.currentUser!.id;
    final exercises = await _getWorkoutExercises(workoutId);

    for (final ex in exercises) {
      final completedSets = ex.sets.where((s) => s.completed).toList();
      if (completedSets.isEmpty) continue;

      final strengthSets = completedSets
          .where((s) => !s.isCardio && !s.isWarmup && s.weight != null)
          .toList();
      final previousMax = strengthSets.isEmpty
          ? 0.0
          : await _maxRecordedWeightKg(
              userId: userId,
              exerciseId: ex.exerciseId,
            );
      WorkoutSet? bestOneRmSet;
      var bestOneRm = 0.0;
      for (final set in strengthSets) {
        final weight = set.weight!;
        final oneRm = PersonalRecord.calculate1RM(weight, set.reps);
        final improves = bestOneRmSet == null ||
            oneRm > bestOneRm ||
            (oneRm == bestOneRm && weight > bestOneRmSet.weight!);
        if (!improves) continue;
        bestOneRm = oneRm;
        bestOneRmSet = set;
      }
      final bestSet = bestOneRmSet;
      if (bestSet != null) {
        await _upsertPersonalRecord(
          userId: userId,
          exerciseId: ex.exerciseId,
          exerciseName: ex.exerciseName,
          recordType: PersonalRecordType.strength,
          payload: {
            'weight': bestSet.weight,
            'reps': bestSet.reps,
            'one_rep_max': bestOneRm,
          },
          isBetter: (existing) =>
              existing == null ||
              ((existing['one_rep_max'] as num?)?.toDouble() ?? 0) < bestOneRm,
        );
      }

      if (strengthSets.isNotEmpty) {
        WorkoutSet? maxWeightSet;
        for (final set in strengthSets) {
          final weight = set.weight!;
          if (maxWeightSet == null || weight > maxWeightSet.weight!) {
            maxWeightSet = set;
          }
        }
        if (maxWeightSet != null) {
          if (maxWeightSet.weight! <= previousMax) continue;

          await _upsertPersonalRecord(
            userId: userId,
            exerciseId: ex.exerciseId,
            exerciseName: ex.exerciseName,
            recordType: PersonalRecordType.strengthMaxWeight,
            payload: {
              'weight': maxWeightSet.weight,
              'reps': maxWeightSet.reps,
            },
            isBetter: (existing) =>
                existing == null ||
                ((existing['weight'] as num?)?.toDouble() ?? 0) <
                    maxWeightSet!.weight!,
          );
        }
      }

      final cardioSets = completedSets.where((s) => s.isCardio).toList();
      if (cardioSets.isEmpty) continue;

      final maxDistance = cardioSets
          .map((s) => s.distanceMeters)
          .whereType<double>()
          .fold<double?>(null, (best, v) => best == null || v > best ? v : best);
      if (maxDistance != null) {
        await _upsertPersonalRecord(
          userId: userId,
          exerciseId: ex.exerciseId,
          exerciseName: ex.exerciseName,
          recordType: PersonalRecordType.cardioDistance,
          payload: {'distance_meters': maxDistance},
          isBetter: (existing) =>
              existing == null ||
              (existing['distance_meters'] as num?)?.toDouble() == null ||
              (existing['distance_meters'] as num).toDouble() < maxDistance,
        );
      }

      final maxDuration = cardioSets
          .map((s) => s.durationSeconds)
          .whereType<int>()
          .fold<int?>(null, (best, v) => best == null || v > best ? v : best);
      if (maxDuration != null) {
        await _upsertPersonalRecord(
          userId: userId,
          exerciseId: ex.exerciseId,
          exerciseName: ex.exerciseName,
          recordType: PersonalRecordType.cardioDuration,
          payload: {'duration_seconds': maxDuration},
          isBetter: (existing) =>
              existing == null ||
              (existing['duration_seconds'] as int?) == null ||
              (existing['duration_seconds'] as int) < maxDuration,
        );
      }

      final maxSteps = cardioSets
          .map((s) => s.steps)
          .whereType<int>()
          .fold<int?>(null, (best, v) => best == null || v > best ? v : best);
      if (maxSteps != null) {
        await _upsertPersonalRecord(
          userId: userId,
          exerciseId: ex.exerciseId,
          exerciseName: ex.exerciseName,
          recordType: PersonalRecordType.cardioSteps,
          payload: {'steps': maxSteps},
          isBetter: (existing) =>
              existing == null ||
              (existing['steps'] as int?) == null ||
              (existing['steps'] as int) < maxSteps,
        );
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
        if (config.tracksDifficulty) {
          await _upsertPersonalRecord(
            userId: userId,
            exerciseId: ex.exerciseId,
            exerciseName: ex.exerciseName,
            recordType: PersonalRecordType.cardioDifficulty,
            payload: {'incline_percent': maxIncline},
            isBetter: (existing) =>
                existing == null ||
                (existing['incline_percent'] as num?)?.toDouble() == null ||
                (existing['incline_percent'] as num).toDouble() < maxIncline,
          );
        } else if (config.tracksIncline) {
          await _upsertPersonalRecord(
            userId: userId,
            exerciseId: ex.exerciseId,
            exerciseName: ex.exerciseName,
            recordType: PersonalRecordType.cardioIncline,
            payload: {'incline_percent': maxIncline},
            isBetter: (existing) =>
                existing == null ||
                (existing['incline_percent'] as num?)?.toDouble() == null ||
                (existing['incline_percent'] as num).toDouble() < maxIncline,
          );
        }
      }
    }
  }

  Future<double> _maxRecordedWeightKg({
    required String userId,
    required String exerciseId,
  }) async {
    final rows = await _client
        .from('personal_records')
        .select('weight, record_type')
        .eq('user_id', userId)
        .eq('exercise_id', exerciseId)
        .inFilter('record_type', [
          PersonalRecordType.strength.toJson(),
          PersonalRecordType.strengthMaxWeight.toJson(),
        ]);

    var maxWeight = 0.0;
    for (final row in rows as List) {
      final weight = (row['weight'] as num?)?.toDouble() ?? 0;
      if (weight > maxWeight) maxWeight = weight;
    }
    return maxWeight;
  }

  Future<void> _upsertPersonalRecord({
    required String userId,
    required String exerciseId,
    required String exerciseName,
    required PersonalRecordType recordType,
    required Map<String, dynamic> payload,
    required bool Function(Map<String, dynamic>? existing) isBetter,
  }) async {
    final existing = await _client
        .from('personal_records')
        .select()
        .eq('user_id', userId)
        .eq('exercise_id', exerciseId)
        .eq('record_type', recordType.toJson())
        .maybeSingle();

    if (!isBetter(existing == null ? null : Map<String, dynamic>.from(existing))) {
      return;
    }

    await _client.from('personal_records').upsert(
      {
        'user_id': userId,
        'exercise_id': exerciseId,
        'exercise_name': exerciseName,
        'record_type': recordType.toJson(),
        'achieved_at': SupabaseDateTime.nowUtc.toIso8601String(),
        ...payload,
      },
      onConflict: 'user_id,exercise_id,record_type',
    );
  }

  Future<void> _upsertLoggedSet({
    required String workoutExerciseId,
    required WorkoutSet set,
    String? workoutId,
  }) async {
    final row = {
      'id': set.id,
      'workout_exercise_id': workoutExerciseId,
      ...set.toJson(),
    };
    try {
      await _client.from('workout_sets').upsert(row);
    } on PostgrestException catch (error) {
      final canRestore = error.code == '42501' &&
          workoutId != null &&
          workoutId.isNotEmpty &&
          await _restoreLocalExercise(workoutId, workoutExerciseId);
      if (!canRestore) rethrow;
      await _client.from('workout_sets').upsert(row);
    }
  }

  /// Vuelve a subir el entreno local si el servidor ya no tiene el ejercicio.
  /// Pasa cuando la sesión se borró o el alta se cortó antes de crear las series.
  Future<bool> _restoreLocalExercise(String workoutId, String workoutExerciseId) async {
    final offline = _offline;
    final userId = SupabaseService.currentUser?.id;
    if (offline == null || userId == null) return false;

    final existing = await _client
        .from('workout_exercises')
        .select('id')
        .eq('id', workoutExerciseId)
        .maybeSingle();
    if (existing != null) return false;

    final local = await offline.localWorkout(workoutId);
    if (local == null || local.userId != userId) return false;

    await _client.from('workouts').upsert({
      'id': local.id,
      'user_id': userId,
      'routine_id': local.routineId,
      'name': local.name,
      'started_at': local.startedAt.toUtc().toIso8601String(),
      'last_activity_at': (local.lastActivityAt ?? local.startedAt).toUtc().toIso8601String(),
      'duration_minutes': local.durationMinutes,
      'total_volume': local.totalVolume,
      if (local.completedAt != null)
        'completed_at': local.completedAt!.toUtc().toIso8601String(),
      if (local.activeCaloriesKcal != null)
        'active_calories_kcal': local.activeCaloriesKcal,
      if (local.notes != null && local.notes!.isNotEmpty) 'notes': local.notes,
    });

    final match = local.exercises.where((exercise) => exercise.id == workoutExerciseId);
    final exercises = match.isEmpty ? local.exercises : match.toList();
    for (final exercise in exercises) {
      await _upsertExerciseWithSets(local.id, exercise);
    }
    return exercises.isNotEmpty;
  }

  Future<void> _upsertExerciseWithSets(String workoutId, WorkoutExercise exercise) async {
    final exId = exercise.id.isEmpty ? _uuid.v4() : exercise.id;
    await _client.from('workout_exercises').upsert({
      'id': exId,
      'workout_id': workoutId,
      'exercise_id': exercise.exerciseId,
      'exercise_name': exercise.exerciseName,
      'image_url': exercise.imageUrl,
      'order_index': exercise.orderIndex,
      'notes': exercise.notes,
      'superset_group_id': exercise.supersetGroupId,
      'superset_slot': exercise.supersetSlot,
    });

    if (exercise.sets.isEmpty) return;
    final setRows = exercise.sets
        .map(
          (set) => {
            'id': set.id.isEmpty ? _uuid.v4() : set.id,
            'workout_exercise_id': exId,
            ...set.toJson(),
          },
        )
        .toList();
    await _client.from('workout_sets').upsert(setRows);
  }

  Future<void> logSet(String workoutExerciseId, WorkoutSet set, {String? workoutId}) async {
    final resolvedSet = set.id.isEmpty
        ? WorkoutSet(
            id: _uuid.v4(),
            setNumber: set.setNumber,
            weight: set.weight,
            reps: set.reps,
            rir: set.rir,
            completed: set.completed,
            restTaken: set.restTaken,
            durationSeconds: set.durationSeconds,
            distanceMeters: set.distanceMeters,
            inclinePercent: set.inclinePercent,
            steps: set.steps,
            loggingType: set.loggingType,
            setType: set.setType,
          )
        : set;

    final offline = _offline;
    if (offline != null && workoutId != null) {
      await offline.updateLocalSet(
        workoutId: workoutId,
        workoutExerciseId: workoutExerciseId,
        set: resolvedSet,
      );
    }

    if (offline != null && workoutId != null && workoutId.isNotEmpty) {
      await offline.runRemoteOrQueue(
        () => _upsertLoggedSet(
          workoutExerciseId: workoutExerciseId,
          set: resolvedSet,
          workoutId: workoutId,
        ),
        fallbackType: SyncOperationType.logSet,
        workoutId: workoutId,
        payload: {
          'workout_exercise_id': workoutExerciseId,
          'set': {
            'id': resolvedSet.id,
            ...resolvedSet.toJson(),
          },
        },
      );
      if (resolvedSet.completed) {
        await _touchLastActivity(workoutId);
      }
      return;
    }

    await _upsertLoggedSet(
      workoutExerciseId: workoutExerciseId,
      set: resolvedSet,
      workoutId: workoutId,
    );
    if (resolvedSet.completed && workoutId != null) {
      await _touchLastActivity(workoutId);
    }
  }

  Future<void> _touchLastActivity(String workoutId) async {
    final ts = SupabaseDateTime.nowUtc.toIso8601String();
    try {
      await _client.from('workouts').update({
        'last_activity_at': ts,
      }).eq('id', workoutId);
    } catch (_) {}
  }

  Future<void> deleteSet(
    String workoutExerciseId,
    String setId, {
    String? workoutId,
  }) async {
    final offline = _offline;
    if (offline != null && workoutId != null) {
      final local = await offline.localWorkout(workoutId);
      if (local != null) {
        final exercises = local.exercises.map((ex) {
          if (ex.id != workoutExerciseId) return ex;
          final sets = ex.sets.where((s) => s.id != setId).toList();
          for (var i = 0; i < sets.length; i++) {
            sets[i] = WorkoutSet(
              id: sets[i].id,
              setNumber: i + 1,
              weight: sets[i].weight,
              reps: sets[i].reps,
              rir: sets[i].rir,
              completed: sets[i].completed,
              restTaken: sets[i].restTaken,
              durationSeconds: sets[i].durationSeconds,
              distanceMeters: sets[i].distanceMeters,
              inclinePercent: sets[i].inclinePercent,
              steps: sets[i].steps,
              loggingType: sets[i].loggingType,
              setType: sets[i].setType,
            );
          }
          return ex.copyWith(sets: sets);
        }).toList();
        await offline.persistActiveWorkout(
          Workout(
            id: local.id,
            userId: local.userId,
            routineId: local.routineId,
            routineName: local.routineName,
            name: local.name,
            startedAt: local.startedAt,
            completedAt: local.completedAt,
            lastActivityAt: local.lastActivityAt,
            durationMinutes: local.durationMinutes,
            activeCaloriesKcal: local.activeCaloriesKcal,
            exercises: exercises,
            notes: local.notes,
            totalVolume: local.totalVolume,
            runnerSurface: local.runnerSurface,
            runnerRoute: local.runnerRoute,
            runnerSplits: local.runnerSplits,
            runnerAvgPaceSecPerKm: local.runnerAvgPaceSecPerKm,
            runnerElevationGainMeters: local.runnerElevationGainMeters,
            runnerElevationLossMeters: local.runnerElevationLossMeters,
          ),
        );
      }
    }

    Future<void> remoteDelete() async {
      await _client.from('workout_sets').delete().eq('id', setId);

      final data = await _client
          .from('workout_sets')
          .select('id')
          .eq('workout_exercise_id', workoutExerciseId)
          .order('set_number', ascending: true);

      final rows = data as List;
      for (var i = 0; i < rows.length; i++) {
        await _client
            .from('workout_sets')
            .update({'set_number': i + 1})
            .eq('id', (rows[i] as Map<String, dynamic>)['id'] as String);
      }
    }

    if (offline != null && workoutId != null) {
      await offline.runRemoteOrQueue(
        remoteDelete,
        fallbackType: SyncOperationType.deleteSet,
        workoutId: workoutId,
        payload: {
          'workout_exercise_id': workoutExerciseId,
          'set_id': setId,
        },
      );
      return;
    }

    await remoteDelete();
  }

  Future<List<PersonalRecord>> getPersonalRecords() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return [];

    final data = await _client
        .from('personal_records')
        .select()
        .eq('user_id', userId)
        .order('achieved_at', ascending: false);

    return (data as List)
        .map((r) => PersonalRecord.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  Future<List<BodyMeasurement>> getBodyMeasurements({String type = 'weight'}) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return [];

    final data = await _client
        .from('body_measurements')
        .select()
        .eq('user_id', userId)
        .eq('type', type)
        .order('measured_at', ascending: false)
        .limit(30);

    return (data as List)
        .map((m) => BodyMeasurement.fromJson(m as Map<String, dynamic>))
        .toList();
  }

  Future<void> addBodyMeasurement(BodyMeasurement measurement) async {
    final userId = SupabaseService.currentUser!.id;
    await _client.from('body_measurements').insert({
      'id': _uuid.v4(),
      'user_id': userId,
      ...measurement.toJson(),
    });
  }

  Future<int> importHistoricalWorkouts(
    List<Workout> workouts, {
    void Function(int done, int total)? onProgress,
  }) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null || workouts.isEmpty) return 0;

    final existingDates = await getCompletedWorkoutTimestamps();
    final existingMinuteKeys = existingDates
        .map((d) {
          final u = d.toUtc();
          return '${u.year}-${u.month}-${u.day}-${u.hour}:${u.minute}';
        })
        .toSet();

    var imported = 0;
    for (var idx = 0; idx < workouts.length; idx++) {
      final w = workouts[idx];
      final completedUtc = (w.completedAt ?? w.startedAt).toUtc();
      final key =
          '${completedUtc.year}-${completedUtc.month}-${completedUtc.day}-${completedUtc.hour}:${completedUtc.minute}';
      if (existingMinuteKeys.contains(key)) {
        onProgress?.call(idx + 1, workouts.length);
        continue;
      }
      existingMinuteKeys.add(key);

      final workoutId = _uuid.v4();
      await _client.from('workouts').insert({
        'id': workoutId,
        'user_id': userId,
        'name': w.name,
        'started_at': w.startedAt.toUtc().toIso8601String(),
        'completed_at': completedUtc.toIso8601String(),
        'duration_minutes': w.durationMinutes,
        'total_volume': w.totalVolume,
        'validation_status': 'valid',
      });

      for (final ex in w.exercises) {
        final weId = _uuid.v4();
        await _client.from('workout_exercises').insert({
          'id': weId,
          'workout_id': workoutId,
          'exercise_id': ex.exerciseId,
          'exercise_name': ex.exerciseName,
          'image_url': ex.imageUrl,
          'order_index': ex.orderIndex,
          'notes': ex.notes,
        });

        if (ex.sets.isNotEmpty) {
          final setRows = ex.sets
              .map(
                (s) => {
                  'id': _uuid.v4(),
                  'workout_exercise_id': weId,
                  ...s.toJson(),
                },
              )
              .toList();
          await _client.from('workout_sets').insert(setRows);
        }
      }

      await _updatePersonalRecords(workoutId);
      imported++;
      onProgress?.call(idx + 1, workouts.length);
    }

    return imported;
  }

  Future<String?> getUserExerciseNote(String exerciseId) async {
    if (exerciseId.isEmpty) return null;
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return null;
    try {
      final notes = await UserExerciseNoteRemote.fetch(
        _client,
        userId: userId,
        exerciseId: exerciseId,
      );
      await _userNotes.write(userId, exerciseId, notes);
      return notes;
    } catch (_) {
      return _userNotes.read(userId, exerciseId);
    }
  }

  Future<void> updateWorkoutExerciseNotes({
    required String workoutExerciseId,
    required String? notes,
    String? workoutId,
    String? exerciseId,
  }) async {
    final value = UserExerciseNoteText.clean(notes);
    final catalogId = exerciseId?.trim() ?? '';
    final userId = SupabaseService.currentUser?.id;
    if (userId != null && catalogId.isNotEmpty) {
      await _userNotes.write(userId, catalogId, value);
    }
    final offline = _offline;
    if (offline != null && workoutId != null && workoutId.isNotEmpty) {
      await offline.updateLocalExerciseNotes(
        workoutId: workoutId,
        workoutExerciseId: workoutExerciseId,
        notes: value,
      );
      await offline.runRemoteOrQueue(
        () async {
          await _pushUserExerciseNote(catalogId, value);
          await _client.from('workout_exercises').update({
            'notes': value,
          }).eq('id', workoutExerciseId);
        },
        fallbackType: SyncOperationType.updateExerciseNotes,
        workoutId: workoutId,
        payload: {
          'workout_exercise_id': workoutExerciseId,
          if (catalogId.isNotEmpty) 'exercise_id': catalogId,
          'notes': value,
        },
      );
      return;
    }

    await _pushUserExerciseNote(catalogId, value);
    await _client.from('workout_exercises').update({
      'notes': value,
    }).eq('id', workoutExerciseId);
  }

  Future<void> _pushUserExerciseNote(String exerciseId, String? notes) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null || exerciseId.isEmpty) return;
    await UserExerciseNoteRemote.push(
      _client,
      userId: userId,
      exerciseId: exerciseId,
      notes: notes,
    );
  }

  Future<void> _pushStoredExerciseNotes(String workoutId) async {
    final offline = _offline;
    if (offline == null) return;
    final local = await offline.localWorkout(workoutId);
    if (local == null) return;
    for (final exercise in local.exercises) {
      final cleaned = UserExerciseNoteText.clean(exercise.notes);
      await _pushUserExerciseNote(exercise.exerciseId, cleaned);
      await _client.from('workout_exercises').update({
        'notes': cleaned,
      }).eq('id', exercise.id);
    }
  }

  /// Si el servidor todavía no tiene la nota, conserva la copia local.
  Workout _keepUnsyncedExerciseNotes(Workout? local, Workout remote) {
    if (local == null) return remote;
    final localNotes = <String, String>{};
    for (final exercise in local.exercises) {
      final note = exercise.notes?.trim();
      if (note == null || note.isEmpty) continue;
      localNotes[exercise.id] = note;
    }
    if (localNotes.isEmpty) return remote;

    final exercises = remote.exercises.map((exercise) {
      final kept = localNotes[exercise.id];
      if (kept == null) return exercise;
      final remoteNote = exercise.notes?.trim();
      if (remoteNote != null && remoteNote.isNotEmpty) return exercise;
      return exercise.copyWith(notes: kept);
    }).toList();
    return Workout(
      id: remote.id,
      userId: remote.userId,
      routineId: remote.routineId,
      routineName: remote.routineName,
      name: remote.name,
      startedAt: remote.startedAt,
      completedAt: remote.completedAt,
      lastActivityAt: remote.lastActivityAt,
      durationMinutes: remote.durationMinutes,
      activeCaloriesKcal: remote.activeCaloriesKcal,
      exercises: exercises,
      notes: remote.notes,
      totalVolume: remote.totalVolume,
      runnerSurface: remote.runnerSurface,
      runnerRoute: remote.runnerRoute,
      runnerSplits: remote.runnerSplits,
      runnerAvgPaceSecPerKm: remote.runnerAvgPaceSecPerKm,
      runnerElevationGainMeters: remote.runnerElevationGainMeters,
      runnerElevationLossMeters: remote.runnerElevationLossMeters,
      hyroxValidationStatus: remote.hyroxValidationStatus,
      hyroxValidationReasons: remote.hyroxValidationReasons,
      validationStatus: remote.validationStatus,
      validationReasons: remote.validationReasons,
      finishPhotoPath: remote.finishPhotoPath,
    );
  }

  Map<String, double> calculateMuscleRecovery(
    List<Workout> recentWorkouts, {
    List<Exercise>? catalog,
  }) {
    final recovery = <String, double>{};
    final now = DateTime.now();

    for (final muscle in AppConstants.muscleGroups) {
      if (muscle == 'Cardio') continue;
      recovery[muscle] = 100.0;
    }

    for (final workout in recentWorkouts.where((w) => w.completedAt != null)) {
      final hoursSince = now.difference(workout.completedAt!).inMinutes / 60.0;

      // Sesiones Runner o con ruta impactan piernas y glúteos proporcionalmente.
      if (workout.runnerSurface != null && workout.durationMinutes >= 10) {
        final runHours = _recoveryHours('Piernas');
        final runTimeRec = (hoursSince / runHours * 100).clamp(0.0, 100.0);
        final runFatigue = (workout.durationMinutes.clamp(10, 75) / 75.0) * 0.55;
        for (final m in const ['Piernas', 'Glúteos']) {
          final rec = runTimeRec + (100 - runTimeRec) * (1 - runFatigue);
          recovery[m] = recovery[m]!.clamp(0.0, rec);
        }
      }

      for (final ex in workout.exercises) {
        final effectiveSets = ex.sets
            .where((s) => s.completed && !s.isWarmup)
            .toList();
        if (effectiveSets.isEmpty) continue;

        final impacts = MuscleInference.resolveImpacts(
          exerciseName: ex.exerciseName,
          exerciseId: ex.exerciseId,
          catalog: catalog,
        );
        if (impacts.isEmpty) continue;

        // Pondera esfuerzo real según RIR y tipo de serie (fallo/dropset pesan más).
        var weightedSetUnits = 0.0;
        for (final s in effectiveSets) {
          var mult = 1.0;
          if (s.setType == WorkoutSetType.failure || s.rir == 0) {
            mult = 1.18;
          } else if (s.setType == WorkoutSetType.dropset) {
            mult = 1.12;
          } else if (s.rir != null && s.rir! >= 3) {
            mult = 0.85;
          }
          weightedSetUnits += mult;
        }

        final fatigueDepth =
            (0.45 + (weightedSetUnits.clamp(1.0, 7.0) / 7.0) * 0.55)
                .clamp(0.45, 1.0);

        for (final entry in impacts.entries) {
          if (entry.value < MuscleInference.minVisibleImpact) continue;
          final muscle = entry.key;
          if (!recovery.containsKey(muscle)) continue;

          final recoveryHours = _recoveryHours(muscle);
          final timeRecovery =
              (hoursSince / recoveryHours * 100).clamp(0.0, 100.0);
          final effectiveFatigue = (fatigueDepth * entry.value).clamp(0.0, 1.0);
          final muscleRecovery =
              timeRecovery + (100 - timeRecovery) * (1 - effectiveFatigue);

          recovery[muscle] = recovery[muscle]!.clamp(0.0, muscleRecovery);
        }
      }
    }

    return recovery;
  }

  double _recoveryHours(String muscle) {
    return AppConstants.muscleRecoveryHours[muscle]?.toDouble() ?? 48.0;
  }
}
