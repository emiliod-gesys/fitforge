import 'package:fitforge/core/utils/rank_lift.dart';
import 'package:fitforge/models/exercise.dart';
import 'package:flutter_test/flutter_test.dart';

Exercise _ex(
  String id,
  String name, {
  List<String> equipment = const [],
  bool perArmWeight = false,
  bool bundled = false,
}) {
  return Exercise(
    catalogId: id,
    name: name,
    equipment: equipment,
    perArmWeight: perArmWeight,
    isBundled: bundled,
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
      ),
    ],
    loggedWeightKg: weight,
    reps: reps,
    bodyWeightKg: bodyWeightKg,
  );
}

void main() {
  test('la máquina de pecho y el jalón no cuentan', () {
    expect(_lift(name: 'Press de banca en máquina', equipment: ['Máquina']), isNull);
    expect(_lift(name: 'Jalón al pecho en polea', equipment: ['Polea']), isNull);
    expect(_lift(name: 'Remo sentado en máquina', equipment: ['Máquina']), isNull);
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
    final press = _lift(name: 'Prensa de piernas con discos', weight: 200);
    expect(press!.mechanicallyAdjusted, isTrue);
    expect(press.oneRmKg, closeTo(200 * 0.70710678118, 0.01));
    expect(press.onlyMuscles, containsAll(['Cuádriceps', 'Glúteos']));

    final hack = _lift(name: 'Hack squat en máquina', weight: 150);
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
    expect(curl.onlyMuscles, contains('Bíceps'));
    expect(curl.onlyMuscles, isNot(contains('Pecho')));

    final halved = _lift(
      name: 'Curl de bíceps en polea 2:1',
      equipment: ['Polea'],
      weight: 40,
      bundled: true,
    );
    expect(halved!.oneRmKg, closeTo(20, 0.01));
  });

  test('dominada sin lastre usa el peso corporal', () {
    final pullup = _lift(name: 'Dominadas', weight: 0, bodyWeightKg: 80);
    expect(pullup!.oneRmKg, 80);
    expect(pullup.mechanicallyAdjusted, isFalse);
  });
}
