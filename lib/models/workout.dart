import '../core/hyrox/hyrox_validation.dart';
import '../core/workout/workout_validation.dart';
import '../core/runner/runner_models.dart';
import '../core/runner/runner_standards.dart';
import '../core/utils/supabase_datetime.dart';
import '../core/utils/exercise_load.dart';
import '../core/utils/exercise_logging_resolver.dart';
import 'exercise.dart';
import 'exercise_logging.dart';

enum WorkoutSetType {
  normal('normal'),
  warmup('warmup'),
  dropset('dropset'),
  failure('failure');

  const WorkoutSetType(this.code);
  final String code;

  static WorkoutSetType fromJson(String? raw) {
    for (final value in values) {
      if (value.code == raw) return value;
    }
    return WorkoutSetType.normal;
  }

  WorkoutSetType next() {
    return switch (this) {
      WorkoutSetType.normal => WorkoutSetType.warmup,
      WorkoutSetType.warmup => WorkoutSetType.dropset,
      WorkoutSetType.dropset => WorkoutSetType.failure,
      WorkoutSetType.failure => WorkoutSetType.normal,
    };
  }
}

class WorkoutSet {
  final String id;
  final int setNumber;
  final double? weight;
  final int reps;
  final int? rir;
  final bool completed;
  final Duration? restTaken;
  final int? durationSeconds;
  final double? distanceMeters;
  final double? inclinePercent;
  final double? powerWatts;
  final int? steps;
  final ExerciseLoggingType loggingType;
  final WorkoutSetType setType;

  const WorkoutSet({
    required this.id,
    required this.setNumber,
    this.weight,
    this.reps = 0,
    this.rir,
    this.completed = false,
    this.restTaken,
    this.durationSeconds,
    this.distanceMeters,
    this.inclinePercent,
    double? powerWatts,
    this.steps,
    this.loggingType = ExerciseLoggingType.strength,
    this.setType = WorkoutSetType.normal,
  }) : powerWatts = loggingType == ExerciseLoggingType.cardio &&
                powerWatts != null &&
                powerWatts >= 1 &&
                powerWatts <= 2500
            ? powerWatts
            : null;

  bool get isCardio => loggingType == ExerciseLoggingType.cardio;
  bool get isWarmup => setType == WorkoutSetType.warmup;

  factory WorkoutSet.fromJson(Map<String, dynamic> json) {
    return WorkoutSet(
      id: json['id'] as String,
      setNumber: json['set_number'] as int? ?? 1,
      weight: (json['weight'] as num?)?.toDouble(),
      reps: json['reps'] as int? ?? 0,
      rir: json['rir'] as int?,
      completed: json['completed'] as bool? ?? false,
      restTaken: json['rest_seconds'] != null
          ? Duration(seconds: json['rest_seconds'] as int)
          : null,
      durationSeconds: json['duration_seconds'] as int?,
      distanceMeters: (json['distance_meters'] as num?)?.toDouble(),
      inclinePercent: (json['incline_percent'] as num?)?.toDouble(),
      powerWatts: (json['power_watts'] as num?)?.toDouble(),
      steps: json['steps'] as int?,
      loggingType: ExerciseLoggingType.fromJson(json['logging_type'] as String?),
      setType: WorkoutSetType.fromJson(json['set_type'] as String?),
    );
  }

  Map<String, dynamic> toJson() => {
        'set_number': setNumber,
        'weight': weight,
        'reps': reps,
        'rir': rir,
        'completed': completed,
        'rest_seconds': restTaken?.inSeconds,
        if (durationSeconds != null) 'duration_seconds': durationSeconds,
        if (distanceMeters != null) 'distance_meters': distanceMeters,
        if (inclinePercent != null) 'incline_percent': inclinePercent,
        // Un null explícito borra los vatios al editar una serie ya subida.
        if (isCardio) 'power_watts': powerWatts,
        if (steps != null) 'steps': steps,
        'logging_type': loggingType.toJson(),
        'set_type': setType.code,
      };

