import 'dart:convert';

import '../../models/food_entry.dart';
import 'food_serving_parser.dart';

/// Parsea la respuesta JSON de estimación nutricional por IA.
abstract final class FoodEstimateParser {
  /// Serializa la estimación previa para correcciones incrementales.
  static Map<String, dynamic> toRevisionContext(FoodNutritionEstimate estimate) {
    return {
      'name': estimate.name,
      'brand': estimate.brand,
      'calories_kcal': estimate.caloriesKcal,
      'protein_g': estimate.proteinG,
      'carbs_g': estimate.carbsG,
      'fat_g': estimate.fatG,
      'fiber_g': estimate.fiberG,
      'serving_description': estimate.servingDescription,
      'reference_amount_g': estimate.referenceAmount,
      'ingredients': estimate.ingredients,
      if (estimate.ingredientPortions.isNotEmpty)
        'ingredient_portions': estimate.ingredientPortions.map((p) => p.toJson()).toList(),
    };
  }

  static List<FoodIngredientPortion> parseIngredientPortions(dynamic raw) {
    if (raw is! List) return const [];
    final portions = <FoodIngredientPortion>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final portion = FoodIngredientPortion.fromJson(Map<String, dynamic>.from(item));
      if (portion.name.isEmpty || portion.gramsG <= 0) continue;
      portions.add(portion);
    }
    return portions;
  }

  static List<String> ingredientNamesFromPortions(List<FoodIngredientPortion> portions) {
    return portions.map((portion) => portion.name).toList();
  }

  static bool correctionImpliesRemoval(String correction) {
    final lower = correction.toLowerCase();
    const markers = [
      'sin ',
      'quitar',
      'elimina',
      'remove',
      'no hay',
      'no lleva',
      'no tiene',
      'solo ',
      'solamente',
    ];
    return markers.any(lower.contains);
  }

  static bool ingredientRejectedByCorrection(String ingredient, String correction) {
    final ing = ingredient.toLowerCase().trim();
    if (ing.isEmpty) return false;
    final lower = correction.toLowerCase();
    const prefixes = ['no es ', 'no era ', 'no son ', 'sin '];
    for (final prefix in prefixes) {
      final index = lower.indexOf(prefix);
      if (index < 0) continue;
      final after = lower.substring(index + prefix.length);
      if (after.contains(ing)) return true;
    }
    return false;
  }

  /// Evita que una corrección puntual borre ingredientes no mencionados.
  static FoodNutritionEstimate stabilizeRevision({
    required FoodNutritionEstimate previous,
    required FoodNutritionEstimate revised,
    required String correction,
  }) {
    if (correctionImpliesRemoval(correction)) return revised;
    if (previous.ingredients.isEmpty && previous.ingredientPortions.isEmpty) return revised;

    final mergedIngredients = <String>[...revised.ingredients];
    for (final ingredient in previous.ingredients) {
      if (ingredientRejectedByCorrection(ingredient, correction)) continue;
      final alreadyListed = mergedIngredients.any(
        (item) => item.toLowerCase() == ingredient.toLowerCase(),
      );
      if (!alreadyListed) mergedIngredients.add(ingredient);
    }

    final mergedPortions = <FoodIngredientPortion>[...revised.ingredientPortions];
    for (final portion in previous.ingredientPortions) {
      if (ingredientRejectedByCorrection(portion.name, correction)) continue;
      final alreadyListed = mergedPortions.any(
        (item) => item.name.toLowerCase() == portion.name.toLowerCase(),
      );
      if (!alreadyListed) mergedPortions.add(portion);
    }

    final ingredientsChanged = mergedIngredients.length > revised.ingredients.length;
    final portionsChanged = mergedPortions.length > revised.ingredientPortions.length;
    if (!ingredientsChanged && !portionsChanged) return revised;

    return FoodNutritionEstimate(
      name: revised.name,
      brand: revised.brand,
      caloriesKcal: revised.caloriesKcal,
      proteinG: revised.proteinG,
      carbsG: revised.carbsG,
      fatG: revised.fatG,
      fiberG: revised.fiberG,
      servingDescription: revised.servingDescription ?? previous.servingDescription,
      ingredients: ingredientsChanged ? mergedIngredients : revised.ingredients,
      ingredientPortions: portionsChanged ? mergedPortions : revised.ingredientPortions,
      referenceAmount: revised.referenceAmount > 0 ? revised.referenceAmount : previous.referenceAmount,
      amountUnit: revised.amountUnit.isNotEmpty ? revised.amountUnit : previous.amountUnit,
    );
  }

  static FoodNutritionEstimate? parse(String response) {
    try {
      final cleaned = response.replaceAll(RegExp(r'```json|```'), '').trim();
      final start = cleaned.indexOf('{');
      final end = cleaned.lastIndexOf('}');
      if (start < 0 || end <= start) return null;

      final json = jsonDecode(cleaned.substring(start, end + 1));
      if (json is! Map<String, dynamic>) return null;

      final name = json['name'] as String?;
      if (name == null || name.isEmpty) return null;

      final servingRaw = json['serving_description'] as String?;
      final unit = FoodServingParser.unitFromDescription(servingRaw);
      final refFromJson = _readNum(json, const [
        'reference_amount_g',
        'reference_amount',
        'amount_g',
        'grams',
        'weight_g',
      ])?.toDouble();
      final parsedFromServing = FoodServingParser.amountFromDescription(servingRaw);
      final referenceAmount = refFromJson ?? parsedFromServing ?? 100.0;
      final servingDescription = servingRaw != null && servingRaw.trim().isNotEmpty
          ? servingRaw.trim()
          : (refFromJson != null || parsedFromServing != null)
              ? FoodServingParser.formatAmount(referenceAmount, unit)
              : null;

      final ingredientPortions = parseIngredientPortions(
        json['ingredient_portions'] ?? json['ingredients_portions'] ?? json['portions'],
      );
      final ingredientsRaw = (json['ingredients'] as List?)?.map((e) => e.toString()).toList() ?? const [];
      final ingredients = ingredientPortions.isNotEmpty
          ? ingredientNamesFromPortions(ingredientPortions)
          : ingredientsRaw;

      return FoodNutritionEstimate(
        name: name,
        brand: json['brand'] as String?,
        caloriesKcal: _readNum(json, const [
              'calories_kcal',
              'calories',
              'kcal',
              'calorias',
              'calorías',
            ])
                ?.round()
                .clamp(0, 9999) ??
            0,
        proteinG: _readNum(json, const ['protein_g', 'protein', 'proteina', 'proteína'])?.toDouble() ?? 0,
        carbsG: _readNum(json, const ['carbs_g', 'carbohydrates_g', 'carbs', 'carbohidratos'])?.toDouble() ?? 0,
        fatG: _readNum(json, const ['fat_g', 'fat', 'fats', 'grasa', 'grasas'])?.toDouble() ?? 0,
        fiberG: _readNum(json, const ['fiber_g', 'fibre_g', 'fiber', 'fibra'])?.toDouble() ?? 0,
        sugarG: _readNum(json, const ['sugar_g', 'sugars_g', 'azucar_g', 'azúcares_g'])?.toDouble(),
        sodiumMg: _readNum(json, const ['sodium_mg', 'sodio_mg'])?.toDouble(),
        saturatedFatG: _readNum(json, const ['saturated_fat_g', 'grasa_saturada_g'])?.toDouble(),
        servingDescription: servingDescription,
        ingredients: ingredients,
        ingredientPortions: ingredientPortions,
        referenceAmount: referenceAmount,
        amountUnit: unit,
      );
    } catch (_) {
      return null;
    }
  }

  static num? _readNum(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is num) return value;
      if (value is String) {
        final parsed = num.tryParse(value.trim().replaceAll(',', '.'));
        if (parsed != null) return parsed;
      }
    }
    return null;
  }
}
