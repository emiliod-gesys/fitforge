import 'dart:convert';

import '../../models/exercise.dart';
import '../../models/workout.dart';
import 'exercise_smart_search.dart';
import 'workout_csv_importer.dart';

/// Petición que ve el modelo: nombres sueltos, candidatos cercanos y,
/// si hacen falta, un recorte del catálogo.
class ImportedExercisePrompt {
  final String text;
  final Set<String> allowedIds;

  const ImportedExercisePrompt({required this.text, required this.allowedIds});
}

/// Acerca los nombres que el CSV no pudo igualar letra por letra.
abstract final class ImportedExerciseAlignment {
  static const _stopWords = {
    'con',
    'del',
    'las',
    'los',
    'the',
    'and',
    'with',
    'for',
    'para',
    'una',
    'uno',
    'por',
    'bar',
  };

  static List<String> unmatchedNames(ImportedWorkoutPreview preview) {
    final names = <String>[];
    final seen = <String>{};
    for (final workout in preview.workouts) {
      for (final exercise in workout.exercises) {
        if (!exercise.exerciseId.startsWith('imported_')) continue;
        final name = exercise.exerciseName.trim();
        if (name.isEmpty || !seen.add(name)) continue;
        names.add(name);
      }
    }
    return names;
  }

  static List<Exercise> candidates(
    String rawName,
    List<Exercise> catalog, {
    int limit = 8,
  }) {
    final queryWords = _words(rawName);
    if (queryWords.isEmpty) return const [];
    final scored = <({Exercise exercise, int score})>[];
    for (final exercise in catalog) {
      var score = _score(queryWords, _words(exercise.name));
      for (final alias in exercise.aliases) {
        final aliasScore = _score(queryWords, _words(alias));
        if (aliasScore > score) score = aliasScore;
      }
      if (score <= 0) continue;
      scored.add((exercise: exercise, score: score));
    }
    scored.sort((a, b) => b.score.compareTo(a.score));
    final out = <Exercise>[];
    final seen = <String>{};
    for (final row in scored) {
      if (!seen.add(row.exercise.id)) continue;
      out.add(row.exercise);
      if (out.length >= limit) break;
    }
    return out;
  }

  static ImportedExercisePrompt prompt({
    required List<String> names,
    required List<Exercise> catalog,
  }) {
    final allowed = <String>{};
    final blocks = <String>[];
    var needsCatalog = false;
    for (var i = 0; i < names.length; i++) {
      final options = candidates(names[i], catalog);
      if (options.length < 3) needsCatalog = true;
      final lines = <String>[];
      for (final exercise in options) {
        allowed.add(exercise.id);
        lines.add(_brief(exercise));
      }
      blocks.add(
        '${i + 1}. ${names[i]}\n${lines.isEmpty ? '(sin candidatos cercanos)' : lines.join('\n')}',
      );
    }
    final catalogBrief = needsCatalog
        ? ExerciseSmartSearch.catalogBrief(catalog, limit: 280)
        : '';
    if (catalogBrief.isNotEmpty) {
      for (final line in catalogBrief.split('\n')) {
        final id = line.split(' | ').first.trim();
        if (id.isNotEmpty) allowed.add(id);
      }
    }
    final catalogBlock = catalogBrief.isEmpty
        ? ''
        : '\n\nCatálogo de respaldo. Úsalo solo si ningún candidato es el mismo ejercicio:\n$catalogBrief';
    return ImportedExercisePrompt(
      text: 'Nombres a encajar:\n${blocks.join('\n\n')}$catalogBlock',
      allowedIds: allowed,
    );
  }

  /// Acepta solo ids que se le mostraron al modelo y nombres de esta tanda.
  static Map<String, String> parse(
    String raw, {
    required List<String> names,
    required Set<String> allowedIds,
  }) {
    final start = raw.indexOf('{');
    final end = raw.lastIndexOf('}');
    if (start < 0 || end <= start) return const {};
    try {
      final decoded = jsonDecode(raw.substring(start, end + 1));
      if (decoded is! Map) return const {};
      final matches = decoded['matches'];
      if (matches is! List) return const {};
      final out = <String, String>{};
      for (final item in matches) {
        if (item is! Map) continue;
        final id = item['id']?.toString().trim() ?? '';
        if (id.isEmpty || id == 'null' || !allowedIds.contains(id)) continue;
        final index = item['n'];
        final number = index is num ? index.toInt() : int.tryParse('$index');
        if (number == null || number < 1 || number > names.length) continue;
        out[names[number - 1]] = id;
      }
      return out;
    } catch (_) {
      return const {};
    }
  }

