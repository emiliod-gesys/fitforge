import '../constants/cloud_exercise_catalog.dart';
import '../../models/exercise.dart';
import '../../models/exercise_logging.dart';
import '../../models/workout.dart';

/// Cómo interpretar el peso registrado en una serie (total vs. por brazo).
abstract final class ExerciseLoad {
  static Exercise? _findInCatalog(
      String exerciseId, Iterable<Exercise> catalog) {
    for (final exercise in catalog) {
      if (exercise.id == exerciseId) return exercise;
    }
    return null;
  }

  static bool _hasTrustedLoadMetadata(Exercise exercise) {
    return exercise.isBundled ||
        exercise.isUserCustom ||
        CloudExerciseCatalogIds.isCloudId(exercise.id);
  }

  /// Override explícito desde catálogo o ejercicio personalizado (`null` = inferir del nombre).
  static bool? perArmWeightOverride(Exercise? exercise) {
    if (exercise == null) return null;
    if (_hasTrustedLoadMetadata(exercise)) return exercise.perArmWeight;
    return null;
  }

  static bool? perArmWeightForExerciseId(
      String exerciseId, Iterable<Exercise> catalog) {
    return perArmWeightOverride(_findInCatalog(exerciseId, catalog));
  }

  static bool? unilateralForExerciseId(
      String exerciseId, Iterable<Exercise> catalog) {
    final exercise = _findInCatalog(exerciseId, catalog);
    if (exercise == null) return null;
    if (_hasTrustedLoadMetadata(exercise)) return exercise.unilateral;
    return null;
  }

  static bool? weightOptionalForExerciseId(
    String exerciseId,
    Iterable<Exercise> catalog, {
    String? exerciseName,
  }) {
    final exercise = _findInCatalog(exerciseId, catalog);
    final name = exerciseName ?? exercise?.name ?? exerciseId;

    // Crunch en máquina/palanca: la carga es la pila, no el peso corporal.
    if (_isSelectorizedCrunchMachine(name)) return false;

    // Nombre / asistido tienen prioridad: el catálogo a veces marca bodyweight como single_load.
    if (_inferBodyweightByName(name) || isAssistedExercise(name)) return true;

    if (exercise != null && _hasTrustedLoadMetadata(exercise)) {
      if (exercise.weightOptional || exercise.loadMode.weightOptional)
        return true;
      if (_isBodyweightEquipmentOnly(exercise.equipment)) return true;
      return false;
    }

    if (exercise != null && _isBodyweightEquipmentOnly(exercise.equipment)) {
      return true;
    }
    return null;
  }

  static ExerciseLoadMode? loadModeForExerciseId(
    String exerciseId,
    Iterable<Exercise> catalog, {
    String? exerciseName,
  }) {
    final exercise = _findInCatalog(exerciseId, catalog);
    final name = exerciseName ?? exercise?.name ?? exerciseId;
    if (_isSelectorizedCrunchMachine(name)) {
      return ExerciseLoadMode.machineStack;
    }
    if (exercise != null && _hasTrustedLoadMetadata(exercise)) {
      return exercise.loadMode;
    }
    return _inferLoadModeByName(name);
  }

