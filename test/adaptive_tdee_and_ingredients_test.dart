import 'package:fitforge/core/utils/adaptive_tdee_calculator.dart';
import 'package:fitforge/models/food_entry.dart';
import 'package:fitforge/models/profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ajusta gramos de un ingrediente individual y recalcula calorías y macros proporcionalmente', () {
    const base = FoodNutritionEstimate(
      name: 'Pollo con arroz',
      caloriesKcal: 500,
      proteinG: 50,
      carbsG: 50,
      fatG: 10,
      referenceAmount: 250,
      ingredientPortions: [
        FoodIngredientPortion(name: 'Pechuga de pollo', gramsG: 150),
        FoodIngredientPortion(name: 'Arroz blanco', gramsG: 100),
      ],
    );

    final increased = base.withAdjustedIngredientGrams(1, 50);
    expect(increased.referenceAmount, 300);
    expect(increased.caloriesKcal, 600);
    expect(increased.proteinG, closeTo(60, 0.1));

    final removed = base.withRemovedIngredientAt(1);
    expect(removed.ingredientPortions.length, 1);
    expect(removed.referenceAmount, 150);
    expect(removed.caloriesKcal, 300);
  });

  test('estima TDEE adaptativo cuando el peso se mantiene estable a 2400 kcal', () {
    final now = DateTime(2026, 12, 2, 12);
    final entries = <FoodEntry>[
      for (var d = 1; d <= 10; d++)
        FoodEntry(
          id: 'f$d',
          userId: 'u1',
          loggedAt: now.subtract(Duration(days: d)),
          mealType: MealType.lunch,
          name: 'Día completo',
          caloriesKcal: 2400,
          proteinG: 170,
          carbsG: 250,
          fatG: 70,
        ),
    ];
    final weights = <BodyMeasurement>[
      BodyMeasurement(
        id: 'm1',
        userId: 'u1',
        type: 'weight',
        value: 80.0,
        unit: 'kg',
        measuredAt: now.subtract(const Duration(days: 14)),
      ),
      BodyMeasurement(
        id: 'm2',
        userId: 'u1',
        type: 'weight',
        value: 80.0,
        unit: 'kg',
        measuredAt: now.subtract(const Duration(days: 7)),
      ),
      BodyMeasurement(
        id: 'm3',
        userId: 'u1',
        type: 'weight',
        value: 80.0,
        unit: 'kg',
        measuredAt: now.subtract(const Duration(days: 1)),
      ),
    ];

    final res = AdaptiveTdeeCalculator.evaluate(
      entries: entries,
      weightMeasurements: weights,
      fitnessGoal: 'Pérdida de grasa',
      now: now,
    );

    expect(res.isReady, isTrue);
    expect(res.estimatedTdeeKcal, closeTo(2400, 30));
    expect(res.recommendedGoalKcal, closeTo(2040, 40));
  });
}
