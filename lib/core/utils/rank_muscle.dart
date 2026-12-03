import '../../models/exercise.dart';

/// Músculo principal para el rango. Un press de banca cuenta en pecho,
/// aunque los hombros y los tríceps ayuden. Las piernas se parten en
/// cuádriceps, femorales y gemelos.
abstract final class RankMuscle {
  static const quads = 'Cuádriceps';
  static const hamstrings = 'Femorales';
  static const calves = 'Gemelos';

  static List<String> primaryGroups({
    required String exerciseName,
    String? exerciseId,
    List<Exercise>? catalog,
  }) {
    final named = _fromName(exerciseName);
    if (named.isNotEmpty) return named;

    final exercise = _find(exerciseId, exerciseName, catalog);
    if (exercise == null) return const [];
    return _fromCatalog(exercise);
  }

  static List<String> _fromName(String exerciseName) {
    final n = _normalize(exerciseName);
    if (n.isEmpty) return const [];

    if (_has(n, const [
      'calf raise',
      'elevacion de gemelo',
      'elevaciones de gemelo',
      'gemelo',
      'pantorrilla',
      'soleo',
      'donkey calf',
    ])) {
      return const [calves];
    }

    if (_has(n, const [
      'leg curl',
      'curl femoral',
      'curl de femoral',
      'hamstring curl',
      'nordic',
    ])) {
      return const [hamstrings];
    }

    if (_has(n, const [
      'romanian',
      'rumano',
      'stiff leg',
      'stiff-leg',
      'piernas rigidas',
      'good morning',
      'buenos dias',
    ]) || _hasWord(n, 'rdl')) {
      return const [hamstrings, 'Glúteos'];
    }

    if (_has(n, const ['agarre cerrado', 'close grip', 'close-grip'])) {
      return const ['Tríceps'];
    }

    if (_has(n, const ['sentadilla', 'squat']) &&
        _has(n, const ['overhead', 'por encima', 'snatch'])) {
      return const [quads, 'Glúteos', 'Hombros'];
    }

    if (_has(n, const [
      'militar',
      'overhead',
      'arnold',
      'press de hombro',
      'shoulder press',
      'elevacion lateral',
      'elevaciones laterales',
      'lateral raise',
      'elevacion frontal',
      'front raise',
      'face pull',
      'upright row',
      'remo al menton',
      'rear delt',
      'deltoides posterior',
      'pajaro',
      'reverse fly',
      'reverse pec',
      'pec deck invertido',
    ])) {
      return const ['Hombros'];
    }

    if (_has(n, const [
      'bench press',
      'bench',
      'banca',
      'press de pecho',
      'apertura',
      'fly',
      'pec deck',
      'push up',
      'push-up',
      'flexion de brazos',
      'flexiones',
    ]) && !_has(n, const ['hombro', 'shoulder', 'militar', 'overhead', 'squat', 'sentadilla'])) {
      return const ['Pecho'];
    }

    if (_has(n, const ['fondo', 'fondos', 'dip', 'dips']) &&
        !_has(n, const ['hip dip', 'triceps', 'tricep'])) {
      return const ['Pecho'];
    }

    if (_has(n, const ['triceps', 'tricep']) ||
        _has(n, const [
          'pushdown',
          'press down',
          'skull crusher',
          'press frances',
          'french press',
        ])) {
      return const ['Tríceps'];
    }

    if (_has(n, const ['muneca', 'wrist', 'antebrazo', 'forearm', 'farmer', 'paseo del granjero'])) {
      return const ['Antebrazos'];
    }

    if (_has(n, const ['curl', 'biceps', 'bicep', 'martillo', 'hammer curl']) &&
        !_has(n, const ['femoral', 'leg curl', 'pierna'])) {
      return const ['Bíceps'];
    }

    if (_has(n, const [
      'hip thrust',
      'empuje de cadera',
      'puente de gluteo',
      'glute bridge',
      'patada de gluteo',
      'glute kickback',
    ])) {
      return const ['Glúteos'];
    }

    if (_has(n, const [
      'extension de cuadriceps',
      'extension de piernas',
      'leg extension',
    ])) {
      return const [quads];
    }

    if (_has(n, const ['prensa', 'leg press', 'hack'])) {
      return const [quads, 'Glúteos'];
    }

    if (_has(n, const ['sentadilla', 'squat']) && !_has(n, const ['hack'])) {
      if (_has(n, const ['overhead', 'por encima', 'snatch'])) {
        return const [quads, 'Glúteos', 'Hombros'];
      }
      return const [quads, 'Glúteos'];
    }

    if (_has(n, const [
      'zancada',
      'lunge',
      'estocada',
      'bulgarian',
      'bulgara',
      'step up',
      'step-up',
      'subida al cajon',
      'split squat',
    ])) {
      return const [quads, 'Glúteos'];
    }

    if (_has(n, const ['sumo'])) {
      return const [quads, hamstrings, 'Glúteos'];
    }

    if (_has(n, const ['peso muerto', 'deadlift'])) {
      return const ['Espalda', hamstrings, 'Glúteos'];
    }

    if (_has(n, const [
      'crunch',
      'abdominal',
      'sit up',
      'sit-up',
      'plancha',
      'plank',
      'rueda abdominal',
      'ab wheel',
      'elevacion de piernas',
      'leg raise',
    ])) {
      return const ['Abdominales'];
    }

    if (_has(n, const [
      'remo',
      'row',
      'jalon',
      'pulldown',
      'dominada',
      'pull up',
      'pull-up',
      'pullup',
      'chin up',
      'chin-up',
      'pullover',
    ]) || _has(n, const ['shrug', 'encogimiento de hombros', 'encogimiento de trapecio'])) {
      return const ['Espalda'];
    }

    return const [];
  }

