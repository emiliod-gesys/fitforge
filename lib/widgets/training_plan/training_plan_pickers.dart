import 'package:flutter/material.dart';
import 'package:flutter_body_heatmap/flutter_body_heatmap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/workout/training_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../models/profile.dart';
import '../ff/ff_selectable_tile.dart';

class TrainingDaysPicker extends StatelessWidget {
  final AppLocalizations l10n;
  final Color accent;
  final int? days;
  final int recommended;
  final ValueChanged<int> onChanged;

  const TrainingDaysPicker({
    super.key,
    required this.l10n,
    required this.accent,
    required this.days,
    required this.onChanged,
    this.recommended = 4,
  });

  String _split(int count) => switch (count) {
        2 => l10n.trainingDaysSplit2,
        3 => l10n.trainingDaysSplit3,
        4 => l10n.trainingDaysSplit4,
        5 => l10n.trainingDaysSplit5,
        _ => l10n.trainingDaysSplit6,
      };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var count = TrainingPlanSetup.minDays; count <= TrainingPlanSetup.maxDays; count++)
          FfSelectableTile(
            title: l10n.trainingDaysOption(count),
            subtitle: _split(count),
            badge: count == recommended ? l10n.trainingDaysRecommended : null,
            selected: days == count,
            accent: accent,
            onTap: () => onChanged(count),
          ),
      ],
    );
  }
}

class TrainingFocusPicker extends StatelessWidget {
  final AppLocalizations l10n;
  final Color accent;
  final String languageCode;
  final TrainingFocus? focus;
  final Gender? gender;
  final ValueChanged<TrainingFocus> onChanged;

  const TrainingFocusPicker({
    super.key,
    required this.l10n,
    required this.accent,
    required this.languageCode,
    required this.focus,
    required this.onChanged,
    this.gender,
  });

  static const _upper = {
    Muscle.chest,
    Muscle.deltoids,
    Muscle.biceps,
    Muscle.triceps,
    Muscle.forearm,
    Muscle.upperBack,
    Muscle.trapezius,
  };
  static const _lower = {
    Muscle.quadriceps,
    Muscle.adductors,
    Muscle.hamstring,
    Muscle.gluteal,
    Muscle.calves,
    Muscle.tibialis,
  };
  static const _core = {Muscle.abs, Muscle.obliques, Muscle.lowerBack};

  static Set<Muscle> highlighted(TrainingFocus focus) => switch (focus) {
        TrainingFocus.fullBody => {..._upper, ..._lower, ..._core},
        TrainingFocus.upperBody => _upper,
        TrainingFocus.lowerBody => _lower,
        TrainingFocus.core => _core,
        TrainingFocus.chest => const {Muscle.chest},
        TrainingFocus.back => const {Muscle.upperBack, Muscle.trapezius, Muscle.lowerBack},
        TrainingFocus.shoulders => const {Muscle.deltoids},
        TrainingFocus.arms => const {Muscle.biceps, Muscle.triceps, Muscle.forearm},
        TrainingFocus.glutes => const {Muscle.gluteal},
        TrainingFocus.legs => const {
            Muscle.quadriceps,
            Muscle.adductors,
            Muscle.hamstring,
            Muscle.calves,
            Muscle.tibialis,
          },
      };

  static TrainingFocus? fromMuscle(Muscle muscle) => switch (muscle) {
        Muscle.chest => TrainingFocus.chest,
        Muscle.abs || Muscle.obliques => TrainingFocus.core,
        Muscle.deltoids => TrainingFocus.shoulders,
        Muscle.biceps || Muscle.triceps || Muscle.forearm => TrainingFocus.arms,
        Muscle.upperBack || Muscle.trapezius || Muscle.lowerBack => TrainingFocus.back,
        Muscle.gluteal => TrainingFocus.glutes,
        Muscle.quadriceps ||
        Muscle.adductors ||
        Muscle.hamstring ||
        Muscle.calves ||
        Muscle.tibialis =>
          TrainingFocus.legs,
        _ => null,
      };

