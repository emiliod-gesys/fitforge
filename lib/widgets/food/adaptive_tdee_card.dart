import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/adaptive_tdee_calculator.dart';
import '../../core/utils/calorie_budget_adjustment.dart';
import '../../core/utils/daily_nutrition_budget.dart';
import '../../l10n/l10n_extensions.dart';
import '../../models/food_entry.dart';
import '../../models/manual_activity_entry.dart';
import '../../models/profile.dart';
import '../../models/workout.dart';
import '../../providers/app_providers.dart';
import '../../core/utils/workout_calorie_estimator.dart';

class _AdaptiveWindow {
  final List<FoodEntry> entries;
  final List<BodyMeasurement> weights;
  final int loggedActivityKcal;

  const _AdaptiveWindow({
    required this.entries,
    required this.weights,
    required this.loggedActivityKcal,
  });
}

final _adaptiveWindowProvider = FutureProvider<_AdaptiveWindow>((ref) async {
  final userId = ref.watch(authUserIdProvider);
  ref.watch(foodSelectedDayProvider);
  if (userId == null) {
    return const _AdaptiveWindow(
        entries: [], weights: [], loggedActivityKcal: 0);
  }
  final since = DateTime.now().subtract(const Duration(days: 28));
  final results = await Future.wait([
    ref.watch(foodServiceProvider).getEntriesSince(since),
    ref.watch(workoutServiceProvider).getBodyMeasurements(),
    ref.watch(workoutServiceProvider).getCompletedWorkoutsSince(since),
    ref.watch(activityLogServiceProvider).getEntriesSince(since),
  ]);
  final workouts = results[2] as List<Workout>;
  final activities = results[3] as List<ManualActivityEntry>;
  final profile = ref.watch(profileProvider).valueOrNull;
  final metrics = ref.watch(bodyMetricSnapshotsProvider).valueOrNull;
  var logged = 0;
  for (final workout in workouts) {
    logged += WorkoutCalorieEstimator.resolvedActiveCalories(
      workout: workout,
      profile: profile,
      bodyMetrics: metrics,
    );
  }
  for (final activity in activities) {
    if (activity.caloriesKcal > 0) logged += activity.caloriesKcal;
  }
  final days = workouts.isEmpty && activities.isEmpty
      ? 1
      : DateTime.now().difference(since).inDays.clamp(1, 28);
  return _AdaptiveWindow(
    entries: results[0] as List<FoodEntry>,
    weights: results[1] as List<BodyMeasurement>,
    loggedActivityKcal: (logged / days).round(),
  );
});

class AdaptiveTdeeCard extends ConsumerStatefulWidget {
  final bool embedded;
  final VoidCallback? onApplied;

  const AdaptiveTdeeCard({
    super.key,
    this.embedded = false,
    this.onApplied,
  });

  @override
  ConsumerState<AdaptiveTdeeCard> createState() => _AdaptiveTdeeCardState();
}

class _AdaptiveTdeeCardState extends ConsumerState<AdaptiveTdeeCard> {
  bool _applying = false;

  Future<void> _apply(int maintenanceKcal) async {
    if (_applying) return;
    HapticFeedback.mediumImpact();
    setState(() => _applying = true);
    try {
      await ref
          .read(profileServiceProvider)
          .applyAdaptiveMaintenance(maintenanceKcal);
      ref.invalidate(profileProvider);
      ref.invalidate(dailyNutritionProvider);
      ref.invalidate(_adaptiveWindowProvider);
      widget.onApplied?.call();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.budgetSaveFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = context.accentColor;
    final profile = ref.watch(profileProvider).valueOrNull;
    if (profile == null || profile.isMinor) return const SizedBox.shrink();

    final window = ref.watch(_adaptiveWindowProvider).valueOrNull;
    if (window == null) return const SizedBox.shrink();

    final metrics = ref.watch(bodyMetricSnapshotsProvider).valueOrNull;
    final formula = DailyNutritionBudget.plan(
      profile: profile,
      bodyMetrics: metrics,
    );
    final current = profile.nutrition.adaptiveTdeeKcal ??
        ((formula.maintenanceKcal ?? 0) + window.loggedActivityKcal);
    final estimate = AdaptiveTdeeCalculator.evaluate(
      entries: window.entries,
      weightMeasurements: window.weights,
      fitnessGoal: profile.fitnessGoal,
      currentMaintenanceKcal: current > 0 ? current : null,
      lastAppliedAt: profile.nutrition.adaptiveAppliedAt,
      adjustmentPct: CalorieBudgetAdjustment.resolvedPercent(
        profile.fitnessGoal,
        profile.calorieAdjustmentPct,
      ),
      age: profile.effectiveAge,
    );

    final content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_graph_rounded, color: accent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.adaptiveBudgetTitle,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.adaptiveDataProgress(
              estimate.validNutritionDays,
              estimate.weightEntriesCount,
              estimate.spanDays,
            ),
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12.5,
              height: 1.35,
            ),
          ),
          if (!estimate.isReady) ...[
            const SizedBox(height: 6),
            Text(
              l10n.adaptiveDataHint,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ] else ...[
            const SizedBox(height: 8),
            Text(
              l10n.adaptiveEstimate(estimate.estimatedTdeeKcal!),
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.adaptiveProposal(
                estimate.suggestedMaintenanceKcal!,
                estimate.recommendedGoalKcal!,
              ),
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${l10n.energyConfidence(estimate.confidencePct)} · ${l10n.adaptiveActivityIncluded}',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                onPressed: !estimate.canApply || _applying
                    ? null
                    : () => _apply(estimate.suggestedMaintenanceKcal!),
                child: Text(
                  estimate.canApply
                      ? l10n.adaptiveApply
                      : l10n.adaptiveCooldown,
                ),
              ),
            ),
          ],
        ],
      );

    if (widget.embedded) return content;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: content,
    );
  }
}
