import 'package:flutter/material.dart';
import 'package:flutter_body_heatmap/flutter_body_heatmap.dart';

import '../core/theme/app_accent.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_tokens.dart';
import '../core/utils/exercise_category_illustration.dart';

/// Filtro muscular con un recorte del maniquí en la zona del grupo.
class MuscleFilterChip extends StatelessWidget {
  const MuscleFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.muscle,
  });

  final String? muscle;
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final accent = context.accentColor;
    final radius = BorderRadius.circular(AppTokens.radiusSm);
    return Material(
      color: selected ? accent.withValues(alpha: 0.2) : AppColors.cardElevated,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? accent : AppColors.border.withValues(alpha: 0.8),
        ),
      ),
      child: InkWell(
        onTap: () => onSelected(!selected),
        borderRadius: radius,
        child: Padding(
          padding: EdgeInsets.fromLTRB(muscle == null ? 12 : 6, 6, 12, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (muscle != null) ...[
                MuscleFilterMannequin(muscle: muscle!),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? accent : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MuscleFilterMannequin extends StatelessWidget {
  const MuscleFilterMannequin({super.key, required this.muscle});

  final String muscle;

  static const _view = 48.0;
  static const _bodyW = 120.0;
  static const _bodyH = 240.0;

  @override
  Widget build(BuildContext context) {
    final config = ExerciseCategoryIllustration.resolve(category: muscle);
    if (config == null) return const SizedBox.shrink();
    final crop = _cropFor(muscle);
    final scale = (_view / _bodyW) * crop.zoom;
    final dx = _view / 2 - crop.cx * _bodyW * scale;
    final dy = _view / 2 - crop.cy * _bodyH * scale;

    return SizedBox(
      width: _view,
      height: _view,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: ColoredBox(
          color: AppColors.card,
          child: OverflowBox(
            alignment: Alignment.topLeft,
            minWidth: 0,
            maxWidth: double.infinity,
            minHeight: 0,
            maxHeight: double.infinity,
            child: Transform.translate(
              offset: Offset(dx, dy),
              child: Transform.scale(
                scale: scale,
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: _bodyW,
                  height: _bodyH,
                  child: BodyHeatmap(
                    side: config.side,
                    gender: BodyGender.male,
                    data: config.data,
                    colors: ExerciseCategoryIllustration.highlightColors,
                    bodyColor: const Color(0xFF343A42),
                    borderColor: const Color(0xFF252A30),
                    showBorder: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MuscleCrop {
  const _MuscleCrop({
    required this.cx,
    required this.cy,
    required this.zoom,
  });

  final double cx;
  final double cy;
  final double zoom;
}

_MuscleCrop _cropFor(String muscle) {
  switch (muscle) {
    case 'Pecho':
      return const _MuscleCrop(cx: 0.50, cy: 0.26, zoom: 3.4);
    case 'Espalda':
      return const _MuscleCrop(cx: 0.50, cy: 0.32, zoom: 2.8);
    case 'Hombros':
      return const _MuscleCrop(cx: 0.50, cy: 0.24, zoom: 2.3);
    case 'Bíceps':
      return const _MuscleCrop(cx: 0.50, cy: 0.31, zoom: 2.0);
    case 'Tríceps':
      return const _MuscleCrop(cx: 0.50, cy: 0.32, zoom: 2.0);
    case 'Piernas':
      return const _MuscleCrop(cx: 0.50, cy: 0.56, zoom: 2.0);
    case 'Glúteos':
      return const _MuscleCrop(cx: 0.50, cy: 0.48, zoom: 2.6);
    case 'Abdominales':
      return const _MuscleCrop(cx: 0.50, cy: 0.40, zoom: 2.8);
    case 'Antebrazos':
      return const _MuscleCrop(cx: 0.50, cy: 0.42, zoom: 1.7);
    case 'Cardio':
      return const _MuscleCrop(cx: 0.50, cy: 0.40, zoom: 1.7);
    default:
      return const _MuscleCrop(cx: 0.50, cy: 0.36, zoom: 2.2);
  }
}
