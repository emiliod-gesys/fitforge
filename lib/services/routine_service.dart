import 'package:uuid/uuid.dart';
import '../core/errors/routine_limit_exception.dart';
import '../core/subscription/subscription_features.dart';
import '../core/workout/routine_group_layout.dart';
import '../models/profile.dart';
import '../models/routine.dart';
import '../models/routine_group.dart';
import '../core/utils/connection_error.dart';
import 'offline/connectivity_service.dart';
import 'offline/routine_cache_store.dart';
import 'supabase_service.dart';

/// Id de fila en Postgres. Un borrador del Coach (`draft-0-ff_...`) no es UUID.
String routineExerciseRowId(String id, {String Function()? create}) {
  if (Uuid.isValidUUID(fromString: id)) return id;
  return (create ?? const Uuid().v4)();
}

class RoutineService {
  final _client = SupabaseService.client;
  final _uuid = const Uuid();
  final RoutineCacheStore? _routineCache;
  final ConnectivityService? _connectivity;

  RoutineService({
    RoutineCacheStore? routineCache,
    ConnectivityService? connectivity,
  })  : _routineCache = routineCache,
        _connectivity = connectivity;

  static const maxFavoriteRoutines = 5;
  static const maxRoutineGroups = 20;

  Future<List<Routine>> getRoutines() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return [];
    return getRoutinesForUser(userId);
  }

  Future<List<Routine>> getRoutinesForUser(String userId) async {
    if (_connectivity?.isOnline == false && _routineCache != null) {
      final cached = await _routineCache!.loadAll(userId);
      if (cached.isNotEmpty) return cached;
    }

    try {
      if (_isStudentRoutine(userId)) {
        final data = await _client.rpc(
          'get_student_routines',
          params: {'p_student_id': userId},
        );
        final routines = _routinesFromRpcList(data);
        await _routineCache?.saveAll(userId, routines);
        return routines;
      }

      final routinesData = await _client
          .from('routines')
          .select()
          .eq('user_id', userId)
          .order('updated_at', ascending: false);

      final routines = <Routine>[];
      for (final r in routinesData as List) {
        routines.add(await _routineFromRow(r as Map<String, dynamic>));
      }
      await _routineCache?.saveAll(userId, routines);
      return routines;
    } catch (e) {
      if (_routineCache != null) {
        try {
          final cached = await _routineCache!.loadAll(userId);
          if (cached.isNotEmpty) return cached;
        } catch (_) {}
      }
      if (isConnectionError(e)) return [];
      rethrow;
    }
  }

  Future<List<Routine>> getFavoriteRoutinesForUser(String userId) async {
    final routinesData = await _client
        .from('routines')
        .select()
        .eq('user_id', userId)
        .eq('is_favorite', true)
        .order('favorite_order', ascending: true)
        .order('updated_at', ascending: false);

    final routines = <Routine>[];
    for (final r in routinesData as List) {
      routines.add(await _routineFromRow(r as Map<String, dynamic>));
    }
    return routines;
  }

  Future<void> setRoutineFavorite(String routineId, bool favorite) async {
    await _client.rpc(
      'set_routine_favorite',
      params: {
        'p_routine_id': routineId,
        'p_favorite': favorite,
      },
    );
  }

  Future<int> countRoutinesForUser(String userId) async {
    final data = await _client
        .from('routines')
        .select('id')
        .eq('user_id', userId)
        .eq('is_hyrox_system', false)
        .eq('is_runner_system', false);
    return (data as List).length;
  }

  Future<List<Routine>> getRunnerSystemRoutines(String userId) async {
    final routinesData = await _client
        .from('routines')
        .select()
        .eq('user_id', userId)
        .eq('is_runner_system', true)
        .order('runner_type', ascending: true);

    final routines = <Routine>[];
    for (final r in routinesData as List) {
      routines.add(await _routineFromRow(r as Map<String, dynamic>));
    }
    return routines;
  }

  /// Crea rutina sistema Runner sin consumir el cupo de rutinas guardadas.
  Future<Routine> createRunnerSystemRoutine(Routine routine) async {
    final userId = SupabaseService.currentUser!.id;
    final routineId = routine.id.isEmpty ? _uuid.v4() : routine.id;
    final description = routine.description?.trim();
    final now = DateTime.now().toUtc().toIso8601String();

    await _client.from('routines').insert({
      'id': routineId,
      'user_id': userId,
      'name': routine.name,
      'description': description == null || description.isEmpty ? null : description,
      'target_muscles': routine.targetMuscles,
      'is_ai_generated': false,
      'is_runner_system': true,
      'runner_type': routine.runnerType?.code,
      'updated_at': now,
    });

    if (routine.exercises.isNotEmpty) {
      await _client.from('routine_exercises').insert(
        routine.exercises
            .map(
              (ex) => {
                ...ex.toJson(),
                'routine_id': routineId,
                'id': routineExerciseRowId(ex.id, create: _uuid.v4),
              },
            )
            .toList(),
      );
    }

    return Routine(
      id: routineId,
      userId: userId,
      name: routine.name,
      description: routine.description,
      targetMuscles: routine.targetMuscles,
      exercises: routine.exercises,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isAiGenerated: false,
      isRunnerSystem: true,
      runnerType: routine.runnerType,
    );
  }

  Future<List<Routine>> getHyroxSystemRoutines(String userId) async {
    final routinesData = await _client
        .from('routines')
        .select()
        .eq('user_id', userId)
        .eq('is_hyrox_system', true)
        .order('hyrox_level', ascending: true);

    final routines = <Routine>[];
    for (final r in routinesData as List) {
      routines.add(await _routineFromRow(r as Map<String, dynamic>));
    }
    return routines;
  }

  /// Crea rutina sistema Hyrox sin consumir el cupo de rutinas guardadas.
  Future<Routine> createHyroxSystemRoutine(Routine routine) async {
    final userId = SupabaseService.currentUser!.id;
    final routineId = routine.id.isEmpty ? _uuid.v4() : routine.id;
    final description = routine.description?.trim();
    final now = DateTime.now().toUtc().toIso8601String();

    await _client.from('routines').insert({
      'id': routineId,
      'user_id': userId,
      'name': routine.name,
      'description': description == null || description.isEmpty ? null : description,
      'target_muscles': routine.targetMuscles,
      'is_ai_generated': false,
      'is_hyrox_system': true,
      'hyrox_level': routine.hyroxLevel?.code,
      'updated_at': now,
    });

    if (routine.exercises.isNotEmpty) {
      await _client.from('routine_exercises').insert(
        routine.exercises
            .map(
              (ex) => {
                ...ex.toJson(),
                'routine_id': routineId,
                'id': routineExerciseRowId(ex.id, create: _uuid.v4),
              },
            )
            .toList(),
      );
    }

    return Routine(
      id: routineId,
      userId: userId,
      name: routine.name,
      description: routine.description,
      targetMuscles: routine.targetMuscles,
      exercises: routine.exercises,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isAiGenerated: false,
      isHyroxSystem: true,
      hyroxLevel: routine.hyroxLevel,
    );
  }

  Future<SubscriptionTier> _subscriptionTierForUser(String userId) async {
    final row = await _client
        .from('profiles')
        .select('subscription_tier')
        .eq('id', userId)
        .maybeSingle();
    return SubscriptionTier.fromCode(row?['subscription_tier'] as String?);
  }

  Future<void> assertCanCreateRoutine(String userId) async {
    final tier = await _subscriptionTierForUser(userId);
    final count = await countRoutinesForUser(userId);
    if (count >= tier.maxSavedRoutines) {
      throw RoutineLimitReachedException(limit: tier.maxSavedRoutines, tier: tier);
    }
  }

  Future<Routine> copyRoutineToCurrentUser(Routine source) async {
    return createRoutine(source.copyForCurrentUser());
  }

  Future<Routine?> getRoutineById(String routineId, {String? forStudentId}) async {
    if (_isStudentRoutine(forStudentId)) {
      final data = await _client.rpc(
        'get_student_routine',
        params: {'p_routine_id': routineId},
      );
      if (data == null) return null;
      return _routineFromRpcMap(Map<String, dynamic>.from(data as Map));
    }

    final row = await _client.from('routines').select().eq('id', routineId).maybeSingle();
    if (row == null) return null;
    return _routineFromRow(Map<String, dynamic>.from(row));
  }

  List<Routine> _routinesFromRpcList(dynamic data) {
    if (data == null) return [];
    final list = data as List;
    return list
        .map((item) => _routineFromRpcMap(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Routine _routineFromRpcMap(Map<String, dynamic> map) {
    final mapCopy = Map<String, dynamic>.from(map);
    final exercisesRaw = mapCopy.remove('exercises');
    final exercises = <RoutineExercise>[];
    if (exercisesRaw is List) {
      for (final item in exercisesRaw) {
        exercises.add(RoutineExercise.fromJson(Map<String, dynamic>.from(item as Map)));
      }
    }
    return Routine.fromJson(mapCopy, exercises: exercises);
  }

  Future<Routine> _routineFromRow(Map<String, dynamic> row) async {
    final routineId = row['id'] as String;
    final exercisesData = await _client
        .from('routine_exercises')
        .select()
        .eq('routine_id', routineId)
        .order('order_index', ascending: true);

    final exercises = (exercisesData as List)
        .map((e) => RoutineExercise.fromJson(e as Map<String, dynamic>))
        .toList();

    return Routine.fromJson(row, exercises: exercises);
  }

  bool _isStudentRoutine(String? forUserId) {
    final currentId = SupabaseService.currentUser?.id;
    return forUserId != null && forUserId.isNotEmpty && forUserId != currentId;
  }

  Map<String, dynamic> _exerciseToRpcJson(RoutineExercise ex) => {
        'id': routineExerciseRowId(ex.id) == ex.id ? ex.id : null,
        'exercise_id': ex.exerciseId,
        'exercise_name': ex.exerciseName,
        'order_index': ex.orderIndex,
        'target_sets': ex.targetSets,
        'target_reps': ex.targetReps,
        if (ex.targetWeight != null) 'target_weight': ex.targetWeight,
        'rest_seconds': ex.restSeconds,
        if (ex.imageUrl != null) 'image_url': ex.imageUrl,
        'logging_type': ex.loggingType.toJson(),
        if (ex.targetDurationSeconds != null) 'target_duration_seconds': ex.targetDurationSeconds,
        if (ex.targetDistanceMeters != null) 'target_distance_meters': ex.targetDistanceMeters,
        if (ex.targetInclinePercent != null) 'target_incline_percent': ex.targetInclinePercent,
        if (ex.targetSteps != null) 'target_steps': ex.targetSteps,
        if (ex.perArmWeight != null) 'per_arm_weight': ex.perArmWeight,
        if (ex.targetSetDetails.isNotEmpty)
          'target_set_details': ex.targetSetDetails.map((s) => s.toJson()).toList(),
      };

  Future<String> _saveStudentRoutineViaRpc({
    required String studentId,
    required Routine routine,
    String? routineId,
  }) async {
    final payload = <String, dynamic>{
      'student_id': studentId,
      'name': routine.name,
      'description': routine.description,
      'target_muscles': routine.targetMuscles,
      'is_ai_generated': routine.isAiGenerated,
      'exercises': routine.exercises.map(_exerciseToRpcJson).toList(),
      if (routineId != null && routineId.isNotEmpty) 'routine_id': routineId,
    };

    final id = await _client.rpc(
      'save_student_routine',
      params: {'p_payload': payload},
    );
    return id as String;
  }

  Future<Routine> createRoutine(Routine routine, {String? forUserId}) async {
    if (_isStudentRoutine(forUserId)) {
      await assertCanCreateRoutine(forUserId!);
      final routineId = await _saveStudentRoutineViaRpc(
        studentId: forUserId!,
        routine: routine,
      );
      final saved = await getRoutineById(routineId, forStudentId: forUserId);
      return saved ??
          Routine(
            id: routineId,
            userId: forUserId,
            name: routine.name,
            description: routine.description,
            targetMuscles: routine.targetMuscles,
            exercises: routine.exercises,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            isAiGenerated: routine.isAiGenerated,
          );
    }

    final userId = SupabaseService.currentUser!.id;
    await assertCanCreateRoutine(userId);
    final routineId = routine.id.isEmpty ? _uuid.v4() : routine.id;
    final description = routine.description?.trim();
    final now = DateTime.now().toUtc().toIso8601String();

    await _client.from('routines').insert({
      'id': routineId,
      'user_id': userId,
      'name': routine.name,
      'description': description == null || description.isEmpty ? null : description,
      'target_muscles': routine.targetMuscles,
      'is_ai_generated': routine.isAiGenerated,
      if (routine.isWeeklyPlan) 'is_weekly_plan': true,
      if (routine.groupId != null) 'group_id': routine.groupId,
      'updated_at': now,
    });

    if (routine.exercises.isNotEmpty) {
      try {
        await _client.from('routine_exercises').insert(
          routine.exercises
              .map(
                (ex) => {
                  ...ex.toJson(),
                  'routine_id': routineId,
                  'id': routineExerciseRowId(ex.id, create: _uuid.v4),
                },
              )
              .toList(),
        );
      } catch (_) {
        await _client.from('routines').delete().eq('id', routineId);
        rethrow;
      }
    }

    return Routine(
      id: routineId,
      userId: userId,
      name: routine.name,
      description: routine.description,
      targetMuscles: routine.targetMuscles,
      exercises: routine.exercises,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isAiGenerated: routine.isAiGenerated,
      isWeeklyPlan: routine.isWeeklyPlan,
      groupId: routine.groupId,
    );
  }

  Future<void> updateRoutine(Routine routine, {String? forStudentId}) async {
    if (_isStudentRoutine(forStudentId)) {
      await _saveStudentRoutineViaRpc(
        studentId: forStudentId!,
        routine: routine,
        routineId: routine.id,
      );
      return;
    }

    final description = routine.description?.trim();
    await _client.from('routines').update({
      'name': routine.name,
      'description': description == null || description.isEmpty ? null : description,
      'target_muscles': routine.targetMuscles,
      'is_ai_generated': routine.isAiGenerated,
      if (routine.isHyroxSystem) 'is_hyrox_system': true,
      if (routine.hyroxLevel != null) 'hyrox_level': routine.hyroxLevel!.code,
      if (routine.isRunnerSystem) 'is_runner_system': true,
      if (routine.runnerType != null) 'runner_type': routine.runnerType!.code,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', routine.id);

    await _client.from('routine_exercises').delete().eq('routine_id', routine.id);

    if (routine.exercises.isEmpty) return;

    await _client.from('routine_exercises').insert(
      routine.exercises
          .map(
            (ex) => {
              ...ex.toJson(),
              'routine_id': routine.id,
              'id': routineExerciseRowId(ex.id, create: _uuid.v4),
            },
          )
          .toList(),
    );
  }

  Future<void> deleteRoutine(String id, {String? forStudentId}) async {
    if (_isStudentRoutine(forStudentId)) {
      await _client.rpc('delete_student_routine', params: {'p_routine_id': id});
      return;
    }

    await _client.from('routine_exercises').delete().eq('routine_id', id);
    await _client.from('routines').delete().eq('id', id);
  }

  Future<List<RoutineGroup>> getRoutineGroups() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return [];
    if (_connectivity?.isOnline == false) return [];

    try {
      final data = await _client
          .from('routine_groups')
          .select()
          .eq('user_id', userId)
          .order('sort_order', ascending: true)
          .order('created_at', ascending: true);
      return (data as List)
          .map((row) => RoutineGroup.fromJson(Map<String, dynamic>.from(row as Map)))
          .toList();
    } catch (e) {
      if (isConnectionError(e)) return [];
      rethrow;
    }
  }

  Future<RoutineGroup> createRoutineGroup(String name) async {
    final userId = SupabaseService.currentUser!.id;
    final trimmed = name.trim();
    final existing = await getRoutineGroups();
    if (existing.length >= maxRoutineGroups) {
      throw StateError('routine_group_limit');
    }
    final nextOrder = existing.isEmpty
        ? 0
        : existing.map((group) => group.sortOrder).reduce((a, b) => a > b ? a : b) + 1;
    final row = await _client
        .from('routine_groups')
        .insert({
          'user_id': userId,
          'name': trimmed,
          'sort_order': nextOrder,
        })
        .select()
        .single();
    return RoutineGroup.fromJson(Map<String, dynamic>.from(row));
  }

  Future<RoutineGroup> createRoutineGroupWithAvailableName(String baseName) async {
    final existing = await getRoutineGroups();
    return createRoutineGroup(
      nextAvailableGroupName(baseName, existing.map((group) => group.name)),
    );
  }

  Future<void> deleteRoutineGroupsIfEmpty(Iterable<String> groupIds) async {
    final ids = groupIds.where((id) => id.isNotEmpty).toSet();
    if (ids.isEmpty) return;
    final routines = await getRoutines();
    final used = routines.map((routine) => routine.groupId).whereType<String>().toSet();
    for (final id in ids) {
      if (!used.contains(id)) {
        await deleteRoutineGroup(id);
      }
    }
  }

  Future<void> renameRoutineGroup(String groupId, String name) async {
    await _client.from('routine_groups').update({
      'name': name.trim(),
    }).eq('id', groupId);
  }

  Future<void> deleteRoutineGroup(String groupId) async {
    final routines = await getRoutines();
    for (final routine in routines.where((item) => item.groupId == groupId)) {
      await deleteRoutine(routine.id);
    }
    await _client.from('routine_groups').delete().eq('id', groupId);
  }

  Future<void> setRoutineGroup(String routineId, String? groupId) async {
    await _client.from('routines').update({
      'group_id': groupId,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', routineId);
  }
}