  /// Ejercicios donde el usuario puede alternar peso conjunto vs. por lado en la sesión.
  static bool supportsPerArmToggle(
    String exerciseId,
    Iterable<Exercise> catalog,
    String exerciseName,
  ) {
    final exercise = _findInCatalog(exerciseId, catalog);

    if (exercise != null) {
      if (exercise.isCardio ||
          exercise.loadMode == ExerciseLoadMode.cardioMachine ||
          exercise.loadMode == ExerciseLoadMode.cardioOutdoor) {
        return false;
      }

      if (exercise.loadMode == ExerciseLoadMode.machineStack ||
          exercise.loadMode == ExerciseLoadMode.dualLoad) {
        return true;
      }
    }

    if (exercise != null && _hasTrustedLoadMetadata(exercise)) {
      if (exercise.perArmWeight) return true;
    }

    // Una mancuerna por mano: el peso se puede anotar por brazo.
    if (_isDumbbellRomanianDeadlift(_normalize(exerciseName), exercise)) {
      return true;
    }

    // Polea, cable, banda o elástica: se puede hacer a un brazo aunque el
    // nombre del catálogo sea la variante a dos manos.
    if (_isCableOrBandExercise(exercise, exerciseName)) return true;

    if (exercise != null && exercise.equipment.any(_isMachineEquipment)) {
      return true;
    }

    if (_inferMachineByName(exerciseName)) return true;

    if (isLowerBodySideLoad(
      exerciseName: exerciseName,
      exercise: exercise,
      exerciseId: exerciseId,
      catalog: catalog,
    )) {
      return _inferMachineByName(exerciseName) ||
          (exercise?.equipment.any(_isMachineEquipment) ?? false) ||
          _isLegMachineByName(exerciseName);
    }

    if (exercise != null && exercise.equipment.any(_isDumbbellEquipment)) {
      final n = _normalize(exerciseName);
      if (!_singleDumbbellBothHands(n)) return true;
    }

    final n = _normalize(exerciseName);
    if (_usesDumbbell(n) && !_singleDumbbellBothHands(n)) return true;
    return false;
  }

  /// Etiqueta del modo conjunto según brazos o piernas.
  static bool combinedModeUsesLegLabel({
    required String exerciseName,
    Exercise? exercise,
    String? exerciseId,
    Iterable<Exercise>? catalog,
  }) {
    return isLowerBodySideLoad(
      exerciseName: exerciseName,
      exercise: exercise,
      exerciseId: exerciseId,
      catalog: catalog,
    );
  }

  static bool _isLegMachineByName(String exerciseName) {
    final n = _normalize(exerciseName);
    return _hasAny(n, [
      'leg extension',
      'leg curl',
      'leg press',
      'extension de piernas',
      'extension de cuadricep',
      'curl femoral',
      'prensa de piernas',
      'prensa horizontal',
      'hack squat',
      'hip abductor',
      'hip adductor',
      'abductor',
      'aductor',
    ]);
  }

  static bool resolvePerArmWeight({
    required String exerciseId,
    required Iterable<Exercise> catalog,
    required String exerciseName,
    bool? sessionOverride,
  }) {
    if (sessionOverride != null) return sessionOverride;

    final exercise = _findInCatalog(exerciseId, catalog);
    final catalogPerArm = perArmWeightForExerciseId(exerciseId, catalog);
    final n = _normalize(exerciseName);

    // El nombre ya es a un brazo: el flag del catálogo cloud a veces viene en false.
    if (_isUnilateral(n: n)) return true;

    // Encogimiento en palanca: cada lado tiene su propia carga.
    if (_isLeverShrug(n)) return true;

    // dual_load = dos implementos (p. ej. mancuernas): el peso es por lado.
    if (exercise != null &&
        exercise.loadMode == ExerciseLoadMode.dualLoad &&
        catalogPerArm != true) {
      return true;
    }

    // Unilateral con mancuerna/kettlebell, polea o banda: el peso registrado es
    // del lado activo, incluso si el nombre corto no dice «single arm».
    if (exercise != null &&
        exercise.unilateral &&
        exercise.equipment.any(
          (equipment) =>
              _isDumbbellEquipment(equipment) ||
              _isCableEquipment(equipment) ||
              _isBandEquipment(equipment),
        ) &&
        catalogPerArm != true) {
      return true;
    }

    // Bandas de aislamiento bilateral (p. ej. reverse fly): carga por lado.
    if (exercise != null &&
        catalogPerArm != true &&
        exercise.equipment.any(_isBandEquipment) &&
        _isPerArmBand(_normalize(exerciseName))) {
      return true;
    }

    return isPerArmWeight(
      exerciseName,
      perArmWeight: catalogPerArm,
    );
  }

