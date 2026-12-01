import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/training_year_calendar.dart';
import '../../l10n/app_localizations.dart';

const _restDot = Color(0xFF5C6168);

const _monthsEs = [
  'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
  'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic',
];

const _monthsEn = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

class ProgressTrainingCalendar extends StatefulWidget {
  final List<DateTime> completedAt;
  final AppLocalizations l10n;
  final DateTime? now;

  const ProgressTrainingCalendar({
    super.key,
    required this.completedAt,
    required this.l10n,
    this.now,
  });

  @override
  State<ProgressTrainingCalendar> createState() => _ProgressTrainingCalendarState();
}

class _ProgressTrainingCalendarState extends State<ProgressTrainingCalendar> {
  TrainingCalendarDay? _selected;

  @override
  Widget build(BuildContext context) {
    final now = widget.now ?? DateTime.now();
    final years = TrainingYearCalendar.build(widget.completedAt, now: now);
    final months = widget.l10n.localeName.startsWith('es') ? _monthsEs : _monthsEn;
    final trainedAny = years.any((year) => year.trainedDays > 0);
    final accent = context.accentColor;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.l10n.progressTrainingCalendarTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _LegendDot(color: _restDot, label: widget.l10n.progressTrainingRest),
              _LegendDot(color: accent, label: widget.l10n.progressTrainingSession),
            ],
          ),
          if (!trainedAny) ...[
            const SizedBox(height: 10),
            Text(
              widget.l10n.progressTrainingEmpty,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ],
          if (_selected != null && _selected!.inYear) ...[
            const SizedBox(height: 10),
            Text(
              _selectedLabel(widget.l10n, _selected!),
              style: TextStyle(
                color: _selected!.mark == TrainingDayMark.trained
                    ? accent
                    : AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          for (final year in years) ...[
            const SizedBox(height: 16),
            Semantics(
              label: '${year.year}, ${widget.l10n.progressTrainingDayCount(year.trainedDays)}',
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${year.year}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.l10n.progressTrainingDayCount(year.trainedDays),
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _YearHeatmap(
              year: year,
              monthLabels: months,
              trained: accent,
              rest: _restDot,
              today: DateTime(now.year, now.month, now.day),
              selected: _selected?.date,
              onTap: (day) {
                HapticFeedback.selectionClick();
                setState(() => _selected = day);
              },
            ),
          ],
        ],
      ),
    );
  }

  String _selectedLabel(AppLocalizations l10n, TrainingCalendarDay day) {
    final date = DateFormat('d MMM yyyy', l10n.localeName).format(day.date);
    final status = day.mark == TrainingDayMark.trained
        ? l10n.progressTrainingSession
        : l10n.progressTrainingRest;
    return '$date · $status';
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
      ],
    );
  }
}

class _YearHeatmap extends StatelessWidget {
  final TrainingYear year;
  final List<String> monthLabels;
  final Color trained;
  final Color rest;
  final DateTime today;
  final DateTime? selected;
  final ValueChanged<TrainingCalendarDay> onTap;

  const _YearHeatmap({
    required this.year,
    required this.monthLabels,
    required this.trained,
    required this.rest,
    required this.today,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final weeks = year.weeks.length;
        if (weeks == 0 || constraints.maxWidth <= 0) {
          return const SizedBox.shrink();
        }
        final cell = constraints.maxWidth / weeks;
        final height = _HeatmapPainter.labelBand + cell * DateTime.daysPerWeek;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) {
            final dy = details.localPosition.dy - _HeatmapPainter.labelBand;
            if (dy < 0) return;
            final col = (details.localPosition.dx / cell).floor();
            final row = (dy / cell).floor();
            if (col < 0 || col >= weeks || row < 0 || row >= DateTime.daysPerWeek) {
              return;
            }
            final day = year.weeks[col].days[row];
            if (day.mark == TrainingDayMark.outside ||
                day.mark == TrainingDayMark.upcoming) {
              return;
            }
            onTap(day);
          },
          child: CustomPaint(
            size: Size(constraints.maxWidth, height),
            painter: _HeatmapPainter(
              year: year,
              monthLabels: monthLabels,
              cell: cell,
              trained: trained,
              rest: rest,
              today: today,
              selected: selected,
            ),
          ),
        );
      },
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  static const labelBand = 16.0;

  final TrainingYear year;
  final List<String> monthLabels;
  final double cell;
  final Color trained;
  final Color rest;
  final DateTime today;
  final DateTime? selected;

  const _HeatmapPainter({
    required this.year,
    required this.monthLabels,
    required this.cell,
    required this.trained,
    required this.rest,
    required this.today,
    required this.selected,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    _paintMonths(canvas, size.width);
    _paintDots(canvas);
    canvas.restore();
  }

  void _paintMonths(Canvas canvas, double width) {
    final anchors = <int, double>{};
    for (var week = 0; week < year.weeks.length; week++) {
      for (final day in year.weeks[week].days) {
        if (day.inYear && day.date.day == 1) {
          anchors[day.date.month] = week * cell;
        }
      }
    }
    for (var month = 1; month <= 12; month++) {
      final start = anchors[month];
      if (start == null) continue;
      final end = month == 12
          ? year.weeks.length * cell
          : (anchors[month + 1] ?? width);
      final painter = TextPainter(
        text: TextSpan(
          text: monthLabels[month - 1],
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 8,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      var x = start + (end - start - painter.width) / 2;
      if (x + painter.width > width) x = width - painter.width;
      if (x < 0) x = 0;
      painter.paint(canvas, Offset(x, 1));
      painter.dispose();
    }
  }

  void _paintDots(Canvas canvas) {
    final radius = cell * 0.32;
    for (var week = 0; week < year.weeks.length; week++) {
      final days = year.weeks[week].days;
      for (var row = 0; row < days.length; row++) {
        final day = days[row];
        final color = switch (day.mark) {
          TrainingDayMark.trained => trained,
          TrainingDayMark.rest => rest,
          TrainingDayMark.upcoming || TrainingDayMark.outside => null,
        };
        if (color == null) continue;
        final center = Offset(
          week * cell + cell / 2,
          labelBand + row * cell + cell / 2,
        );
        canvas.drawCircle(center, radius, Paint()..color = color);
        final isSelected = selected != null &&
            selected!.year == day.date.year &&
            selected!.month == day.date.month &&
            selected!.day == day.date.day;
        final isToday = day.date == today;
        if (!isSelected && !isToday) continue;
        canvas.drawCircle(
          center,
          radius + 1.2,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = isSelected ? AppColors.textPrimary : trained,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HeatmapPainter oldDelegate) {
    return oldDelegate.year != year ||
        oldDelegate.cell != cell ||
        oldDelegate.trained != trained ||
        oldDelegate.rest != rest ||
        oldDelegate.today != today ||
        oldDelegate.selected != selected ||
        oldDelegate.monthLabels != monthLabels;
  }
}
