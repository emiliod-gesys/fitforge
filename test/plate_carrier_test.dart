import 'package:fitforge/models/exercise.dart';
import 'package:fitforge/models/exercise_logging.dart';
import 'package:fitforge/widgets/workout/plate_calculator_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

Exercise _ex(
  String id,
  String name, {
  List<String> equipment = const [],
  ExerciseLoadMode loadMode = ExerciseLoadMode.singleLoad,
}) {
  return Exercise(
    catalogId: id,
    name: name,
    equipment: equipment,
    loadMode: loadMode,
  );
}

void main() {
  test('la calculadora solo sale en barra, Smith y máquina de discos', () {
    PlateCarrier? kind(Exercise exercise) {
      return PlateCarrierResolver.resolve(
        exerciseId: exercise.id,
        exerciseName: exercise.name,
        catalog: [exercise],
      );
    }

    expect(
      kind(_ex('bench', 'Press banca con barra', equipment: ['Barra'])),
      PlateCarrier.barbell,
    );
    expect(
      kind(_ex('db', 'Press de banca con mancuernas', equipment: ['Mancuernas'])),
      isNull,
    );
    expect(
      kind(_ex(
        'ext',
        'Extensión de piernas en máquina',
        equipment: ['Máquina'],
        loadMode: ExerciseLoadMode.machineStack,
      )),
      isNull,
    );
    expect(
      kind(_ex('press', 'Prensa de piernas', equipment: ['Máquina'])),
      PlateCarrier.machine,
    );
    expect(
      kind(_ex('hack', 'Hack squat en máquina', equipment: ['Máquina'])),
      PlateCarrier.machine,
    );
    expect(
      kind(_ex('smith', 'Sentadilla en máquina Smith', equipment: ['Smith'])),
      PlateCarrier.machine,
    );
    expect(
      kind(_ex('cable', 'Jalón al pecho', equipment: ['Polea'])),
      isNull,
    );
  });
}