  static bool isLoadedDistance(
    String exerciseId,
    Iterable<Exercise> catalog, {
    String? exerciseName,
  }) {
    final mode = loadModeForExerciseId(
      exerciseId,
      catalog,
      exerciseName: exerciseName,
    );
    if (mode == ExerciseLoadMode.loadedDistance) return true;
    return _inferLoadedDistanceByName(exerciseName ?? exerciseId);
  }

  /// Unidades de volumen: reps normales o metros (1 m = 1 rep de volumen).
  static int volumeUnitsForSet(
    WorkoutSet set, {
    required String exerciseName,
    ExerciseLoadMode? loadMode,
  }) {
    final mode = loadMode ?? _inferLoadModeByName(exerciseName);
    if (mode == ExerciseLoadMode.loadedDistance ||
        _inferLoadedDistanceByName(exerciseName)) {
      final meters = set.distanceMeters;
      if (meters == null || meters <= 0) return 0;
      return meters.round();
    }
    return set.reps;
  }

  static bool isBodyweightLoad(
    String exerciseId,
    Iterable<Exercise> catalog,
    String exerciseName,
  ) {
    if (_isSelectorizedCrunchMachine(exerciseName)) return false;
    final mode = loadModeForExerciseId(
      exerciseId,
      catalog,
      exerciseName: exerciseName,
    );
    if (mode == ExerciseLoadMode.bodyweight) return true;
    if (mode == ExerciseLoadMode.assistedBodyweight) return true;
    return _inferBodyweightByName(exerciseName);
  }

  /// Peso adicional registrado (0 si vacío en ejercicios de peso corporal).
  static double additionalWeightKg(WorkoutSet set) {
    return set.weight ?? 0;
  }

  /// Peso efectivo para volumen y récords: corporal + adicional en bodyweight.
  static double? effectiveWeightKg(
    WorkoutSet set, {
    required String exerciseName,
    ExerciseLoadMode? loadMode,
    double? bodyWeightKg,
  }) {
    if (set.isCardio) return null;
    if (isAssistedExercise(exerciseName, loadMode: loadMode)) return null;

    final additional = additionalWeightKg(set);
    if (_isSelectorizedCrunchMachine(exerciseName)) {
      if (additional <= 0) return null;
      return additional;
    }
    final mode = loadMode ?? _inferLoadModeByName(exerciseName);

    if (mode == ExerciseLoadMode.bodyweight) {
      final base =
          (bodyWeightKg ?? 0) * bodyweightFractionForExercise(exerciseName);
      if (base <= 0 && additional <= 0) return null;
      return base + additional;
    }

    if (additional <= 0) return null;
    return additional;
  }

  /// En ejercicios asistidos el peso registrado es contrapeso a favor, no carga levantada.
  static bool isAssistedExercise(
    String exerciseName, {
    ExerciseLoadMode? loadMode,
  }) {
    if (loadMode == ExerciseLoadMode.assistedBodyweight) return true;
    final n = _normalize(exerciseName);
    return n.contains('assisted') || n.contains('asistid');
  }

  /// Muestra la etiqueta «(por brazo)» / «(por pierna)» en la UI de series.
  static bool isPerArmWeight(String exerciseName, {bool? perArmWeight}) {
    if (perArmWeight == true) return true;
    if (perArmWeight == false) return false;

    final n = _normalize(exerciseName);
    if (_singleDumbbellBothHands(n)) return false;
    if (_usesDumbbell(n)) return true;
    if (_isPerArmCable(n)) return true;
    return false;
  }

