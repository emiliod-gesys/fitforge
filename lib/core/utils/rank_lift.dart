import 'dart:math' as math;

import '../../models/exercise.dart';
import '../../models/exercise_logging.dart';
import '../../models/profile.dart';
import 'exercise_load.dart';

/// Carga comparable para el rango muscular.
///
/// El peso libre cuenta tal cual. La prensa y la hack no: el carro va en
/// diagonal, así que la fuerza real es el peso por el seno del ángulo.
/// Una polea que solo cambia de dirección transmite casi toda la pila
/// (se descuenta la fricción). Una polea móvil 2:1 transmite la mitad.
class RankLift {
  final double oneRmKg;
  final bool mechanicallyAdjusted;

  /// Null = vale para cualquier músculo que el ejercicio trabaje.
  /// Si no es null, solo esos grupos pueden usar esta marca.
  final Set<String>? onlyMuscles;

  const RankLift({
    required this.oneRmKg,
    required this.mechanicallyAdjusted,
    this.onlyMuscles,
  });

  static RankLift? comparableOneRm({
    required String exerciseName,
    required String exerciseId,
    required Iterable<Exercise> catalog,
    required double loggedWeightKg,
    required int reps,
    double? bodyWeightKg,
  }) {
    if (reps <= 0) return null;
    final exercise = _find(exerciseId, exerciseName, catalog);
    final kind = _classify(exerciseName, exercise);
    if (kind == _LiftKind.skip) return null;

    final perArm = ExerciseLoad.resolvePerArmWeight(
      exerciseId: exerciseId,
      catalog: catalog,
      exerciseName: exerciseName,
    );
    final unilateral = ExerciseLoad.unilateralForExerciseId(exerciseId, catalog);
    final sides = ExerciseLoad.volumeMultiplier(
      exerciseName,
      perArmWeight: perArm,
      unilateral: unilateral,
    );

    final double externalKg;
    switch (kind) {
      case _LiftKind.bodyweight:
        final fraction = ExerciseLoad.bodyweightFractionForExercise(exerciseName);
        final base = (bodyWeightKg ?? 0) * fraction;
        final added = _addedBodyweightLoad(
          loggedWeightKg: loggedWeightKg,
          bodyWeightKg: bodyWeightKg ?? 0,
          reps: reps,
        );
        externalKg = (base + added) * sides;
        if (externalKg <= 0) return null;
      case _LiftKind.skip:
        return null;
      case _LiftKind.freeWeight:
      case _LiftKind.smith:
      case _LiftKind.machine:
      case _LiftKind.cable:
        if (loggedWeightKg <= 0) return null;
        externalKg = loggedWeightKg * sides;
    }

    final factor = _mechanicalFactor(kind, exerciseName);
    final comparable = externalKg * factor;
    if (comparable <= 0) return null;

    return RankLift(
      oneRmKg: PersonalRecord.calculate1RM(comparable, reps),
      mechanicallyAdjusted: factor != 1,
      onlyMuscles: null,
    );
  }

  static Exercise? _find(String exerciseId, String exerciseName, Iterable<Exercise> catalog) {
    for (final exercise in catalog) {
      if (exercise.id == exerciseId) return exercise;
    }
    for (final exercise in catalog) {
      if (exercise.matchesName(exerciseName)) return exercise;
    }
    return null;
  }

  static _LiftKind _classify(String exerciseName, Exercise? exercise) {
    final name = _normalize(exerciseName);
    final equipment = (exercise?.equipment ?? const <String>[])
        .map(_normalize)
        .toList();
    final mode = exercise?.loadMode;

    if (ExerciseLoad.isAssistedExercise(exerciseName, loadMode: mode)) {
      return _LiftKind.skip;
    }
    if (mode == ExerciseLoadMode.cardioMachine ||
        mode == ExerciseLoadMode.cardioOutdoor ||
        mode == ExerciseLoadMode.loadedDistance) {
      return _LiftKind.skip;
    }

    if (mode == ExerciseLoadMode.bodyweight || _isBodyweightGear(equipment)) {
      return _LiftKind.bodyweight;
    }
    if (_matchesAny(name, equipment, const ['smith'])) return _LiftKind.smith;
    if (_isCable(name, equipment)) return _LiftKind.cable;
    if (mode == ExerciseLoadMode.machineStack || _isMachineGear(name, equipment)) {
      return _LiftKind.machine;
    }
    if (mode == ExerciseLoadMode.singleLoad ||
        mode == ExerciseLoadMode.dualLoad ||
        _isFreeWeight(name, equipment)) {
      return _LiftKind.freeWeight;
    }
    return _LiftKind.skip;
  }

  /// Fracción del peso anotado que realmente se empuja o se tira.
  static double _mechanicalFactor(_LiftKind kind, String exerciseName) {
    final name = _normalize(exerciseName);
    switch (kind) {
      case _LiftKind.freeWeight:
      case _LiftKind.bodyweight:
        return 1;
      case _LiftKind.cable:
        if (_containsAny(name, const [
          '2:1',
          'doble polea',
          'double pulley',
          'polea movil',
        ])) {
          return 0.50;
        }
        return 0.90;
      case _LiftKind.smith:
        // La barra va en rieles y el contrapeso del carro ayuda un poco.
        return 0.90;
      case _LiftKind.machine:
        return _machineFactor(name);
      case _LiftKind.skip:
        return 0;
    }
  }

