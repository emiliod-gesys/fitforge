import 'package:fitforge/core/utils/muscle_rank_calculator.dart';
import 'package:fitforge/core/utils/rank_muscle.dart';
import 'package:fitforge/models/exercise.dart';
import 'package:fitforge/models/profile.dart';
import 'package:fitforge/models/workout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el press de banca cuenta solo para pecho', () {
    final groups = RankMuscle.primaryGroups(
      exerciseName: 'Press de banca con barra',
      exerciseId: 'bench',
      catalog: const [
        Exercise(
          catalogId: 'bench',
          name: 'Press de banca con barra',
          category: 'Pecho',
          muscles: ['Pecho', 'Hombros', 'Tríceps'],
        ),
      ],
    );

    expect(groups, ['Pecho']);
  });

  test('separa cuádriceps, femorales y gemelos', () {
    expect(
      RankMuscle.primaryGroups(exerciseName: 'Sentadilla con barra'),
      ['Cuádriceps', 'Glúteos'],
    );
    expect(
      RankMuscle.primaryGroups(exerciseName: 'Curl femoral acostado'),
      contains('Femorales'),
    );
    expect(
      RankMuscle.primaryGroups(exerciseName: 'Elevación de gemelos de pie'),
      ['Gemelos'],
    );
  });

  test('una banca no sube el rango de hombros', () {
    final summary = MuscleRankCalculator.evaluate(
      personalRecords: [
        PersonalRecord(
          id: 'pr',
          exerciseId: 'bench',
          exerciseName: 'Bench press',
          weight: 100,
          reps: 5,
          achievedAt: DateTime(2026, 12, 1),
        ),
      ],
      recentWorkouts: const [],
      catalog: const [
        Exercise(
          catalogId: 'bench',
          name: 'Bench press',
          category: 'Pecho',
          muscles: ['Pecho', 'Hombros', 'Tríceps'],
        ),
      ],
      bodyWeightKg: 80,
      gender: Gender.male,
    );

    expect(summary.byMuscle['Pecho']!.topExerciseName, 'Bench press');
    expect(summary.byMuscle['Hombros']!.league, MuscleLeague.unranked);
    expect(summary.byMuscle['Tríceps']!.league, MuscleLeague.unranked);
    expect(summary.byMuscle.containsKey('Cuádriceps'), isTrue);
    expect(summary.byMuscle.containsKey('Femorales'), isTrue);
    expect(summary.byMuscle.containsKey('Gemelos'), isTrue);
    expect(summary.byMuscle.containsKey('Piernas'), isFalse);
  });

  test('las series de la semana salen de los ejercicios del entreno', () {
    final summary = MuscleRankCalculator.evaluate(
      personalRecords: const [],
      recentWorkouts: [
        Workout(
          id: 'w',
          userId: 'u',
          name: 'Pecho',
          startedAt: DateTime.now().subtract(const Duration(hours: 2)),
          completedAt: DateTime.now().subtract(const Duration(hours: 1)),
          exercises: [
            WorkoutExercise(
              id: 'e1',
              exerciseId: 'bench',
              exerciseName: 'Press de banca con barra',
              orderIndex: 0,
              sets: [
                WorkoutSet(id: 's1', setNumber: 1, reps: 8, completed: true),
                WorkoutSet(id: 's2', setNumber: 2, reps: 8, completed: true),
                WorkoutSet(id: 's3', setNumber: 3, reps: 8, completed: true, setType: WorkoutSetType.warmup),
              ],
            ),
          ],
        ),
      ],
      catalog: const [],
      bodyWeightKg: 80,
      gender: Gender.male,
    );

    expect(summary.byMuscle['Pecho']!.weeklyEffectiveSets, 2);
    expect(summary.byMuscle['Hombros']!.weeklyEffectiveSets, 0);
  });

  test('sentadilla con banca en el nombre y pec deck invertido no van a pecho', () {
    expect(
      RankMuscle.primaryGroups(exerciseName: 'dumbbell bench squat'),
      ['Cuádriceps', 'Glúteos'],
    );
    expect(
      RankMuscle.primaryGroups(exerciseName: 'Reverse Pec Deck Machine'),
      ['Hombros'],
    );
  });
}
