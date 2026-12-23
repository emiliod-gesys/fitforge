import '../../models/food_entry.dart';
import '../../models/profile.dart';
import 'calorie_budget_adjustment.dart';
import 'unit_converter.dart';

class AdaptiveTdeeEstimate {
  /// Gasto diario observado, redondeado a 25 kcal, sin límite semanal.
  final int? estimatedTdeeKcal;

  /// Mantenimiento total tras limitar el cambio. Ya incluye el ejercicio;
  /// no contiene el déficit o superávit de [recommendedGoalKcal].
  final int? suggestedMaintenanceKcal;
  final int? recommendedGoalKcal;
  final int validNutritionDays;

  /// Fechas distintas, no número de lecturas de la báscula.
  final int weightEntriesCount;

  /// Días de calendario entre el primer y último pesaje, ambos incluidos.
  final int spanDays;

  /// Cambio semanal suavizado en pasos de 0,05 kg; positivo si gana peso.
  final double? weeklyWeightDeltaKg;

  /// Índice orientativo de cobertura y estabilidad, no una probabilidad.
  final int confidencePct;

  /// Puede haber una estimación lista pero no aplicable (edad o espera).
  final bool canApply;

  const AdaptiveTdeeEstimate({
    required this.estimatedTdeeKcal,
    required this.recommendedGoalKcal,
    required this.validNutritionDays,
    required this.weightEntriesCount,
    this.weeklyWeightDeltaKg,
    this.suggestedMaintenanceKcal,
    this.spanDays = 0,
    this.confidencePct = 0,
    this.canApply = false,
  });

  bool get isReady => estimatedTdeeKcal != null && recommendedGoalKcal != null;
}

/// Balance energético de los últimos 21–28 días locales cerrados:
/// ingesta media − tendencia de peso en kg/día × 7700 kcal/kg.
/// Se requieren 14 días de comida y 6 fechas de pesaje entre los extremos,
/// con al menos 3 y 2, respectivamente, en cada tercio del intervalo.
///
/// Es una aproximación, no una medición metabólica. La composición del cambio
/// de peso, la hidratación persistente y el subregistro sistemático no se
/// pueden inferir de la báscula y el diario.
abstract final class AdaptiveTdeeCalculator {
  static const kcalPerKgBodyMass = 7700.0;
  static const windowDays = 28;
  static const minSpanDays = 21;
  static const minValidCaloriesPerDay = 1200;
  static const maxValidCaloriesPerDay = 6000;
  static const minDaysRequired = 14;
  static const minWeightsRequired = 6;

  /// [currentMaintenanceKcal] es el mantenimiento vigente, no la meta de
  /// ingesta. Si falta, se muestra la estimación sin limitar. Un [adjustmentPct]
  /// explícito, incluido cero, prevalece sobre el valor por objetivo.
  /// [AdaptiveTdeeEstimate.canApply] bloquea menores de 18 años conocidos
  /// y cambios antes de siete días completos desde [lastAppliedAt].
  static AdaptiveTdeeEstimate evaluate({
    required List<FoodEntry> entries,
    required List<BodyMeasurement> weightMeasurements,
    String? fitnessGoal,
    DateTime? now,
    int? currentMaintenanceKcal,
    DateTime? lastAppliedAt,
    int? adjustmentPct,
    int? age,
  }) {
    final clock = now ?? DateTime.now();
    final weights = _dailyWeights(weightMeasurements, _localDay(clock));
    final dates = weights.keys.toList()..sort();
    final span = dates.isEmpty ? 0 : dates.last - dates.first + 1;
    final intake = dates.isEmpty
        ? const <int, int>{}
        : _dailyIntake(entries, dates.first, dates.last);
    final unavailable = AdaptiveTdeeEstimate(
      estimatedTdeeKcal: null,
      recommendedGoalKcal: null,
      validNutritionDays: intake.length,
      weightEntriesCount: dates.length,
      spanDays: span,
    );

    // No extrapolar dos grupos de pesajes o una quincena aislada a todo el mes.
    if (span < minSpanDays ||
        intake.length < minDaysRequired ||
        dates.length < minWeightsRequired ||
        !_coversThirds(dates, dates.first, span, minimum: 2) ||
        !_coversThirds(intake.keys, dates.first, span, minimum: 3)) {
      return unavailable;
    }

    final trend = _weightTrend(dates, weights);
    if (trend == null) return unavailable;
    final meanKcal = intake.values.reduce((a, b) => a + b) / intake.length;
    final tdee = meanKcal - trend.kgPerDay * kcalPerKgBodyMass;
    // No recortar un balance inverosímil para simular una estimación válida.
    if (tdee < 1100 ||
        tdee > 5200 ||
        (currentMaintenanceKcal != null && currentMaintenanceKcal <= 0)) {
      return unavailable;
    }

    final estimate = (tdee / 25).round() * 25;
    var maintenance = estimate;
    if (currentMaintenanceKcal != null) {
      // El menor de 100 kcal y 5 %, hacia abajo para no exceder el límite.
      final step = (currentMaintenanceKcal ~/ 20).clamp(0, 100);
      maintenance = estimate.clamp(
        currentMaintenanceKcal - step,
        currentMaintenanceKcal + step,
      );
    }

    // Hasta 90 puntos: diario (40), frecuencia de pesajes (30, hasta 14)
    // y duración (20). La dispersión residual resta hasta 20 puntos.
    final confidence = 40 * intake.length / span +
        30 * (dates.length / 14).clamp(0, 1) +
        20 * span / windowDays -
        20 * trend.noiseFraction;

    return AdaptiveTdeeEstimate(
      estimatedTdeeKcal: estimate,
      suggestedMaintenanceKcal: maintenance,
      recommendedGoalKcal: CalorieBudgetAdjustment.goalFromTdee(
        maintenance,
        adjustmentPct ?? CalorieBudgetAdjustment.defaultPercent(fitnessGoal),
      ),
      validNutritionDays: intake.length,
      weightEntriesCount: dates.length,
      spanDays: span,
      weeklyWeightDeltaKg: (trend.kgPerDay * 7 * 20).round() / 20,
      confidencePct: (confidence / 5).round() * 5,
      canApply: (age == null || age >= 18) &&
          (lastAppliedAt == null ||
              clock.difference(lastAppliedAt) >= const Duration(days: 7)),
    );
  }