  WorkoutSet copyWith({
    String? id,
    int? setNumber,
    double? weight,
    int? reps,
    int? rir,
    bool? completed,
    Duration? restTaken,
    int? durationSeconds,
    double? distanceMeters,
    double? inclinePercent,
    double? powerWatts,
    bool clearPowerWatts = false,
    int? steps,
    ExerciseLoggingType? loggingType,
    WorkoutSetType? setType,
  }) {
    return WorkoutSet(
      id: id ?? this.id,
      setNumber: setNumber ?? this.setNumber,
      weight: weight ?? this.weight,
      reps: reps ?? this.reps,
      rir: rir ?? this.rir,
      completed: completed ?? this.completed,
      restTaken: restTaken ?? this.restTaken,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      inclinePercent: inclinePercent ?? this.inclinePercent,
      powerWatts: clearPowerWatts ? null : (powerWatts ?? this.powerWatts),
      steps: steps ?? this.steps,
      loggingType: loggingType ?? this.loggingType,
      setType: setType ?? this.setType,
    );
  }
}

class WorkoutExercise {
  final String id;
  final String exerciseId;
  final String exerciseName;
  final String? imageUrl;
  final int orderIndex;
  final List<WorkoutSet> sets;
  final String? notes;
  final String? supersetGroupId;
  final int? supersetSlot;

  const WorkoutExercise({
    required this.id,
    required this.exerciseId,
    required this.exerciseName,
    this.imageUrl,
    required this.orderIndex,
    this.sets = const [],
    this.notes,
    this.supersetGroupId,
    this.supersetSlot,
  });

  factory WorkoutExercise.fromJson(Map<String, dynamic> json, {List<WorkoutSet>? sets}) {
    return WorkoutExercise(
      id: json['id'] as String,
      exerciseId: json['exercise_id'] as String,
      exerciseName: json['exercise_name'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
      orderIndex: json['order_index'] as int? ?? 0,
      sets: sets ?? [],
      notes: json['notes'] as String?,
      supersetGroupId: json['superset_group_id'] as String?,
      supersetSlot: (json['superset_slot'] as num?)?.toInt(),
    );
  }

  WorkoutExercise copyWith({
    String? id,
    String? exerciseId,
    String? exerciseName,
    String? imageUrl,
    int? orderIndex,
    List<WorkoutSet>? sets,
    String? notes,
    String? supersetGroupId,
    int? supersetSlot,
    bool clearSuperset = false,
    bool clearNotes = false,
  }) {
    return WorkoutExercise(
      id: id ?? this.id,
      exerciseId: exerciseId ?? this.exerciseId,
      exerciseName: exerciseName ?? this.exerciseName,
      imageUrl: imageUrl ?? this.imageUrl,
      orderIndex: orderIndex ?? this.orderIndex,
      sets: sets ?? this.sets,
      notes: clearNotes ? null : (notes ?? this.notes),
      supersetGroupId: clearSuperset ? null : (supersetGroupId ?? this.supersetGroupId),
      supersetSlot: clearSuperset ? null : (supersetSlot ?? this.supersetSlot),
    );
  }

  /// Bici y elíptica comparten métricas; la dificultad no identifica la máquina.
  bool supportsPowerWatts(Iterable<Exercise> catalog) {
    final entry = ExerciseLoggingResolver.findInCatalog(exerciseId, catalog) ??
        ExerciseLoggingResolver.findByName(exerciseName, catalog);
    if (entry != null && !entry.isCardio) return false;

    bool bikeName(String name) {
      final normalized = CardioNameMatcher.normalize(name);
      if (CardioNameMatcher.isClearlyStrength(normalized) ||
          normalized.contains('crunch') ||
          normalized.contains('abdominal')) {
        return false;
      }
      return ExerciseLoggingResolver.inferPresetFromName(normalized) ==
              CardioPreset.bike ||
          normalized.contains('ciclismo') ||
          normalized.contains('bicycle');
    }

    return bikeName(exerciseName) ||
        (entry != null && (bikeName(entry.name) || entry.aliases.any(bikeName))) ||
        (exerciseId.startsWith('ff_cardio_') && bikeName(exerciseId));
  }

  double totalVolume({bool? perArmWeight, bool? unilateral, ExerciseLoadMode? loadMode}) => sets
      .where((s) => s.completed)
      .fold(
        0.0,
        (sum, s) => sum +
            ExerciseLoad.setVolumeKg(
              s,
              exerciseName: exerciseName,
              perArmWeight: perArmWeight,
              unilateral: unilateral,
              loadMode: loadMode,
            ),
      );
}

class Workout {
  final String id;
  final String userId;
  final String? routineId;
  final String? routineName;
  final String name;
  final DateTime startedAt;
  final DateTime? completedAt;
  final DateTime? lastActivityAt;
  final int durationMinutes;
  final int? activeCaloriesKcal;
  final int? calorieConfidencePct;
  final List<WorkoutExercise> exercises;
  final String? notes;
  final double totalVolume;
  final RunningSurface? runnerSurface;
  final List<RunnerRoutePoint> runnerRoute;
  final List<RunnerKmSplit> runnerSplits;
  final double? runnerAvgPaceSecPerKm;
  final double? runnerElevationGainMeters;
  final double? runnerElevationLossMeters;
  final HyroxValidationStatus? hyroxValidationStatus;
  final List<String> hyroxValidationReasons;
  final WorkoutValidationStatus? validationStatus;
  final List<String> validationReasons;
  final String? finishPhotoPath;

