import '../../models/body_metric.dart';
import '../../models/food_entry.dart';
import '../../models/manual_activity_entry.dart';
import '../../models/nutrition_preferences.dart';
import '../../models/profile.dart';
import '../../models/workout.dart';
import 'bmr_calculator.dart';
import 'calorie_budget_adjustment.dart';
import 'nutrition_targets.dart';
import 'workout_calorie_estimator.dart';

/// El editor, el perfil y el diario parten de la misma estimación.
class DailyEnergyPlan {
  final int? maintenanceKcal;
  final int adjustmentPct;
  final bool isAdaptive;
  final bool isYouth;
  final double? bodyFatPct;
  final bool compositionUnavailable;

  const DailyEnergyPlan({
    required this.maintenanceKcal,
    this.adjustmentPct = 0,
    this.isAdaptive = false,
    this.isYouth = false,
    this.bodyFatPct,
    this.compositionUnavailable = false,
  });

  bool get includesActivity => isAdaptive || isYouth;

  int get baseGoal {
    final maintenance = maintenanceKcal;
    if (maintenance == null) return 2200;
    if (isYouth) return maintenance;
    return CalorieBudgetAdjustment.goalFromTdee(maintenance, adjustmentPct);
  }
}

/// Calcula objetivo calórico diario, macros y balance con entrenos del día.
/// Las kcal importadas desde Apple Health / Health Connect no entran aquí (Fase A).
abstract final class DailyNutritionBudget {
  static DailyEnergyPlan plan({
    UserProfile? profile,
    Map<String, BodyMetricSnapshot>? bodyMetrics,
    DateTime? day,
    NutritionPreferences? preferences,
    int? adjustmentPct,
  }) {
    final date = day ?? DateTime.now();
    final age = BmrCalculator.ageAt(profile, date);
    final weight = BmrCalculator.resolveWeightKg(profile, bodyMetrics);
    if (age != null && age < 18) {
      return DailyEnergyPlan(
        isYouth: true,
        maintenanceKcal: NutritionTargets.youthEnergy(
          age: age,
          weightKg: weight,
          profile: profile!,
        ),
      );
    }
    final prefs =
        preferences ?? profile?.nutrition ?? const NutritionPreferences();
    final useFat = prefs.method != RestingEnergyMethod.mifflin && age != null;
    final fatPct =
        useFat ? BmrCalculator.recentBodyFatPct(bodyMetrics, asOf: date) : null;
    final calibrated = age != null && prefs.calibratedFor(date);
    final bmr = BmrCalculator.calculate(
      profile: profile,
      snapshots: bodyMetrics,
      asOf: date,
      method: prefs.method,
    );
    return DailyEnergyPlan(
      maintenanceKcal: calibrated
          ? prefs.adaptiveTdeeKcal
          : bmr == null
              ? null
              : computeTdee(
                  bmr: bmr,
                  activityLevel: profile!.activityLevel,
                  preferences: prefs,
                ),
      adjustmentPct: CalorieBudgetAdjustment.resolvedPercent(
        profile?.fitnessGoal,
        adjustmentPct ?? profile?.calorieAdjustmentPct,
      ),
      bodyFatPct: fatPct,
      compositionUnavailable: useFat && fatPct == null,
      isAdaptive: calibrated,
    );
  }

