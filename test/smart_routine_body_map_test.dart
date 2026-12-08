import 'package:fitforge/core/workout/smart_routine_catalog.dart';
import 'package:fitforge/widgets/smart_routine_body_map.dart';
import 'package:fitforge/widgets/smart_routine_body_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_body_heatmap/flutter_body_heatmap.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('cada músculo de la rutina aparece una sola vez junto al maniquí', () {
    final labels = SmartRoutineBodyMap.labelIds;
    expect(labels.length, labels.toSet().length);
    expect(
      labels.toSet(),
      SmartRoutineCatalog.targets.map((target) => target.id).toSet(),
    );
  });

  test('tocar el pecho elige las tres zonas y volver a tocarlo las quita', () {
    final chest = SmartRoutineBodyMap.tapTargets(Muscle.chest, back: false);
    final selected = SmartRoutineBodyMap.applyTap(const {}, chest);
    expect(selected, {'pecho', 'pecho_superior', 'pecho_inferior'});
    expect(SmartRoutineBodyMap.applyTap(selected, chest), isEmpty);
  });

  test('el hombro de atrás no enciende el deltoides frontal', () {
    expect(
      SmartRoutineBodyMap.tapTargets(Muscle.deltoids, back: true),
      ['deltoides_posterior'],
    );
    expect(
      SmartRoutineBodyMap.tapTargets(Muscle.deltoids, back: false),
      ['deltoides_anterior', 'deltoides_lateral'],
    );
  });

  test('un músculo elegido pinta su zona del maniquí', () {
    final paint = SmartRoutineBodyMap.heatmap({'dorsales', 'biceps'}, const Color(0xFF4A9EFF));
    expect(paint.containsKey(Muscle.upperBack), isTrue);
    expect(paint.containsKey(Muscle.biceps), isTrue);
    expect(paint.containsKey(Muscle.chest), isFalse);
  });

  testWidgets('el frontal y el posterior muestran nombres que se pueden elegir', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final selected = <String>{};
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return ListView(
                children: [
                  SmartRoutineBodyPicker(
                    languageCode: 'es',
                    selected: selected,
                    onToggle: (id, on) {
                      setState(() {
                        if (on) {
                          selected.add(id);
                        } else {
                          selected.remove(id);
                        }
                      });
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('Frontal'), findsOneWidget);
    expect(find.text('Posterior'), findsOneWidget);
    expect(find.text('Pecho superior'), findsOneWidget);
    expect(find.text('Dorsales'), findsOneWidget);
    await tester.tap(find.text('Pecho'));
    await tester.pump();
    expect(selected, {'pecho'});
    expect(tester.takeException(), isNull);
  });
}
