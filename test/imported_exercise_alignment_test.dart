import 'package:fitforge/core/utils/imported_exercise_alignment.dart';
import 'package:fitforge/core/utils/workout_csv_importer.dart';
import 'package:fitforge/models/exercise.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const incline = Exercise(
    catalogId: 'ff_chest_incline_dumbbell_bench_press',
    name: 'Incline Dumbbell Bench Press',
    aliases: ['Press inclinado con mancuernas'],
    category: 'Pecho',
    muscles: ['Pecho'],
    isBundled: true,
  );
  const flat = Exercise(
    catalogId: 'ff_chest_barbell_bench_press',
    name: 'Barbell Bench Press',
    aliases: ['Press de banca'],
    category: 'Pecho',
    muscles: ['Pecho'],
    isBundled: true,
  );
  const catalog = [incline, flat];

  test('los candidatos cercanos ponen el press inclinado delante del plano', () {
    final options = ImportedExerciseAlignment.candidates(
      'Incline DB Press',
      catalog,
    );
    expect(options.first.id, incline.id);
  });

  test('sin palabras en común el modelo recibe el catálogo de respaldo', () {
    final request = ImportedExerciseAlignment.prompt(
      names: const ['Jalón al pecho'],
      catalog: catalog,
    );
    expect(request.text, contains('Catálogo de respaldo'));
    expect(request.allowedIds, contains(incline.id));
  });

  test('solo acepta ids mostrados y descarta el resto', () {
    final matches = ImportedExerciseAlignment.parse(
      '{"matches":[{"n":1,"id":"ff_chest_incline_dumbbell_bench_press"},{"n":2,"id":"inventado"},{"n":3,"id":null}]}',
      names: const ['Incline DB Press', 'Sentadilla rara', 'Otro'],
      allowedIds: {incline.id},
    );
    expect(matches, {'Incline DB Press': incline.id});
  });

  test('aplica el id del catálogo y junta series del mismo ejercicio', () {
    const csv = '''
title,start_time,end_time,description,exercise_title,superset_id,exercise_notes,set_index,set_type,weight_kg,reps,distance_km,duration_seconds,rpe
Push,"14 Nov 2026, 18:00","14 Nov 2026, 19:00",,Incline DB Press,,,0,normal,20,10,,,
Push,"14 Nov 2026, 18:00","14 Nov 2026, 19:00",,Press inclinado mancuerna,,,1,normal,22,8,,,
''';
    final preview = WorkoutCsvImporter.parseCsv(
      csvContent: csv,
      catalog: catalog,
      userId: 'u1',
    );
    expect(preview.workouts.first.exercises, hasLength(2));

    final aligned = ImportedExerciseAlignment.apply(
      preview: preview,
      catalog: catalog,
      nameToId: const {
        'Incline DB Press': 'ff_chest_incline_dumbbell_bench_press',
        'Press inclinado mancuerna': 'ff_chest_incline_dumbbell_bench_press',
      },
    );
    final exercise = aligned.workouts.first.exercises.single;
    expect(exercise.exerciseId, incline.id);
    expect(exercise.exerciseName, incline.name);
    expect(exercise.sets, hasLength(2));
    expect(exercise.sets.last.setNumber, 2);
  });
}