  /// True si el toggle de peso por lado debería decir «por pierna» en vez de «por brazo».
  static bool isLowerBodySideLoad({
    required String exerciseName,
    Exercise? exercise,
    String? exerciseId,
    Iterable<Exercise>? catalog,
  }) {
    final resolved = exercise ??
        (exerciseId != null && catalog != null
            ? _findInCatalog(exerciseId, catalog)
            : null);

    // Mancuernas: cada mano lleva la suya, así que el lado es el brazo.
    if (_isDumbbellRomanianDeadlift(_normalize(exerciseName), resolved)) {
      return false;
    }

    if (resolved != null) {
      final cat = _normalize(resolved.category);
      if (_hasAny(cat, [
        'piernas',
        'legs',
        'gluteos',
        'glutes',
        'pantorrillas',
        'calves',
      ])) {
        return true;
      }
      for (final muscle in resolved.muscles) {
        final m = _normalize(muscle);
        if (_hasAny(m, [
          'cuadricep',
          'quad',
          'femoral',
          'hamstring',
          'glute',
          'pantorrilla',
          'calf',
          'aductor',
          'adductor',
          'abductor',
          'gemelo',
          'isquiotibial',
        ])) {
          return true;
        }
      }
    }

    final n = _normalize(exerciseName);
    // Evitar confundir elevaciones de piernas (core) con cargas de pierna.
    if (_hasAny(n, ['leg raise', 'elevacion de piernas', 'hanging leg'])) {
      return false;
    }
    return _hasAny(n, [
      'pierna',
      'leg press',
      'leg extension',
      'leg curl',
      'prensa',
      'extension de piernas',
      'extension de cuadricep',
      'femoral',
      'cuadricep',
      'pantorrilla',
      'gemelo',
      'calf',
      'sentadilla',
      'squat',
      'hack squat',
      'hip thrust',
      'puente de gluteo',
      'abductor',
      'aductor',
      'adductor',
      'zancada',
      'lunge',
      'step up',
      'step-up',
      'peso muerto rumano',
      'romanian deadlift',
      'bulgarian',
      'bulgara',
    ]);
  }

  static Exercise? exerciseFromCatalog(
      String exerciseId, Iterable<Exercise> catalog) {
    return _findInCatalog(exerciseId, catalog);
  }

  /// Multiplicador de volumen respecto al peso registrado por serie.
  static double volumeMultiplier(
    String exerciseName, {
    bool? perArmWeight,
    bool? unilateral,
  }) {
    final n = _normalize(exerciseName);
    if (unilateral == true) return 1;

    if (perArmWeight == true) {
      if (_isUnilateral(n: n)) return 1;
      return 2;
    }
    if (perArmWeight == false) return 1;

    if (!isPerArmWeight(exerciseName)) return 1;
    if (_isUnilateral(n: n)) return 1;
    if (_usesDumbbell(n)) return 2;
    if (_usesCable(n) && _cableBilateralSimultaneous(n)) return 2;
    return 1;
  }

  static double setVolumeKg(
    WorkoutSet set, {
    required String exerciseName,
    bool? perArmWeight,
    bool? unilateral,
    ExerciseLoadMode? loadMode,
    double? bodyWeightKg,
  }) {
    if (set.isCardio) return 0;
    if (isAssistedExercise(exerciseName, loadMode: loadMode)) return 0;

    final effective = effectiveWeightKg(
      set,
      exerciseName: exerciseName,
      loadMode: loadMode,
      bodyWeightKg: bodyWeightKg,
    );
    final units = volumeUnitsForSet(
      set,
      exerciseName: exerciseName,
      loadMode: loadMode,
    );
    if (effective == null || effective <= 0 || !set.completed || units <= 0)
      return 0;

    return effective *
        units *
        volumeMultiplier(
          exerciseName,
          perArmWeight: perArmWeight,
          unilateral: unilateral,
        );
  }

