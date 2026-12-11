import 'package:fitforge/core/utils/exercise_load.dart';
import 'package:fitforge/data/bundled_exercise_catalog.dart';
import 'package:fitforge/models/exercise.dart';
import 'package:fitforge/models/exercise_logging.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExerciseLoad.isLowerBodySideLoad', () {
    test('detects leg machines by name', () {
      expect(
        ExerciseLoad.isLowerBodySideLoad(exerciseName: 'Prensa de piernas'),
        isTrue,
      );
      expect(
        ExerciseLoad.isLowerBodySideLoad(
            exerciseName: 'Extensión de cuádriceps'),
        isTrue,
      );
      expect(
        ExerciseLoad.isLowerBodySideLoad(exerciseName: 'Leg curl'),
        isTrue,
      );
    });

    test('does not flag arm exercises', () {
      expect(
        ExerciseLoad.isLowerBodySideLoad(
            exerciseName: 'Curl de bíceps con mancuernas'),
        isFalse,
      );
      expect(
        ExerciseLoad.isLowerBodySideLoad(exerciseName: 'Press militar'),
        isFalse,
      );
    });

    test('uses category from catalog exercise', () {
      const legs = Exercise(
        name: 'Máquina desconocida',
        category: 'Piernas',
        loadMode: ExerciseLoadMode.machineStack,
        isBundled: true,
      );
      expect(
        ExerciseLoad.isLowerBodySideLoad(
          exerciseName: legs.name,
          exercise: legs,
        ),
        isTrue,
      );
    });

    test('weightLabel picks leg suffix when requested', () {
      expect(
        ExerciseLoad.weightLabel(
          'kg',
          'Prensa',
          perArmWeight: true,
          useLegLabel: true,
          perLegSuffix: '(por pierna)',
        ),
        'kg (por pierna)',
      );
      expect(
        ExerciseLoad.weightLabel(
          'kg',
          'Curl',
          perArmWeight: true,
          useLegLabel: false,
        ),
        'kg (por brazo)',
      );
    });
  });

  group('ExerciseLoad.supportsPerArmToggle', () {
    test('dumbbell romanian deadlift offers per-arm, not per-leg', () {
      const rdl = Exercise(
        catalogId: 'ext_1652',
        name: 'Peso muerto rumano con mancuernas',
        category: 'Piernas',
        muscles: ['Isquiotibiales', 'Glúteos'],
        equipment: ['Mancuernas'],
      );
      const catalog = [rdl];

      expect(
        ExerciseLoad.supportsPerArmToggle(rdl.id, catalog, rdl.name),
        isTrue,
      );
      expect(
        ExerciseLoad.supportsPerArmToggle(
          'ext_1652',
          const [],
          'Dumbbell Romanian Deadlift',
        ),
        isTrue,
      );
      expect(
        ExerciseLoad.isLowerBodySideLoad(
          exerciseName: rdl.name,
          exercise: rdl,
        ),
        isFalse,
      );
      expect(
        ExerciseLoad.resolvePerArmWeight(
          exerciseId: rdl.id,
          catalog: catalog,
          exerciseName: rdl.name,
        ),
        isFalse,
      );
      expect(
        ExerciseLoad.resolvePerArmWeight(
          exerciseId: rdl.id,
          catalog: catalog,
          exerciseName: rdl.name,
          sessionOverride: true,
        ),
        isTrue,
      );
      expect(
        ExerciseLoad.volumeMultiplier(
          rdl.name,
          perArmWeight: true,
        ),
        2,
      );
      expect(
        ExerciseLoad.supportsPerArmToggle(
          'ff_back_romanian_deadlift',
          const [],
          'Peso muerto rumano con barra',
        ),
        isFalse,
      );
    });

    test('leg extension machine supports combined/per-leg toggle', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final catalog = await BundledExerciseCatalog.load(locale: 'es');
      final legExt = catalog
          .firstWhere((e) => e.catalogId == 'ff_legs_leg_extension_machine');

      expect(legExt.loadMode, ExerciseLoadMode.machineStack);
      expect(legExt.perArmWeight, isFalse);
      expect(
        ExerciseLoad.supportsPerArmToggle(legExt.id, catalog, legExt.name),
        isTrue,
      );
      expect(
        ExerciseLoad.resolvePerArmWeight(
          exerciseId: legExt.id,
          catalog: catalog,
          exerciseName: legExt.name,
        ),
        isFalse,
      );
      expect(
        ExerciseLoad.resolvePerArmWeight(
          exerciseId: legExt.id,
          catalog: catalog,
          exerciseName: legExt.name,
          sessionOverride: true,
        ),
        isTrue,
      );
      expect(
        ExerciseLoad.resolvePerArmWeight(
          exerciseId: legExt.id,
          catalog: catalog,
          exerciseName: legExt.name,
          sessionOverride: false,
        ),
        isFalse,
      );
      expect(
          ExerciseLoad.combinedModeUsesLegLabel(
              exerciseName: legExt.name, exercise: legExt),
          isTrue);
    });

    test('concentration curl supports per-arm toggle via dumbbell equipment',
        () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final catalog = await BundledExerciseCatalog.load(locale: 'en');
      final concentration = catalog.firstWhere(
        (e) => e.catalogId == 'ff_biceps_concentration_curl',
      );

      expect(concentration.name, 'Concentration Curl');
      expect(concentration.equipment, contains('Dumbbell'));
      expect(concentration.unilateral, isTrue);
      expect(
        ExerciseLoad.supportsPerArmToggle(
            concentration.id, catalog, concentration.name),
        isTrue,
      );
      expect(
        ExerciseLoad.resolvePerArmWeight(
          exerciseId: concentration.id,
          catalog: catalog,
          exerciseName: concentration.name,
        ),
        isTrue,
      );
      expect(
        ExerciseLoad.weightLabel(
          'kg',
          concentration.name,
          perArmWeight: ExerciseLoad.resolvePerArmWeight(
            exerciseId: concentration.id,
            catalog: catalog,
            exerciseName: concentration.name,
          ),
        ),
        'kg (por brazo)',
      );
    });

    test('unilateral cable row supports and defaults to per-arm', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final catalog = await BundledExerciseCatalog.load(locale: 'en');
      final cableRow = catalog.firstWhere(
        (e) => e.catalogId == 'ff_back_high_cable_row',
      );

      expect(cableRow.equipment, contains('Cable'));
      expect(cableRow.unilateral, isTrue);
      expect(
        ExerciseLoad.supportsPerArmToggle(cableRow.id, catalog, cableRow.name),
        isTrue,
      );
      expect(
        ExerciseLoad.resolvePerArmWeight(
          exerciseId: cableRow.id,
          catalog: catalog,
          exerciseName: cableRow.name,
        ),
        isTrue,
      );
    });

    test('cloud exercises respect per-arm and unilateral metadata', () {
      const cloudExercise = Exercise(
        catalogId: 'ext_cable_one_arm_bent_over_row',
        name: 'Cable One Arm Bent Over Row',
        equipment: ['Cable'],
        perArmWeight: true,
        unilateral: true,
      );
      const catalog = [cloudExercise];

      expect(
        ExerciseLoad.perArmWeightForExerciseId(cloudExercise.id, catalog),
        isTrue,
      );
      expect(
        ExerciseLoad.unilateralForExerciseId(cloudExercise.id, catalog),
        isTrue,
      );
      expect(
        ExerciseLoad.supportsPerArmToggle(
          cloudExercise.id,
          catalog,
          cloudExercise.name,
        ),
        isTrue,
      );
      expect(
        ExerciseLoad.resolvePerArmWeight(
          exerciseId: cloudExercise.id,
          catalog: catalog,
          exerciseName: cloudExercise.name,
        ),
        isTrue,
      );
    });

    test('cable/band names get the one-arm toggle even without catalog flags',
        () {
      const oneArmRow = Exercise(
        catalogId: 'ext_cable_one_arm_bent_over_row',
        name: 'cable one arm bent over row',
        equipment: ['Cable'],
        perArmWeight: false,
        unilateral: false,
        loadMode: ExerciseLoadMode.singleLoad,
      );
      const seatedRow = Exercise(
        catalogId: 'ext_seated_cable_row',
        name: 'Seated cable row',
        equipment: ['Cable'],
        perArmWeight: false,
        unilateral: false,
        loadMode: ExerciseLoadMode.singleLoad,
      );
      const bandPullThrough = Exercise(
        catalogId: 'ext_band_pull_through',
        name: 'band pull through',
        equipment: ['Band'],
        perArmWeight: false,
        unilateral: false,
        loadMode: ExerciseLoadMode.singleLoad,
      );
      const catalog = [oneArmRow, seatedRow, bandPullThrough];

      expect(
        ExerciseLoad.supportsPerArmToggle(
          oneArmRow.id,
          catalog,
          oneArmRow.name,
        ),
        isTrue,
      );
      expect(
        ExerciseLoad.resolvePerArmWeight(
          exerciseId: oneArmRow.id,
          catalog: catalog,
          exerciseName: oneArmRow.name,
        ),
        isTrue,
      );
      expect(
        ExerciseLoad.supportsPerArmToggle(
          '',
          const [],
          'cable one arm bent over row',
        ),
        isTrue,
      );
      expect(
        ExerciseLoad.supportsPerArmToggle(
          seatedRow.id,
          catalog,
          seatedRow.name,
        ),
        isTrue,
      );
      expect(
        ExerciseLoad.resolvePerArmWeight(
          exerciseId: seatedRow.id,
          catalog: catalog,
          exerciseName: seatedRow.name,
        ),
        isFalse,
      );
      expect(
        ExerciseLoad.supportsPerArmToggle(
          bandPullThrough.id,
          catalog,
          bandPullThrough.name,
        ),
        isTrue,
      );
      expect(
        ExerciseLoad.supportsPerArmToggle(
          'x',
          const [],
          'Remo en polea baja',
        ),
        isTrue,
      );
      expect(
        ExerciseLoad.supportsPerArmToggle(
          'x',
          const [],
          'Curl con banda elástica',
        ),
        isTrue,
      );
    });

    test('lever shrug defaults to per-arm even outside the bundled catalog', () {
      expect(
        ExerciseLoad.supportsPerArmToggle('ext_0604', const [], 'lever shrug'),
        isTrue,
      );
      expect(
        ExerciseLoad.resolvePerArmWeight(
          exerciseId: 'ext_0604',
          catalog: const [],
          exerciseName: 'lever shrug',
        ),
        isTrue,
      );
      expect(
        ExerciseLoad.resolvePerArmWeight(
          exerciseId: 'ext_0604',
          catalog: const [],
          exerciseName: 'lever shrug',
          sessionOverride: false,
        ),
        isFalse,
      );

      const stored = Exercise(
        catalogId: 'ext_0604',
        name: 'lever shrug',
        equipment: ['Máquina'],
        perArmWeight: false,
        unilateral: false,
        loadMode: ExerciseLoadMode.machineStack,
      );
      expect(
        ExerciseLoad.resolvePerArmWeight(
          exerciseId: stored.id,
          catalog: [stored],
          exerciseName: stored.name,
        ),
        isTrue,
      );
      expect(
        ExerciseLoad.resolvePerArmWeight(
          exerciseId: 'ext_press',
          catalog: const [],
          exerciseName: 'lever shoulder press',
        ),
        isFalse,
      );
    });

    test('band reverse fly defaults to per-arm even if catalog flag is false',
        () {
      const bandFly = Exercise(
        catalogId: 'ext_0993',
        name: 'band reverse fly',
        equipment: ['Banda'],
        perArmWeight: false,
        unilateral: false,
        loadMode: ExerciseLoadMode.singleLoad,
      );
      const catalog = [bandFly];

      expect(
        ExerciseLoad.supportsPerArmToggle(bandFly.id, catalog, bandFly.name),
        isTrue,
      );
      expect(
        ExerciseLoad.resolvePerArmWeight(
          exerciseId: bandFly.id,
          catalog: catalog,
          exerciseName: bandFly.name,
        ),
        isTrue,
      );
    });

    test('dual_load cloud exercises default to per-arm', () {
      const dbFly = Exercise(
        catalogId: 'ext_0383',
        name: 'dumbbell reverse fly',
        equipment: ['Mancuernas'],
        perArmWeight: false,
        unilateral: false,
        loadMode: ExerciseLoadMode.dualLoad,
      );
      const catalog = [dbFly];

      expect(
        ExerciseLoad.resolvePerArmWeight(
          exerciseId: dbFly.id,
          catalog: catalog,
          exerciseName: dbFly.name,
        ),
        isTrue,
      );
    });
  });
}
