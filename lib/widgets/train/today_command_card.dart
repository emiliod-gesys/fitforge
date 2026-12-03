import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/water_goal_calculator.dart';
import '../../models/food_entry.dart';
import '../../models/routine.dart';
import '../../providers/app_providers.dart';
import '../ff/ff_animated_appear.dart';

/// Centro de Mando "Hoy" integrado en Entrenar:
/// resume en 3 segundos nutrición restante, proteína, agua (+250 ml rápido) y misión del día.
class TodayCommandCard extends ConsumerStatefulWidget {
  final Routine? suggestedRoutine;
  final VoidCallback? onStartSuggested;

  const TodayCommandCard({
    super.key,
    this.suggestedRoutine,
    this.onStartSuggested,
  });

  @override
  ConsumerState<TodayCommandCard> createState() => _TodayCommandCardState();
}

class _TodayCommandCardState extends ConsumerState<TodayCommandCard> {
  bool _addingWater = false;

  Future<void> _quickAddWater() async {
    if (_addingWater) return;
    HapticFeedback.lightImpact();
    setState(() => _addingWater = true);
    try {
      await ref.read(waterLogServiceProvider).addGlass(amountMl: 250);
      ref.invalidate(waterEntriesProvider);
    } catch (_) {
      // Silencioso si está sin red.
    } finally {
      if (mounted) setState(() => _addingWater = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final accent = context.accentColor;
    final profile = ref.watch(profileProvider).valueOrNull;
    final nutritionAsync = ref.watch(dailyNutritionProvider);
    final waterAsync = ref.watch(waterEntriesProvider);
    final bodyMetrics = ref.watch(bodyMetricSnapshotsProvider).valueOrNull;

    final waterGoalMl = WaterGoalCalculator.goalMl(
      profile: profile,
      bodyMetrics: bodyMetrics,
    );
    final waterMl = (waterAsync.valueOrNull ?? const [])
        .fold<int>(0, (sum, entry) => sum + entry.amountMl);
    final waterProgress =
        waterGoalMl > 0 ? (waterMl / waterGoalMl).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(AppTokens.space16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: accent.withValues(alpha: 0.35)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bolt_rounded, size: 14, color: accent),
                    const SizedBox(width: 4),
                    Text(
                      isEn ? 'TODAY MISSION' : 'RESUMEN DE HOY',
                      style: TextStyle(
                        color: accent,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () => context.go('/ai-coach'),
                borderRadius: BorderRadius.circular(999),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome_rounded, size: 14, color: accent),
                      const SizedBox(width: 4),
                      Text(
                        isEn ? 'Ask Coach' : 'Coach IA',
                        style: TextStyle(
                          color: accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          nutritionAsync.when(
            data: (summary) => _NutritionTodayRow(
              summary: summary,
              waterMl: waterMl,
              waterGoalMl: waterGoalMl,
              waterProgress: waterProgress,
              addingWater: _addingWater,
              onTapNutrition: () => context.go('/food'),
              onAddWater: _quickAddWater,
              isEn: isEn,
              accent: accent,
            ),
            loading: () => _CompactLoadingRow(accent: accent),
            error: (_, __) => const SizedBox.shrink(),
          ),
          if (widget.suggestedRoutine != null &&
              widget.onStartSuggested != null) ...[
            const SizedBox(height: 14),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEn ? 'Suggested session' : 'Tu entreno recomendado hoy',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.suggestedRoutine!.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton.icon(
                  onPressed: widget.onStartSuggested,
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: Text(isEn ? 'Train' : 'Iniciar'),
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _NutritionTodayRow extends StatelessWidget {
  final DailyNutritionSummary summary;
  final int waterMl;
  final int waterGoalMl;
  final double waterProgress;
  final bool addingWater;
  final VoidCallback onTapNutrition;
  final VoidCallback onAddWater;
  final bool isEn;
  final Color accent;

  const _NutritionTodayRow({
    required this.summary,
    required this.waterMl,
    required this.waterGoalMl,
    required this.waterProgress,
    required this.addingWater,
    required this.onTapNutrition,
    required this.onAddWater,
    required this.isEn,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final kcalProgress = summary.calorieBudget > 0
        ? (summary.caloriesEaten / summary.calorieBudget).clamp(0.0, 1.0)
        : 0.0;
    final proteinTarget = summary.targets.proteinG.round();
    final proteinEaten = summary.eaten.proteinG.round();
    final proteinProgress = proteinTarget > 0
        ? (proteinEaten / proteinTarget).clamp(0.0, 1.0)
        : 0.0;

    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onTapNutrition,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.cardElevated,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEn ? 'Kcal left' : 'Kcal libres',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  FfAnimatedInt(
                    value: summary.caloriesRemaining,
                    suffix: ' kcal',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: kcalProgress,
                      minHeight: 4,
                      backgroundColor: AppColors.border,
                      color: accent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: InkWell(
            onTap: onTapNutrition,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.cardElevated,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEn ? 'Protein' : 'Proteína',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${proteinEaten}g / ${proteinTarget}g',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: proteinProgress,
                      minHeight: 4,
                      backgroundColor: AppColors.border,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: InkWell(
            onTap: onAddWater,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.cardElevated,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isEn ? 'Water' : 'Agua',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '+250',
                        style: TextStyle(
                          color: accent,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(waterMl / 1000).toStringAsFixed(1)} L',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: waterProgress,
                      minHeight: 4,
                      backgroundColor: AppColors.border,
                      color: AppColors.info,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CompactLoadingRow extends StatelessWidget {
  final Color accent;
  const _CompactLoadingRow({required this.accent});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: Center(
        child: LinearProgressIndicator(
          minHeight: 3,
          backgroundColor: AppColors.border,
          color: accent,
        ),
      ),
    );
  }
}