  static double exerciseTotalVolumeKg(
    WorkoutExercise exercise, {
    required Iterable<Exercise> catalog,
    Map<String, bool>? perArmOverrides,
    double? bodyWeightKg,
  }) {
    final loadMode = loadModeForExerciseId(
      exercise.exerciseId,
      catalog,
      exerciseName: exercise.exerciseName,
    );
    final perArm = resolvePerArmWeight(
      exerciseId: exercise.exerciseId,
      catalog: catalog,
      exerciseName: exercise.exerciseName,
      sessionOverride: perArmOverrides?[exercise.exerciseId],
    );
    final unilateral = unilateralForExerciseId(exercise.exerciseId, catalog);

    return exercise.sets.fold<double>(
      0,
      (sum, set) =>
          sum +
          setVolumeKg(
            set,
            exerciseName: exercise.exerciseName,
            perArmWeight: perArm,
            unilateral: unilateral,
            loadMode: loadMode,
            bodyWeightKg: bodyWeightKg,
          ),
    );
  }

  static String weightLabel(
    String unitLabel,
    String exerciseName, {
    bool? perArmWeight,
    bool? weightOptional,
    ExerciseLoadMode? loadMode,
    String additionalSuffix = '(+ extra)',
    String perArmSuffix = '(por brazo)',
    String perLegSuffix = '(por pierna)',
    bool useLegLabel = false,
  }) {
    final isBw = !_isSelectorizedCrunchMachine(exerciseName) &&
        (weightOptional == true ||
            loadMode == ExerciseLoadMode.bodyweight ||
            loadMode == ExerciseLoadMode.assistedBodyweight ||
            _inferBodyweightByName(exerciseName));
    if (isBw) {
      return '$unitLabel $additionalSuffix';
    }
    if (isPerArmWeight(exerciseName, perArmWeight: perArmWeight)) {
      return '$unitLabel ${useLegLabel ? perLegSuffix : perArmSuffix}';
    }
    return unitLabel;
  }

  /// Fracción del peso corporal que cuenta como carga en ejercicios de peso corporal.
  /// Abdominales/crunch: solo el torso que se flexiona (~30–42 %). Dominadas/fondos: ~100 %.
  /// Extensión de espalda / hiperextensión: torso, cabeza y brazos (~60 %).
  static double bodyweightFractionForExercise(String exerciseName) {
    final n = _normalize(exerciseName);
    if (_isPartialTorsoCoreExercise(n)) {
      if (n.contains('declin')) return 0.42;
      return 0.32;
    }
    if (_hasAny(n, [
      'push up',
      'push-up',
      'pushup',
      'flexion de brazos',
      'flexiones',
    ])) {
      return 0.65;
    }
    if (_isTorsoBackExtension(n)) return 0.60;
    return 1.0;
  }

  /// Hiperextensión o extensión de espalda en banca: se levanta el torso, no todo el cuerpo.
  static bool _isTorsoBackExtension(String n) {
    if (_inferMachineByName(n)) return false;
    if (n.contains('reverse') ||
        n.contains('inversa') ||
        n.contains('inverso')) {
      return false;
    }
    return n.contains('hyperextension') ||
        n.contains('hiperextension') ||
        n.contains('back extension') ||
        n.contains('extension de espalda');
  }

  /// Variantes de banca o peso corporal. Máquina, balón y versión ya cargada
  /// conservan el modo del catálogo.
  static bool _isBodyweightBackExtensionName(String n) {
    if (!_isTorsoBackExtension(n)) return false;
    if (n.contains('weighted') || n.contains('con peso')) return false;
    if (_hasWord(n, 'ball') || n.contains('balon') || n.contains('fitball')) {
      return false;
    }
    return true;
  }

  static bool _isPartialTorsoCoreExercise(String n) {
    if (_hasAny(
        n, ['machine', 'maquina', 'polea', 'cable', 'barbell', 'barra'])) {
      return false;
    }
    const patterns = [
      'crunch',
      'sit-up',
      'sit up',
      'situp',
      'abdominal',
      'bicicleta',
      'bicycle crunch',
      'leg raise',
      'elevacion de piernas',
      'dead bug',
      'v-up',
      'jackknife',
      'russian twist',
    ];
    return patterns.any((p) => n.contains(_normalize(p)));
  }

