import 'package:fitforge/core/utils/exercise_load.dart';
import 'package:fitforge/models/exercise.dart';
import 'package:fitforge/models/exercise_logging.dart';
import 'package:fitforge/models/workout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('weightOptionalForExerciseId', () {
    test('treats catalog bodyweight load mode as optional', () {
      final catalog = [
        const Exercise(
          catalogId: 'bw1',
          name: 'Plank hold',
          isBundled: true,
          weightOptional: true,
          loadMode: ExerciseLoadMode.bodyweight,
        ),
      ];
      expect(
        ExerciseLoad.weightOptionalForExerciseId('bw1', catalog,
            exerciseName: 'Plank hold'),
        isTrue,
      );
    });

    test('overrides mis-tagged single_load when name is bodyweight', () {
      final catalog = [
        const Exercise(
          catalogId: 'cloud_burpee',
          name: 'Burpees',
          isBundled: true,
          weightOptional: false,
          loadMode: ExerciseLoadMode.singleLoad,
        ),
      ];
      expect(
        ExerciseLoad.weightOptionalForExerciseId(
          'cloud_burpee',
          catalog,
          exerciseName: 'Burpees',
        ),
        isTrue,
      );
    });

    test('treats bodyweight-only equipment as optional', () {
      final catalog = [
        const Exercise(
          catalogId: 'core1',
          name: 'Hollow hold variation',
          isBundled: true,
          weightOptional: false,
          loadMode: ExerciseLoadMode.singleLoad,
          equipment: ['body weight', 'none'],
        ),
      ];
      expect(
        ExerciseLoad.weightOptionalForExerciseId(
          'core1',
          catalog,
          exerciseName: 'Hollow hold variation',
        ),
        isTrue,
      );
    });

    test('crunch en máquina no usa peso corporal', () {
      final catalog = [
        const Exercise(
          catalogId: 'ff_abs_ab_crunch_machine',
          name: 'Crunch abdominal en máquina',
          isBundled: true,
          weightOptional: false,
          loadMode: ExerciseLoadMode.machineStack,
          equipment: ['Máquina'],
        ),
        const Exercise(
          catalogId: 'ff_abs_machine_seated_leg_raise_crunch',
          name: 'Crunch con elevación de piernas en máquina',
          isBundled: true,
          weightOptional: false,
          loadMode: ExerciseLoadMode.machineStack,
          equipment: ['Máquina'],
        ),
        const Exercise(
          catalogId: 'cloud_lever_seated_crunch',
          name: 'Lever Seated Crunch',
          isBundled: true,
          weightOptional: true,
          loadMode: ExerciseLoadMode.bodyweight,
          equipment: ['Machine'],
        ),
      ];

      for (final exercise in catalog) {
        expect(
          ExerciseLoad.weightOptionalForExerciseId(
            exercise.id,
            catalog,
            exerciseName: exercise.name,
          ),
          isFalse,
          reason: exercise.name,
        );
        expect(
          ExerciseLoad.isBodyweightLoad(exercise.id, catalog, exercise.name),
          isFalse,
          reason: exercise.name,
        );
        expect(
          ExerciseLoad.loadModeForExerciseId(
            exercise.id,
            catalog,
            exerciseName: exercise.name,
          ),
          ExerciseLoadMode.machineStack,
          reason: exercise.name,
        );
        expect(
          ExerciseLoad.effectiveWeightKg(
            const WorkoutSet(id: 's', setNumber: 1, weight: 25, reps: 12),
            exerciseName: exercise.name,
            loadMode: ExerciseLoadMode.bodyweight,
            bodyWeightKg: 80,
          ),
          25,
          reason: exercise.name,
        );
        expect(
          ExerciseLoad.weightLabel('kg', exercise.name, weightOptional: true),
          'kg',
          reason: exercise.name,
        );
      }

      for (final name in [
        'Ab Crunch Machine',
        'Machine Seated Leg Raise Crunch',
        'Lever Seated Crunch',
      ]) {
        expect(ExerciseLoad.isBodyweightLoad('x', catalog, name), isFalse,
            reason: name);
        expect(
          ExerciseLoad.effectiveWeightKg(
            const WorkoutSet(id: 's', setNumber: 1, weight: 40, reps: 10),
            exerciseName: name,
            loadMode: ExerciseLoadMode.bodyweight,
            bodyWeightKg: 75,
          ),
          40,
          reason: name,
        );
      }
    });

    test('el crunch de suelo sigue contando peso corporal', () {
      final catalog = [
        const Exercise(
          catalogId: 'ff_abs_crunch',
          name: 'Crunch abdominal',
          isBundled: true,
          weightOptional: true,
          loadMode: ExerciseLoadMode.bodyweight,
          equipment: ['Peso corporal'],
        ),
      ];
      expect(
        ExerciseLoad.isBodyweightLoad(
            'ff_abs_crunch', catalog, 'Crunch abdominal'),
        isTrue,
      );
      expect(
        ExerciseLoad.effectiveWeightKg(
          const WorkoutSet(id: 's', setNumber: 1, weight: 5, reps: 12),
          exerciseName: 'Crunch abdominal',
          loadMode: ExerciseLoadMode.bodyweight,
          bodyWeightKg: 80,
        ),
        closeTo(80 * 0.32 + 5, 0.01),
      );
    });

    test('back extension en banca usa peso corporal y carga opcional', () {
      final catalog = [
        const Exercise(
          catalogId: 'ext_curated_glute_focused_back_extension',
          name: 'Extensión de espalda enfocada en glúteo',
          isBundled: false,
          weightOptional: true,
          loadMode: ExerciseLoadMode.bodyweight,
          equipment: ['Banca'],
        ),
        const Exercise(
          catalogId: 'ff_back_back_extension_machine',
          name: 'Back Extension Machine',
          isBundled: true,
          weightOptional: false,
          loadMode: ExerciseLoadMode.machineStack,
          equipment: ['Máquina'],
        ),
      ];
      expect(
        ExerciseLoad.weightOptionalForExerciseId(
          'ext_curated_glute_focused_back_extension',
          catalog,
          exerciseName: 'Extensión de espalda enfocada en glúteo',
        ),
        isTrue,
      );
      expect(
        ExerciseLoad.isBodyweightLoad(
          'ext_curated_glute_focused_back_extension',
          catalog,
          'Glute Focused Back Extension',
        ),
        isTrue,
      );
      expect(
        ExerciseLoad.weightOptionalForExerciseId(
          'ff_back_back_extension_machine',
          catalog,
          exerciseName: 'Back Extension Machine',
        ),
        isFalse,
      );
      expect(
        ExerciseLoad.isBodyweightLoad(
          'ff_back_back_extension_machine',
          catalog,
          'Back Extension Machine',
        ),
        isFalse,
      );
    });

    test('sin catalogo local el back extension online sigue siendo peso corporal', () {
      const catalog = <Exercise>[];
      expect(
        ExerciseLoad.weightOptionalForExerciseId(
          'ext_curated_glute_focused_back_extension',
          catalog,
          exerciseName: 'Glute Focused Back Extension',
        ),
        isTrue,
      );
      expect(
        ExerciseLoad.isBodyweightLoad(
          'ext_curated_glute_focused_back_extension',
          catalog,
          'Glute Focused Back Extension',
        ),
        isTrue,
      );
      expect(
        ExerciseLoad.loadModeForExerciseId(
          'ext_curated_glute_focused_back_extension',
          catalog,
          exerciseName: 'Glute Focused Back Extension',
        ),
        ExerciseLoadMode.bodyweight,
      );
      expect(
        ExerciseLoad.weightLabel(
          'lb',
          'Glute Focused Back Extension',
          weightOptional: true,
          loadMode: ExerciseLoadMode.bodyweight,
          additionalSuffix: '(+ extra)',
        ),
        'lb (+ extra)',
      );
    });

    test('el catalogo online aporta load_mode aunque el nombre no lo diga', () {
      final catalog = [
        const Exercise(
          catalogId: 'ext_cloud_bw_move',
          name: 'Cloud hinge hold',
          isBundled: false,
          weightOptional: true,
          loadMode: ExerciseLoadMode.bodyweight,
          equipment: ['Banca'],
        ),
      ];
      expect(
        ExerciseLoad.loadModeForExerciseId(
          'ext_cloud_bw_move',
          catalog,
          exerciseName: 'Cloud hinge hold',
        ),
        ExerciseLoadMode.bodyweight,
      );
      expect(
        ExerciseLoad.weightOptionalForExerciseId(
          'ext_cloud_bw_move',
          catalog,
          exerciseName: 'Cloud hinge hold',
        ),
        isTrue,
      );
    });

    test('keeps weighted barbell lifts required', () {
      final catalog = [
        const Exercise(
          catalogId: 'sq1',
          name: 'Back squat',
          isBundled: true,
          weightOptional: false,
          loadMode: ExerciseLoadMode.singleLoad,
          equipment: ['barbell'],
        ),
      ];
      expect(
        ExerciseLoad.weightOptionalForExerciseId(
          'sq1',
          catalog,
          exerciseName: 'Back squat',
        ),
        isFalse,
      );
    });
  });
}
