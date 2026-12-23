import '../core/utils/food_serving_parser.dart';
import '../core/utils/json_parsing.dart';
import '../core/utils/supabase_datetime.dart';
import 'manual_activity_entry.dart';

enum MealType {
  breakfast,
  lunch,
  dinner,
  snack;

  String toJson() => name;

  static MealType fromJson(String? value) {
    return MealType.values.firstWhere(
      (m) => m.name == value,
      orElse: () => MealType.snack,
    );
  }
}

enum FoodEntrySource {
  manual,
  quick,
  search,
  aiPhoto,
  aiText,
  barcode;

  String toJson() => switch (this) {
        FoodEntrySource.aiPhoto => 'ai_photo',
        FoodEntrySource.aiText => 'ai_text',
        _ => name,
      };

  static FoodEntrySource fromJson(String? value) {
    switch (value) {
      case 'quick':
        return FoodEntrySource.quick;
      case 'search':
        return FoodEntrySource.search;
      case 'ai_photo':
        return FoodEntrySource.aiPhoto;
      case 'ai_text':
        return FoodEntrySource.aiText;
      case 'barcode':
        return FoodEntrySource.barcode;
      default:
        return FoodEntrySource.manual;
    }
  }
}

class FoodEntry {
  final String id;
  final String userId;
  final DateTime loggedAt;
  final MealType mealType;
  final String name;
  final String? brand;
  final int caloriesKcal;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final double? sugarG;
  final double? sodiumMg;
  final double? saturatedFatG;
  final String? servingDescription;
  final FoodEntrySource source;
  final String? notes;

  const FoodEntry({
    required this.id,
    required this.userId,
    required this.loggedAt,
    required this.mealType,
    required this.name,
    this.brand,
    required this.caloriesKcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.fiberG = 0,
    this.sugarG,
    this.sodiumMg,
    this.saturatedFatG,
    this.servingDescription,
    this.source = FoodEntrySource.manual,
    this.notes,
  });

  factory FoodEntry.fromJson(Map<String, dynamic> json) {
    return FoodEntry(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      loggedAt: SupabaseDateTime.parse(json['logged_at'] as String),
      mealType: MealType.fromJson(json['meal_type'] as String?),
      name: json['name'] as String? ?? '',
      brand: json['brand'] as String?,
      caloriesKcal: parseJsonInt(json['calories_kcal']),
      proteinG: (json['protein_g'] as num?)?.toDouble() ?? 0,
      carbsG: (json['carbs_g'] as num?)?.toDouble() ?? 0,
      fatG: (json['fat_g'] as num?)?.toDouble() ?? 0,
      fiberG: (json['fiber_g'] as num?)?.toDouble() ?? 0,
      sugarG: (json['sugar_g'] as num?)?.toDouble(),
      sodiumMg: (json['sodium_mg'] as num?)?.toDouble(),
      saturatedFatG: (json['saturated_fat_g'] as num?)?.toDouble(),
      servingDescription: json['serving_description'] as String?,
      source: FoodEntrySource.fromJson(json['source'] as String?),
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toInsertJson() => {
        'meal_type': mealType.toJson(),
        'name': name,
        if (brand != null) 'brand': brand,
        'calories_kcal': caloriesKcal,
        'protein_g': proteinG,
        'carbs_g': carbsG,
        'fat_g': fatG,
        'fiber_g': fiberG,
        if (sugarG != null) 'sugar_g': sugarG,
        if (sodiumMg != null) 'sodium_mg': sodiumMg,
        if (saturatedFatG != null) 'saturated_fat_g': saturatedFatG,
        if (servingDescription != null) 'serving_description': servingDescription,
        'source': source.toJson(),
        if (notes != null) 'notes': notes,
        'logged_at': loggedAt.toUtc().toIso8601String(),
      };
}

class MacroTotals {
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final int caloriesKcal;

  const MacroTotals({
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
    this.fiberG = 0,
    this.caloriesKcal = 0,
  });

  static const zero = MacroTotals();

  MacroTotals operator +(MacroTotals other) => MacroTotals(
        proteinG: proteinG + other.proteinG,
        carbsG: carbsG + other.carbsG,
        fatG: fatG + other.fatG,
        fiberG: fiberG + other.fiberG,
        caloriesKcal: caloriesKcal + other.caloriesKcal,
      );

  static MacroTotals fromEntries(Iterable<FoodEntry> entries) {
    var protein = 0.0;
    var carbs = 0.0;
    var fat = 0.0;
    var fiber = 0.0;
    var kcal = 0;
    for (final e in entries) {
      protein += e.proteinG;
      carbs += e.carbsG;
      fat += e.fatG;
      fiber += e.fiberG;
      kcal += e.caloriesKcal;
    }
    return MacroTotals(
      proteinG: protein,
      carbsG: carbs,
      fatG: fat,
      fiberG: fiber,
      caloriesKcal: kcal,
    );
  }
}

class MacroTargets {
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;

  const MacroTargets({
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.fiberG = 30,
  });
}

/// Componente del plato con peso estimado (foto IA).
class FoodIngredientPortion {
  final String name;
  final double gramsG;

  const FoodIngredientPortion({
    required this.name,
    required this.gramsG,
  });

  FoodIngredientPortion scaledBy(double factor) {
    if (factor == 1) return this;
    return FoodIngredientPortion(
      name: name,
      gramsG: gramsG * factor,
    );
  }

  factory FoodIngredientPortion.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] as String?)?.trim() ?? '';
    final grams = (json['grams_g'] as num?)?.toDouble() ??
        (json['grams'] as num?)?.toDouble() ??
        0;
    return FoodIngredientPortion(name: name, gramsG: grams);
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'grams_g': gramsG,
      };
}

