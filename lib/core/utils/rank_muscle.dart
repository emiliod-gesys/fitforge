import '../../models/exercise.dart';

/// Músculo del rango según el músculo principal del ejercicio.
///
/// El catálogo guarda ese dato en el primer músculo (`primaryMuscle`).
/// Los secundarios no suman rango: un press de banca con tríceps y hombro
/// de apoyo cuenta solo en pecho.
abstract final class RankMuscle {
  static const quads = 'Cuádriceps';
  static const hamstrings = 'Femorales';
  static const calves = 'Gemelos';

  static List<String> primaryGroups({
    required String exerciseName,
    String? exerciseId,
    List<Exercise>? catalog,
  }) {
    final exercise = _find(exerciseId, exerciseName, catalog);
    if (exercise == null) return const [];
    return _fromCatalog(exercise);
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
    if (n.isEmpty || n == 'cardio' || n == 'full body' || n == 'piernas' || n == 'legs') {
      return null;
    }
    if (_has(n, const ['cuadriceps', 'quadriceps', 'quads'])) return quads;
    if (_has(n, const ['isquio', 'hamstring', 'femoral'])) return hamstrings;
    if (_has(n, const ['gemelo', 'pantorrilla', 'calf', 'soleo'])) return calves;
    if (_has(n, const ['pecho', 'chest', 'pectoral'])) return 'Pecho';
    if (_has(n, const ['hombro', 'shoulder', 'deltoid', 'deltoide'])) return 'Hombros';
    if (_has(n, const ['braquial', 'brachialis', 'biceps', 'bicep'])) return 'Bíceps';
    if (_has(n, const ['triceps', 'tricep'])) return 'Tríceps';
    if (_has(n, const ['gluteo', 'glute'])) return 'Glúteos';
    if (_has(n, const ['abdominal', 'abs', 'oblicuo', 'core'])) return 'Abdominales';
    if (_has(n, const ['antebrazo', 'forearm'])) return 'Antebrazos';
    if (_has(n, const ['espalda', 'back', 'dorsal', 'lat', 'trapecio', 'trap'])) return 'Espalda';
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
    }
    for (final exercise in catalog) {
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
