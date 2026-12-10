import 'package:fitforge/core/utils/pantry_recipe_macros.dart';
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
}
