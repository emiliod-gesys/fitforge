import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/adaptive_tdee_calculator.dart';
import '../../core/utils/bmr_calculator.dart';
import '../../providers/app_providers.dart';

final _recent28dFoodEntriesProvider = FutureProvider((ref) async {
  ref.watch(authUserIdProvider);
  final since = DateTime.now().subtract(const Duration(days: 28));
  return ref.watch(foodServiceProvider).getEntriesSince(since);
});

class AdaptiveTdeeCard extends ConsumerStatefulWidget {
  const AdaptiveTdeeCard({super.key});

  @override
  ConsumerState<AdaptiveTdeeCard> createState() => _AdaptiveTdeeCardState();
}

class _AdaptiveTdeeCardState extends ConsumerState<AdaptiveTdeeCard> {
  bool _applying = false;

  Future<void> _applyAdaptiveTarget(int recommendedGoalKcal) async {
    if (_applying) return;
    final profile = ref.read(profileProvider).valueOrNull;
    final snapshots = ref.read(bodyMetricSnapshotsProvider).valueOrNull;
    if (profile == null) return;

    final bmr = BmrCalculator.calculate(
      profile: profile,
      snapshots: snapshots,
    );
    if (bmr == null || bmr <= 0) return;

    final baseTdee = bmr * profile.activityLevel.tdeeFactor;
    if (baseTdee <= 0) return;

    final pct = (((recommendedGoalKcal / baseTdee) - 1.0) * 100.0)
        .round()
        .clamp(-35, 35);

    HapticFeedback.mediumImpact();
    setState(() => _applying = true);
    try {
      await ref.read(profileServiceProvider).setTrainingPreferences(
            calorieAdjustmentPct: pct,
            setCalorieAdjustment: true,
          );
      ref.invalidate(profileProvider);
      ref.invalidate(dailyNutritionProvider);
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final accent = context.accentColor;
    final entriesAsync = ref.watch(_recent28dFoodEntriesProvider);
    final measurementsAsync = ref.watch(bodyMeasurementsProvider);
    final profile = ref.watch(profileProvider).valueOrNull;

    final entries = entriesAsync.valueOrNull;
    final measurements = measurementsAsync.valueOrNull;
    if (entries == null || measurements == null) {
      return const SizedBox.shrink();
    }

    final estimate = AdaptiveTdeeCalculator.evaluate(
      entries: entries,
      weightMeasurements: measurements,
      fitnessGoal: profile?.fitnessGoal,
    );

    if (!estimate.isReady) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(Icons.insights_rounded, color: accent, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isEn
                    ? 'Adaptive TDEE calibrating: ${estimate.validNutritionDays}/5 food days · ${estimate.weightEntriesCount}/2 weigh-ins'
                    : 'TDEE adaptativo calibrando: ${estimate.validNutritionDays}/5 días de comida · ${estimate.weightEntriesCount}/2 pesajes',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12.5,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.42)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.auto_graph_rounded, color: accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEn
                      ? 'Real TDEE: ${estimate.estimatedTdeeKcal} kcal/day'
                      : 'Gasto real (TDEE): ${estimate.estimatedTdeeKcal} kcal/día',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isEn
                      ? 'Recommended target: ${estimate.recommendedGoalKcal} kcal'
                      : 'Meta óptima según tu báscula: ${estimate.recommendedGoalKcal} kcal',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.tonal(
            onPressed: _applying
                ? null
                : () => _applyAdaptiveTarget(estimate.recommendedGoalKcal!),
            child: Text(isEn ? 'Apply' : 'Aplicar'),
          ),
        ],
      ),
    );
  }
}
