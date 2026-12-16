import 'dart:io';

import 'package:fitforge/services/offline/local_workout_store.dart';
import 'package:fitforge/services/offline/offline_json_file.dart';
import 'package:fitforge/services/offline/workout_local_serializer.dart';
import 'package:fitforge/models/workout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WorkoutLocalSerializer', () {
    test('roundtrips workout with exercises and sets', () {
      final workout = Workout(
        id: 'w1',
        userId: 'u1',
        name: 'Push',
        startedAt: DateTime.utc(2026, 1, 1, 12),
        exercises: const [
          WorkoutExercise(
            id: 'we1',
            exerciseId: 'bench',
            exerciseName: 'Bench Press',
            orderIndex: 0,
            sets: [
              WorkoutSet(
                id: 's1',
                setNumber: 1,
                reps: 8,
                weight: 80,
                completed: true,
              ),
            ],
          ),
        ],
      );

      final json = WorkoutLocalSerializer.toJson(workout, pendingSync: true);
      final restored = WorkoutLocalSerializer.fromJson(json);

      expect(restored.id, workout.id);
      expect(restored.exercises, hasLength(1));
      expect(restored.exercises.first.sets.first.weight, 80);
      expect(json['pending_sync'], isTrue);
    });
  });

  group('LocalWorkoutStore', () {
    late Directory root;

    setUp(() async {
      root = await Directory.systemTemp.createTemp('ff_local_workouts');
      OfflineJsonFile.debugSetRoot(root);
    });

    tearDown(() async {
      OfflineJsonFile.debugSetRoot(null);
      if (await root.exists()) await root.delete(recursive: true);
    });

    Workout session({DateTime? completedAt}) {
      return Workout(
        id: 'w1',
        userId: 'u1',
        name: 'Espalda',
        startedAt: DateTime.utc(2026, 12, 16),
        completedAt: completedAt,
      );
    }

    test('un guardado atrasado no reabre un entreno ya terminado', () async {
      final store = LocalWorkoutStore();
      final active = session();
      await store.saveWorkout(active, pendingSync: true);
      await store.saveWorkout(
        session(completedAt: DateTime.utc(2026, 12, 16, 2, 24)),
        pendingSync: false,
      );

      await Future.wait([
        store.saveWorkout(active, pendingSync: true),
        store.setActiveWorkoutId('u1', active.id),
      ]);

      final stored = await store.getWorkout(active.id);
      expect(stored?.completedAt, isNotNull);
      expect(await store.getActiveWorkout('u1'), isNull);
    });

    test('cerrar en el servidor no deja la copia local activa', () async {
      final store = LocalWorkoutStore();
      final active = session();
      await store.saveWorkout(active, pendingSync: true);
      await store.markCompleted(
        active.id,
        completedAt: DateTime.utc(2026, 12, 16, 2, 45),
        durationMinutes: 129,
      );

      expect((await store.getWorkout(active.id))?.completedAt, isNotNull);
      expect(await store.getActiveWorkout('u1'), isNull);
    });
  });
}
