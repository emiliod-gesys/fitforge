import 'package:fitforge/core/utils/adaptive_tdee_calculator.dart';
import 'package:fitforge/models/food_entry.dart';
import 'package:fitforge/models/profile.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 22, 16);

DateTime _day(int ago) =>
    DateTime(_now.year, _now.month, _now.day - ago, 1).toUtc();

FoodEntry _food(int ago, {int kcal = 2400, String? id}) => FoodEntry(
      id: id ?? 'f$ago',
      userId: 'test',
      loggedAt: _day(ago),
      mealType: MealType.lunch,
      name: 'Registro de prueba',
      caloriesKcal: kcal,
      proteinG: 0,
      carbsG: 0,
      fatG: 0,
    );

BodyMeasurement _weight(
  int ago, {
  double kg = 80,
  String unit = 'kg',
  String type = 'weight',
}) =>
    BodyMeasurement(
      id: 'w$ago-$kg',
      userId: 'test',
      measuredAt: _day(ago),
      type: type,
      unit: unit,
      value: kg,
    );

AdaptiveTdeeEstimate _evaluate({
  List<FoodEntry>? food,
  List<BodyMeasurement>? weights,
  int? current,
  DateTime? lastAppliedAt,
  int? age,
  String? goal,
  int? adjustmentPct,
}) =>
    AdaptiveTdeeCalculator.evaluate(
      entries: food ?? [for (var d = 1; d <= 28; d++) _food(d)],
      weightMeasurements: weights ?? [for (var d = 1; d <= 28; d++) _weight(d)],
      currentMaintenanceKcal: current,
      lastAppliedAt: lastAppliedAt,
      age: age,
      fitnessGoal: goal,
      adjustmentPct: adjustmentPct,
      now: _now,
    );