  static double _machineFactor(String name) {
    if (_containsAny(name, const [
      'horizontal',
      'seated leg press',
      'hack',
      'prensa',
      'leg press',
      'sled',
      'pendulum',
      'pendulo',
      'belt squat',
      'sentadilla de cinturon',
      'hip thrust',
      'puente de gluteo',
      'empuje de cadera',
    ])) {
      return _legMachineFactor(name);
    }
    if (_containsAny(name, const [
      'extension de pierna',
      'extension de cuadricep',
      'leg extension',
      'leg curl',
      'curl femoral',
      'femoral',
      'pec deck',
      'abductor',
      'aductor',
      'adductor',
      'crunch',
      'gemelo',
      'pantorrilla',
      'calf',
    ])) {
      return 0.55;
    }
    return 0.75;
  }

  static bool _isBodyweightGear(List<String> equipment) {
    return equipment.any(
      (item) => item.contains('peso corporal') || item.contains('bodyweight'),
    );
  }

  static bool _isMachineGear(String name, List<String> equipment) {
    if (_containsAny(name, const ['maquina', 'machine', 'palanca', 'lever'])) {
      return true;
    }
    return equipment.any(
      (item) =>
          item.contains('maquina') ||
          item.contains('machine') ||
          item.contains('palanca'),
    );
  }

  static double _legMachineFactor(String name) {
    if (_containsAny(name, const ['horizontal', 'sentada', 'seated leg press'])) {
      return 0.95;
    }
    if (_containsAny(name, const ['hack'])) {
      // Riel típico ~53° sobre la horizontal. Fuerza = peso × sen(ángulo).
      return _sinDegrees(53);
    }
    if (_containsAny(name, const [
      'prensa',
      'leg press',
      'sled',
    ])) {
      // Prensa de gimnasio a 45°. sen(45°) ≈ 0.707.
      return _sinDegrees(45);
    }
    if (_containsAny(name, const ['pendulum', 'pendulo'])) {
      return 0.85;
    }
    if (_containsAny(name, const ['belt squat', 'sentadilla de cinturon'])) {
      return 1;
    }
    if (_containsAny(name, const [
      'hip thrust',
      'puente de gluteo',
      'empuje de cadera',
    ])) {
      return 0.85;
    }
    // Extensión, curl femoral, aductores, gemelos en palanca: el brazo
    // de la pila es más corto que el del apoyo. Relación habitual ~1:2.
    return 0.50;
  }

  static bool _isCable(String name, List<String> equipment) {
    if (_containsAny(name, const ['polea', 'cable', 'pulley'])) return true;
    return equipment.any(
      (item) =>
          item.contains('polea') || item.contains('cable') || item.contains('pulley'),
    );
  }

  static bool _isFreeWeight(String name, List<String> equipment) {
    const terms = [
      'barra',
      'barbell',
      'mancuerna',
      'dumbbell',
      'kettlebell',
      'pesa rusa',
      'ez bar',
      'barra z',
      'trap bar',
      'hex bar',
      'landmine',
      'mina terrestre',
      'peso muerto',
      'deadlift',
      'sentadilla',
      'squat',
      'hip thrust',
      'puente de cadera',
      'press de banca',
      'bench press',
      'press militar',
      'overhead press',
      'remo ',
      'good morning',
      'zancada',
      'lunge',
      'cargada',
      'arrancada',
      'clean',
      'snatch',
      'thruster',
    ];
    if (_containsAny(name, terms)) return true;
    return equipment.any((item) {
      return _containsAny(item, const [
        'barra',
        'barbell',
        'mancuerna',
        'dumbbell',
        'kettlebell',
        'pesa rusa',
        'ez',
      ]);
    });
  }

  /// Lastre de una dominada o un fondo. Si el peso anotado es casi el
  /// corporal y hay varias reps, es el cuerpo escrito en la casilla, no un disco.
  static double _addedBodyweightLoad({
    required double loggedWeightKg,
    required double bodyWeightKg,
    required int reps,
  }) {
    if (loggedWeightKg <= 0) return 0;
    if (bodyWeightKg <= 0 || reps < 6) return loggedWeightKg;
    final ratio = loggedWeightKg / bodyWeightKg;
    if (ratio >= 0.85 && ratio <= 1.20) return 0;
    return loggedWeightKg;
  }

  static bool _matchesAny(String name, List<String> equipment, List<String> terms) {
    if (_containsAny(name, terms)) return true;
    return equipment.any((item) => _containsAny(item, terms));
  }

  static bool _containsAny(String value, List<String> terms) {
    for (final term in terms) {
      if (value.contains(_normalize(term))) return true;
    }
    return false;
  }

  static double _sinDegrees(double degrees) => math.sin(degrees * math.pi / 180);

  static String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ñ', 'n');
  }
}

enum _LiftKind { freeWeight, smith, bodyweight, machine, cable, skip }