  IconData _icon(TrainingFocus area) => switch (area) {
        TrainingFocus.fullBody => Icons.accessibility_new_rounded,
        TrainingFocus.upperBody => Icons.fitness_center_rounded,
        TrainingFocus.lowerBody => Icons.directions_walk_rounded,
        _ => Icons.center_focus_strong_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final current = focus;
    final data = {
      if (current != null)
        for (final muscle in highlighted(current)) muscle: MuscleData(intensity: 1, color: accent),
    };
    final bodyGender = gender == Gender.female ? BodyGender.female : BodyGender.male;

    void tapMuscle(Muscle muscle, MuscleSide _) {
      final picked = fromMuscle(muscle);
      if (picked != null) onChanged(picked);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 250,
          child: Row(
            children: [
              for (final side in const [BodySide.front, BodySide.back])
                Expanded(
                  child: BodyHeatmap(
                    side: side,
                    gender: bodyGender,
                    data: data,
                    colors: [accent],
                    bodyColor: const Color(0xFF343A42),
                    borderColor: const Color(0xFF4A5160),
                    onMusclePressed: tapMuscle,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.trainingFocusBodyHint,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 14),
        for (var row = 0; row < 2; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                for (var col = 0; col < 2; col++) ...[
                  if (col == 1) const SizedBox(width: 8),
                  Expanded(
                    child: _AreaCard(
                      icon: _icon(TrainingFocus.areas[row * 2 + col]),
                      title: TrainingFocus.areas[row * 2 + col].label(languageCode),
                      subtitle: TrainingFocus.areas[row * 2 + col].description(languageCode),
                      selected: current == TrainingFocus.areas[row * 2 + col],
                      accent: accent,
                      onTap: () => onChanged(TrainingFocus.areas[row * 2 + col]),
                    ),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 10),
        Text(l10n.trainingFocusSpecific, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final muscle in TrainingFocus.muscles)
              ChoiceChip(
                label: Text(muscle.label(languageCode)),
                selected: current == muscle,
                selectedColor: accent.withValues(alpha: 0.25),
                onSelected: (_) => onChanged(muscle),
              ),
          ],
        ),
      ],
    );
  }
}

class _AreaCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _AreaCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? accent.withValues(alpha: 0.12) : AppColors.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 104,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? accent : AppColors.border.withValues(alpha: 0.7),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: selected ? accent : AppColors.textMuted, size: 22),
              const SizedBox(height: 6),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Expanded(
                child: Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11, height: 1.25),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TrainingEquipmentPicker extends StatelessWidget {
  final AppLocalizations l10n;
  final Color accent;
  final String languageCode;
  final TrainingEquipment? equipment;
  final Set<GymKit> customKits;
  final ValueChanged<TrainingEquipment> onChanged;
  final ValueChanged<Set<GymKit>> onKitsChanged;

  const TrainingEquipmentPicker({
    super.key,
    required this.l10n,
    required this.accent,
    required this.languageCode,
    required this.equipment,
    required this.customKits,
    required this.onChanged,
    required this.onKitsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final option in TrainingEquipment.values)
          FfSelectableTile(
            title: option.label(languageCode),
            subtitle: option.description(languageCode),
            selected: equipment == option,
            accent: accent,
            onTap: () => onChanged(option),
          ),
        if (equipment == TrainingEquipment.custom) ...[
          const SizedBox(height: 6),
          Text(
            l10n.trainingEquipmentCustomHint,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12, height: 1.35),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final kit in GymKit.values)
                FilterChip(
                  label: Text(kit.label(languageCode)),
                  selected: customKits.contains(kit),
                  selectedColor: accent.withValues(alpha: 0.25),
                  onSelected: (selected) {
                    final next = {...customKits};
                    selected ? next.add(kit) : next.remove(kit);
                    onKitsChanged(next);
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class TrainingSessionPicker extends StatelessWidget {
  final AppLocalizations l10n;
  final Color accent;
  final String languageCode;
  final SessionLength? length;
  final PlanCardio? cardio;
  final ValueChanged<SessionLength> onLength;
  final ValueChanged<PlanCardio> onCardio;

  const TrainingSessionPicker({
    super.key,
    required this.l10n,
    required this.accent,
    required this.languageCode,
    required this.length,
    required this.cardio,
    required this.onLength,
    required this.onCardio,
  });

  @override
  Widget build(BuildContext context) {
    final chosen = length ?? SessionLength.oneHour;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final option in SessionLength.values)
          FfSelectableTile(
            title: option.label(languageCode),
            subtitle: switch (option) {
              SessionLength.oneHour => l10n.trainingSessionOneHourHint,
              SessionLength.ninetyMinutes => l10n.trainingSessionNinetyHint,
              SessionLength.twoHours => l10n.trainingSessionTwoHoursHint,
            },
            selected: length == option,
            accent: accent,
            onTap: () => onLength(option),
          ),
        const SizedBox(height: 18),
        Text(l10n.trainingCardioTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        const SizedBox(height: 6),
        Text(
          l10n.trainingCardioHint(chosen.cardioMinutes),
          style: const TextStyle(color: AppColors.textMuted, height: 1.35),
        ),
        const SizedBox(height: 12),
        for (final option in PlanCardio.choices)
          FfSelectableTile(
            title: option.label(languageCode),
            selected: cardio == option,
            accent: accent,
            onTap: () => onCardio(option),
          ),
      ],
    );
  }
}
