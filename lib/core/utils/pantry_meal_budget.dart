import '../../models/food_entry.dart';

/// El Chef arma una comida, no el resto del día.
/// De mañana el restante es casi todo el presupuesto; el plato usa la porción
/// de esa comida y nunca pasa de lo que todavía queda.
abstract final class PantryMealBudget {
  static MealType mealAt(int hour) {
    if (hour < 11) return MealType.breakfast;
    if (hour < 16) return MealType.lunch;
    if (hour < 21) return MealType.dinner;
    return MealType.snack;
  }

  static int calories({
    DailyNutritionSummary? summary,
    required MealType meal,
  }) {
    if (summary == null) return 600;
    final share = summary.mealCalorieGoal(meal);
    if (summary.isYouth) return share;
    if (summary.caloriesRemaining <= 0) return share.clamp(250, 450);
    if (summary.caloriesRemaining < share) return summary.caloriesRemaining;
    return share;
  }

  static int protein({
    required double dailyProteinG,
    required int calorieBudget,
    required int plateCalories,
  }) {
    final budget = calorieBudget <= 0 ? plateCalories : calorieBudget;
    if (budget <= 0 || plateCalories <= 0) return 30;
    return (dailyProteinG * plateCalories / budget).round().clamp(15, 80);
  }
}
