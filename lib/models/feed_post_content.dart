import 'dart:ui' show Offset;

import 'routine.dart';

enum FeedWorkoutMode { gym, runner, hyrox }

/// Números del entreno que el servidor guarda en la publicación automática.
/// Las publicaciones anteriores a la migración 090 no traen ninguno.
class FeedWorkoutStats {
  const FeedWorkoutStats({
    this.mode = FeedWorkoutMode.gym,
    this.durationMinutes,
    this.volumeKg,
    this.calories,
    this.exerciseCount,
    this.setCount,
    this.distanceMeters,
    this.paceSecPerKm,
    this.routeShape = const [],
  });

  final FeedWorkoutMode mode;
  final int? durationMinutes;
  final double? volumeKg;
  final int? calories;
  final int? exerciseCount;
  final int? setCount;
  final double? distanceMeters;
  final double? paceSecPerKm;

  /// Silueta del recorrido en una caja de 0 a 1000, con el norte arriba.
  final List<Offset> routeShape;

  bool get hasRoute => routeShape.length >= 2;

  factory FeedWorkoutStats.fromMetadata(Map<String, dynamic>? metadata) {
    final m = metadata ?? const <String, dynamic>{};
    return FeedWorkoutStats(
      mode: switch (m['mode']) {
        'runner' => FeedWorkoutMode.runner,
        'hyrox' => FeedWorkoutMode.hyrox,
        _ => FeedWorkoutMode.gym,
      },
      durationMinutes: _positiveInt(m['duration_minutes']),
      volumeKg: _positiveDouble(m['volume_kg']),
      calories: _positiveInt(m['calories']),
      exerciseCount: _positiveInt(m['exercise_count']),
      setCount: _positiveInt(m['set_count']),
      distanceMeters: _positiveDouble(m['distance_m']),
      paceSecPerKm: _positiveDouble(m['pace_sec_per_km']),
      routeShape: _shape(m['route_shape']),
    );
  }

  static int? _positiveInt(Object? value) =>
      value is num && value > 0 ? value.round() : null;

  static double? _positiveDouble(Object? value) =>
      value is num && value > 0 ? value.toDouble() : null;

  static List<Offset> _shape(Object? raw) {
    if (raw is! List) return const [];
    return [
      for (final point in raw)
        if (point is List && point.length >= 2 && point[0] is num && point[1] is num)
          Offset((point[0] as num).toDouble(), (point[1] as num).toDouble()),
    ];
  }
}

/// Rutina adjunta a una publicación, tal como la copió el servidor al publicar.
abstract final class FeedRoutineSnapshot {
  static Routine? fromMetadata(
    Map<String, dynamic>? metadata, {
    required String ownerId,
    required DateTime publishedAt,
  }) {
    final raw = metadata?['routine'];
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final name = (map['name'] as String?)?.trim() ?? '';
    if (name.isEmpty) return null;

    final exercises = <RoutineExercise>[];
    final rawExercises = map['exercises'];
    if (rawExercises is List) {
      for (final item in rawExercises) {
        if (item is! Map) continue;
        try {
          exercises.add(RoutineExercise.fromJson(Map<String, dynamic>.from(item)));
        } catch (_) {
          // Un ejercicio mal formado no tumba la rutina entera.
        }
      }
    }
    exercises.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

    final muscles = map['target_muscles'];
    return Routine(
      id: map['id'] as String? ?? '',
      userId: ownerId,
      name: name,
      description: (map['description'] as String?)?.trim(),
      targetMuscles: muscles is List ? muscles.whereType<String>().toList() : const [],
      exercises: exercises,
      createdAt: publishedAt,
      updatedAt: publishedAt,
    );
  }
}