  static DailyNutritionSummary build({
    required DateTime day,
    required List<FoodEntry> entries,
    required List<Workout> workoutsCompletedOnDay,
    List<ManualActivityEntry> manualActivities = const [],
    UserProfile? profile,
    Map<String, BodyMetricSnapshot>? bodyMetrics,
  }) {
    final dayStart = DateTime(day.year, day.month, day.day);
    final dayEnd = DateTime(day.year, day.month, day.day + 1);

    final dayEntries = entries.where((e) {
      final local = e.loggedAt.toLocal();
      return !local.isBefore(dayStart) && local.isBefore(dayEnd);
    }).toList();

    final eaten = MacroTotals.fromEntries(dayEntries);
    final energy =
        plan(profile: profile, bodyMetrics: bodyMetrics, day: dayStart);
    final weightKg = BmrCalculator.resolveWeightKg(profile, bodyMetrics) ?? 70;

    var workoutBurned = 0;
    var workoutCredited = 0;
    var enduranceSession = false;
    final ids = <String>{};
    for (final workout in workoutsCompletedOnDay) {
      final completed = workout.completedAt?.toLocal();
      if (completed == null ||
          completed.isBefore(dayStart) ||
          !completed.isBefore(dayEnd) ||
          !ids.add(workout.id)) {
        continue;
      }
      final burned = WorkoutCalorieEstimator.resolvedActiveCalories(
        workout: workout,
        profile: profile,
        bodyMetrics: bodyMetrics,
      );
      workoutBurned += burned;
      enduranceSession |= workout.runnerSurface != null ||
          workout.runnerAvgPaceSecPerKm != null ||
          workout.hyroxValidationStatus != null;
      if (!energy.includesActivity) {
        final credit = workoutCreditPercent(
          profile: profile,
          confidencePct: workout.calorieConfidencePct,
        );
        workoutCredited += (burned * credit / 100).round();
      }
    }

    var manualBurned = 0;
    final dayActivities = <ManualActivityEntry>[];
    final activityIds = <String>{};
    for (final activity in manualActivities) {
      final local = activity.loggedAt.toLocal();
      if (!local.isBefore(dayStart) &&
          local.isBefore(dayEnd) &&
          activity.caloriesKcal > 0 &&
          activityIds.add(activity.id)) {
        dayActivities.add(activity);
        manualBurned += activity.caloriesKcal;
      }
    }

    final manualCredited = energy.includesActivity ? 0 : manualBurned;
    final calorieBudget = energy.baseGoal + workoutCredited + manualCredited;
    final eatenKcal = eaten.caloriesKcal;
    final balance = calorieBudget - eatenKcal;
    final remaining = balance.clamp(0, 99999);
    final surplus = (-balance).clamp(0, 99999);

    final targets = NutritionTargets.macros(
      calorieGoal: calorieBudget,
      weightKg: weightKg,
      profile: profile,
      isYouth: energy.isYouth,
      bodyFatPct: energy.bodyFatPct,
      workoutKcal: workoutBurned,
      enduranceSession: enduranceSession,
    );

    final byMeal = <MealType, List<FoodEntry>>{
      for (final meal in MealType.values) meal: [],
    };
    for (final entry in dayEntries) {
      byMeal[entry.mealType]!.add(entry);
    }
    for (final list in byMeal.values) {
      list.sort((a, b) => a.loggedAt.compareTo(b.loggedAt));
    }

    return DailyNutritionSummary(
      day: dayStart,
      baseCalorieGoal: energy.baseGoal,
      workoutCaloriesBurned: workoutBurned,
      manualActivityCaloriesBurned: manualBurned,
      workoutCaloriesCredited: workoutCredited,
      manualActivityCaloriesCredited: manualCredited,
      isAdaptive: energy.isAdaptive,
      isYouth: energy.isYouth,
      compositionUnavailable: energy.compositionUnavailable,
      calorieBudget: calorieBudget,
      caloriesEaten: eatenKcal,
      caloriesRemaining: remaining,
      caloriesSurplus: surplus,
      targets: targets,
      eaten: eaten,
      entriesByMeal: byMeal,
      manualActivities: dayActivities,
      bmrAvailable: energy.maintenanceKcal != null,
    );
  }

  static int computeTdee({
    required double bmr,
    required DailyActivityLevel activityLevel,
    NutritionPreferences preferences = const NutritionPreferences(),
  }) {
    // Interpolación orientativa entre los niveles, no kcal por paso. Los pasos
    // sustituyen a la categoría. El trabajo sólo añade esfuerzo no contado.
    final steps = preferences.nonTrainingSteps;
    final movement = steps == null
        ? activityLevel.tdeeFactor
        : 1.2 + (steps - 2000).clamp(0, 13500) / 25000;
    final work = switch (preferences.physicalWork) {
      PhysicalWork.none => 0.0,
      PhysicalWork.moderate => 0.06,
      PhysicalWork.heavy => 0.12,
    };
    final factor = (movement + work).clamp(1.2, 1.85);
    // Evita que el error de coma flotante redondee x.5 distinto de Postgres.
    return (bmr * factor + 1e-9).round();
  }

  /// Política voluntaria de presupuesto, no un ajuste al gasto fisiológico.
  /// Las sesiones antiguas sin indicador se tratan como confianza media.
  static int workoutCreditPercent({
    UserProfile? profile,
    int? confidencePct,
  }) {
    final pct = profile?.nutrition.workoutCreditPct ?? 100;
    if (pct != NutritionPreferences.automaticCredit) return pct.clamp(0, 100);
    final confidence = confidencePct ?? 60;
    final deficit = CalorieBudgetAdjustment.goalMode(profile?.fitnessGoal) ==
        CalorieGoalMode.deficit;
    if (confidence >= 80) return 100;
    if (confidence >= 55) return deficit ? 85 : 95;
    return deficit ? 70 : 85;
  }

  static bool isSameCalendarDay(DateTime a, DateTime b) {
    final la = a.toLocal();
    final lb = b.toLocal();
    return la.year == lb.year && la.month == lb.month && la.day == lb.day;
  }
}
