import 'package:fitforge/core/utils/muscle_rank_calculator.dart';
import 'package:fitforge/models/exercise.dart';
import 'package:fitforge/models/profile.dart';
import 'package:fitforge/models/workout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const catalog = [
    Exercise(
      catalogId: 'bench',
      name: 'Press de banca con barra',
      category: 'Pecho',
      muscles: ['Pecho'],
    ),
    Exercise(
      catalogId: 'row',
      name: 'Remo con barra',
      category: 'Espalda',
      muscles: ['Espalda'],
    ),
  ];

  test('calcula ligas relativas al peso corporal y detecta desbalance pecho vs espalda', () {
    final prs = [
      PersonalRecord(
        id: 'pr1',
        exerciseId: 'bench',
        exerciseName: 'Press de banca con barra',
        weight: 105,
        reps: 5,
        oneRepMax: PersonalRecord.calculate1RM(105, 5),
        achievedAt: DateTime(2026, 12, 1),
      ),
      PersonalRecord(
        id: 'pr2',
        exerciseId: 'row',
        exerciseName: 'Remo con barra',
        weight: 50,
        reps: 6,
        oneRepMax: PersonalRecord.calculate1RM(50, 6),
        achievedAt: DateTime(2026, 12, 1),
      ),
    ];

    final workouts = [
      Workout(
        id: 'w1',
        userId: 'u1',
        name: 'Upper',
        startedAt: DateTime(2026, 12, 1, 17),
        completedAt: DateTime(2026, 12, 1, 18),
        exercises: const [
          WorkoutExercise(
            id: 'we1',
            exerciseId: 'bench',
            exerciseName: 'Press de banca con barra',
            orderIndex: 0,
            sets: [
              WorkoutSet(
                id: 's0',
                setNumber: 1,
                weight: 50,
                reps: 8,
                completed: true,
                setType: WorkoutSetType.warmup,
              ),
              WorkoutSet(
                id: 's1',
                setNumber: 2,
                weight: 100,
                reps: 8,
                completed: true,
              ),
              WorkoutSet(
                id: 's2',
                setNumber: 3,
                weight: 100,
                reps: 8,
                completed: true,
              ),
            ],
          ),
        ],
      ),
    ];

    final summary = MuscleRankCalculator.evaluate(
      personalRecords: prs,
      recentWorkouts: workouts,
      catalog: catalog,
      bodyWeightKg: 75,
      gender: Gender.male,
      now: DateTime(2026, 12, 2),
    );

    expect(summary.byMuscle['Pecho']!.points, greaterThan(summary.byMuscle['Espalda']!.points));
    // La serie warmup no se cuenta como serie efectiva semanal.
    expect(summary.byMuscle['Pecho']!.weeklyEffectiveSets, 2);
    expect(summary.imbalanceHintEs, contains('Pecho supera a Espalda'));
  });

  test('los rangos de músculo usan las ligas de Forgen, de Bronce a Inmortal', () {
    expect(MuscleRankCalculator.leagueFromPoints(0).league, MuscleLeague.unranked);
    expect(MuscleRankCalculator.leagueFromPoints(8).league, MuscleLeague.bronze);
    expect(MuscleRankCalculator.leagueFromPoints(15).league, MuscleLeague.silver);
    expect(MuscleRankCalculator.leagueFromPoints(55).league, MuscleLeague.master);
    expect(MuscleRankCalculator.leagueFromPoints(96).league, MuscleLeague.immortal);
    expect(MuscleLeague.master.label('es'), 'Maestro');
    expect(MuscleLeague.immortal.label('en'), 'Immortal');
    expect(MuscleLeague.legend.label('es'), 'Leyenda');
  });
}
