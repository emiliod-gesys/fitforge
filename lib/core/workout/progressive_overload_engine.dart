import '../../models/workout.dart';
import '../utils/gym_weight.dart';
import '../utils/unit_converter.dart';

class OverloadRecommendation {
  final List<WorkoutSet> sets;
  final String? badgeEs;
  final String? badgeEn;

  const OverloadRecommendation({
    required this.sets,
    this.badgeEs,
    this.badgeEn,
  });

  String? badge(String languageCode) =>
      languageCode == 'en' ? badgeEn : badgeEs;
}

/// Motor determinista estilo Fitbod / Symmetry:
/// - Doble progresión en rango de repeticiones (ej. 8–12) guiada por RIR real.
/// - Reingreso seguro (-10 %) tras >= 14 días sin realizar el movimiento.
/// - Generador instantáneo de series de calentamiento (50 % × 8 y 75 % × 4).
abstract final class ProgressiveOverloadEngine {
  static const defaultMinReps = 8;
  static const defaultMaxReps = 12;
  static const layoffDaysThreshold = 14;

  static double _incrementKg(double currentKg, String unitSystem) {
    if (UnitConverter.isLb(unitSystem)) {
      final lb = UnitConverter.kgToDisplay(currentKg, 'lb');
      final stepLb = lb < 35 ? 2.5 : 5.0;
      return UnitConverter.displayToKg(stepLb, 'lb');
    }
    return currentKg < 16 ? 1.25 : 2.5;
  }

  static OverloadRecommendation recommendFromHistory({
    required List<WorkoutSet> previousSets,
    required String unitSystem,
    DateTime? lastPerformedAt,
    DateTime? now,
    int minReps = defaultMinReps,
    int maxReps = defaultMaxReps,
  }) {
    final working = previousSets
        .where((s) => !s.isCardio && !s.isWarmup && (s.weight ?? 0) > 0 && s.reps > 0)
        .toList();
    if (working.isEmpty) {
      return OverloadRecommendation(sets: previousSets);
    }

    final clock = now ?? DateTime.now();
    if (lastPerformedAt != null) {
      final daysAway = clock.difference(lastPerformedAt).inDays;
      if (daysAway >= layoffDaysThreshold) {
        final deloaded = previousSets.map((s) {
          if (s.isCardio || s.weight == null || s.weight! <= 0) return s;
          final nextKg = GymWeight.snapKg(s.weight! * 0.90, unitSystem);
          return s.copyWith(weight: nextKg > 0 ? nextKg : s.weight);
        }).toList();
        return OverloadRecommendation(
          sets: deloaded,
          badgeEs: 'Reingreso seguro (-10 %) tras $daysAway días',
          badgeEn: 'Safe return (-10%) after $daysAway days off',
        );
      }
    }

    final avgRir = _averageRir(working);
    final allHitTopReps = working.every((s) => s.reps >= maxReps);
    final leadWeight = working.first.weight!;
    final stepKg = _incrementKg(leadWeight, unitSystem);

    // Subida de peso: alcanzó tope de reps con margen o reportó RIR >= 3 consistente.
    if ((allHitTopReps && (avgRir == null || avgRir >= 1.5)) ||
        (avgRir != null && avgRir >= 3.0)) {
      final bumped = previousSets.map((s) {
        if (s.isCardio || s.isWarmup || s.weight == null || s.weight! <= 0) {
          return s;
        }
        final nextKg = GymWeight.snapKg(s.weight! + stepKg, unitSystem);
        final nextReps = allHitTopReps ? minReps : s.reps;
        return s.copyWith(weight: nextKg, reps: nextReps);
      }).toList();

      final deltaDisplay = UnitConverter.formatGymMass(stepKg, unitSystem);
      return OverloadRecommendation(
        sets: bumped,
        badgeEs: 'Sobrecarga +$deltaDisplay sugerida',
        badgeEn: 'Suggested overload +$deltaDisplay',
      );
    }

    // Progresión en repeticiones dentro del rango cuando el esfuerzo fue controlado.
    if (!allHitTopReps && (avgRir == null || avgRir >= 1.0)) {
      var incrementedOne = false;
      final progressed = previousSets.map((s) {
        if (incrementedOne || s.isCardio || s.isWarmup || s.reps >= maxReps) {
          return s;
        }
        incrementedOne = true;
        return s.copyWith(reps: s.reps + 1);
      }).toList();
      if (incrementedOne) {
        return OverloadRecommendation(
          sets: progressed,
          badgeEs: 'Objetivo hoy: +1 repetición limpia',
          badgeEn: 'Today target: +1 clean rep',
        );
      }
    }

    return OverloadRecommendation(sets: previousSets);
  }

  static double? _averageRir(List<WorkoutSet> working) {
    final rirs = working.map((s) => s.rir).whereType<int>().toList();
    if (rirs.isEmpty) return null;
    final total = rirs.fold<int>(0, (sum, v) => sum + v);
    return total / rirs.length;
  }

  /// Genera 2 series progresivas de aproximación (50 % × 8, 75 % × 4) antes del peso efectivo.
  static List<WorkoutSet> generateWarmupSets({
    required double workingWeightKg,
    required String unitSystem,
  }) {
    if (workingWeightKg <= 0) return const [];
    final minBarKg = UnitConverter.isLb(unitSystem)
        ? UnitConverter.displayToKg(45, 'lb')
        : 20.0;
    if (workingWeightKg <= minBarKg * 1.15) {
      final light = GymWeight.snapKg(workingWeightKg * 0.6, unitSystem);
      if (light <= 0) return const [];
      return [
        WorkoutSet(
          id: '',
          setNumber: 1,
          weight: light,
          reps: 8,
          setType: WorkoutSetType.warmup,
        ),
      ];
    }

    final w1 = GymWeight.snapKg(workingWeightKg * 0.50, unitSystem);
    final w2 = GymWeight.snapKg(workingWeightKg * 0.75, unitSystem);
    return [
      WorkoutSet(
        id: '',
        setNumber: 1,
        weight: w1 < minBarKg ? minBarKg : w1,
        reps: 8,
        setType: WorkoutSetType.warmup,
      ),
      WorkoutSet(
        id: '',
        setNumber: 2,
        weight: w2 < minBarKg ? minBarKg : w2,
        reps: 4,
        setType: WorkoutSetType.warmup,
      ),
    ];
  }
}
