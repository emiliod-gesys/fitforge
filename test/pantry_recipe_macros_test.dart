import 'package:fitforge/core/utils/pantry_meal_budget.dart';
import 'package:fitforge/core/utils/pantry_recipe_macros.dart';
import 'package:fitforge/models/food_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PantryRecipeMacros', () {
    test('las calorías del plato son la suma de los ingredientes', () {
      final recipe = PantryRecipeMacros.tally({
        'name': 'Pollo al limón',
        'calories_kcal': 1100,
        'protein_g': 52,
        'ingredients': [
          {
            'name': 'pechuga de pollo',
            'grams': 180,
            'kcal': 297,
            'protein_g': 56,
            'carbs_g': 0,
            'fat_g': 4,
            'fiber_g': 0,
          },
          {
            'name': 'arroz cocido',
            'grams': 120,
            'kcal': 156,
            'protein_g': 3,
            'carbs_g': 34,
            'fat_g': 0,
            'fiber_g': 1,
          },
          {
            'name': 'verduras mixtas',
            'grams': 100,
            'kcal': 35,
            'protein_g': 2,
            'carbs_g': 7,
            'fat_g': 0,
            'fiber_g': 3,
          },
          {
            'name': 'aceite de oliva',
            'grams': 15,
            'kcal': 119,
            'protein_g': 0,
            'carbs_g': 0,
            'fat_g': 14,
            'fiber_g': 0,
          },
        ],
      });

      expect(recipe['calories_kcal'], 607);
      expect(recipe['protein_g'], 61);
      expect(recipe['carbs_g'], 41);
      expect(recipe['fat_g'], 18);
      expect(recipe['fiber_g'], 4);
      expect(recipe['ingredients'], [
        '180 g pechuga de pollo',
        '120 g arroz cocido',
        '100 g verduras mixtas',
        '15 g aceite de oliva',
      ]);
    });

    test('una lista de texto se muestra igual y no inventa calorías', () {
      final recipe = PantryRecipeMacros.tally({
        'calories_kcal': 480,
        'ingredients': ['180 g pechuga de pollo', '120 g arroz cocido'],
      });

      expect(recipe['calories_kcal'], 480);
      expect(recipe['ingredients'], [
        '180 g pechuga de pollo',
        '120 g arroz cocido',
      ]);
    });

    test('un plato más chico se queda en su suma aunque sobre presupuesto', () {
      final recipe = PantryRecipeMacros.tally({
        'calories_kcal': 1100,
        'ingredients': [
          {
            'name': 'pechuga de pollo',
            'grams': 180,
            'kcal': 297,
            'protein_g': 56,
            'carbs_g': 0,
            'fat_g': 4,
            'fiber_g': 0,
          },
          {
            'name': 'arroz cocido',
            'grams': 120,
            'kcal': 156,
            'protein_g': 3,
            'carbs_g': 34,
            'fat_g': 0,
            'fiber_g': 1,
          },
          {
            'name': 'verduras mixtas',
            'grams': 100,
            'kcal': 35,
            'protein_g': 2,
            'carbs_g': 7,
            'fat_g': 0,
            'fiber_g': 3,
          },
          {
            'name': 'aceite de oliva',
            'grams': 15,
            'kcal': 119,
            'protein_g': 0,
            'carbs_g': 0,
            'fat_g': 14,
            'fiber_g': 0,
          },
        ],
      }, targetCalories: 1100);

      expect(recipe['calories_kcal'], 607);
      expect(recipe['ingredients'], [
        '180 g pechuga de pollo',
        '120 g arroz cocido',
        '100 g verduras mixtas',
        '15 g aceite de oliva',
      ]);
    });

    test('baja los gramos cuando el plato se pasa del presupuesto', () {
      final recipe = PantryRecipeMacros.tally({
        'calories_kcal': 800,
        'ingredients': [
          {'name': 'arroz cocido', 'grams': 200, 'kcal': 400, 'protein_g': 8, 'carbs_g': 88, 'fat_g': 1},
          {'name': 'pechuga de pollo', 'grams': 200, 'kcal': 400, 'protein_g': 62, 'carbs_g': 0, 'fat_g': 8},
        ],
      }, targetCalories: 500);

      expect(recipe['calories_kcal'], 500);
      expect(recipe['ingredients'], [
        '125 g arroz cocido',
        '125 g pechuga de pollo',
      ]);
    });

    test('deja quieto un plato que ya cabe en el presupuesto', () {
      final recipe = PantryRecipeMacros.tally({
        'calories_kcal': 200,
        'ingredients': [
          {'name': 'arroz cocido', 'grams': 200, 'kcal': 1020, 'protein_g': 20, 'carbs_g': 220, 'fat_g': 2},
        ],
      }, targetCalories: 1100);

      expect(recipe['calories_kcal'], 1020);
      expect(recipe['ingredients'], ['200 g arroz cocido']);
    });

    test('descarta un ingrediente con densidad imposible y suma el resto', () {
      final recipe = PantryRecipeMacros.tally({
        'calories_kcal': 1100,
        'ingredients': [
          {
            'name': 'pechuga de pollo',
            'grams': 50,
            'kcal': 1100,
            'protein_g': 52,
            'carbs_g': 0,
            'fat_g': 0,
          },
          {
            'name': 'arroz cocido',
            'grams': 120,
            'kcal': 156,
            'protein_g': 3,
            'carbs_g': 34,
            'fat_g': 0,
          },
        ],
      });

      expect(recipe['calories_kcal'], 156);
      expect(recipe['ingredients'], [
        '50 g pechuga de pollo',
        '120 g arroz cocido',
      ]);
    });
  });

  group('PantryMealBudget', () {
    DailyNutritionSummary summary({
      required int budget,
      required int remaining,
    }) {
      return DailyNutritionSummary(
        day: DateTime(2026, 12, 10),
        baseCalorieGoal: budget,
        workoutCaloriesBurned: 0,
        calorieBudget: budget,
        caloriesEaten: budget - remaining,
        caloriesRemaining: remaining,
        targets: const MacroTargets(proteinG: 160, carbsG: 250, fatG: 70),
        eaten: const MacroTotals(),
        entriesByMeal: const <MealType, List<FoodEntry>>{},
      );
    }

    test('de mañana el plato es el desayuno, no el día entero', () {
      final day = summary(budget: 2400, remaining: 2400);

      expect(PantryMealBudget.mealAt(8), MealType.breakfast);
      expect(
        PantryMealBudget.calories(summary: day, meal: MealType.breakfast),
        600,
      );
      expect(
        PantryMealBudget.protein(
          dailyProteinG: 160,
          calorieBudget: 2400,
          plateCalories: 600,
        ),
        40,
      );
    });

    test('el almuerzo usa su parte y, si queda menos, se queda en lo que queda', () {
      final full = summary(budget: 2400, remaining: 2400);
      final late = summary(budget: 2400, remaining: 500);

      expect(PantryMealBudget.mealAt(13), MealType.lunch);
      expect(PantryMealBudget.calories(summary: full, meal: MealType.lunch), 840);
      expect(PantryMealBudget.calories(summary: late, meal: MealType.lunch), 500);
    });

    test('la cena y el snack también son una fracción del día', () {
      final day = summary(budget: 2400, remaining: 2400);

      expect(PantryMealBudget.mealAt(19), MealType.dinner);
      expect(PantryMealBudget.mealAt(22), MealType.snack);
      expect(PantryMealBudget.calories(summary: day, meal: MealType.dinner), 720);
      expect(PantryMealBudget.calories(summary: day, meal: MealType.snack), 240);
    });
  });
}
