import '../../models/exercise.dart';
import '../../models/routine.dart';
import '../../models/workout.dart';
import 'muscle_inference.dart';

enum TrainSuggestionReason { lastRoutine, recovery, defaultPick }

class TrainSuggestion {
  final Routine routine;
  final TrainSuggestionReason reason;

  const TrainSuggestion({
    required this.routine,
    required this.reason,
  });
}

/// Elige una rutina guardada por el usuario según los ejercicios que contiene.
/// El nombre y los músculos etiquetados no cuentan.
///
/// Gana la que más grupos primarios tiene por encima del mismo umbral que
/// pinta el maniquí. Si alguna está en rojo, queda por debajo de cualquiera
/// cuyos ejercicios estén frescos.
abstract final class TrainSuggestionResolver {
  /// Igual que el maniquí: por debajo de esto el músculo se ve fatigado.
  static const _recoveryThreshold = 88.0;

  /// Por debajo de esto el músculo es sinergista, no el trabajo de la rutina.
  static const _primaryImpact = 0.75;

  static TrainSuggestion? resolve({
    required List<Routine> routines,
    required List<Workout> recentWorkouts,
    required Map<String, double> recovery,
    List<Exercise> catalog = const [],
    DateTime? now,
  }) {
    if (routines.isEmpty) return null;

    final clock = now ?? DateTime.now();
    final lastRoutineId = _lastRoutineIdFromWorkouts(recentWorkouts);

    Routine? bestRoutine;
    var bestScore = double.negativeInfinity;
    var bestAverage = 0.0;

    for (final routine in routines) {
      final muscles = _strengthMuscles(routine, catalog);
      final hoursSince = _hoursSinceRoutine(routine, recentWorkouts, clock);
      final scored = _score(
        muscles: muscles,
        recovery: recovery,
        recencyPenalty: _recencyPenalty(hoursSince),
      );
      if (!scored.hasMuscles) continue;
      if (scored.score > bestScore) {
        bestScore = scored.score;
        bestAverage = scored.average;
        bestRoutine = routine;
      }
    }

    if (bestRoutine == null) return null;

    return TrainSuggestion(
      routine: bestRoutine,
      reason: _reasonForPick(
        routine: bestRoutine,
        averageRecovery: bestAverage,
        lastRoutineId: lastRoutineId,
      ),
    );
  }

  static TrainSuggestionReason _reasonForPick({
    required Routine routine,
    required double averageRecovery,
    required String? lastRoutineId,
  }) {
    if (averageRecovery < _recoveryThreshold) {
      return TrainSuggestionReason.defaultPick;
    }
    if (lastRoutineId != null && routine.id == lastRoutineId) {
      return TrainSuggestionReason.lastRoutine;
    }
    return TrainSuggestionReason.recovery;
  }

  static String? _lastRoutineIdFromWorkouts(List<Workout> recentWorkouts) {
    for (final workout in recentWorkouts) {
      if (workout.completedAt == null) continue;
      final routineId = workout.routineId;
      if (routineId != null) return routineId;
    }
    return null;
  }

  static Set<String> _strengthMuscles(Routine routine, List<Exercise> catalog) {
    if (routine.isRunnerSystem || routine.isHyroxSystem) return const {};

    final muscles = <String>{};
    for (final exercise in routine.exercises) {
      if (exercise.isCardio) continue;
      final impacts = MuscleInference.resolveImpacts(
        exerciseName: exercise.exerciseName,
        exerciseId: exercise.exerciseId,
        catalog: catalog,
      );
      for (final entry in impacts.entries) {
        if (entry.key == 'Cardio' || entry.value < _primaryImpact) continue;
        muscles.add(entry.key);
      }
    }
    return muscles;
  }

  static ({double score, double average, bool hasMuscles}) _score({
    required Set<String> muscles,
    required Map<String, double> recovery,
    required double recencyPenalty,
  }) {
    final known = <String, double>{};
    for (final muscle in muscles) {
      final value = recovery[muscle];
      if (value == null) continue;
      known[muscle] = value;
    }
    if (known.isEmpty) {
      return (score: -1000 - recencyPenalty, average: 0, hasMuscles: false);
    }

    var total = 0.0;
    var fresh = 0;
    var worst = 100.0;
    for (final value in known.values) {
      total += value;
      if (value < worst) worst = value;
      if (value >= _recoveryThreshold) fresh++;
    }

    final average = total / known.length;
    final ready = worst >= _recoveryThreshold;
    // Una rutina con algún grupo fatigado queda por debajo de cualquier
    // rutina cuyos grupos estén todos frescos, aunque tenga más etiquetas.
    final score = (ready ? 1000.0 : 0.0) +
        (ready ? fresh * 10.0 : worst) +
        (ready ? worst / 100 : 0) -
        recencyPenalty;

    return (score: score, average: average, hasMuscles: true);
  }

  /// Horas desde la última vez que se completó esta rutina.
  static double? _hoursSinceRoutine(
    Routine routine,
    List<Workout> recentWorkouts,
    DateTime now,
  ) {
    DateTime? latest;
    for (final workout in recentWorkouts) {
      if (workout.routineId != routine.id || workout.completedAt == null) continue;
      final at = workout.completedAt!;
      if (latest == null || at.isAfter(latest)) latest = at;
    }
    if (latest == null) return null;
    return now.difference(latest).inMinutes / 60.0;
  }

  /// Penaliza repetir la misma rutina. No alcanza para ganar a una sesión
  /// claramente más amplia y fresca.
  static double _recencyPenalty(double? hoursSince) {
    if (hoursSince == null) return -0.25;
    if (hoursSince < 18) return 1.6;
    if (hoursSince < 48) return 1.15;
    if (hoursSince < 120) return 0.4;
    return 0;
  }

}
