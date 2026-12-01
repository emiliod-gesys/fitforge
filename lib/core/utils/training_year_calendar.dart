import 'workout_day_utils.dart';

enum TrainingDayMark { trained, rest, upcoming, outside }

class TrainingCalendarDay {
  final DateTime date;
  final TrainingDayMark mark;

  const TrainingCalendarDay(this.date, this.mark);

  bool get inYear => mark != TrainingDayMark.outside;
}

class TrainingWeekColumn {
  /// Siete celdas, de lunes a domingo.
  final List<TrainingCalendarDay> days;

  const TrainingWeekColumn(this.days);
}

class TrainingYear {
  final int year;
  final List<TrainingWeekColumn> weeks;
  final int trainedDays;

  const TrainingYear({
    required this.year,
    required this.weeks,
    required this.trainedDays,
  });

  TrainingCalendarDay? day(int month, int day) {
    for (final week in weeks) {
      for (final cell in week.days) {
        if (cell.inYear && cell.date.month == month && cell.date.day == day) {
          return cell;
        }
      }
    }
    return null;
  }
}

/// Un año de puntos: cada columna es una semana (lunes arriba) y los meses
/// quedan alineados de enero a diciembre.
abstract final class TrainingYearCalendar {
  static const maxYears = 8;

  static List<TrainingYear> build(
    Iterable<DateTime> completedAt, {
    DateTime? now,
    int maxYears = TrainingYearCalendar.maxYears,
  }) {
    final today = WorkoutDayUtils.localDay(now ?? DateTime.now());
    final trained = WorkoutDayUtils.uniqueLocalDays(completedAt);

    var firstYear = today.year;
    for (final day in trained) {
      if (day.isAfter(today)) continue;
      if (day.year < firstYear) firstYear = day.year;
    }
    final earliest = today.year - (maxYears - 1);
    if (firstYear < earliest) firstYear = earliest;

    return [
      for (var year = today.year; year >= firstYear; year--)
        _year(year, trained, today),
    ];
  }

  static TrainingYear _year(
    int year,
    Set<DateTime> trained,
    DateTime today,
  ) {
    final end = DateTime(year, 12, 31);
    var cursor = DateTime(year, 1, 1);
    cursor = cursor.subtract(Duration(days: cursor.weekday - DateTime.monday));

    final weeks = <TrainingWeekColumn>[];
    var trainedDays = 0;
    while (!cursor.isAfter(end)) {
      final days = <TrainingCalendarDay>[];
      for (var i = 0; i < DateTime.daysPerWeek; i++) {
        final date = cursor.add(Duration(days: i));
        final TrainingDayMark mark;
        if (date.year != year) {
          mark = TrainingDayMark.outside;
        } else if (trained.contains(date)) {
          mark = TrainingDayMark.trained;
          trainedDays++;
        } else if (date.isAfter(today)) {
          mark = TrainingDayMark.upcoming;
        } else {
          mark = TrainingDayMark.rest;
        }
        days.add(TrainingCalendarDay(date, mark));
      }
      weeks.add(TrainingWeekColumn(days));
      cursor = cursor.add(const Duration(days: DateTime.daysPerWeek));
    }

    return TrainingYear(year: year, weeks: weeks, trainedDays: trainedDays);
  }
}
