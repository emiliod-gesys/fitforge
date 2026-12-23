import 'package:fitforge/l10n/app_localizations.dart';
import 'package:fitforge/models/exercise.dart';
import 'package:fitforge/models/exercise_logging.dart';
import 'package:fitforge/widgets/exercise_load_controls.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('back extension online muestra peso corporal y carga adicional',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ExerciseLoadControls(
            exerciseId: 'ext_curated_glute_focused_back_extension',
            exerciseName: 'Glute Focused Back Extension',
            catalog: const <Exercise>[],
            perArmEnabled: false,
            onPerArmChanged: (_) {},
            bodyWeightKg: 80,
            unitSystem: 'lb',
            onUnitSystemChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('60% of your body weight'),
      findsOneWidget,
    );
    expect(find.textContaining('extra load'), findsOneWidget);
  });

  testWidgets('con catalogo online usa load_mode bodyweight', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ExerciseLoadControls(
            exerciseId: 'ext_cloud_bw_move',
            exerciseName: 'Cloud hinge hold',
            catalog: const [
              Exercise(
                catalogId: 'ext_cloud_bw_move',
                name: 'Cloud hinge hold',
                weightOptional: true,
                loadMode: ExerciseLoadMode.bodyweight,
              ),
            ],
            perArmEnabled: false,
            onPerArmChanged: (_) {},
            unitSystem: 'kg',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Este ejercicio usa tu peso corporal. El campo es carga adicional opcional.',
      ),
      findsOneWidget,
    );
  });
}
