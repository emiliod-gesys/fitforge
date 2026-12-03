import 'package:fitforge/core/utils/workout_csv_importer.dart';
import 'package:fitforge/models/exercise.dart';
import 'package:fitforge/models/workout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const catalog = [
    Exercise(
      catalogId: 'ff_chest_barbell_bench_press',
      name: 'Barbell Bench Press',
      aliases: ['Bench Press (Barbell)', 'Press de banca'],
      category: 'Pecho',
      muscles: ['Pecho'],
    ),
  ];

  test('importa CSV de Hevy con series warmup y normales', () {
    const hevyCsv = '''
title,start_time,end_time,description,exercise_title,superset_id,exercise_notes,set_index,set_type,weight_kg,reps,distance_km,duration_seconds,rpe
Push Day,"14 Nov 2026, 18:00","14 Nov 2026, 19:05",,Bench Press (Barbell),,,0,warmup,40,10,,,
Push Day,"14 Nov 2026, 18:00","14 Nov 2026, 19:05",,Bench Press (Barbell),,,1,normal,80,8,,,8.5
''';

    final preview = WorkoutCsvImporter.parseCsv(
      csvContent: hevyCsv,
      catalog: catalog,
      userId: 'u1',
    );

    expect(preview.sourceFormat, 'hevy');
    expect(preview.workouts.length, 1);
    expect(preview.totalSets, 2);
    final ex = preview.workouts.first.exercises.first;
    expect(ex.exerciseId, 'ff_chest_barbell_bench_press');
    expect(ex.sets[0].setType, WorkoutSetType.warmup);
    expect(ex.sets[1].setType, WorkoutSetType.normal);
    expect(ex.sets[1].weight, 80);
    expect(ex.sets[1].rir, 2);
  });

  test('importa CSV de Strong convirtiendo libras a kg', () {
    const strongCsv = '''
Date,Workout Name,Duration,Exercise Name,Set Order,Weight (lbs),Reps,Distance,Seconds,Notes,Workout Notes,RPE
2026-11-20 17:30:00,Evening Lift,55m,Barbell Bench Press,1,135,10,0,0,,,8
''';

    final preview = WorkoutCsvImporter.parseCsv(
      csvContent: strongCsv,
      catalog: catalog,
      userId: 'u1',
    );

    expect(preview.sourceFormat, 'strong');
    expect(preview.workouts.length, 1);
    expect(preview.workouts.first.durationMinutes, 55);
    expect(preview.workouts.first.exercises.first.sets.first.weight, closeTo(61.23, 0.2));
  });
}
