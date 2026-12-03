import 'package:fitforge/core/utils/rank_lift.dart';
import 'package:fitforge/models/exercise.dart';
import 'package:fitforge/models/exercise_logging.dart';
import 'package:flutter_test/flutter_test.dart';

Exercise _ex(
  String id,
  String name, {
  List<String> equipment = const [],
  bool perArmWeight = false,
  bool bundled = false,
  ExerciseLoadMode loadMode = ExerciseLoadMode.singleLoad,
}) {
  return Exercise(
    catalogId: id,
    name: name,
    equipment: equipment,
    perArmWeight: perArmWeight,
    isBundled: bundled,
    loadMode: loadMode,
  );
}

RankLift? _lift({
  required String name,
  double weight = 100,
  int reps = 1,
  List<String> equipment = const [],
  double bodyWeightKg = 80,
  bool perArmWeight = false,
  bool bundled = false,
  ExerciseLoadMode loadMode = ExerciseLoadMode.singleLoad,
}) {
  return RankLift.comparableOneRm(
    exerciseName: name,
    exerciseId: 'id',
    catalog: [
      _ex(
        'id',
        name,
        equipment: equipment,
        perArmWeight: perArmWeight,
        bundled: bundled,
        loadMode: loadMode,
      ),
    ],
    loggedWeightKg: weight,
    reps: reps,
    bodyWeightKg: bodyWeightKg,
  );
}

void main() {
  test('la máquina y la polea cuentan con descuento', () {
    final chest = _lift(name: 'Press de pecho en máquina', equipment: ['Máquina'], weight: 100);
    expect(chest, isNotNull);
    expect(chest!.mechanicallyAdjusted, isTrue);
    expect(chest.oneRmKg, closeTo(75, 0.01));

    final pulldown = _lift(name: 'Jalón al pecho', equipment: ['Polea'], weight: 80);
    expect(pulldown!.oneRmKg, closeTo(72, 0.01));

    final row = _lift(name: 'Remo sentado en máquina', equipment: ['Máquina'], weight: 100);
    expect(row!.oneRmKg, closeTo(75, 0.01));
  });

  test('barra, mancuernas por lado y peso muerto cuentan el peso real', () {
    final bench = _lift(name: 'Press de banca con barra', weight: 100);
    expect(bench!.oneRmKg, 100);
    expect(bench.mechanicallyAdjusted, isFalse);

    final dumbbells = _lift(name: 'Press de banca con mancuernas', weight: 40);
    expect(dumbbells!.oneRmKg, 80);

    final oneArm = _lift(name: 'Curl concentrado con mancuerna', weight: 20);
    expect(oneArm!.oneRmKg, 20);

    final deadlift = _lift(name: 'Peso muerto', equipment: ['Barra'], weight: 180);
    expect(deadlift!.oneRmKg, 180);
  });

  test('prensa a 45° y hack usan el seno del ángulo', () {
    final press = _lift(name: 'Prensa de piernas con discos', equipment: ['Máquina'], weight: 200);
    expect(press!.mechanicallyAdjusted, isTrue);
    expect(press.oneRmKg, closeTo(200 * 0.70710678118, 0.01));

    final hack = _lift(name: 'Hack squat en máquina', equipment: ['Máquina'], weight: 150);
    expect(hack!.oneRmKg, closeTo(150 * 0.79863551, 0.05));
  });

  test('la polea de bíceps descuenta fricción y la 2:1 descuenta la mitad', () {
    final curl = _lift(
      name: 'Curl de bíceps en polea',
      equipment: ['Polea'],
      weight: 30,
      bundled: true,
    );
    expect(curl!.oneRmKg, closeTo(27, 0.01));
    expect(curl.mechanicallyAdjusted, isTrue);

    final halved = _lift(
      name: 'Curl de bíceps en polea 2:1',
      equipment: ['Polea'],
      weight: 40,
      bundled: true,
    );
    expect(halved!.oneRmKg, closeTo(20, 0.01));
  });

  test('dominada sin lastre usa el peso corporal', () {
    final pullup = _lift(
      name: 'Dominadas',
      weight: 0,
      bodyWeightKg: 80,
      loadMode: ExerciseLoadMode.bodyweight,
    );
    expect(pullup!.oneRmKg, 80);
    expect(pullup.mechanicallyAdjusted, isFalse);
  });

  test('un peso casi corporal en varias reps no se suma otra vez', () {
    final loggedAsBody = _lift(
      name: 'Chin-ups',
      weight: 80,
      reps: 10,
      bodyWeightKg: 78,
      loadMode: ExerciseLoadMode.bodyweight,
    );
    expect(loggedAsBody!.oneRmKg, closeTo(78 * (1 + 10 / 30), 0.01));

    final added = _lift(
      name: 'Chin-ups',
      weight: 20,
      reps: 5,
      bodyWeightKg: 80,
      loadMode: ExerciseLoadMode.bodyweight,
    );
    expect(added!.oneRmKg, closeTo(100 * (1 + 5 / 30), 0.01));
  });

  test('el crunch con carga cuenta solo para abdominales', () {
    final decline = _lift(
      name: 'Abdominales en banca declinada',
      weight: 16,
      bodyWeightKg: 73,
      equipment: ['Banca'],
      loadMode: ExerciseLoadMode.bodyweight,
    );
    expect(decline!.oneRmKg, closeTo((73 * 0.42 + 16), 0.01));

    final cable = _lift(name: 'Crunch en polea', equipment: ['Polea'], weight: 40);
    expect(cable!.oneRmKg, closeTo(36, 0.01));

    final machine = _lift(
      name: 'Crunch abdominal en máquina',
      equipment: ['Máquina'],
      weight: 60,
    );
    expect(machine!.oneRmKg, closeTo(33, 0.01));
  });
}
