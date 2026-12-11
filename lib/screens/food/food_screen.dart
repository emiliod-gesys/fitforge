import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';

import '../../core/utils/workout_calorie_estimator.dart';

import '../../l10n/l10n_extensions.dart';

import '../../models/food_entry.dart';

import '../../providers/app_providers.dart';
import '../../providers/onboarding_progress_provider.dart';

import '../../core/subscription/plan_upgrade.dart';
import '../../core/theme/app_accent.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/tutorials/tutorial_targets.dart';
import 'meal_planner_screen.dart';
import '../../widgets/fitforge_app_bar.dart';
import '../../widgets/fitforge_loading_indicator.dart';
import '../../widgets/food/calorie_budget_editor_sheet.dart';
import '../../widgets/food/energy_output_section.dart';
import '../../widgets/food/food_budget_header.dart';
import '../../widgets/food/food_week_strip.dart';
import '../../widgets/food/macro_chip_grid.dart';
import '../../widgets/food/manual_activity_sheet.dart';
import '../../widgets/food/meal_timeline.dart';
import '../../widgets/food/water_intake_section.dart';
import '../../core/utils/water_goal_calculator.dart';
import 'food_add_screen.dart';

class FoodScreen extends ConsumerWidget {
  const FoodScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    final day = ref.watch(foodSelectedDayProvider);

    final anchored = ref.watch(foodDayAnchoredOnProvider);

    final today = foodCalendarDay(DateTime.now());

    if (foodCalendarDay(anchored) != today &&
        foodCalendarDay(day) == foodCalendarDay(anchored)) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => reconcileFoodSelectedDay(ref));

      return const FitForgeLoadingScreen();
    }

    final summaryAsync = ref.watch(dailyNutritionProvider);

    void invalidateNutrition() {
      ref.invalidate(dailyNutritionProvider);

      ref.invalidate(foodEntriesProvider);

      ref.invalidate(foodDayWorkoutsProvider);

      ref.invalidate(manualActivitiesProvider);

      ref.invalidate(waterEntriesProvider);
    }

    final mealLocked = mealPlannerEntryLocked(ref.watch(profileProvider));

    return Scaffold(
      appBar: FitForgeAppBar(
        title: l10n.foodTitle,
        showBrandMark: true,
        actions: [
          IconButton(
            tooltip: Localizations.localeOf(context).languageCode == 'en'
                ? 'AI Meal Planner'
                : 'Menú semanal IA',
            icon: PlanFeatureLock(
              locked: mealLocked,
              child: Icon(
                Icons.calendar_month_rounded,
                color: context.accentColor,
              ),
            ),
            onPressed: () => openMealPlanner(context, ref),
          ),
        ],
      ),
      body: _FoodBody(
        summaryAsync: summaryAsync,
        day: day,
        onRefresh: () async => invalidateNutrition(),
        onDeleteEntry: (entryId) async {
          await ref.read(foodServiceProvider).deleteEntry(entryId);
          invalidateNutrition();
          final onboarding = ref.read(onboardingProgressProvider);
          if (onboarding.practiceFoodEntryId == entryId) {
            ref.read(onboardingProgressProvider.notifier).markFoodDeleted();
            if (context.mounted && context.canPop()) {
              context.pop();
            }
          }
        },
        onDeleteActivity: (activityId) async {
          await ref.read(activityLogServiceProvider).deleteEntry(activityId);

          invalidateNutrition();
        },
        onAdd: (meal, selectedDay) {
          ref.read(foodAddRouteArgsProvider.notifier).state = FoodAddRouteArgs(
            mealType: meal,
            day: selectedDay,
          );
          context.push('/food/add', extra: {'meal': meal, 'day': selectedDay});
        },
        onAddActivity: (selectedDay) => ManualActivitySheet.show(
          context,
          service: ref.read(activityLogServiceProvider),
          day: selectedDay,
          onSaved: invalidateNutrition,
        ),
        onDayChanged: (d) => selectFoodDay(ref, d),
      ),
    );
  }
}

class _FoodBody extends ConsumerWidget {
  final AsyncValue<DailyNutritionSummary> summaryAsync;

  final DateTime day;

  final Future<void> Function() onRefresh;

  final Future<void> Function(String entryId) onDeleteEntry;

  final Future<void> Function(String activityId) onDeleteActivity;

  final void Function(MealType meal, DateTime day) onAdd;

  final void Function(DateTime day) onAddActivity;

  final ValueChanged<DateTime> onDayChanged;

