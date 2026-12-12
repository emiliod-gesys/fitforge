import 'package:fitforge/core/workout/training_plan.dart';
import 'package:fitforge/l10n/app_localizations.dart';
import 'package:fitforge/widgets/training_plan/training_plan_pickers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AppLocalizations> _pump(WidgetTester tester, Widget Function(AppLocalizations) child) async {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  late AppLocalizations l10n;
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) {
            l10n = AppLocalizations.of(context);
            return ListView(padding: const EdgeInsets.all(20), children: [child(l10n)]);
          },
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return l10n;
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

void main() {
  testWidgets('prioridad: tocar una zona la elige', (tester) async {
    TrainingFocus? picked;
    await _pump(
      tester,
      (l10n) => TrainingFocusPicker(
        l10n: l10n,
        accent: Colors.blue,
        languageCode: 'es',
        focus: TrainingFocus.arms,
        onChanged: (focus) => picked = focus,
      ),
    );
    expect(tester.takeException(), isNull);
    await _tapText(tester, 'Tren inferior');
    expect(picked, TrainingFocus.lowerBody);
    await _tapText(tester, 'Glúteos');
    expect(picked, TrainingFocus.glutes);
  });

  testWidgets('días y equipo personalizado se muestran sin desbordes', (tester) async {
    int? days;
    Set<GymKit>? kits;
    await _pump(
      tester,
      (l10n) => Column(
        children: [
          TrainingDaysPicker(l10n: l10n, accent: Colors.blue, days: 4, onChanged: (d) => days = d),
          TrainingEquipmentPicker(
            l10n: l10n,
            accent: Colors.blue,
            languageCode: 'es',
            equipment: TrainingEquipment.custom,
            customKits: const {GymKit.dumbbell},
            onChanged: (_) {},
            onKitsChanged: (k) => kits = k,
          ),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
    await _tapText(tester, '5 días');
    expect(days, 5);
    await _tapText(tester, 'Poleas');
    expect(kits, {GymKit.dumbbell, GymKit.cable});
  });
}
