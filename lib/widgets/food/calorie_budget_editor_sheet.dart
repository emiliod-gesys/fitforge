import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/bmr_calculator.dart';
import '../../core/utils/calorie_budget_adjustment.dart';
import '../../core/utils/daily_nutrition_budget.dart';
import '../../l10n/l10n_extensions.dart';
import '../../models/body_metric.dart';
import '../../models/nutrition_preferences.dart';
import '../../models/profile.dart';
import '../../providers/app_providers.dart';
import '../ff/ff_button.dart';
import 'adaptive_tdee_card.dart';

class CalorieBudgetEditorSheet {
  static Future<void> show(
    BuildContext context, {
    required UserProfile? profile,
    required Map<String, BodyMetricSnapshot>? bodyMetrics,
    required VoidCallback onSaved,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.cardElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _CalorieBudgetEditorBody(
        profile: profile,
        bodyMetrics: bodyMetrics,
        onSaved: onSaved,
      ),
    );
  }
}

class _CalorieBudgetEditorBody extends ConsumerStatefulWidget {
  final UserProfile? profile;
  final Map<String, BodyMetricSnapshot>? bodyMetrics;
  final VoidCallback onSaved;

  const _CalorieBudgetEditorBody({
    required this.profile,
    required this.bodyMetrics,
    required this.onSaved,
  });

  @override
  ConsumerState<_CalorieBudgetEditorBody> createState() =>
      _CalorieBudgetEditorBodyState();
}

