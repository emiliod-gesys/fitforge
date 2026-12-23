import 'package:fitforge/core/utils/bmr_calculator.dart';
import 'package:fitforge/core/utils/calorie_budget_adjustment.dart';
import 'package:fitforge/core/utils/daily_nutrition_budget.dart';
import 'package:fitforge/core/utils/nutrition_targets.dart';
import 'package:fitforge/models/body_metric.dart';
import 'package:fitforge/models/nutrition_preferences.dart';
import 'package:fitforge/models/profile.dart';
import 'package:fitforge/models/workout.dart';
import 'package:flutter_test/flutter_test.dart';

UserProfile _adult({
  String goal = 'Mantenimiento',
  DailyActivityLevel activity = DailyActivityLevel.sedentary,
  NutritionPreferences nutrition = const NutritionPreferences(),
  int? adjustment,
  Gender gender = Gender.female,
  double weight = 100,
  double height = 160,
  int age = 50,
}) {
  return UserProfile(
    id: 'u1',
    bodyWeight: weight,
    age: age,
    gender: gender,
    heightCm: height,
    fitnessGoal: goal,
    activityLevel: activity,
    calorieAdjustmentPct: adjustment,
    nutrition: nutrition,
    createdAt: DateTime(2026, 1, 1),
  );
}

void main() {
  final day = DateTime(2026, 6, 15);

  test('los macros caben en el presupuesto de una mujer sedentaria', () {
    final summary = DailyNutritionBudget.build(
      day: day,
      entries: const [],
      workoutsCompletedOnDay: const [],
      profile: _adult(goal: 'Pérdida de grasa'),
    );
    final kcal = summary.targets.proteinG * 4 +
        summary.targets.carbsG * 4 +
        summary.targets.fatG * 9;
    expect(kcal, summary.calorieBudget);
    expect(summary.targets.carbsG, greaterThanOrEqualTo(0));
    expect(summary.targets.proteinG * 4,
        lessThanOrEqualTo(summary.calorieBudget * 0.35 + 4));
  });

  test('un cero guardado no se recalcula al cambiar el perfil', () {
    final workout = Workout(
      id: 'w1',
      userId: 'u1',
      name: 'Push',
      startedAt: day,
      completedAt: day.add(const Duration(hours: 1)),
      durationMinutes: 60,
      totalVolume: 5000,
      activeCaloriesKcal: 0,
    );
    final summary = DailyNutritionBudget.build(
      day: day,
      entries: const [],
      workoutsCompletedOnDay: [workout],
      profile: _adult(weight: 80, height: 180, age: 30, gender: Gender.male),
    );
    expect(summary.workoutCaloriesBurned, 0);
  });

  test('el crédito parcial no cambia las kcal mostradas', () {
    final workout = Workout(
      id: 'w1',
      userId: 'u1',
      name: 'Push',
      startedAt: day,
      completedAt: day.add(const Duration(hours: 1)),
      durationMinutes: 40,
      activeCaloriesKcal: 400,
      calorieConfidencePct: 40,
    );
    final summary = DailyNutritionBudget.build(
      day: day,
      entries: const [],
      workoutsCompletedOnDay: [workout],
      profile: _adult(
        goal: 'Pérdida de grasa',
        nutrition: const NutritionPreferences(
          workoutCreditPct: NutritionPreferences.automaticCredit,
        ),
      ),
    );
    expect(summary.workoutCaloriesBurned, 400);
    expect(summary.workoutCaloriesCredited, 280);
    expect(summary.calorieBudget, summary.baseCalorieGoal + 280);
  });

  test('el mantenimiento adaptativo no vuelve a sumar el entreno', () {
    final workout = Workout(
      id: 'w1',
      userId: 'u1',
      name: 'Push',
      startedAt: day,
      completedAt: day.add(const Duration(hours: 1)),
      activeCaloriesKcal: 400,
    );
    final summary = DailyNutritionBudget.build(
      day: day,
      entries: const [],
      workoutsCompletedOnDay: [workout],
      profile: _adult(
        nutrition: NutritionPreferences(
          adaptiveTdeeKcal: 2400,
          adaptiveAppliedAt: DateTime(2026, 6, 1),
        ),
      ),
    );
    expect(summary.isAdaptive, isTrue);
    expect(summary.workoutCaloriesBurned, 400);
    expect(summary.workoutCaloriesCredited, 0);
    expect(summary.calorieBudget, 2400);
  });

  test('Katch-McArdle usa grasa reciente y cae a Mifflin si está vieja', () {
    final profile = _adult(
      weight: 80,
      height: 180,
      age: 30,
      gender: Gender.male,
      nutrition: const NutritionPreferences(method: RestingEnergyMethod.katch),
    );
    final recent = {
      'body_fat': BodyMetricSnapshot(
        type: 'body_fat',
        rawValue: 20,
        measuredAt: DateTime(2026, 6, 1),
      ),
    };
    expect(
      BmrCalculator.calculate(profile: profile, snapshots: recent, asOf: day)!
          .round(),
      (370 + 21.6 * 64).round(),
    );
    final stale = {
      'body_fat': BodyMetricSnapshot(
        type: 'body_fat',
        rawValue: 20,
        measuredAt: DateTime(2026, 1, 1),
      ),
    };
    expect(
      BmrCalculator.calculate(profile: profile, snapshots: stale, asOf: day)!
          .round(),
      1780,
    );
  });

  test('un menor no recibe déficit ni suma otra vez el entreno', () {
    final profile = UserProfile(
      id: 'teen',
      bodyWeight: 60,
      age: 15,
      gender: Gender.male,
      heightCm: 170,
      fitnessGoal: 'Pérdida de grasa',
      activityLevel: DailyActivityLevel.moderate,
      createdAt: DateTime(2026, 1, 1),
    );
    final workout = Workout(
      id: 'w1',
      userId: 'teen',
      name: 'Push',
      startedAt: day,
      completedAt: day.add(const Duration(hours: 1)),
      activeCaloriesKcal: 300,
    );
    final summary = DailyNutritionBudget.build(
      day: day,
      entries: const [],
      workoutsCompletedOnDay: [workout],
      profile: profile,
    );
    final expected = NutritionTargets.youthEnergy(
      profile: profile,
      age: 15,
      weightKg: 60,
    );
    expect(summary.isYouth, isTrue);
    expect(summary.baseCalorieGoal, expected);
    expect(summary.calorieBudget, expected);
    expect(summary.workoutCaloriesCredited, 0);
    expect(BmrCalculator.calculate(profile: profile), isNull);
  });

  test('fuerza admite mantenimiento y un déficit guardado no se invierte', () {
    expect(CalorieBudgetAdjustment.adjustmentFromDisplay('Fuerza', 0), 0);
    expect(
      CalorieBudgetAdjustment.resolvedPercent('Hipertrofia', -15),
      8,
    );
    expect(
      CalorieBudgetAdjustment.goalMode('Recomposición corporal'),
      CalorieGoalMode.maintenance,
    );
  });

  test('los pasos sustituyen el nivel de actividad', () {
    final sedentary = DailyNutritionBudget.computeTdee(
      bmr: 1500,
      activityLevel: DailyActivityLevel.sedentary,
    );
    final stepped = DailyNutritionBudget.computeTdee(
      bmr: 1500,
      activityLevel: DailyActivityLevel.sedentary,
      preferences: const NutritionPreferences(nonTrainingSteps: 8000),
    );
    expect(sedentary, 1800);
    expect(stepped, greaterThan(sedentary));
  });
}