  // Ordinal de la fecha local; dos días consecutivos distan siempre una
  // unidad, incluso si hay cambio de hora o la entrada llegó en UTC.
  static int _localDay(DateTime timestamp) {
    final d = timestamp.toLocal();
    return DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
  }

  static Map<int, double> _dailyWeights(
    List<BodyMeasurement> measurements,
    int today,
  ) {
    final samples = <int, Set<double>>{};
    for (final m in measurements) {
      if (m.type != 'weight') continue;
      final day = _localDay(m.measuredAt);
      if (day < today - windowDays || day >= today) continue;
      final kg = switch (m.unit.trim().toLowerCase()) {
        'kg' => m.value,
        'lb' || 'lbs' => UnitConverter.displayToKg(m.value, 'lb'),
        _ => double.nan,
      };
      if (!kg.isFinite || kg <= 25 || kg > 350) continue;
      (samples[day] ??= <double>{}).add(kg);
    }
    final daily = samples.map((day, values) => MapEntry(day, _median(values)));
    if (daily.isNotEmpty) {
      // Un error de unidad o de teclado no debe extender el intervalo.
      final typical = _median(daily.values);
      daily.removeWhere((_, kg) => (kg - typical).abs() > typical * 0.10);
    }
    return daily;
  }

  static Map<int, int> _dailyIntake(
    List<FoodEntry> entries,
    int first,
    int last,
  ) {
    final daily = <int, int>{};
    final seen = <(int, String)>{};
    for (final entry in entries) {
      final day = _localDay(entry.loggedAt);
      final kcal = entry.caloriesKcal;
      if (day < first ||
          day > last ||
          kcal <= 0 ||
          kcal > maxValidCaloriesPerDay) {
        continue;
      }
      if (!seen.add((day, entry.id))) continue;
      daily[day] = (daily[day] ?? 0) + kcal;
    }
    // No existe señal de «día completo». Tras el filtro de 1200–6000 kcal
    // usamos el 70–160 % del P75: si la mitad de los días son parciales,
    // la mediana subestimaría el nivel habitual de un registro completo.
    daily.removeWhere(
      (_, kcal) =>
          kcal < minValidCaloriesPerDay || kcal > maxValidCaloriesPerDay,
    );
    if (daily.isNotEmpty) {
      final ordered = daily.values.toList()..sort();
      final p75 = ordered[(ordered.length * 0.75).ceil() - 1];
      daily.removeWhere((_, kcal) => kcal < p75 * 0.7 || kcal > p75 * 1.6);
    }
    return daily;
  }

  static bool _coversThirds(
    Iterable<int> dates,
    int first,
    int span, {
    required int minimum,
  }) {
    final counts = [0, 0, 0];
    for (final day in dates) {
      counts[(day - first) * 3 ~/ span]++;
    }
    return counts.every((n) => n >= minimum);
  }

  /// Mediana centrada de tres días y mediana de pendientes (Theil–Sen
  /// acotado). Los pares de 3–9 días suavizan el ruido diario y evitan que
  /// un salto puntual de agua domine todos los pares largos. Se usan días
  /// reales, no índices de medición ni un primer peso como ancla.
  static ({double kgPerDay, double noiseFraction})? _weightTrend(
    List<int> dates,
    Map<int, double> weights,
  ) {
    final smoothed = <double>[
      for (final day in dates)
        if (weights.containsKey(day - 1) && weights.containsKey(day + 1))
          _median([weights[day - 1]!, weights[day]!, weights[day + 1]!])
        else
          weights[day]!,
    ];
    final slopes = <double>[];
    for (var i = 0; i < dates.length; i++) {
      for (var j = i + 1; j < dates.length; j++) {
        final days = dates[j] - dates[i];
        if (days > 9) break;
        if (days >= 3) slopes.add((smoothed[j] - smoothed[i]) / days);
      }
    }
    if (slopes.length < minWeightsRequired - 1) return null;
    final slope = _median(slopes);
    final detrended = [
      for (final day in dates) weights[day]! - slope * (day - dates.first),
    ];
    final baseline = _median(detrended);
    final scatter = detrended.fold<double>(
          0,
          (sum, kg) => sum + (kg - baseline).abs(),
        ) /
        dates.length;
    // Descartar cambios semanales o desviaciones absolutas medias superiores
    // al 2 % del peso: no hay una señal estable para inferir el gasto.
    final tolerance = baseline * 0.02;
    if (slope.abs() * 7 > tolerance || scatter > tolerance) return null;
    return (kgPerDay: slope, noiseFraction: scatter / tolerance);
  }

  static double _median(Iterable<num> values) {
    final sorted = values.toList()..sort();
    return (sorted[(sorted.length - 1) ~/ 2] + sorted[sorted.length ~/ 2]) / 2;
  }
}
