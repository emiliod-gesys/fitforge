import 'package:flutter_test/flutter_test.dart';
import 'package:fitforge/core/utils/workout_calorie_estimator.dart';
import 'package:fitforge/models/body_metric.dart';
import 'package:fitforge/models/exercise_logging.dart';
import 'package:fitforge/models/profile.dart';
import 'package:fitforge/models/workout.dart';

void main() {
  test('estima calorías con peso del perfil y duración', () {
    final profile = UserProfile(
      id: 'u1',
      bodyWeight: 80,
      age: 28,
      heightCm: 178,
      gender: Gender.male,
      createdAt: DateTime.utc(2026),
    );

    final result = WorkoutCalorieEstimator.estimate(
      durationMinutes: 50,
      totalVolumeKg: 6000,
      completedSets: 18,
      totalReps: 120,
      profile: profile,
    );

    expect(result.isAvailable, isTrue);
    expect(result.caloriesKcal, inInclusiveRange(180, 480));
    expect(result.usedDefaultWeight, isFalse);
    expect(result.met, inInclusiveRange(3.5, 6.0));
  });

  test('usa peso por defecto si no hay datos corporales', () {
    final result = WorkoutCalorieEstimator.estimate(
      durationMinutes: 45,
      totalVolumeKg: 4000,
      completedSets: 15,
      totalReps: 90,
    );

    expect(result.isAvailable, isTrue);
    expect(result.usedDefaultWeight, isTrue);
  });

  test('prioriza peso de métricas corporales', () {
    final profile = UserProfile(
      id: 'u1',
      bodyWeight: 60,
      createdAt: DateTime.utc(2026),
    );

    final result = WorkoutCalorieEstimator.estimate(
      durationMinutes: 40,
      totalVolumeKg: 3000,
      completedSets: 12,
      totalReps: 72,
      profile: profile,
      bodyMetrics: {
        'weight': const BodyMetricSnapshot(type: 'weight', valueKg: 85),
      },
    );

    expect(result.usedDefaultWeight, isFalse);
    expect(result.caloriesKcal, greaterThan(150));
  });

  test('net active calories are lower than gross MET estimate', () {
    final profile = UserProfile(
      id: 'u1',
      bodyWeight: 80,
      age: 28,
      heightCm: 178,
      gender: Gender.male,
      createdAt: DateTime.utc(2026),
    );

    final result = WorkoutCalorieEstimator.estimate(
      durationMinutes: 60,
      totalVolumeKg: 5000,
      completedSets: 20,
      totalReps: 100,
      profile: profile,
    );

    final met = result.met!;
    const durationHours = 1.0;
    const weightKg = 80.0;
    final gross = met * weightKg * durationHours;

    expect(result.caloriesKcal!, lessThan(gross.round()));
  });

  test('resolvedActiveCalories prefers stored value over estimate', () {
    final workout = Workout(
      id: 'w1',
      userId: 'u1',
      name: 'Leg day',
      startedAt: DateTime.utc(2026, 6, 15, 9),
      completedAt: DateTime.utc(2026, 6, 15, 10),
      durationMinutes: 90,
      totalVolume: 12000,
      activeCaloriesKcal: 390,
    );

    expect(
      WorkoutCalorieEstimator.resolvedActiveCalories(workout: workout),
      390,
    );
  });

  test('estimates runner calories from cardio set when wall clock duration is zero', () {
    final profile = UserProfile(
      id: 'u1',
      bodyWeight: 75,
      age: 30,
      heightCm: 175,
      gender: Gender.male,
      createdAt: DateTime.utc(2026),
    );

    final workout = Workout(
      id: 'w-run',
      userId: 'u1',
      name: 'Salir a correr',
      startedAt: DateTime.utc(2026, 7, 18, 2, 59, 38),
      completedAt: DateTime.utc(2026, 7, 18, 2, 59, 40),
      durationMinutes: 0,
      runnerAvgPaceSecPerKm: 360,
      exercises: [
        WorkoutExercise(
          id: 'ex1',
          exerciseId: 'ff_runner_outdoor',
          exerciseName: 'Salir a correr',
          orderIndex: 0,
          sets: const [
            WorkoutSet(
              id: 's1',
              setNumber: 1,
              completed: true,
              loggingType: ExerciseLoggingType.cardio,
              durationSeconds: 1800,
              distanceMeters: 5000,
            ),
          ],
        ),
      ],
    );

    final estimate = WorkoutCalorieEstimator.estimateForWorkout(
      workout: workout,
      durationMinutes: 0,
      totalVolumeKg: 0,
      profile: profile,
    );

    expect(estimate.isAvailable, isTrue);
    expect(estimate.caloriesKcal, inInclusiveRange(180, 420));
    expect(WorkoutCalorieEstimator.resolveDurationMinutes(workout: workout, wallClockMinutes: 0), 30);
  });

  test('resolvedActiveCalories uses runner pace from summary without exercise detail', () {
    final profile = UserProfile(
      id: 'u1',
      bodyWeight: 75,
      age: 30,
      heightCm: 175,
      gender: Gender.male,
      createdAt: DateTime.utc(2026),
    );

    final workout = Workout(
      id: 'w-run',
      userId: 'u1',
      name: 'Salir a correr',
      startedAt: DateTime.utc(2026, 7, 18, 12),
      completedAt: DateTime.utc(2026, 7, 18, 12, 30),
      durationMinutes: 30,
      runnerAvgPaceSecPerKm: 360,
    );

    final calories = WorkoutCalorieEstimator.resolvedActiveCalories(
      workout: workout,
      profile: profile,
    );

    expect(calories, inInclusiveRange(180, 420));
  });

  test('running MET increases with faster pace', () {
    final slow = WorkoutCalorieEstimator.runningMetFromPaceSecPerKm(720);
    final fast = WorkoutCalorieEstimator.runningMetFromPaceSecPerKm(300);
    expect(fast, greaterThan(slow));
  });

  test('un descanso de 180 s cuenta mas que el hueco corto anterior', () {
    final profile = UserProfile(
      id: 'u1',
      bodyWeight: 73.5,
      age: 29,
      heightCm: 174,
      gender: Gender.male,
      createdAt: DateTime.utc(2026),
    );
    Workout session({Duration? rest}) {
      WorkoutSet set(int n) => WorkoutSet(
            id: 's$n',
            setNumber: n,
            weight: 40,
            reps: 10,
            rir: 1,
            completed: true,
            restTaken: n < 4 ? rest : null,
          );
      return Workout(
        id: 'w-pull',
        userId: 'u1',
        name: 'Pull Day',
        startedAt: DateTime.utc(2026, 12, 22, 22),
        completedAt: DateTime.utc(2026, 12, 22, 23, 32),
        lastActivityAt: DateTime.utc(2026, 12, 22, 23, 31),
        durationMinutes: 92,
        exercises: [
          WorkoutExercise(
            id: 'e1',
            exerciseId: 'row',
            exerciseName: 'Remo con barra',
            orderIndex: 0,
            sets: [set(1), set(2), set(3), set(4)],
          ),
        ],
      );
    }

    final shortGaps = WorkoutCalorieEstimator.estimateForWorkout(
      workout: session(rest: const Duration(seconds: 70)),
      durationMinutes: 92,
      totalVolumeKg: 1600,
      profile: profile,
    );
    final habitual = WorkoutCalorieEstimator.estimateForWorkout(
      workout: session(rest: const Duration(seconds: 180)),
      durationMinutes: 92,
      totalVolumeKg: 1600,
      profile: profile,
    );
    final overtime = WorkoutCalorieEstimator.estimateForWorkout(
      workout: session(rest: const Duration(seconds: 240)),
      durationMinutes: 92,
      totalVolumeKg: 1600,
      profile: profile,
    );

    expect(habitual.caloriesKcal, greaterThan(shortGaps.caloriesKcal!));
    expect(overtime.caloriesKcal, greaterThan(habitual.caloriesKcal!));
    expect(
      overtime.caloriesKcal! - habitual.caloriesKcal!,
      lessThan(habitual.caloriesKcal! - shortGaps.caloriesKcal!),
    );
  });

  test('sin descanso guardado reparte el reloj y no deja un tiron de 92 min en 112 kcal',
      () {
    final profile = UserProfile(
      id: 'u1',
      bodyWeight: 73.5,
      age: 29,
      heightCm: 174,
      gender: Gender.male,
      createdAt: DateTime.utc(2026),
    );
    final workout = Workout(
      id: 'w-pull',
      userId: 'u1',
      name: 'Pull Day',
      startedAt: DateTime.utc(2026, 12, 22, 22, 8),
      completedAt: DateTime.utc(2026, 12, 22, 23, 40),
      lastActivityAt: DateTime.utc(2026, 12, 22, 23, 39),
      durationMinutes: 92,
      exercises: [
        WorkoutExercise(
          id: 'e1',
          exerciseId: 'chin',
          exerciseName: 'Chin Up',
          orderIndex: 0,
          sets: [
            for (var n = 1; n <= 4; n++)
              WorkoutSet(
                id: 'c$n',
                setNumber: n,
                weight: 0,
                reps: 9,
                completed: true,
              ),
          ],
        ),
        WorkoutExercise(
          id: 'e2',
          exerciseId: 'row',
          exerciseName: 'Remo inclinado con mancuernas',
          orderIndex: 1,
          sets: [
            for (var n = 1; n <= 3; n++)
              WorkoutSet(
                id: 'r$n',
                setNumber: n,
                weight: 30,
                reps: 10,
                completed: true,
              ),
          ],
        ),
        WorkoutExercise(
          id: 'e3',
          exerciseId: 'cable-row',
          exerciseName: 'Remo a un brazo en polea',
          orderIndex: 2,
          sets: [
            for (var n = 1; n <= 3; n++)
              WorkoutSet(
                id: 'p$n',
                setNumber: n,
                weight: 35,
                reps: 12,
                completed: true,
              ),
          ],
        ),
        WorkoutExercise(
          id: 'e4',
          exerciseId: 'curl',
          exerciseName: 'Curl en polea',
          orderIndex: 3,
          sets: [
            for (var n = 1; n <= 3; n++)
              WorkoutSet(
                id: 'u$n',
                setNumber: n,
                weight: 27,
                reps: 10,
                completed: true,
              ),
          ],
        ),
        WorkoutExercise(
          id: 'e5',
          exerciseId: 'incline-curl',
          exerciseName: 'Curl inclinado con mancuernas',
          orderIndex: 4,
          sets: [
            for (var n = 1; n <= 3; n++)
              WorkoutSet(
                id: 'i$n',
                setNumber: n,
                weight: 14,
                reps: 9,
                completed: true,
              ),
          ],
        ),
        WorkoutExercise(
          id: 'e6',
          exerciseId: 'wrist',
          exerciseName: 'Curl de muneca con barra',
          orderIndex: 5,
          sets: [
            for (var n = 1; n <= 3; n++)
              WorkoutSet(
                id: 'w$n',
                setNumber: n,
                weight: 40,
                reps: 8,
                completed: true,
              ),
          ],
        ),
      ],
    );

    final estimate = WorkoutCalorieEstimator.estimateForWorkout(
      workout: workout,
      durationMinutes: 92,
      totalVolumeKg: 4000,
      profile: profile,
    );

    expect(estimate.caloriesKcal, greaterThan(220));
    expect(estimate.caloriesKcal, lessThan(450));
  });
}