class _CalorieBudgetEditorBodyState
    extends ConsumerState<_CalorieBudgetEditorBody> {
  late int _adjustmentPct;
  late RestingEnergyMethod _method;
  late PhysicalWork _physicalWork;
  late int _creditPct;
  late bool _useAdaptive;
  late final TextEditingController _steps;
  String? _stepsError;
  bool _saving = false;

  bool get _youth {
    final age = BmrCalculator.ageAt(widget.profile, DateTime.now());
    return age != null && age < 18;
  }

  @override
  void initState() {
    super.initState();
    final profile = widget.profile;
    final prefs = profile?.nutrition ?? const NutritionPreferences();
    _adjustmentPct = CalorieBudgetAdjustment.resolvedPercent(
      profile?.fitnessGoal,
      profile?.calorieAdjustmentPct,
    );
    _method = prefs.method;
    _physicalWork = prefs.physicalWork;
    _creditPct = prefs.workoutCreditPct;
    _useAdaptive = prefs.adaptiveTdeeKcal != null;
    _steps = TextEditingController(
      text: prefs.nonTrainingSteps?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _steps.dispose();
    super.dispose();
  }

  UserProfile? get _profile =>
      ref.read(profileProvider).valueOrNull ?? widget.profile;

  NutritionPreferences get _draftPrefs {
    final raw = _steps.text.trim();
    final steps = raw.isEmpty ? null : int.tryParse(raw);
    return NutritionPreferences(
      method: _method,
      nonTrainingSteps: steps,
      physicalWork: _physicalWork,
      workoutCreditPct: _creditPct,
      adaptiveTdeeKcal:
          _useAdaptive ? _profile?.nutrition.adaptiveTdeeKcal : null,
      adaptiveAppliedAt:
          _useAdaptive ? _profile?.nutrition.adaptiveAppliedAt : null,
    );
  }

  DailyEnergyPlan get _plan => DailyNutritionBudget.plan(
        profile: _profile,
        bodyMetrics: widget.bodyMetrics,
        preferences: _draftPrefs,
        adjustmentPct: _adjustmentPct,
      );

  bool _stepsValid() {
    final raw = _steps.text.trim();
    if (raw.isEmpty) return true;
    final steps = int.tryParse(raw);
    return steps != null && steps >= 0 && steps <= 50000;
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_youth && !_stepsValid()) {
      setState(() => _stepsError = context.l10n.budgetStepRange);
      return;
    }
    setState(() {
      _saving = true;
      _stepsError = null;
    });
    try {
      final service = ref.read(profileServiceProvider);
      if (!_youth) {
        final defaultPct =
            CalorieBudgetAdjustment.defaultPercent(_profile?.fitnessGoal);
        final value = _adjustmentPct == defaultPct ? null : _adjustmentPct;
        await service.setTrainingPreferences(
          calorieAdjustmentPct: value,
          setCalorieAdjustment: true,
        );
        final hadAdaptive = _profile?.nutrition.adaptiveTdeeKcal != null;
        if (hadAdaptive && !_useAdaptive) {
          await service.clearAdaptiveMaintenance();
        }
        await service.setNutritionPreferences(_draftPrefs);
      }
      ref.invalidate(profileProvider);
      ref.invalidate(dailyNutritionProvider);
      if (mounted) {
        widget.onSaved();
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.budgetSaveFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Color _modeColor(CalorieGoalMode mode) => switch (mode) {
        CalorieGoalMode.deficit => const Color(0xFF64B5F6),
        CalorieGoalMode.surplus => const Color(0xFFFFB74D),
        CalorieGoalMode.maintenance => context.accentColor,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = context.accentColor;
    ref.watch(profileProvider);
    final goal = _profile?.fitnessGoal;
    final goalLabel = l10n.goalLabel(goal);
    final mode = CalorieBudgetAdjustment.goalMode(goal);
    final modeColor = _youth ? accent : _modeColor(mode);
    final plan = _plan;
    final tdee = plan.maintenanceKcal;
    final numberFmt =
        NumberFormat.decimalPattern(Localizations.localeOf(context).toString());

    if (tdee == null) {
      return Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 12,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _SheetHandle(),
            const SizedBox(height: 16),
            Text(l10n.calorieBudgetEditorTitle,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Text(
              _youth ? l10n.nutritionYouthNote : l10n.calorieBudgetBmrRequired,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, height: 1.4),
            ),
            const SizedBox(height: 24),
            FfButton(
                label: l10n.close, onPressed: () => Navigator.pop(context)),
          ],
        ),
      );
    }

    final spec = CalorieBudgetAdjustment.displaySliderSpec(goal);
    final display =
        CalorieBudgetAdjustment.displayIntensity(goal, _adjustmentPct)
            .clamp(spec.min, spec.max);
    final baseGoal = plan.baseGoal;
    final absKcal = CalorieBudgetAdjustment.absoluteKcal(tdee, _adjustmentPct);
    final warning = _youth || plan.isAdaptive
        ? null
        : CalorieBudgetAdjustment.evaluate(
            goal: goal,
            tdee: tdee,
            adjustmentPct: _adjustmentPct,
          );
    final warningText = warning != null
        ? l10n.calorieBudgetWarningMessage(warning, kcal: absKcal)
        : null;
    final defaultPct = CalorieBudgetAdjustment.defaultPercent(goal);
    final defaultDisplay =
        CalorieBudgetAdjustment.displayIntensity(goal, defaultPct);
    final intensityLabel = l10n.calorieBudgetIntensityLabel(mode, display);
    final endpoints = l10n.calorieBudgetSliderEndpoints(mode);
    final kcalDeltaLabel = mode == CalorieGoalMode.maintenance
        ? l10n.calorieBudgetMaintenanceDelta(
            _adjustmentPct == 0
                ? '0'
                : _adjustmentPct > 0
                    ? '+$absKcal'
                    : '−$absKcal',
          )
        : l10n.calorieBudgetKcalDeltaLabel(mode, absKcal);
    final fatOk = BmrCalculator.recentBodyFatPct(widget.bodyMetrics) != null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const _SheetHandle(),
            const SizedBox(height: 16),
            Text(
              l10n.calorieBudgetEditorTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            _GoalHero(
              goalLabel: _youth ? l10n.nutritionYouthActivity : goalLabel,
              modeLabel: _youth
                  ? l10n.nutritionYouthActivity
                  : l10n.fitnessGoalCalorieModeLabel(goalLabel),
              modeColor: modeColor,
              currentGoalCaption: l10n.calorieBudgetCurrentGoal,
            ),
            const SizedBox(height: 16),
            Text(
              _youth
                  ? l10n.nutritionYouthNote
                  : plan.isAdaptive
                      ? l10n.adaptiveActivityIncluded
                      : l10n.calorieBudgetEditorSubtitle(mode),
              style: const TextStyle(
                  color: AppColors.textMuted, fontSize: 13, height: 1.45),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(AppTokens.space16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: AppTokens.borderRadiusLg,
                border: Border.all(color: modeColor.withValues(alpha: 0.35)),
              ),
              child: Column(
                children: [
                  _BudgetRow(
                    label: plan.isAdaptive
                        ? l10n.adaptiveBudgetTitle
                        : _youth
                            ? l10n.nutritionYouthActivity
                            : l10n.calorieBudgetTdeeLabel,
                    value: '${numberFmt.format(tdee)} kcal',
                  ),
                  if (!_youth &&
                      !plan.isAdaptive &&
                      mode != CalorieGoalMode.maintenance) ...[
                    const SizedBox(height: 12),
                    _BudgetRow(
                      label: l10n.calorieBudgetModeLabel(mode),
                      value: intensityLabel,
                      valueColor: modeColor,
                      subtitle: kcalDeltaLabel,
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Divider(
                        color: AppColors.border.withValues(alpha: 0.6),
                        height: 1),
                  ),
                  _BudgetRow(
                    label: l10n.calorieBudgetResultLabel,
                    value: '${numberFmt.format(baseGoal)} kcal',
                    emphasized: true,
                    valueColor: accent,
                  ),
                ],
              ),
            ),
            if (!_youth && !plan.isAdaptive) ...[
              const SizedBox(height: 24),
              Text(
                l10n.calorieBudgetSliderTitle(mode),
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              if (CalorieBudgetAdjustment.isStrength(goal)) ...[
                const SizedBox(height: 4),
                Text(
                  l10n.budgetStrengthHint,
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 12, height: 1.35),
                ),
              ],
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    endpoints.$1,
                    style: TextStyle(
                        color: AppColors.textMuted.withValues(alpha: 0.85),
                        fontSize: 11),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: modeColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(999),
                      border:
                          Border.all(color: modeColor.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      intensityLabel,
                      style: TextStyle(
                          color: modeColor,
                          fontWeight: FontWeight.w800,
                          fontSize: 13),
                    ),
                  ),
                  Text(
                    endpoints.$2,
                    style: TextStyle(
                        color: AppColors.textMuted.withValues(alpha: 0.85),
                        fontSize: 11),
                  ),
                ],
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: modeColor,
                  inactiveTrackColor: AppColors.border,
                  thumbColor: modeColor,
                  overlayColor: modeColor.withValues(alpha: 0.15),
                ),
                child: Slider(
                  min: spec.min.toDouble(),
                  max: spec.max.toDouble(),
                  divisions: spec.divisions,
                  value: display.toDouble(),
                  label: intensityLabel,
                  onChanged: (v) => setState(() {
                    _adjustmentPct =
                        CalorieBudgetAdjustment.adjustmentFromDisplay(
                            goal, v.round());
                  }),
                ),
              ),
              Center(
                child: Text(
                  kcalDeltaLabel,
                  style: TextStyle(
                      color: modeColor.withValues(alpha: 0.9), fontSize: 12),
                ),
              ),
            ],
            if (!_youth) ...[
              const SizedBox(height: 20),
              Text(l10n.budgetMethod,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(
                l10n.budgetCompositionHint,
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 12, height: 1.35),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<RestingEnergyMethod>(
                initialValue: _method,
                decoration: const InputDecoration(isDense: true),
                items: [
                  DropdownMenuItem(
                    value: RestingEnergyMethod.mifflin,
                    child: Text(l10n.budgetMethodMifflin),
                  ),
                  DropdownMenuItem(
                    value: RestingEnergyMethod.katch,
                    enabled: fatOk || _method == RestingEnergyMethod.katch,
                    child: Text(l10n.budgetMethodKatch),
                  ),
                  DropdownMenuItem(
                    value: RestingEnergyMethod.cunningham,
                    enabled: fatOk || _method == RestingEnergyMethod.cunningham,
                    child: Text(l10n.budgetMethodCunningham),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _method = value);
                },
              ),
              if (_method != RestingEnergyMethod.mifflin && !fatOk) ...[
                const SizedBox(height: 8),
                Text(
                  plan.compositionUnavailable
                      ? l10n.budgetCompositionStale
                      : l10n.budgetCompositionMissing,
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 12, height: 1.35),
                ),
              ],
              const SizedBox(height: 16),
              TextField(
                controller: _steps,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: l10n.budgetStepCount,
                  errorText: _stepsError,
                  helperText: l10n.budgetStepsHint(
                    l10n.activityLevelLabel(
                      widget.profile?.activityLevel ??
                          DailyActivityLevel.moderate,
                    ),
                  ),
                  helperMaxLines: 3,
                ),
                onChanged: (_) => setState(() => _stepsError = null),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<PhysicalWork>(
                initialValue: _physicalWork,
                decoration: InputDecoration(
                  labelText: l10n.budgetPhysicalWork,
                  isDense: true,
                ),
                items: [
                  DropdownMenuItem(
                    value: PhysicalWork.none,
                    child: Text(l10n.budgetWorkNone),
                  ),
                  DropdownMenuItem(
                    value: PhysicalWork.moderate,
                    child: Text(l10n.budgetWorkModerate),
                  ),
                  DropdownMenuItem(
                    value: PhysicalWork.heavy,
                    child: Text(l10n.budgetWorkHeavy),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _physicalWork = value);
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _creditPct,
                decoration: InputDecoration(
                  labelText: l10n.budgetCredit,
                  isDense: true,
                ),
                items: [
                  DropdownMenuItem(
                    value: NutritionPreferences.automaticCredit,
                    child: Text(l10n.budgetCreditAuto),
                  ),
                  for (final pct in {
                    100,
                    85,
                    70,
                    50,
                    0,
                    if (_creditPct >= 0) _creditPct,
                  })
                    DropdownMenuItem(value: pct, child: Text('$pct %')),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _creditPct = value);
                },
              ),
              const SizedBox(height: 6),
              Text(
                _creditPct >= 0 && _creditPct < 70
                    ? l10n.budgetCreditLow
                    : l10n.budgetCreditHint,
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 12, height: 1.35),
              ),
              if (_profile?.nutrition.adaptiveTdeeKcal != null) ...[
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.adaptiveActive),
                  subtitle: Text(
                    _useAdaptive
                        ? l10n.adaptiveActivityIncluded
                        : l10n.adaptiveDisable,
                    style: const TextStyle(fontSize: 12, height: 1.35),
                  ),
                  value: _useAdaptive,
                  onChanged: (value) => setState(() => _useAdaptive = value),
                ),
              ],
              const SizedBox(height: 12),
              AdaptiveTdeeCard(
                embedded: true,
                onApplied: () => setState(() => _useAdaptive = true),
              ),
            ],
            if (warningText != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB74D).withValues(alpha: 0.12),
                  borderRadius: AppTokens.borderRadiusMd,
                  border: Border.all(
                      color: const Color(0xFFFFB74D).withValues(alpha: 0.45)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline,
                        size: 18, color: Color(0xFFFFB74D)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        warningText,
                        style: const TextStyle(fontSize: 12, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (!_youth && !plan.isAdaptive) ...[
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => setState(() => _adjustmentPct = defaultPct),
                child: Text(
                  l10n.calorieBudgetResetRecommended(
                    l10n.calorieBudgetIntensityLabel(mode, defaultDisplay),
                  ),
                  style: TextStyle(color: accent.withValues(alpha: 0.9)),
                ),
              ),
            ],
            const SizedBox(height: 8),
            FfButton(
              label: _youth ? l10n.close : l10n.calorieBudgetSave,
              loading: _saving,
              expanded: true,
              onPressed: _saving
                  ? null
                  : _youth
                      ? () => Navigator.pop(context)
                      : _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalHero extends StatelessWidget {
  final String goalLabel;
  final String modeLabel;
  final Color modeColor;
  final String currentGoalCaption;

  const _GoalHero({
    required this.goalLabel,
    required this.modeLabel,
    required this.modeColor,
    required this.currentGoalCaption,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            modeColor.withValues(alpha: 0.22),
            AppColors.card,
          ],
        ),
        borderRadius: AppTokens.borderRadiusLg,
        border: Border.all(color: modeColor.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            currentGoalCaption,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            goalLabel,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: modeColor.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: modeColor.withValues(alpha: 0.45)),
            ),
            child: Text(
              modeLabel,
              style: TextStyle(
                color: modeColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _BudgetRow extends StatelessWidget {
  final String label;
  final String value;
  final String? subtitle;
  final bool emphasized;
  final Color? valueColor;

  const _BudgetRow({
    required this.label,
    required this.value,
    this.subtitle,
    this.emphasized = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: emphasized ? 13 : 12,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!,
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 11)),
              ],
            ],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: emphasized ? FontWeight.w800 : FontWeight.w700,
            fontSize: emphasized ? 22 : 15,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