  const _FoodBody({
    required this.summaryAsync,
    required this.day,
    required this.onRefresh,
    required this.onDeleteEntry,
    required this.onDeleteActivity,
    required this.onAdd,
    required this.onAddActivity,
    required this.onDayChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    if (summaryAsync.hasError && !summaryAsync.hasValue) {
      return Center(child: Text(l10n.errorGeneric('${summaryAsync.error}')));
    }

    if (!summaryAsync.hasValue) {
      return const FitForgeLoadingScreen();
    }

    final summary = summaryAsync.value!;

    final normalizedDay = DateTime(day.year, day.month, day.day);

    final onboarding = ref.watch(onboardingProgressProvider);

    final showOnboardingBanner = onboarding.practiceFoodEntryId != null &&
        !onboarding.foodTutorialCompleted;

    final profile = ref.watch(profileProvider).valueOrNull;

    final bodyMetrics = ref.watch(bodyMetricSnapshotsProvider).valueOrNull;

    final workouts =
        ref.watch(foodDayWorkoutsProvider(normalizedDay)).valueOrNull ??
            const [];

    final workoutItems = workouts
        .map(
          (workout) => WorkoutEnergyItem(
            name: l10n.workoutDisplayName(workout.name),
            kcal: WorkoutCalorieEstimator.resolvedActiveCalories(
              workout: workout,
              profile: profile,
              bodyMetrics: bodyMetrics,
            ),
          ),
        )
        .toList();

    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: onRefresh,
          color: context.accentColor,
          child: ListView(
            key: const PageStorageKey<String>('food-tab-scroll'),
            padding: AppTokens.pagePaddingWithBottomInset(context),
            children: [
              if (showOnboardingBanner) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: context.accentColor.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.school_outlined,
                          color: context.accentColor, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.onboardingFoodPracticeBanner,
                          style: const TextStyle(fontSize: 13, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              FoodWeekStrip(
                key: TutorialTargets.foodWeekKey,
                selectedDay: normalizedDay,
                onChanged: onDayChanged,
              ),
              const SizedBox(height: 20),
              FoodBudgetHeader(
                key: TutorialTargets.foodBudgetKey,
                summary: summary,
                l10n: l10n,
              ),
              const SizedBox(height: 12),
              _FoodSmartQuickBar(selectedDay: normalizedDay),
              const SizedBox(height: 16),
              MacroChipGrid(
                eaten: summary.eaten,
                targets: summary.targets,
                proteinLabel: l10n.macroProtein,
                carbsLabel: l10n.macroCarbs,
                fatLabel: l10n.macroFat,
                fiberLabel: l10n.macroFiber,
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: TutorialTargets.foodBudgetEditKey,
                  onPressed: () => CalorieBudgetEditorSheet.show(
                    context,
                    profile: profile,
                    bodyMetrics: bodyMetrics,
                    onSaved: () => ref.invalidate(dailyNutritionProvider),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: context.accentColor,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    l10n.foodEditCalorieBudget,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: context.accentColor,
                      decoration: TextDecoration.underline,
                      decorationColor:
                          context.accentColor.withValues(alpha: 0.65),
                    ),
                  ),
                ),
              ),
              if (!summary.bmrAvailable) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    l10n.foodBmrMissingHint,
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 13),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Builder(
                builder: (context) {
                  final waterAsync = ref.watch(waterEntriesProvider);
                  final entries = waterAsync.valueOrNull ?? const [];
                  final goal = WaterGoalCalculator.goalMl(
                    profile: profile,
                    bodyMetrics: bodyMetrics,
                  );
                  final hasWeight = (bodyMetrics?['weight']?.valueKg ??
                              profile?.bodyWeight) !=
                          null &&
                      ((bodyMetrics?['weight']?.valueKg ??
                              profile?.bodyWeight)! >
                          20);

                  return WaterIntakeSection(
                    day: normalizedDay,
                    entries: entries,
                    goalMl: goal,
                    goalFromMetrics: hasWeight,
                    onChanged: () => ref.invalidate(waterEntriesProvider),
                  );
                },
              ),
              const SizedBox(height: 28),
              Text(
                l10n.foodMealsTitle,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              MealTimeline(
                summary: summary,
                l10n: l10n,
                onAdd: (meal) => onAdd(meal, normalizedDay),
                onDeleteEntry: (id) => onDeleteEntry(id),
              ),
              const SizedBox(height: 28),
              EnergyOutputSection(
                l10n: l10n,
                workoutItems: workoutItems,
                manualActivities: summary.manualActivities,
                onAddActivity: () => onAddActivity(normalizedDay),
                onDeleteActivity: (id) => onDeleteActivity(id),
              ),
            ],
          ),
        ),
        if (summaryAsync.isLoading)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(
                minHeight: 2, color: context.accentColor),
          ),
      ],
    );
  }
}

class _FoodSmartQuickBar extends ConsumerWidget {
  final DateTime selectedDay;

  const _FoodSmartQuickBar({required this.selectedDay});

  MealType _defaultMealForNow() {
    final h = DateTime.now().hour;
    if (h < 11) return MealType.breakfast;
    if (h < 16) return MealType.lunch;
    if (h < 21) return MealType.dinner;
    return MealType.snack;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final accent = context.accentColor;
    final mealLocked = mealPlannerEntryLocked(ref.watch(profileProvider));

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ActionChip(
            avatar: Icon(Icons.mic_rounded, size: 17, color: accent),
            label: Text(
              isEn ? 'Dictate meal' : 'Dictar comida',
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
            ),
            backgroundColor: accent.withValues(alpha: 0.14),
            side: BorderSide(color: accent.withValues(alpha: 0.45)),
            onPressed: () {
              final meal = _defaultMealForNow();
              ref.read(foodAddRouteArgsProvider.notifier).state =
                  FoodAddRouteArgs(
                mealType: meal,
                day: selectedDay,
                initialMode: FoodAddMode.quick,
              );
              context.push(
                '/food/add',
                extra: {
                  'meal': meal,
                  'day': selectedDay,
                  'initialMode': FoodAddMode.quick,
                },
              );
            },
          ),
          const SizedBox(width: 8),
          PlanFeatureLock(
            locked: mealLocked,
            child: ActionChip(
              key: TutorialTargets.mealPlannerEntryKey,
              avatar: Icon(Icons.auto_awesome_rounded, size: 16, color: accent),
              label: Text(
                isEn ? '7-Day Menu & Chef' : 'Menú 7 días y Chef IA',
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
              backgroundColor: AppColors.card,
              side: const BorderSide(color: AppColors.border),
              onPressed: () => openMealPlanner(context, ref),
            ),
          ),
        ],
      ),
    );
  }
}