  static ExerciseLoadMode? _inferLoadModeByName(String name) {
    if (_inferLoadedDistanceByName(name))
      return ExerciseLoadMode.loadedDistance;
    if (_inferBodyweightByName(name)) return ExerciseLoadMode.bodyweight;
    if (isAssistedExercise(name)) return ExerciseLoadMode.assistedBodyweight;
    return null;
  }

  static bool _inferLoadedDistanceByName(String name) {
    final n = _normalize(name);
    return n.contains('farmer') ||
        n.contains('granjero') ||
        n.contains('farmers walk') ||
        n.contains('farmers carry') ||
        n.contains('farmer carry') ||
        n.contains('farmer walk');
  }

  static bool _inferMachineByName(String name) {
    final n = _normalize(name);
    return n.contains('maquina') ||
        _hasWord(n, 'machine') ||
        _hasWord(n, 'lever') ||
        n.contains('leverage') ||
        n.contains('palanca');
  }

  /// Máquina de encogimientos con palanca: el peso se anota por lado.
  static bool _isLeverShrug(String n) {
    final isShrug = _hasWord(n, 'shrug') || n.contains('encogimiento');
    if (!isShrug) return false;
    return _hasWord(n, 'lever') ||
        n.contains('leverage') ||
        n.contains('palanca');
  }

  static bool _isMachineEquipment(String equipment) {
    final n = _normalize(equipment);
    return n.contains('maquina') || n == 'machine';
  }

  static bool _isDumbbellEquipment(String equipment) {
    final n = _normalize(equipment);
    return n.contains('mancuerna') ||
        n.contains('dumbbell') ||
        n.contains('kettlebell') ||
        n.contains('pesa rusa');
  }

  static bool _isCableEquipment(String equipment) {
    final n = _normalize(equipment);
    return n.contains('polea') || n.contains('cable') || n.contains('pulley');
  }

  static bool _isBandEquipment(String equipment) {
    final n = _normalize(equipment);
    return n.contains('banda') ||
        n.contains('band') ||
        n.contains('elastica') ||
        n.contains('elastic') ||
        n.contains('resistance band');
  }

  /// Cable, polea, banda o elástica: se pueden registrar a un brazo.
  static bool _isCableOrBandExercise(Exercise? exercise, String exerciseName) {
    final n = _normalize(exerciseName);
    if (_usesCable(n) || _usesBand(n)) return true;
    if (exercise == null) return false;
    return exercise.equipment.any(
      (equipment) =>
          _isCableEquipment(equipment) || _isBandEquipment(equipment),
    );
  }

  /// Bandas bilaterales de aislamiento (aperturas, elevaciones, etc.): carga por lado.
  static bool _isPerArmBand(String n) {
    if (!_usesBand(n) && !n.contains('banda')) return false;
    if (_hasAny(n, [
      'pulldown',
      'pull-up',
      'pull up',
      'pull through',
      'pallof',
      'assisted',
      'deadlift',
      'squat',
      'crunch',
      'hip thrust',
      'v-up',
      'sit-up',
      'sit up',
    ])) {
      return false;
    }
    return _hasAny(n, [
      'fly',
      'apertura',
      'raise',
      'elevacion',
      'shrug',
      'encogimiento',
      'press',
      'curl',
      'kickback',
      'patada',
      'row',
      'remo',
      'y-raise',
      'wrist',
      'extension',
      'lateral',
      'reverse fly',
      'rear delt',
    ]);
  }

  static bool _usesBand(String n) {
    return n.contains('banda') ||
        n.contains('band') ||
        n.contains('elastica') ||
        n.contains('elastic');
  }

  /// Crunch sentado en máquina o palanca: se empuja una pila, no el torso.
  static bool _isSelectorizedCrunchMachine(String name) {
    final n = _normalize(name);
    if (n.isEmpty || _usesCable(n)) return false;
    final hasCrunch = _hasWord(n, 'crunch') ||
        _hasWord(n, 'crunches') ||
        n.contains('abdominal');
    if (!hasCrunch) return false;
    return n.contains('maquina') ||
        _hasWord(n, 'machine') ||
        _hasWord(n, 'lever') ||
        n.contains('palanca');
  }

