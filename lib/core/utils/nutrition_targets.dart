import 'dart:math' as math;

import '../../models/food_entry.dart';
import '../../models/profile.dart';
import 'calorie_budget_adjustment.dart';

abstract final class NutritionTargets {
  /// NASEM, Dietary Reference Intakes for Energy (2023), EER 3–18 años.
  /// kcal/día, cm y kg. Incluye actividad TOTAL y el coste de crecimiento.
  /// https://www.ncbi.nlm.nih.gov/books/NBK591021/
  static int? youthEnergy({
    required UserProfile profile,
    required int age,
    required double? weightKg,
  }) {
    final h = profile.heightCm;
    final w = weightKg;
    if (age < 13 ||
        age >= 18 ||
        h == null ||
        !h.isFinite ||
        h < 100 ||
        w == null ||
        profile.gender == null) {
      return null;
    }
    final male = switch (profile.activityLevel) {
          DailyActivityLevel.sedentary => -447.51 + 13.01 * h + 13.15 * w,
          DailyActivityLevel.moderate => 19.12 + 8.62 * h + 20.28 * w,
          DailyActivityLevel.high => -388.19 + 12.66 * h + 20.46 * w,
        } +
        3.68 * age +
        (age == 13 ? 25 : 20);
    final female = switch (profile.activityLevel) {
          DailyActivityLevel.sedentary => 55.59 + 8.43 * h + 17.07 * w,
          DailyActivityLevel.moderate => -297.54 + 12.77 * h + 14.73 * w,
          DailyActivityLevel.high => -189.55 + 11.74 * h + 18.34 * w,
        } -
        22.25 * age +
        (age == 13 ? 30 : 20);
    final kcal = switch (profile.gender) {
      Gender.male => male,
      Gender.female => female,
      _ => (male + female) / 2,
    };
    return (kcal + 1e-9).round();
  }

  /// Referencias orientativas, no prescripciones. El gasto neto por kg es un
  /// indicador de la carga del día que no mezcla repeticiones, minutos y metros.
  static MacroTargets macros({
    required int calorieGoal,
    required double weightKg,
    required UserProfile? profile,
    required bool isYouth,
    required double? bodyFatPct,
    required int workoutKcal,
    required bool enduranceSession,
  }) {
    if (isYouth) {
      // Distribución neutra dentro de AMDR. Sin objetivos de pérdida de peso.
      return _distribute(calorieGoal, calorieGoal * 0.15 / 4, 0.30);
    }
    final goal = (profile?.fitnessGoal ?? '').toLowerCase();
    final endurance = goal.contains('resistencia') ||
        goal.contains('endurance') ||
        enduranceSession ||
        (workoutKcal > 0 &&
            (profile?.runnerMode == true || profile?.hyroxMode == true));
    final load = (workoutKcal / (8 * weightKg)).clamp(0.0, 1.0);
    final reference = _proteinWeight(weightKg, profile, bodyFatPct);
    final mode = CalorieBudgetAdjustment.goalMode(goal);
    final proteinPerKg = switch (mode) {
      CalorieGoalMode.deficit => 2.0 + 0.2 * load,
      CalorieGoalMode.surplus when CalorieBudgetAdjustment.isStrength(goal) =>
        1.8 + 0.2 * load,
      CalorieGoalMode.surplus => 1.9 + 0.2 * load,
      CalorieGoalMode.maintenance when goal.contains('recomp') =>
        2.0 + 0.2 * load,
      _ => 1.6 + 0.1 * load,
    };
    var protein = reference * proteinPerKg;
    final trained = const {'intermedio', 'avanzado', 'intermediate', 'advanced'}
        .contains(profile?.experienceLevel?.toLowerCase());
    if (mode == CalorieGoalMode.deficit &&
        bodyFatPct != null &&
        trained &&
        bodyFatPct <= (profile?.gender == Gender.female ? 25 : 18)) {
      final leanKg = weightKg * (1 - bodyFatPct / 100);
      protein = leanKg * (2.3 + 0.3 * load);
    }

    // No desplazar los demás macros con una meta proteica desproporcionada.
    // En días de resistencia se reserva más energía para carbohidratos.
    final proteinLimit = (calorieGoal * 0.35 / 4).floorToDouble();
    final fatFraction = 0.28 - (endurance ? 0.02 : 0) - load * 0.02;
    return _distribute(
        calorieGoal, math.min(protein, proteinLimit), fatFraction);
  }

  /// Con composición consentida se limita el peso de referencia en función
  /// de la masa magra. Sin ella, sólo un cuarto del peso por encima de un
  /// IMC de referencia (27) aumenta la meta; no se infiere un % de grasa.
  static double _proteinWeight(
      double kg, UserProfile? profile, double? fatPct) {
    if (fatPct != null) {
      final lean = kg * (1 - fatPct / 100);
      final fraction = switch (profile?.gender) {
        Gender.male => 0.80,
        Gender.female => 0.70,
        _ => 0.75,
      };
      return math.min(kg, lean / fraction);
    }
    final h = profile?.heightCm;
    if (h == null || h < 100 || !h.isFinite) return kg;
    final reference = 27 * (h / 100) * (h / 100);
    return kg - 0.75 * math.max(0.0, kg - reference);
  }

  static MacroTargets _distribute(
      int kcal, double protein, double fatFraction) {
    final p = protein.round();
    // 9 ≡ 1 (mod 4). El gramo de grasa más cercano con este resto deja
    // carbohidratos enteros y garantiza 4P + 4C + 9G = kcal incluso en la UI.
    final remainder = kcal % 4;
    final f =
        ((kcal * fatFraction / 9 - remainder) / 4).round() * 4 + remainder;
    return MacroTargets(
      proteinG: p.toDouble(),
      fatG: f.toDouble(),
      carbsG: (kcal - p * 4 - f * 9) / 4,
      fiberG: kcal * 14 / 1000,
    );
  }
}