class FoodNutritionEstimate {
  final String name;
  final int caloriesKcal;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final double? sugarG;
  final double? sodiumMg;
  final double? saturatedFatG;
  final String? servingDescription;
  final String? brand;
  final List<String> ingredients;
  final List<FoodIngredientPortion> ingredientPortions;
  /// Cantidad de referencia (g o ml) para la que aplican los macros anteriores.
  final double referenceAmount;
  final String amountUnit;

  const FoodNutritionEstimate({
    required this.name,
    required this.caloriesKcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.fiberG = 0,
    this.sugarG,
    this.sodiumMg,
    this.saturatedFatG,
    this.servingDescription,
    this.brand,
    this.ingredients = const [],
    this.ingredientPortions = const [],
    this.referenceAmount = 100,
    this.amountUnit = 'g',
  });

  factory FoodNutritionEstimate.fromEntry(FoodEntry entry) {
    final unit = FoodServingParser.unitFromDescription(entry.servingDescription);
    final parsed = FoodServingParser.amountFromDescription(entry.servingDescription);
    final reference = parsed ?? 100.0;

    return FoodNutritionEstimate(
      name: entry.name,
      brand: entry.brand,
      caloriesKcal: entry.caloriesKcal,
      proteinG: entry.proteinG,
      carbsG: entry.carbsG,
      fatG: entry.fatG,
      fiberG: entry.fiberG,
      sugarG: entry.sugarG,
      sodiumMg: entry.sodiumMg,
      saturatedFatG: entry.saturatedFatG,
      servingDescription: entry.servingDescription,
      ingredients: const [],
      ingredientPortions: const [],
      referenceAmount: reference,
      amountUnit: unit,
    );
  }

  FoodNutritionEstimate scaledTo(double amount) {
    if (referenceAmount <= 0 || amount <= 0) return this;
    final factor = amount / referenceAmount;
    return FoodNutritionEstimate(
      name: name,
      brand: brand,
      caloriesKcal: (caloriesKcal * factor).round(),
      proteinG: proteinG * factor,
      carbsG: carbsG * factor,
      fatG: fatG * factor,
      fiberG: fiberG * factor,
      sugarG: sugarG != null ? sugarG! * factor : null,
      sodiumMg: sodiumMg != null ? sodiumMg! * factor : null,
      saturatedFatG: saturatedFatG != null ? saturatedFatG! * factor : null,
      servingDescription: FoodServingParser.formatAmount(amount, amountUnit),
      ingredients: ingredients,
      ingredientPortions: ingredientPortions
          .map((portion) => portion.scaledBy(factor))
          .toList(),
      referenceAmount: amount,
      amountUnit: amountUnit,
    );
  }

  /// Ajusta los gramos de un ingrediente individual y recalcula el plato proporcionalmente.
  FoodNutritionEstimate withAdjustedIngredientGrams(int index, double deltaGrams) {
    if (index < 0 || index >= ingredientPortions.length) return this;
    final oldTotal = ingredientPortions.fold<double>(0, (s, p) => s + p.gramsG);
    if (oldTotal <= 0) return this;

    final updatedPortions = List<FoodIngredientPortion>.from(ingredientPortions);
    final current = updatedPortions[index];
    final nextGrams = (current.gramsG + deltaGrams).clamp(5.0, 2000.0);
    updatedPortions[index] = FoodIngredientPortion(
      name: current.name,
      gramsG: nextGrams,
    );

    final newTotal = updatedPortions.fold<double>(0, (s, p) => s + p.gramsG);
    final factor = newTotal / oldTotal;
    return copyWith(
      caloriesKcal: (caloriesKcal * factor).round(),
      proteinG: proteinG * factor,
      carbsG: carbsG * factor,
      fatG: fatG * factor,
      fiberG: fiberG * factor,
      sugarG: sugarG != null ? sugarG! * factor : null,
      sodiumMg: sodiumMg != null ? sodiumMg! * factor : null,
      saturatedFatG: saturatedFatG != null ? saturatedFatG! * factor : null,
      ingredientPortions: updatedPortions,
      ingredients: updatedPortions.map((p) => p.name).toList(),
      referenceAmount: newTotal,
      servingDescription: FoodServingParser.formatAmount(newTotal, amountUnit),
    );
  }

