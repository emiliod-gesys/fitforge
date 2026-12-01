import 'package:fitforge/l10n/app_localizations.dart';
import 'package:fitforge/screens/onboarding/onboarding_pro_trial_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _openSheet(WidgetTester tester) async {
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
          builder: (context) => TextButton(
            onPressed: () => OnboardingProTrialSheet.show(context),
            child: const Text('Abrir'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Abrir'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('la oferta dice que los 7 días no se cobran', (tester) async {
    await _openSheet(tester);

    expect(find.text('7 días de Gymrat Pro'), findsOneWidget);
    expect(
      find.text(
        'Al terminar los 7 días no se te cobrará nada. Vuelves al plan Gratuito.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Siempre podrás adquirir el plan en Perfil, sección Plan.'),
      findsOneWidget,
    );
    expect(find.text('Probar 7 días'), findsOneWidget);
    expect(find.text('Seguir en gratuito'), findsOneWidget);
  });
}