  static List<String> _fromCatalog(Exercise exercise) {
    final candidates = <String>[
      if (exercise.muscles.isNotEmpty) exercise.muscles.first,
      exercise.category,
    ];
    for (final raw in candidates) {
      final group = _mapCatalogLabel(raw);
      if (group != null) return [group];
    }
    return const [];
  }

  static String? _mapCatalogLabel(String raw) {
    final n = _normalize(raw);
    if (_has(n, const ['cuadriceps', 'quadriceps', 'quads'])) return quads;
    if (_has(n, const ['isquio', 'hamstring', 'femoral'])) return hamstrings;
    if (_has(n, const ['gemelo', 'pantorrilla', 'calf', 'soleo'])) return calves;
    if (_has(n, const ['pecho', 'chest', 'pectoral'])) return 'Pecho';
    if (_has(n, const ['espalda', 'back', 'dorsal', 'lat'])) return 'Espalda';
    if (_has(n, const ['hombro', 'shoulder', 'deltoid', 'deltoide'])) return 'Hombros';
    if (_has(n, const ['biceps', 'bicep'])) return 'Bíceps';
    if (_has(n, const ['triceps', 'tricep'])) return 'Tríceps';
    if (_has(n, const ['gluteo', 'glute'])) return 'Glúteos';
    if (_has(n, const ['abdominal', 'abs', 'oblicuo'])) return 'Abdominales';
    if (_has(n, const ['antebrazo', 'forearm'])) return 'Antebrazos';
    return null;
  }

  static Exercise? _find(
    String? exerciseId,
    String exerciseName,
    List<Exercise>? catalog,
  ) {
    if (catalog == null) return null;
    for (final exercise in catalog) {
      if (exerciseId != null && exerciseId.isNotEmpty && exercise.id == exerciseId) {
        return exercise;
      }
      if (exercise.matchesName(exerciseName)) return exercise;
    }
    return null;
  }

  static bool _has(String name, List<String> terms) {
    for (final term in terms) {
      if (name.contains(_normalize(term))) return true;
    }
    return false;
  }

  static bool _hasWord(String name, String word) {
    final w = _normalize(word);
    return RegExp('(^|[^a-z])${RegExp.escape(w)}([^a-z]|\$)').hasMatch(name);
  }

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