  /// Elimina un ingrediente del desglose y descuenta su peso proporcional.
  FoodNutritionEstimate withRemovedIngredientAt(int index) {
    if (index < 0 ||
        index >= ingredientPortions.length ||
        ingredientPortions.length <= 1) {
      return this;
    }
    final oldTotal = ingredientPortions.fold<double>(0, (s, p) => s + p.gramsG);
    if (oldTotal <= 0) return this;

    final updatedPortions = List<FoodIngredientPortion>.from(ingredientPortions)
      ..removeAt(index);
    final newTotal = updatedPortions.fold<double>(0, (s, p) => s + p.gramsG);
    final factor = (newTotal / oldTotal).clamp(0.05, 1.0);
    return copyWith(
      caloriesKcal: (caloriesKcal * factor).round(),
      proteinG: proteinG * factor,
      carbsG: carbsG * factor,
      fatG: fatG * factor,
      fiberG: fiberG * factor,
      sugarG: sugarG != null ? sugarG! * factor : null,
      sodiumMg: sodiumMg != null ? sodiumMg! * factor : null,
      saturatedFatG: saturatedFatG != null ? saturatedFatG! * factor : null,
      ingredientPortions: updatedPortions,
      ingredients: updatedPortions.map((p) => p.name).toList(),
      referenceAmount: newTotal,
      servingDescription: FoodServingParser.formatAmount(newTotal, amountUnit),
    );
  }

  FoodNutritionEstimate copyWith({
    String? name,
    int? caloriesKcal,
    double? proteinG,
    double? carbsG,
    double? fatG,
    double? fiberG,
    double? sugarG,
    double? sodiumMg,
    double? saturatedFatG,
    String? servingDescription,
    String? brand,
    List<String>? ingredients,
    List<FoodIngredientPortion>? ingredientPortions,
    double? referenceAmount,
    String? amountUnit,
  }) {
    return FoodNutritionEstimate(
      name: name ?? this.name,
      caloriesKcal: caloriesKcal ?? this.caloriesKcal,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatG: fatG ?? this.fatG,
      fiberG: fiberG ?? this.fiberG,
      sugarG: sugarG ?? this.sugarG,
      sodiumMg: sodiumMg ?? this.sodiumMg,
      saturatedFatG: saturatedFatG ?? this.saturatedFatG,
      servingDescription: servingDescription ?? this.servingDescription,
      brand: brand ?? this.brand,
      ingredients: ingredients ?? this.ingredients,
      ingredientPortions: ingredientPortions ?? this.ingredientPortions,
      referenceAmount: referenceAmount ?? this.referenceAmount,
      amountUnit: amountUnit ?? this.amountUnit,
    );
  }
}

class DailyNutritionSummary {
  final DateTime day;
  final int baseCalorieGoal;
  final int workoutCaloriesBurned;
  final int manualActivityCaloriesBurned;
  /// La actividad estimada se muestra completa, aunque no modifique la meta.
  final int workoutCaloriesCredited;
  final int manualActivityCaloriesCredited;
  final bool isAdaptive;
  final bool isYouth;
  final bool compositionUnavailable;
  final int calorieBudget;
  final int caloriesEaten;
  final int caloriesRemaining;
  final int caloriesSurplus;
  final MacroTargets targets;
  final MacroTotals eaten;
  final Map<MealType, List<FoodEntry>> entriesByMeal;
  final List<ManualActivityEntry> manualActivities;
  final bool bmrAvailable;

  const DailyNutritionSummary({
    required this.day,
    required this.baseCalorieGoal,
    required this.workoutCaloriesBurned,
    this.manualActivityCaloriesBurned = 0,
    int? workoutCaloriesCredited,
    int? manualActivityCaloriesCredited,
    this.isAdaptive = false,
    this.isYouth = false,
    this.compositionUnavailable = false,
    required this.calorieBudget,
    required this.caloriesEaten,
    required this.caloriesRemaining,
    this.caloriesSurplus = 0,
    required this.targets,
    required this.eaten,
    required this.entriesByMeal,
    this.manualActivities = const [],
    this.bmrAvailable = true,
  })  : workoutCaloriesCredited = workoutCaloriesCredited ?? workoutCaloriesBurned,
        manualActivityCaloriesCredited =
            manualActivityCaloriesCredited ?? manualActivityCaloriesBurned;

  int get totalCaloriesBurned => workoutCaloriesBurned + manualActivityCaloriesBurned;
  int get totalCaloriesCredited => workoutCaloriesCredited + manualActivityCaloriesCredited;

  bool get isCaloricSurplus => caloriesSurplus > 0;

  MacroTotals eatenForMeal(MealType meal) => MacroTotals.fromEntries(entriesByMeal[meal] ?? const []);

  int mealCalorieGoal(MealType meal) {
    final fraction = switch (meal) {
      MealType.breakfast => 0.25,
      MealType.lunch => 0.35,
      MealType.dinner => 0.30,
      MealType.snack => 0.10,
    };
    return (calorieBudget * fraction).round();
  }
}