  static bool _inferBodyweightByName(String name) {
    final n = _normalize(name);
    if (isAssistedExercise(n)) return true;
    if (_isSelectorizedCrunchMachine(name)) return false;
    if (_hasAny(n, [
      'peso corporal',
      'bodyweight',
      'body weight',
      'sin peso',
      'sin carga',
    ])) {
      return true;
    }
    if (_isBodyweightBackExtensionName(n)) return true;
    return _hasAny(n, [
          'pull up',
          'pull-up',
          'pullup',
          'chin up',
          'chin-up',
          'chinup',
          'dominada',
          'muscle up',
          'muscle-up',
          'parallel bar dip',
          'fondos en paralela',
          'fondos en paralelas',
          'bench dip',
          'fondos en banco',
          'push up',
          'push-up',
          'pushup',
          'flexion',
          'flexión',
          'plancha',
          'plank',
          'l-sit',
          'hanging leg raise',
          'hanging knee',
          'elevacion de rodillas',
          'inverted row',
          'remo invertido',
          'australian pull',
          'burpee',
          'burpees',
          'mountain climber',
          'mountain climbers',
          'escalador',
          'escaladores',
          'jumping jack',
          'jumping jacks',
          'saltos de tijera',
          'hollow',
          'bird dog',
          'superman',
          'wall sit',
          'sentadilla en pared',
          'air squat',
          'air squats',
          'sentadilla libre',
          'sentadilla sin peso',
          'glute bridge',
          'glute bridges',
          'puente de gluteos',
          'puente de glúteos',
          'hip thrust sin',
          'pike push',
          'handstand',
          'pistol squat',
          'nordic',
          'sit-up',
          'sit up',
          'situp',
          'situps',
          'crunch',
          'crunches',
          'abdominal',
          'dead bug',
          'v-up',
          'jackknife',
          'russian twist',
          'toe touch',
          'leg raise',
          'elevacion de piernas',
          'dominadas',
          'flexiones',
          'planks',
          'planchas',
        ]) ||
        (_hasWord(n, 'dip') &&
            !_hasAny(n, ['machine', 'maquina', 'máquina', 'cable', 'polea'])) ||
        (_hasWord(n, 'fondos') &&
            !_hasAny(n, ['maquina', 'máquina', 'machine']));
  }

  /// Equipo solo corporal / ninguno (sin barra, mancuernas, máquina, etc.).
  static bool _isBodyweightEquipmentOnly(List<String> equipment) {
    if (equipment.isEmpty) return false;
    const weightedHints = [
      'barbell',
      'barra',
      'dumbbell',
      'mancuerna',
      'kettlebell',
      'pesa rusa',
      'machine',
      'maquina',
      'cable',
      'polea',
      'pulley',
      'smith',
      'band',
      'banda',
      'ez',
      'trap',
      'medicine',
      'balon',
      'landmine',
      'sled',
      'trineo',
    ];
    for (final item in equipment) {
      final n = _normalize(item);
      if (weightedHints.any(n.contains)) return false;
    }
    return equipment.every((item) {
      final n = _normalize(item);
      return n.isEmpty ||
          n.contains('body') ||
          n.contains('peso corporal') ||
          n.contains('bodyweight') ||
          n.contains('ninguno') ||
          n.contains('none') ||
          n.contains('sin equipo') ||
          n.contains('mat') ||
          n.contains('colchoneta') ||
          n.contains('floor') ||
          n.contains('suelo');
    });
  }

  static bool _hasAny(String name, List<String> terms) {
    for (final term in terms) {
      final t = _normalize(term);
      if (t.contains(' ')) {
        if (name.contains(t)) return true;
      } else if (_hasWord(name, t)) {
        return true;
      }
    }
    return false;
  }

  static bool _hasWord(String name, String word) {
    final w = _normalize(word);
    if (w.isEmpty) return false;
    return RegExp(r'(^|[^a-z])' + RegExp.escape(w) + r'([^a-z]|$)')
        .hasMatch(name);
  }