  const Workout({
    required this.id,
    required this.userId,
    this.routineId,
    this.routineName,
    required this.name,
    required this.startedAt,
    this.completedAt,
    this.lastActivityAt,
    this.durationMinutes = 0,
    this.activeCaloriesKcal,
    int? calorieConfidencePct,
    this.exercises = const [],
    this.notes,
    this.totalVolume = 0,
    this.runnerSurface,
    this.runnerRoute = const [],
    this.runnerSplits = const [],
    this.runnerAvgPaceSecPerKm,
    this.runnerElevationGainMeters,
    this.runnerElevationLossMeters,
    this.hyroxValidationStatus,
    this.hyroxValidationReasons = const [],
    this.validationStatus,
    this.validationReasons = const [],
    this.finishPhotoPath,
  }) : calorieConfidencePct = calorieConfidencePct != null &&
                calorieConfidencePct >= 0 &&
                calorieConfidencePct <= 100
            ? calorieConfidencePct
            : null;

  factory Workout.fromJson(Map<String, dynamic> json, {List<WorkoutExercise>? exercises}) {
    final routeRaw = json['runner_route'] as List? ?? [];
    final splitsRaw = json['runner_splits'] as List? ?? [];
    return Workout(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      routineId: json['routine_id'] as String?,
      routineName: json['routine_name'] as String?,
      name: json['name'] as String? ?? 'Entrenamiento',
      startedAt: SupabaseDateTime.parse(json['started_at'] as String),
      completedAt: json['completed_at'] != null
          ? SupabaseDateTime.parse(json['completed_at'] as String)
          : null,
      lastActivityAt: json['last_activity_at'] != null
          ? SupabaseDateTime.parse(json['last_activity_at'] as String)
          : null,
      durationMinutes: json['duration_minutes'] as int? ?? 0,
      activeCaloriesKcal: json['active_calories_kcal'] as int?,
      calorieConfidencePct: json['calorie_confidence_pct'] as int?,
      exercises: exercises ?? [],
      notes: json['notes'] as String?,
      totalVolume: (json['total_volume'] as num?)?.toDouble() ?? 0,
      runnerSurface: RunningSurface.fromCode(json['runner_surface'] as String?),
      runnerRoute: routeRaw
          .map((e) => RunnerRoutePoint.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      runnerSplits: splitsRaw
          .map((e) => RunnerKmSplit.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      runnerAvgPaceSecPerKm: (json['runner_avg_pace_sec_per_km'] as num?)?.toDouble(),
      runnerElevationGainMeters: (json['runner_elevation_gain_m'] as num?)?.toDouble(),
      runnerElevationLossMeters: (json['runner_elevation_loss_m'] as num?)?.toDouble(),
      hyroxValidationStatus:
          HyroxValidationStatus.fromCode(json['hyrox_validation_status'] as String?),
      hyroxValidationReasons: _parseReasons(json['hyrox_validation_reasons']),
      validationStatus:
          WorkoutValidationStatus.fromCode(json['validation_status'] as String?),
      validationReasons: _parseReasons(json['validation_reasons']),
      finishPhotoPath: json['finish_photo_path'] as String?,
    );
  }

  static List<String> _parseReasons(dynamic raw) {
    if (raw is! List) return const [];
    return raw.map((e) => e.toString()).toList();
  }

  bool get isActive => completedAt == null;

  Map<String, double> wattsBySetId(Iterable<Exercise> catalog) => {
        for (final exercise in exercises)
          if (exercise.sets.any((set) => set.powerWatts != null) &&
              exercise.supportsPowerWatts(catalog))
            for (final set in exercise.sets)
              if (set.powerWatts case final watts?) set.id: watts,
      };

  Workout copyWith({
    String? id,
    DateTime? startedAt,
    DateTime? completedAt,
    DateTime? lastActivityAt,
    int? durationMinutes,
    int? activeCaloriesKcal,
    int? calorieConfidencePct,
    List<WorkoutExercise>? exercises,
    double? totalVolume,
    RunningSurface? runnerSurface,
    List<RunnerRoutePoint>? runnerRoute,
    List<RunnerKmSplit>? runnerSplits,
    double? runnerAvgPaceSecPerKm,
    double? runnerElevationGainMeters,
    double? runnerElevationLossMeters,
  }) {
    return Workout(
      id: id ?? this.id,
      userId: userId,
      routineId: routineId,
      routineName: routineName,
      name: name,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      lastActivityAt: lastActivityAt ?? this.lastActivityAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      activeCaloriesKcal: activeCaloriesKcal ?? this.activeCaloriesKcal,
      calorieConfidencePct: calorieConfidencePct ?? this.calorieConfidencePct,
      exercises: exercises ?? this.exercises,
      notes: notes,
      totalVolume: totalVolume ?? this.totalVolume,
      runnerSurface: runnerSurface ?? this.runnerSurface,
      runnerRoute: runnerRoute ?? this.runnerRoute,
      runnerSplits: runnerSplits ?? this.runnerSplits,
      runnerAvgPaceSecPerKm: runnerAvgPaceSecPerKm ?? this.runnerAvgPaceSecPerKm,
      runnerElevationGainMeters:
          runnerElevationGainMeters ?? this.runnerElevationGainMeters,
      runnerElevationLossMeters:
          runnerElevationLossMeters ?? this.runnerElevationLossMeters,
      hyroxValidationStatus: hyroxValidationStatus,
      hyroxValidationReasons: hyroxValidationReasons,
      validationStatus: validationStatus,
      validationReasons: validationReasons,
      finishPhotoPath: finishPhotoPath,
    );
  }

  Map<String, dynamic> get calorieFields => {
        if (activeCaloriesKcal != null) 'active_calories_kcal': activeCaloriesKcal,
        if (calorieConfidencePct != null) 'calorie_confidence_pct': calorieConfidencePct,
      };

  Map<String, dynamic> toJson() => {
        'routine_id': routineId,
        'name': name,
        'started_at': startedAt.toIso8601String(),
        'completed_at': completedAt?.toIso8601String(),
        if (lastActivityAt != null)
          'last_activity_at': lastActivityAt!.toIso8601String(),
        'duration_minutes': durationMinutes,
        ...calorieFields,
        'notes': notes,
        'total_volume': totalVolume,
      };
}
