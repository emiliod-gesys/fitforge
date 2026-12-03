import '../../models/food_entry.dart';
import '../../models/profile.dart';

class AdaptiveTdeeEstimate {
  final int? estimatedTdeeKcal;
  final int? recommendedGoalKcal;
  final int validNutritionDays;
  final int weightEntriesCount;
  final double? weeklyWeightDeltaKg;

  const AdaptiveTdeeEstimate({
    required this.estimatedTdeeKcal,
    required this.recommendedGoalKcal,
    required this.validNutritionDays,
    required this.weightEntriesCount,
    this.weeklyWeightDeltaKg,
  });

  bool get isReady => estimatedTdeeKcal != null && recommendedGoalKcal != null;
}

/// Estimador de TDEE adaptativo estilo MacroFactor:
/// Cruza la tendencia suavizada de peso (EWMA) frente a las calorías reales registradas
/// durante una ventana de 14–28 días (ignorando días con registro incompleto < 800 kcal).
abstract final class AdaptiveTdeeCalculator {
  static const kcalPerKgBodyMass = 7700.0;
  static const minValidCaloriesPerDay = 800;
  static const minDaysRequired = 5;
  static const minWeightsRequired = 2;

  static AdaptiveTdeeEstimate evaluate({
    required List<FoodEntry> entries,
    required List<BodyMeasurement> weightMeasurements,
    String? fitnessGoal,
    DateTime? now,
  }) {
    final clock = now ?? DateTime.now();
    final cutoff = clock.subtract(const Duration(days: 28));

    // 1. Sumar calorías por día calendario local en los últimos 28 días.
    final byDay = <DateTime, int>{};
    for (final e in entries) {
      final local = e.loggedAt.toLocal();
      if (local.isBefore(cutoff)) continue;
      final dayKey = DateTime(local.year, local.month, local.day);
      byDay[dayKey] = (byDay[dayKey] ?? 0) + e.caloriesKcal;
    }

    final validDailyKcal = byDay.values
        .where((kcal) => kcal >= minValidCaloriesPerDay)
        .toList();

    // 2. Ordenar pesajes válidos en la ventana de 28 días.
    final weights = weightMeasurements
        .where((m) => m.type == 'weight' && m.value > 25 && !m.measuredAt.isBefore(cutoff))
        .toList()
      ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));

    if (validDailyKcal.length < minDaysRequired ||
        weights.length < minWeightsRequired) {
      return AdaptiveTdeeEstimate(
        estimatedTdeeKcal: null,
        recommendedGoalKcal: null,
        validNutritionDays: validDailyKcal.length,
        weightEntriesCount: weights.length,
      );
    }

    final spanHours = weights.last.measuredAt
        .difference(weights.first.measuredAt)
        .inHours;
    final spanDays = (spanHours / 24.0).clamp(3.0, 28.0);

    // Suavizado exponencial (EWMA alpha = 0.25) para filtrar fluctuaciones de agua/sodio.
    const alpha = 0.25;
    var trendStart = weights.first.value;
    var trendCurrent = weights.first.value;
    final midIdx = weights.length ~/ 2;
    for (var i = 1; i < weights.length; i++) {
      trendCurrent = alpha * weights[i].value + (1 - alpha) * trendCurrent;
      if (i == midIdx && midIdx > 0) {
        trendStart = weights.first.value;
      }
    }

    final deltaKgPerDay = (trendCurrent - trendStart) / spanDays;
    final avgIntakeKcal =
        validDailyKcal.fold<int>(0, (a, b) => a + b) / validDailyKcal.length;

    // Balance energético: TDEE = Ingesta - (cambio de masa * 7700)
    final rawTdee = avgIntakeKcal - (deltaKgPerDay * kcalPerKgBodyMass);
    final clampedTdee = rawTdee.round().clamp(1100, 5200);

    final goalLower = (fitnessGoal ?? '').toLowerCase();
    final double factor;
    if (goalLower.contains('grasa') || goalLower.contains('fat')) {
      factor = 0.85; // Déficit sostenible -15 %
    } else if (goalLower.contains('hipertrofia') ||
        goalLower.contains('hypertrophy') ||
        goalLower.contains('fuerza') ||
        goalLower.contains('strength')) {
      factor = 1.08; // Superávit limpio +8 %
    } else {
      factor = 1.0;
    }

    final recommended = (clampedTdee * factor).round().clamp(1200, 5500);

    return AdaptiveTdeeEstimate(
      estimatedTdeeKcal: clampedTdee,
      recommendedGoalKcal: recommended,
      validNutritionDays: validDailyKcal.length,
      weightEntriesCount: weights.length,
      weeklyWeightDeltaKg: deltaKgPerDay * 7.0,
    );
  }
}