void main() {
  test('10 días y tres pesajes ya no habilitan una recomendación', () {
    final res = _evaluate(
      food: [for (var d = 1; d <= 10; d++) _food(d)],
      weights: [_weight(14), _weight(7), _weight(1)],
    );
    expect(res.validNutritionDays, 10);
    expect(res.weightEntriesCount, 3);
    expect(res.isReady, isFalse);
    expect(res.canApply, isFalse);
    expect(res.estimatedTdeeKcal, isNull);
    expect(res.suggestedMaintenanceKcal, isNull);
    expect(res.recommendedGoalKcal, isNull);
    expect(res.weeklyWeightDeltaKg, isNull);
    expect(res.confidencePct, 0);
  });

  test('14 días distribuidos entre seis pesajes bastan; fuera no cuentan', () {
    final weights = [
      for (final d in [21, 16, 13, 8, 6, 1]) _weight(d)
    ];
    final food = [
      for (var d = 1; d <= 21; d++)
        if (d % 3 != 0) _food(d),
      for (var d = 22; d <= 28; d++) _food(d, kcal: 3300),
    ];
    final res = _evaluate(food: food, weights: weights);
    expect(res.spanDays, 21);
    expect(res.validNutritionDays, 14);
    expect(res.weightEntriesCount, 6);
    expect(res.estimatedTdeeKcal, 2400);
    expect(res.confidencePct, inExclusiveRange(0, _evaluate().confidencePct));

    final short = _evaluate(food: food.sublist(1), weights: weights);
    expect(short.validNutritionDays, 13);
    expect(short.isReady, isFalse);
  });

  test('exige 21 días y cobertura temporal de ambas series', () {
    expect(_evaluate(weights: []).spanDays, 0);
    final repeated = _evaluate(weights: [
      for (var i = 0; i < 10; i++) ...[_weight(1), _weight(28)],
    ]);
    expect(repeated.weightEntriesCount, 2);
    expect(repeated.isReady, isFalse);
    final short = _evaluate(weights: [
      for (var d = 1; d <= 20; d++) _weight(d),
    ]);
    expect(short.spanDays, 20);
    expect(short.isReady, isFalse);
    final grouped = _evaluate(weights: [
      for (final d in [1, 2, 3, 4, 25, 26, 27, 28]) _weight(d),
    ]);
    expect(grouped.spanDays, 28);
    expect(grouped.isReady, isFalse);
    final partial = _evaluate(food: [
      for (var d = 1; d <= 14; d++) _food(d),
    ]);
    expect(partial.validNutritionDays, 14);
    expect(partial.isReady, isFalse);
  });

  test('usa fechas locales completas y suma comidas sin repetir filas', () {
    final res = _evaluate(
      food: [
        for (var d = -1; d <= 29; d++) ...[
          _food(d, kcal: 600),
          _food(d, kcal: 600),
          _food(d, kcal: d < 1 || d > 28 ? 3000 : 1800, id: 'cena$d'),
          _food(d, kcal: -200, id: 'error$d'),
        ],
      ],
      weights: [
        for (var d = 29; d >= -1; d--) ...[
          _weight(d),
          _weight(d, kg: 80.1),
          _weight(d, kg: 79.9),
        ],
      ],
    );
    expect(res.validNutritionDays, 28);
    expect(res.weightEntriesCount, 28);
    expect(res.spanDays, 28);
    expect(res.estimatedTdeeKcal, 2400);
    expect(res.confidencePct, inInclusiveRange(1, 90));
  });

  test('descarta registros parciales, excesivos y mediciones erróneas', () {
    final res = _evaluate(
      food: [
        for (var d = 1; d <= 28; d++)
          _food(d,
              kcal: switch (d) {
                1 => 800,
                2 => 1300,
                3 => 5800,
                4 => 50000,
                _ => 2400,
              }),
      ],
      weights: [
        for (var d = 2; d <= 21; d++) _weight(d),
        _weight(1, kg: 176.37, unit: 'lb'),
        _weight(22, kg: double.nan),
        _weight(23, kg: double.infinity),
        _weight(24, kg: 140),
        _weight(25, kg: 500),
        _weight(26, kg: 10),
        _weight(27, type: 'waist'),
        _weight(28, unit: 'cm'),
      ],
    );
    expect(res.spanDays, 21);
    expect(res.weightEntriesCount, 21);
    expect(res.validNutritionDays, 17);
    expect(res.estimatedTdeeKcal, 2400);
  });

  test('los días a medio registrar no rebajan su propio umbral', () {
    final food = [
      for (var d = 1; d <= 28; d++) _food(d, kcal: d.isEven ? 2400 : 1300),
    ];
    final res = _evaluate(food: food);
    expect(res.validNutritionDays, 14);
    expect(res.estimatedTdeeKcal, 2400);
    food[1] = _food(2, kcal: 1300);
    final short = _evaluate(food: food);
    expect(short.validNutritionDays, 13);
    expect(short.isReady, isFalse);
  });

  test('recupera la tendencia en ambos sentidos con pesajes irregulares', () {
    for (final delta in [-0.5, 0.5]) {
      final res = _evaluate(weights: [
        for (final d in [1, 6, 8, 12, 15, 18, 22, 24, 28])
          _weight(d, kg: 80 + (28 - d) * delta / 7),
      ]);
      expect(res.weeklyWeightDeltaKg, delta);
      expect(res.estimatedTdeeKcal, 2400 - 1100 * delta);
    }
  });

  test('un salto de agua y picos en los extremos no simulan tejido', () {
    final step = _evaluate(weights: [
      for (var d = 1; d <= 28; d++) _weight(d, kg: d <= 14 ? 81.5 : 80),
    ]);
    expect(step.weeklyWeightDeltaKg, 0);
    expect(step.estimatedTdeeKcal, 2400);
    expect(step.confidencePct, lessThan(_evaluate().confidencePct));

    const water = {1: 2.0, 28: -2.0};
    final spikes = _evaluate(weights: [
      for (var d = 1; d <= 28; d++)
        _weight(d, kg: 80 - (28 - d) * 0.05 + (water[d] ?? 0)),
    ]);
    expect(spikes.weeklyWeightDeltaKg, -0.35);
    expect(spikes.estimatedTdeeKcal, closeTo(2785, 13));
  });

  test('no recorta una señal incoherente para simular una estimación', () {
    final noisy = _evaluate(weights: [
      for (var d = 1; d <= 28; d++) _weight(d, kg: d.isOdd ? 76 : 84),
    ]);
    expect(noisy.isReady, isFalse);
    final excessive = _evaluate(food: [
      for (var d = 1; d <= 28; d++) _food(d, kcal: 5600),
    ]);
    expect(excessive.canApply, isFalse);
    expect(excessive.estimatedTdeeKcal, isNull);
  });

  test('limita el mantenimiento al menor de 100 kcal y 5 % sin pasarse', () {
    final up = _evaluate(current: 1819);
    expect(up.estimatedTdeeKcal, 2400);
    expect(up.suggestedMaintenanceKcal, 1909);
    expect(_evaluate(current: 2100).suggestedMaintenanceKcal, 2200);
    expect(_evaluate(current: 3000).suggestedMaintenanceKcal, 2900);
    expect(_evaluate(current: 2370).suggestedMaintenanceKcal, 2400);
    final down = _evaluate(
      current: 1800,
      food: [for (var d = 1; d <= 28; d++) _food(d, kcal: 1500)],
    );
    expect(down.suggestedMaintenanceKcal, 1710);
  });

  test('calcula la meta una sola vez sobre el mantenimiento limitado', () {
    final strength = _evaluate(goal: 'Fuerza', current: 2000);
    expect(strength.suggestedMaintenanceKcal, 2100);
    expect(strength.recommendedGoalKcal, 2268);
    final neutral = _evaluate(goal: 'Fuerza', adjustmentPct: 0);
    expect(neutral.recommendedGoalKcal, 2400);
    expect(_evaluate(goal: 'Recomposición').recommendedGoalKcal, 2400);
    final custom = _evaluate(current: 2000, adjustmentPct: -10);
    expect(custom.suggestedMaintenanceKcal, 2100);
    expect(custom.recommendedGoalKcal, 1890);
  });

  test('separa estimar de aplicar: mayoría de edad y siete días completos', () {
    final weekAgo = _now.subtract(const Duration(days: 7)).toUtc();
    final waiting = _evaluate(
      lastAppliedAt: weekAgo.add(const Duration(seconds: 1)),
    );
    expect(waiting.isReady, isTrue);
    expect(waiting.canApply, isFalse);
    expect(_evaluate(lastAppliedAt: weekAgo, age: 18).canApply, isTrue);
    expect(_evaluate(age: 17).canApply, isFalse);
    expect(_evaluate(lastAppliedAt: _now.add(const Duration(days: 1))).canApply,
        isFalse);
  });
}
