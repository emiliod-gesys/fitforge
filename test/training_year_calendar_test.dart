import 'package:fitforge/core/utils/training_year_calendar.dart';
import 'package:fitforge/l10n/app_localizations.dart';
import 'package:fitforge/widgets/progress/progress_training_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TrainingCalendarDay? cell(TrainingYear year, int month, int day) => year.day(month, day);

  test('marca el día del entreno y deja el anterior como descanso', () {
    final years = TrainingYearCalendar.build(
      [DateTime(2026, 11, 30, 18), DateTime(2026, 11, 30, 21)],
      now: DateTime(2026, 11, 30, 22),
    );

    expect(years.first.year, 2026);
    expect(years.first.trainedDays, 1);
    expect(cell(years.first, 11, 30)!.mark, TrainingDayMark.trained);
    expect(cell(years.first, 11, 29)!.mark, TrainingDayMark.rest);
    expect(cell(years.first, 12, 1)!.mark, TrainingDayMark.upcoming);
  });

  test('el primer día del año cae en su columna y lo de diciembre anterior queda fuera', () {
    final year = TrainingYearCalendar.build(
      const [],
      now: DateTime(2026, 11, 30),
    ).first;

    expect(DateTime(2026, 1, 1).weekday, DateTime.thursday);
    expect(year.weeks.first.days[3].date, DateTime(2026, 1, 1));
    expect(year.weeks.first.days[3].mark, TrainingDayMark.rest);
    expect(year.weeks.first.days.first.mark, TrainingDayMark.outside);
    expect(year.day(1, 1)!.date.weekday, DateTime.thursday);
  });

  test('incluye los años intermedios desde el primer entreno', () {
    final years = TrainingYearCalendar.build(
      [DateTime(2024, 3, 2, 12)],
      now: DateTime(2026, 11, 30),
    );

    expect(years.map((year) => year.year).toList(), [2026, 2025, 2024]);
    expect(years.last.trainedDays, 1);
    expect(years[1].trainedDays, 0);
    expect(years.last.day(3, 2)!.mark, TrainingDayMark.trained);
  });

  test('no pinta más años que el máximo', () {
    final years = TrainingYearCalendar.build(
      [DateTime(2001, 1, 5, 12)],
      now: DateTime(2026, 6, 1),
    );

    expect(years.length, TrainingYearCalendar.maxYears);
    expect(years.first.year, 2026);
    expect(years.last.year, 2019);
    expect(years.every((year) => year.trainedDays == 0), isTrue);
  });

  testWidgets('muestra la constancia del año con la leyenda', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: Builder(
            builder: (context) => ProgressTrainingCalendar(
              completedAt: [DateTime(2026, 11, 30, 18)],
              now: DateTime(2026, 11, 30, 20),
              l10n: AppLocalizations.of(context),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Constancia'), findsOneWidget);
    expect(find.text('Descanso'), findsOneWidget);
    expect(find.text('Entrenamiento'), findsOneWidget);
    expect(find.text('2026'), findsOneWidget);
    expect(find.text('1 día'), findsOneWidget);
  });
}
