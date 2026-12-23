import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/exercise_load.dart';
import '../core/utils/unit_converter.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_extensions.dart';
import '../core/theme/app_accent.dart';

/// Controles de sesión: unidad kg/lb, peso por lado y aviso de peso corporal.
class ExerciseLoadControls extends StatelessWidget {
  final String exerciseId;
  final String exerciseName;
  final Iterable<Exercise> catalog;
  final bool perArmEnabled;
  final ValueChanged<bool> onPerArmChanged;
  final double? bodyWeightKg;
  final String unitSystem;
  final ValueChanged<String>? onUnitSystemChanged;

  const ExerciseLoadControls({
    super.key,
    required this.exerciseId,
    required this.exerciseName,
    required this.catalog,
    required this.perArmEnabled,
    required this.onPerArmChanged,
    this.bodyWeightKg,
    required this.unitSystem,
    this.onUnitSystemChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final showToggle = ExerciseLoad.supportsPerArmToggle(
      exerciseId,
      catalog,
      exerciseName,
    );
    final isBodyweight = ExerciseLoad.isBodyweightLoad(
      exerciseId,
      catalog,
      exerciseName,
    );
    final showUnitToggle = onUnitSystemChanged != null;
    final useLegLabel = ExerciseLoad.isLowerBodySideLoad(
      exerciseName: exerciseName,
      exerciseId: exerciseId,
      catalog: catalog,
    );
    final perSideLabel =
        useLegLabel ? l10n.loadModePerLeg : l10n.loadModePerArm;
    final combinedLabel =
        useLegLabel ? l10n.loadModeCombinedLeg : l10n.loadModeCombined;
    final bodyweightFraction =
        ExerciseLoad.bodyweightFractionForExercise(exerciseName);

    if (!showToggle && !isBodyweight && !showUnitToggle) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showUnitToggle) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.sessionUnitToggleHint,
                  style:
                      const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'kg', label: Text(l10n.sessionUnitKg)),
                  ButtonSegment(value: 'lb', label: Text(l10n.sessionUnitLb)),
                ],
                selected: {unitSystem == 'lb' ? 'lb' : 'kg'},
                onSelectionChanged: (values) {
                  if (values.isEmpty) return;
                  onUnitSystemChanged!(values.first);
                },
                style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        if (showToggle) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.loadModeToggleHint,
                  style:
                      const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
              Text(
                perArmEnabled ? perSideLabel : combinedLabel,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(width: 8),
              Switch.adaptive(
                value: perArmEnabled,
                activeThumbColor: context.accentColor,
                onChanged: onPerArmChanged,
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        if (isBodyweight) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: context.accentColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: context.accentColor.withValues(alpha: 0.25)),
            ),
            child: Text(
              _bodyweightHint(l10n, bodyweightFraction),
              style: const TextStyle(fontSize: 12, height: 1.35),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  String _bodyweightHint(AppLocalizations l10n, double fraction) {
    final weight = bodyWeightKg;
    if (weight != null && weight > 0) {
      if (fraction < 0.999) {
        return l10n.bodyweightPartialLoadHint(
          UnitConverter.formatGymMass(weight * fraction, unitSystem),
          (fraction * 100).round().toString(),
        );
      }
      return l10n.bodyweightLoadHint(
        UnitConverter.formatGymMass(weight, unitSystem),
      );
    }
    if (fraction < 0.999) return l10n.bodyweightAddedLoadHint;
    return l10n.bodyweightLoadHintNoWeight;
  }
}
