import 'package:flutter/material.dart';
import 'package:flutter_body_heatmap/flutter_body_heatmap.dart';

import '../core/theme/app_accent.dart';
import '../core/theme/app_colors.dart';
import '../core/workout/smart_routine_catalog.dart';
import '../models/profile.dart';
import 'smart_routine_body_map.dart';

/// Maniquí frontal y posterior, con el nombre de cada músculo a los lados.
class SmartRoutineBodyPicker extends StatelessWidget {
  final String languageCode;
  final Set<String> selected;
  final Gender? gender;
  final void Function(String id, bool selected) onToggle;

  const SmartRoutineBodyPicker({
    super.key,
    required this.languageCode,
    required this.selected,
    required this.onToggle,
    this.gender,
  });

  bool get _english => languageCode == 'en';

  @override
  Widget build(BuildContext context) {
    final accent = context.accentColor;
    final labels = {
      for (final target in SmartRoutineCatalog.targets) target.id: target.label(languageCode),
    };
    final highlighted = SmartRoutineBodyMap.heatmap(selected, accent);
    final bodyGender = gender == Gender.female ? BodyGender.female : BodyGender.male;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _BodyView(
          title: _english ? 'Front' : 'Frontal',
          side: BodySide.front,
          gender: bodyGender,
          highlighted: highlighted,
          leftIds: SmartRoutineBodyMap.frontLeft,
          rightIds: SmartRoutineBodyMap.frontRight,
          labels: labels,
          selected: selected,
          accent: accent,
          onLabel: onToggle,
          onMuscle: (muscle) => _toggleRegion(muscle, back: false),
        ),
        const SizedBox(height: 18),
        _BodyView(
          title: _english ? 'Back' : 'Posterior',
          side: BodySide.back,
          gender: bodyGender,
          highlighted: highlighted,
          leftIds: SmartRoutineBodyMap.backLeft,
          rightIds: SmartRoutineBodyMap.backRight,
          labels: labels,
          selected: selected,
          accent: accent,
          onLabel: onToggle,
          onMuscle: (muscle) => _toggleRegion(muscle, back: true),
        ),
      ],
    );
  }

  void _toggleRegion(Muscle muscle, {required bool back}) {
    final ids = SmartRoutineBodyMap.tapTargets(muscle, back: back);
    if (ids.isEmpty) return;
    final turnOn = !ids.every(selected.contains);
    for (final id in ids) {
      if (selected.contains(id) != turnOn) onToggle(id, turnOn);
    }
  }
}

class _BodyView extends StatelessWidget {
  final String title;
  final BodySide side;
  final BodyGender gender;
  final Map<Muscle, MuscleData> highlighted;
  final List<String> leftIds;
  final List<String> rightIds;
  final Map<String, String> labels;
  final Set<String> selected;
  final Color accent;
  final void Function(String id, bool selected) onLabel;
  final ValueChanged<Muscle> onMuscle;

  const _BodyView({
    required this.title,
    required this.side,
    required this.gender,
    required this.highlighted,
    required this.leftIds,
    required this.rightIds,
    required this.labels,
    required this.selected,
    required this.accent,
    required this.onLabel,
    required this.onMuscle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 336,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _NameColumn(
                  ids: leftIds,
                  labels: labels,
                  selected: selected,
                  accent: accent,
                  alignEnd: true,
                  onLabel: onLabel,
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 124,
                child: BodyHeatmap(
                  side: side,
                  gender: gender,
                  data: highlighted,
                  colors: [accent],
                  bodyColor: const Color(0xFF343A42),
                  borderColor: const Color(0xFF4A5160),
                  onMusclePressed: (muscle, _) => onMuscle(muscle),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _NameColumn(
                  ids: rightIds,
                  labels: labels,
                  selected: selected,
                  accent: accent,
                  alignEnd: false,
                  onLabel: onLabel,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NameColumn extends StatelessWidget {
  final List<String> ids;
  final Map<String, String> labels;
  final Set<String> selected;
  final Color accent;
  final bool alignEnd;
  final void Function(String id, bool selected) onLabel;

  const _NameColumn({
    required this.ids,
    required this.labels,
    required this.selected,
    required this.accent,
    required this.alignEnd,
    required this.onLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        for (final id in ids)
          _NameButton(
            label: labels[id] ?? id,
            selected: selected.contains(id),
            accent: accent,
            alignEnd: alignEnd,
            onTap: () => onLabel(id, !selected.contains(id)),
          ),
      ],
    );
  }
}

class _NameButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final bool alignEnd;
  final VoidCallback onTap;

  const _NameButton({
    required this.label,
    required this.selected,
    required this.accent,
    required this.alignEnd,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          decoration: BoxDecoration(
            color: selected ? accent.withValues(alpha: 0.18) : AppColors.card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? accent : AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            child: Text(
              label,
              textAlign: alignEnd ? TextAlign.right : TextAlign.left,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 1.15,
                fontWeight: FontWeight.w600,
                color: selected ? accent : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
