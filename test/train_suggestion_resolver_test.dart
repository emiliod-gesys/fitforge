import 'package:fitforge/core/utils/train_suggestion_resolver.dart';
import 'package:fitforge/models/routine.dart';
import 'package:fitforge/models/workout.dart';
import 'package:flutter_test/flutter_test.dart';

RoutineExercise _exercise(String name) {
  return RoutineExercise(
    id: name,
    exerciseId: name,
    exerciseName: name,
    orderIndex: 0,
  );
}

List<RoutineExercise> _exercisesFor(List<String> groups) {
  const names = {
    'Pecho': 'Press de banca',
    'Hombros': 'Elevación lateral',
    'Espalda': 'Remo con barra',
    'Bíceps': 'Curl de bíceps',
    'Tríceps': 'Extensión de tríceps',
    'Piernas': 'Sentadilla',
    'Cuádriceps': 'Sentadilla',
    'Isquios': 'Curl femoral',
    'Glúteos': 'Hip thrust',
  };
  return [
    for (final group in groups)
      if (names.containsKey(group)) _exercise(names[group]!),
  ];
}

void main() {
  final upperRoutines = [
    Routine(
      id: 'push',
      userId: 'u1',
      name: 'Push',
      targetMuscles: const ['Pecho', 'Hombros'],
      exercises: _exercisesFor(const ['Pecho', 'Hombros']),
      createdAt: DateTime(2025),
      updatedAt: DateTime(2025),
    ),
    Routine(
      id: 'pull',
      userId: 'u1',
      name: 'Pull',
      targetMuscles: const ['Espalda', 'Bíceps'],
      exercises: _exercisesFor(const ['Espalda', 'Bíceps']),
      createdAt: DateTime(2025),
      updatedAt: DateTime(2025),
    ),
  ];

  final allRoutines = [
    ...upperRoutines,
    Routine(
      id: 'legs',
      userId: 'u1',
      name: 'Legs',
      targetMuscles: const ['Cuádriceps', 'Isquios', 'Glúteos'],
      exercises: _exercisesFor(const ['Cuádriceps', 'Isquios', 'Glúteos']),
      createdAt: DateTime(2025),
      updatedAt: DateTime(2025),
    ),
  ];

  Workout workout({
    required String id,
    String? routineId,
    String name = 'Session',
  }) {
    return Workout(
      id: id,
      userId: 'u1',
      routineId: routineId,
      name: name,
      startedAt: DateTime(2025, 6, 1),
      completedAt: DateTime(2025, 6, 1, 1),
    );
  }

  test('prefers routine with best recovery over last completed routine', () {
    final suggestion = TrainSuggestionResolver.resolve(
      routines: upperRoutines,
      recentWorkouts: [
        workout(id: 'w1', routineId: 'pull'),
        workout(id: 'w2', routineId: 'push'),
      ],
      recovery: const {'Pecho': 95, 'Espalda': 40},
    );

    expect(suggestion?.routine.id, 'push');
    expect(suggestion?.reason, TrainSuggestionReason.recovery);
  });

  test('suggests legs when upper body was last and is still fatigued', () {
    final upperBody = Routine(
      id: 'upper',
      userId: 'u1',
      name: 'Upper Body',
      targetMuscles: const ['Pecho', 'Espalda', 'Bíceps'],
      exercises: _exercisesFor(const ['Pecho', 'Espalda', 'Bíceps']),
      createdAt: DateTime(2025),
      updatedAt: DateTime(2025),
    );

    final suggestion = TrainSuggestionResolver.resolve(
      routines: [upperBody, allRoutines[2]],
      recentWorkouts: [workout(id: 'w1', routineId: 'upper')],
      recovery: const {
        'Pecho': 39,
        'Espalda': 35,
        'Bíceps': 32,
        'Piernas': 96,
        'Glúteos': 98,
      },
    );

    expect(suggestion?.routine.id, 'legs');
    expect(suggestion?.reason, TrainSuggestionReason.recovery);
  });

  test('uses last routine reason only when it also has the best recovery', () {
    final suggestion = TrainSuggestionResolver.resolve(
      routines: upperRoutines,
      recentWorkouts: [workout(id: 'w1', routineId: 'push')],
      recovery: const {
        'Pecho': 92,
        'Hombros': 88,
        'Espalda': 40,
        'Bíceps': 35,
      },
    );

    expect(suggestion?.routine.id, 'push');
    expect(suggestion?.reason, TrainSuggestionReason.lastRoutine);
  });

  test('suggests routine with best recovery when no recent routine match', () {
    final suggestion = TrainSuggestionResolver.resolve(
      routines: upperRoutines,
      recentWorkouts: [workout(id: 'w1')],
      recovery: const {
        'Pecho': 95,
        'Hombros': 92,
        'Espalda': 45,
        'Bíceps': 40,
      },
    );

    expect(suggestion?.routine.id, 'push');
    expect(suggestion?.reason, TrainSuggestionReason.recovery);
  });

  test('prefers the broader fresh routine over a narrower one', () {
    final fullBody = Routine(
      id: 'full',
      userId: 'u1',
      name: 'Full body',
      targetMuscles: const ['Pecho', 'Espalda', 'Hombros', 'Piernas'],
      exercises: _exercisesFor(const ['Pecho', 'Espalda', 'Hombros', 'Piernas']),
      createdAt: DateTime(2025),
      updatedAt: DateTime(2025),
    );

    final suggestion = TrainSuggestionResolver.resolve(
      routines: [upperRoutines.first, fullBody],
      recentWorkouts: const [],
      recovery: const {
        'Pecho': 92,
        'Hombros': 88,
        'Espalda': 90,
        'Piernas': 95,
      },
    );

    expect(suggestion?.routine.id, 'full');
    expect(suggestion?.reason, TrainSuggestionReason.recovery);
  });

  test('does not repeat a routine done today when another fresh one exists', () {
    final now = DateTime(2026, 12, 2, 18);
    final suggestion = TrainSuggestionResolver.resolve(
      routines: upperRoutines,
      recentWorkouts: [
        Workout(
          id: 'w-today',
          userId: 'u1',
          routineId: 'push',
          name: 'Push',
          startedAt: now.subtract(const Duration(hours: 3)),
          completedAt: now.subtract(const Duration(hours: 2)),
        ),
      ],
      recovery: const {
        'Pecho': 96,
        'Hombros': 94,
        'Espalda': 93,
        'Bíceps': 91,
      },
      now: now,
    );

    expect(suggestion?.routine.id, 'pull');
    expect(suggestion?.reason, TrainSuggestionReason.recovery);
  });

  test('keeps a much broader fresh routine even if it was done today', () {
    final now = DateTime(2026, 12, 2, 18);
    final fullBody = Routine(
      id: 'full',
      userId: 'u1',
      name: 'Full body',
      targetMuscles: const ['Pecho', 'Espalda', 'Hombros', 'Piernas', 'Glúteos'],
      exercises: _exercisesFor(const ['Pecho', 'Espalda', 'Hombros', 'Piernas', 'Glúteos']),
      createdAt: DateTime(2025),
      updatedAt: DateTime(2025),
    );

    final suggestion = TrainSuggestionResolver.resolve(
      routines: [upperRoutines.first, fullBody],
      recentWorkouts: [
        Workout(
          id: 'w-today',
          userId: 'u1',
          routineId: 'full',
          name: 'Full body',
          startedAt: now.subtract(const Duration(hours: 4)),
          completedAt: now.subtract(const Duration(hours: 3)),
        ),
      ],
      recovery: const {
        'Pecho': 94,
        'Hombros': 92,
        'Espalda': 90,
        'Piernas': 90,
        'Glúteos': 91,
      },
      now: now,
    );

    expect(suggestion?.routine.id, 'full');
  });

  test('does not suggest delts and arms when those groups are the most fatigued', () {
    final delts = Routine(
      id: 'delts',
      userId: 'u1',
      name: 'Delts y Brazos',
      targetMuscles: const ['Piernas', 'Glúteos'],
      exercises: _exercisesFor(const ['Hombros', 'Bíceps', 'Tríceps']),
      createdAt: DateTime(2025),
      updatedAt: DateTime(2025),
    );
    final legs = Routine(
      id: 'pierna',
      userId: 'u1',
      name: 'Rutina inteligente · Pecho',
      targetMuscles: const ['Pecho'],
      exercises: _exercisesFor(const ['Piernas', 'Glúteos']),
      createdAt: DateTime(2025),
      updatedAt: DateTime(2025),
    );

    final suggestion = TrainSuggestionResolver.resolve(
      routines: [delts, legs],
      recentWorkouts: const [],
      recovery: const {
        'Hombros': 31,
        'Bíceps': 28,
        'Tríceps': 34,
        'Pecho': 36,
        'Piernas': 96,
        'Glúteos': 94,
        'Espalda': 91,
      },
    );

    expect(suggestion?.routine.id, 'pierna');
    expect(suggestion?.reason, TrainSuggestionReason.recovery);
  });

  test('a cardio-only routine loses to any strength routine', () {
    final treadmill = Routine(
      id: 'treadmill',
      userId: 'u1',
      name: 'Correr en cinta',
      targetMuscles: const ['Cardio'],
      exercises: const [],
      createdAt: DateTime(2025),
      updatedAt: DateTime(2025),
      isRunnerSystem: true,
    );

    final suggestion = TrainSuggestionResolver.resolve(
      routines: [treadmill, ...upperRoutines],
      recentWorkouts: const [],
      recovery: const {
        'Pecho': 80,
        'Hombros': 78,
        'Espalda': 40,
        'Bíceps': 35,
      },
    );

    expect(suggestion?.routine.id, 'push');
  });

  test('a red chest routine loses to a fresh leg routine', () {
    final chest = Routine(
      id: 'chest',
      userId: 'u1',
      name: 'Rutina inteligente · Pecho',
      targetMuscles: const ['Pecho', 'Hombros', 'Tríceps'],
      exercises: _exercisesFor(const ['Pecho', 'Hombros', 'Tríceps']),
      createdAt: DateTime(2025),
      updatedAt: DateTime(2025),
    );
    final legs = Routine(
      id: 'legs-saved',
      userId: 'u1',
      name: 'Pierna',
      targetMuscles: const ['Pecho'],
      exercises: _exercisesFor(const ['Piernas', 'Glúteos']),
      createdAt: DateTime(2025),
      updatedAt: DateTime(2025),
    );

    final suggestion = TrainSuggestionResolver.resolve(
      routines: [chest, legs],
      recentWorkouts: const [],
      recovery: const {
        'Pecho': 62,
        'Hombros': 58,
        'Tríceps': 70,
        'Piernas': 97,
        'Glúteos': 95,
      },
    );

    expect(suggestion?.routine.id, 'legs-saved');
  });

  test('does not suggest system runner or hyrox routines', () {
    final treadmill = Routine(
      id: 'treadmill',
      userId: 'u1',
      name: 'Correr en cinta',
      exercises: [_exercise('Cinta de correr')],
      createdAt: DateTime(2025),
      updatedAt: DateTime(2025),
      isRunnerSystem: true,
    );

    final suggestion = TrainSuggestionResolver.resolve(
      routines: [treadmill],
      recentWorkouts: const [],
      recovery: const {'Piernas': 100, 'Glúteos': 100},
    );

    expect(suggestion, isNull);
  });

  test('falls back to best available routine when all are fatigued', () {
    final suggestion = TrainSuggestionResolver.resolve(
      routines: allRoutines,
      recentWorkouts: const [],
      recovery: const {
        'Pecho': 30,
        'Hombros': 25,
        'Espalda': 20,
        'Bíceps': 15,
        'Piernas': 28,
        'Glúteos': 18,
      },
    );

    expect(suggestion?.routine.id, 'push');
    expect(suggestion?.reason, TrainSuggestionReason.defaultPick);
  });
}