  static String _normalize(String name) {
    return name
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ñ', 'n');
  }

  static bool _usesDumbbell(String n) {
    return n.contains('mancuerna') ||
        n.contains('dumbbell') ||
        n.contains('kettlebell') ||
        n.contains('pesa rusa');
  }

  static bool _usesCable(String n) {
    return n.contains('polea') ||
        n.contains('poleas') ||
        n.contains('cable') ||
        n.contains('pulley');
  }

  static bool _isPerArmCable(String n) {
    if (!_usesCable(n)) return false;
    if (_isUnilateral(n: n)) return true;
    if (_cableUsesTotalWeight(n)) return false;
    return _cableArmIsolation(n);
  }

  /// Polea con peso total de la pila (no por brazo): jalones, remos, pushdown con barra/cuerda, etc.
  static bool _cableUsesTotalWeight(String n) {
    if (_isUnilateral(n: n)) return false;

    if (_usesCable(n) &&
        (n.contains('triceps') || n.contains('tricep')) &&
        (n.contains('extension') ||
            n.contains('pushdown') ||
            n.contains('press down'))) {
      return true;
    }

    const patterns = [
      'jalon',
      'pulldown',
      'lat pull',
      'remo sentado',
      'seated row',
      'remo bajo',
      'low row',
      'remo alto',
      'high row',
      'face pull',
      'traccion al pecho',
      'dominada asistida',
      'assisted pull',
      'woodchop',
      'pallof',
      'crunch',
      'abdominal',
      'pushdown',
      'press down',
      'encogimiento',
      'shrug',
      'remo en polea baja',
      'remo en polea',
      'pull through',
    ];
    return patterns.any(n.contains);
  }

  /// Aislamiento de brazos/hombros con polea: elevaciones, curls, extensiones unilaterales, etc.
  static bool _cableArmIsolation(String n) {
    const patterns = [
      'lateral',
      'frontal',
      'front raise',
      'elevacion',
      'raise',
      'curl',
      'biceps',
      'bicep',
      'triceps',
      'tricep',
      'extension',
      'fly',
      'apertura',
      'cruce',
      'crossover',
      'kickback',
      'patada',
      'reverse fly',
      'pajarita',
      'pull over',
      'pullover',
      'external rotation',
      'rotacion externa',
      'internal rotation',
      'rotacion interna',
    ];
    return patterns.any(n.contains);
  }

  static bool _cableBilateralSimultaneous(String n) {
    const patterns = [
      'cruce',
      'crossover',
      'iron cross',
      'apertura en polea',
      'fly en polea',
    ];
    return patterns.any(n.contains);
  }

  /// Peso muerto rumano con una mancuerna en cada mano.
  static bool _isDumbbellRomanianDeadlift(String n, Exercise? exercise) {
    final isRdl = n.contains('rumano') || n.contains('romanian');
    if (!isRdl) return false;
    if (n.contains('mancuerna') || n.contains('dumbbell')) return true;
    if (exercise == null) return false;
    return exercise.equipment.any((equipment) {
      final label = _normalize(equipment);
      return label.contains('mancuerna') || label.contains('dumbbell');
    });
  }

  static bool _singleDumbbellBothHands(String n) {
    const patterns = [
      'goblet',
      'copa',
      'pullover',
      'thruster',
      'swing',
      'sumo',
      'romanian',
      'rumano',
      'stiff',
    ];
    return patterns.any(n.contains);
  }

  static bool _isUnilateral({required String n}) {
    const patterns = [
      'unilateral',
      'un brazo',
      'un solo brazo',
      'one arm',
      'one-arm',
      'single arm',
      'single-arm',
      'a una mano',
      'una mano',
      'single handle',
      'concentrado',
      'concentration',
      'martillo altern',
      'alternating',
      'alternado',
    ];
    return patterns.any(n.contains);
  }
}
