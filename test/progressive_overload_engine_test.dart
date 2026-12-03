import 'package:fitforge/core/workout/progressive_overload_engine.dart';
import 'package:fitforge/models/workout.dart';
import 'package:fitforge/widgets/workout/plate_calculator_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProgressiveOverloadEngine', () {
    test('sube peso y reinicia al mínimo del rango cuando todas las series alcanzan 12 reps con RIR >= 2', () {
      final prev = [
        const WorkoutSet(id: '1', setNumber: 1, weight: 60, reps: 12, rir: 2, completed: true),
        const WorkoutSet(id: '2', setNumber: 2, weight: 60, reps: 12, rir: 2, completed: true),
        const WorkoutSet(id: '3', setNumber: 3, weight: 60, reps: 12, rir: 2, completed: true),
      ];

      final rec = ProgressiveOverloadEngine.recommendFromHistory(
        previousSets: prev,
        unitSystem: 'kg',
        lastPerformedAt: DateTime(2026, 11, 29),
        now: DateTime(2026, 12, 2),
      );

      expect(rec.sets.first.weight, 62.5);
      expect(rec.sets.first.reps, 8);
      expect(rec.badgeEs, contains('Sobrecarga'));
    });

    test('suma una repetición a cada serie de trabajo que aún no llega a 12', () {
      final prev = [
        const WorkoutSet(
          id: 'w',
          setNumber: 1,
          weight: 200,
          reps: 8,
          completed: true,
          setType: WorkoutSetType.warmup,
        ),
        const WorkoutSet(id: '1', setNumber: 2, weight: 437, reps: 10, rir: 2, completed: true),
        const WorkoutSet(id: '2', setNumber: 3, weight: 437, reps: 9, rir: 2, completed: true),
        const WorkoutSet(id: '3', setNumber: 4, weight: 437, reps: 12, rir: 1, completed: true),
      ];

      final rec = ProgressiveOverloadEngine.recommendFromHistory(
        previousSets: prev,
        unitSystem: 'lb',
        lastPerformedAt: DateTime(2026, 12, 1),
        now: DateTime(2026, 12, 2),
      );

      expect(rec.badgeEs, 'Objetivo hoy: +1 repetición limpia');
      expect(rec.sets[0].reps, 8);
      expect(rec.sets[0].isWarmup, isTrue);
      expect(rec.sets[1].reps, 11);
      expect(rec.sets[2].reps, 10);
      expect(rec.sets[3].reps, 12);
    });

    test('aplica descarga segura (-10%) tras 14+ días sin entrenar', () {
      final prev = [
        const WorkoutSet(id: '1', setNumber: 1, weight: 100, reps: 8, rir: 1, completed: true),
      ];

      final rec = ProgressiveOverloadEngine.recommendFromHistory(
        previousSets: prev,
        unitSystem: 'kg',
        lastPerformedAt: DateTime(2026, 11, 1),
        now: DateTime(2026, 12, 2),
      );

      expect(rec.sets.first.weight, 90.0);
      expect(rec.badgeEs, contains('Reingreso seguro'));
    });

    test('genera 2 series de calentamiento (50% y 75%) marcadas como warmup', () {
      final warmups = ProgressiveOverloadEngine.generateWarmupSets(
        workingWeightKg: 100,
        unitSystem: 'kg',
      );

      expect(warmups.length, 2);
      expect(warmups.every((w) => w.isWarmup), isTrue);
      expect(warmups[0].weight, 50);
      expect(warmups[1].weight, 75);
    });
  });

  group('PlateBreakdown', () {
    test('calcula discos exactos por lado en kg y lb', () {
      final kgBreak = PlateBreakdown.compute(
        targetTotal: 100,
        barWeight: 20,
        isLb: false,
      );
      expect(kgBreak.platesPerSide, [25, 15]);
      expect(kgBreak.achievedTotal, 100);

      final lbBreak = PlateBreakdown.compute(
        targetTotal: 225,
        barWeight: 45,
        isLb: true,
      );
      expect(lbBreak.platesPerSide, [45, 45]);
      expect(lbBreak.achievedTotal, 225);
    });
  });
}