  static ImportedWorkoutPreview apply({
    required ImportedWorkoutPreview preview,
    required List<Exercise> catalog,
    required Map<String, String> nameToId,
  }) {
    if (nameToId.isEmpty) return preview;
    final byId = <String, Exercise>{};
    for (final exercise in catalog) {
      byId.putIfAbsent(exercise.id, () => exercise);
    }
    final workouts = preview.workouts
        .map((workout) => _rewriteWorkout(workout, byId, nameToId))
        .toList();
    return ImportedWorkoutPreview(
      sourceFormat: preview.sourceFormat,
      workouts: workouts,
      totalSets: preview.totalSets,
    );
  }

  static Workout _rewriteWorkout(
    Workout workout,
    Map<String, Exercise> catalog,
    Map<String, String> nameToId,
  ) {
    final order = <String>[];
    final merged = <String, WorkoutExercise>{};
    for (final exercise in workout.exercises) {
      final catalogExercise = _catalogMatch(exercise, catalog, nameToId);
      if (catalogExercise == null) {
        final key = 'raw:${exercise.orderIndex}:${exercise.exerciseName}';
        order.add(key);
        merged[key] = exercise;
        continue;
      }
      final key = catalogExercise.id;
      final current = merged[key];
      if (current == null) {
        order.add(key);
        merged[key] = exercise.copyWith(
          exerciseId: catalogExercise.id,
          exerciseName: catalogExercise.name,
          imageUrl: catalogExercise.imageUrl ?? exercise.imageUrl,
        );
        continue;
      }
      final notes = _joinNotes(current.notes, exercise.notes);
      merged[key] = current.copyWith(
        sets: [...current.sets, ...exercise.sets],
        notes: notes,
      );
    }
    final exercises = <WorkoutExercise>[];
    for (var i = 0; i < order.length; i++) {
      final exercise = merged[order[i]]!;
      final sets = <WorkoutSet>[
        for (var s = 0; s < exercise.sets.length; s++)
          exercise.sets[s].copyWith(setNumber: s + 1),
      ];
      exercises.add(exercise.copyWith(orderIndex: i, sets: sets));
    }
    final volume = exercises.fold<double>(0, (sum, exercise) {
      final known = catalog[exercise.exerciseId];
      return sum +
          exercise.totalVolume(
            perArmWeight: known?.perArmWeight,
            unilateral: known?.unilateral,
            loadMode: known?.loadMode,
          );
    });
    return Workout(
      id: workout.id,
      userId: workout.userId,
      name: workout.name,
      startedAt: workout.startedAt,
      completedAt: workout.completedAt,
      durationMinutes: workout.durationMinutes,
      totalVolume: volume,
      exercises: exercises,
      notes: workout.notes,
    );
  }

  static Exercise? _catalogMatch(
    WorkoutExercise exercise,
    Map<String, Exercise> catalog,
    Map<String, String> nameToId,
  ) {
    if (!exercise.exerciseId.startsWith('imported_')) return null;
    final id = nameToId[exercise.exerciseName.trim()];
    if (id == null) return null;
    return catalog[id];
  }

  static String? _joinNotes(String? first, String? second) {
    final a = first?.trim() ?? '';
    final b = second?.trim() ?? '';
    if (a.isEmpty) return b.isEmpty ? null : b;
    if (b.isEmpty || a == b) return a;
    return '$a\n$b';
  }

  static String _brief(Exercise exercise) {
    final muscle = (exercise.muscles.isEmpty ? exercise.category : exercise.muscles.first)
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return '${exercise.id} | ${exercise.name} | $muscle';
  }

  static int _score(Set<String> a, Set<String> b) {
    if (a.isEmpty || b.isEmpty) return 0;
    final overlap = a.intersection(b).length;
    if (overlap == 0) return 0;
    final union = a.union(b).length;
    return ((overlap / union) * 100).round();
  }

  static Set<String> _words(String input) {
    final folded = input
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ñ', 'n')
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .trim();
    return folded
        .split(RegExp(r'\s+'))
        .where((word) => word.length > 2 && !_stopWords.contains(word))
        .toSet();
  }
}
