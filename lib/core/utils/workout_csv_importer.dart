import '../../models/exercise.dart';
import '../../models/workout.dart';
import 'unit_converter.dart';

class ImportedWorkoutPreview {
  final String sourceFormat; // 'hevy' | 'strong'
  final List<Workout> workouts;
  final int totalSets;

  const ImportedWorkoutPreview({
    required this.sourceFormat,
    required this.workouts,
    required this.totalSets,
  });
}

/// Importador compatible con exportaciones CSV oficiales de Hevy y Strong.
abstract final class WorkoutCsvImporter {
  static ImportedWorkoutPreview parseCsv({
    required String csvContent,
    required List<Exercise> catalog,
    required String userId,
  }) {
    final rows = _parseCsvRows(csvContent);
    if (rows.length < 2) {
      return const ImportedWorkoutPreview(
        sourceFormat: 'unknown',
        workouts: [],
        totalSets: 0,
      );
    }

    final sepHeaders = rows.first.length == 1 && rows.first.first.contains(';')
        ? _parseCsvRows(csvContent, delimiter: ';')
        : null;
    final activeRows = sepHeaders ?? rows;
    final headers = activeRows.first
        .map((h) => h.replaceAll('\ufeff', '').trim().toLowerCase())
        .toList();

    final isHevy = headers.contains('exercise_title') || headers.contains('start_time');
    final isStrong = headers.contains('workout name') || headers.contains('exercise name');
    if (!isHevy && !isStrong) {
      return const ImportedWorkoutPreview(
        sourceFormat: 'unknown',
        workouts: [],
        totalSets: 0,
      );
    }

    int idx(List<String> candidates) {
      for (final c in candidates) {
        final found = headers.indexOf(c);
        if (found >= 0) return found;
      }
      return -1;
    }

    final titleIdx = idx(['title', 'workout name']);
    final startIdx = idx(['start_time', 'date']);
    final endIdx = idx(['end_time']);
    final durationIdx = idx(['duration', 'workout duration']);
    final exNameIdx = idx(['exercise_title', 'exercise name']);
    final weightKgIdx = idx(['weight_kg']);
    final weightLbIdx = idx(['weight_lbs', 'weight (lbs)']);
    final genericWeightIdx = idx(['weight', 'weight (kg)']);
    final repsIdx = idx(['reps']);
    final distIdx = idx(['distance_km', 'distance', 'distance (meters)']);
    final secIdx = idx(['duration_seconds', 'seconds']);
    final setTypeIdx = idx(['set_type']);
    final rpeIdx = idx(['rpe']);
    final notesIdx = idx(['exercise_notes', 'notes', 'workout notes']);

    final usesLbInGeneric = headers.any((h) => h.contains('lbs') || h.contains('(lb)'));

    final grouped = <String, _DraftWorkout>{};
    var totalSets = 0;

    for (var r = 1; r < activeRows.length; r++) {
      final row = activeRows[r];
      if (row.isEmpty) continue;
      String cell(int i) => (i >= 0 && i < row.length) ? row[i].trim() : '';

      final exRawName = cell(exNameIdx);
      if (exRawName.isEmpty) continue;

      final title = cell(titleIdx).isEmpty ? 'Entrenamiento importado' : cell(titleIdx);
      final startRaw = cell(startIdx);
      final startedAt = _parseFlexibleDate(startRaw) ?? DateTime.now();
      final endAt = _parseFlexibleDate(cell(endIdx));
      final durMin = endAt != null && endAt.isAfter(startedAt)
          ? endAt.difference(startedAt).inMinutes.clamp(1, 360)
          : _parseDurationMinutes(cell(durationIdx));
      final completedAt = endAt ?? startedAt.add(Duration(minutes: durMin));

      final sessionKey =
          '${startedAt.year}-${startedAt.month}-${startedAt.day}-${startedAt.hour}:${startedAt.minute}|$title';
      final draft = grouped.putIfAbsent(
        sessionKey,
        () => _DraftWorkout(
          name: title,
          startedAt: startedAt,
          completedAt: completedAt,
          durationMinutes: durMin,
        ),
      );

      final matched = _matchCatalogExercise(exRawName, catalog);
      final exId = matched?.catalogId ??
          matched?.supabaseId ??
          'imported_${exRawName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}';
      final canonicalName = matched?.name ?? exRawName;
      final draftEx = draft.exercises.putIfAbsent(
        exId,
        () => _DraftExercise(
          exerciseId: exId,
          exerciseName: canonicalName,
          imageUrl: matched?.imageUrl,
          orderIndex: draft.exercises.length,
          notes: cell(notesIdx).isEmpty ? null : cell(notesIdx),
        ),
      );

      double? weightKg;
      if (weightKgIdx >= 0 && cell(weightKgIdx).isNotEmpty) {
        weightKg = double.tryParse(cell(weightKgIdx).replaceAll(',', '.'));
      } else if (weightLbIdx >= 0 && cell(weightLbIdx).isNotEmpty) {
        final lb = double.tryParse(cell(weightLbIdx).replaceAll(',', '.'));
        if (lb != null) weightKg = UnitConverter.displayToKg(lb, 'lb');
      } else if (genericWeightIdx >= 0 && cell(genericWeightIdx).isNotEmpty) {
        final val = double.tryParse(cell(genericWeightIdx).replaceAll(',', '.'));
        if (val != null) {
          weightKg = usesLbInGeneric ? UnitConverter.displayToKg(val, 'lb') : val;
        }
      }

      final reps = (double.tryParse(cell(repsIdx).replaceAll(',', '.')) ?? 0).round();
      final rpe = double.tryParse(cell(rpeIdx).replaceAll(',', '.'));
      final rir = rpe != null ? (10.0 - rpe).round().clamp(0, 4) : null;
      final rawSetType = cell(setTypeIdx).toLowerCase();
      final setType = rawSetType.contains('warmup') || rawSetType == 'w'
          ? WorkoutSetType.warmup
          : rawSetType.contains('drop')
              ? WorkoutSetType.dropset
              : rawSetType.contains('failure') || rawSetType == 'f'
                  ? WorkoutSetType.failure
                  : WorkoutSetType.normal;

      final distVal = double.tryParse(cell(distIdx).replaceAll(',', '.'));
      final distanceMeters = distVal != null && distVal > 0
          ? (headers[distIdx].contains('km') ? distVal * 1000 : distVal)
          : null;
      final durationSec = (double.tryParse(cell(secIdx)) ?? 0).round();

      draftEx.sets.add(
        WorkoutSet(
          id: '',
          setNumber: draftEx.sets.length + 1,
          weight: (weightKg != null && weightKg > 0) ? weightKg : null,
          reps: reps > 0 ? reps : 0,
          rir: rir,
          completed: true,
          durationSeconds: durationSec > 0 ? durationSec : null,
          distanceMeters: distanceMeters,
          setType: setType,
        ),
      );
      totalSets++;
    }

    final workouts = grouped.values.map((d) {
      final exercises = d.exercises.values
          .map(
            (e) => WorkoutExercise(
              id: '',
              exerciseId: e.exerciseId,
              exerciseName: e.exerciseName,
              imageUrl: e.imageUrl,
              orderIndex: e.orderIndex,
              notes: e.notes,
              sets: e.sets,
            ),
          )
          .toList();
      final volume = exercises.fold<double>(
        0,
        (sum, ex) => sum + ex.totalVolume(),
      );
      return Workout(
        id: '',
        userId: userId,
        name: d.name,
        startedAt: d.startedAt,
        completedAt: d.completedAt,
        durationMinutes: d.durationMinutes,
        totalVolume: volume,
        exercises: exercises,
      );
    }).toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));

    return ImportedWorkoutPreview(
      sourceFormat: isHevy ? 'hevy' : 'strong',
      workouts: workouts,
      totalSets: totalSets,
    );
  }

  static Exercise? _matchCatalogExercise(String rawName, List<Exercise> catalog) {
    for (final ex in catalog) {
      if (ex.matchesName(rawName)) return ex;
    }
    final norm = rawName.toLowerCase().replaceAll(RegExp(r'\([^)]*\)'), '').trim();
    for (final ex in catalog) {
      if (ex.matchesName(norm)) return ex;
    }
    return null;
  }

  static int _parseDurationMinutes(String raw) {
    if (raw.isEmpty) return 45;
    final hMatch = RegExp(r'(\d+)\s*h').firstMatch(raw);
    final mMatch = RegExp(r'(\d+)\s*m').firstMatch(raw);
    if (hMatch != null || mMatch != null) {
      final h = int.tryParse(hMatch?.group(1) ?? '0') ?? 0;
      final m = int.tryParse(mMatch?.group(1) ?? '0') ?? 0;
      final total = h * 60 + m;
      if (total > 0) return total.clamp(1, 360);
    }
    final plain = int.tryParse(raw);
    if (plain != null && plain > 0) {
      return (plain > 360 ? plain ~/ 60 : plain).clamp(1, 360);
    }
    return 45;
  }

  static DateTime? _parseFlexibleDate(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return null;
    final direct = DateTime.tryParse(s);
    if (direct != null) return direct;

    // Formato típico de Hevy en inglés: "14 Nov 2026, 18:30"
    const months = {
      'jan': 1, 'ene': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4, 'abr': 4,
      'may': 5,
      'jun': 6,
      'jul': 7,
      'aug': 8, 'ago': 8,
      'sep': 9, 'sept': 9,
      'oct': 10,
      'nov': 11,
      'dec': 12, 'dic': 12,
    };
    final match = RegExp(
      r'^(\d{1,2})\s+([A-Za-z]{3,4})\s+(\d{4})(?:,?\s+(\d{1,2}):(\d{2}))?',
    ).firstMatch(s);
    if (match != null) {
      final day = int.tryParse(match.group(1)!) ?? 1;
      final mon = months[match.group(2)!.toLowerCase()];
      final year = int.tryParse(match.group(3)!) ?? 2026;
      final hour = int.tryParse(match.group(4) ?? '12') ?? 12;
      final min = int.tryParse(match.group(5) ?? '0') ?? 0;
      if (mon != null) {
        return DateTime(year, mon, day, hour, min);
      }
    }
    return null;
  }

  static List<List<String>> _parseCsvRows(
    String input, {
    String delimiter = ',',
  }) {
    final rows = <List<String>>[];
    var currentRow = <String>[];
    final currentCell = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < input.length; i++) {
      final ch = input[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < input.length && input[i + 1] == '"') {
            currentCell.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          currentCell.write(ch);
        }
      } else {
        if (ch == '"') {
          inQuotes = true;
        } else if (ch == delimiter) {
          currentRow.add(currentCell.toString());
          currentCell.clear();
        } else if (ch == '\n' || ch == '\r') {
          if (ch == '\r' && i + 1 < input.length && input[i + 1] == '\n') {
            i++;
          }
          currentRow.add(currentCell.toString());
          currentCell.clear();
          if (currentRow.any((c) => c.trim().isNotEmpty)) {
            rows.add(currentRow);
          }
          currentRow = <String>[];
        } else {
          currentCell.write(ch);
        }
      }
    }
    if (currentCell.isNotEmpty || currentRow.isNotEmpty) {
      currentRow.add(currentCell.toString());
      if (currentRow.any((c) => c.trim().isNotEmpty)) {
        rows.add(currentRow);
      }
    }
    return rows;
  }
}

class _DraftWorkout {
  final String name;
  final DateTime startedAt;
  final DateTime completedAt;
  final int durationMinutes;
  final Map<String, _DraftExercise> exercises = {};

  _DraftWorkout({
    required this.name,
    required this.startedAt,
    required this.completedAt,
    required this.durationMinutes,
  });
}

class _DraftExercise {
  final String exerciseId;
  final String exerciseName;
  final String? imageUrl;
  final int orderIndex;
  final String? notes;
  final List<WorkoutSet> sets = [];

  _DraftExercise({
    required this.exerciseId,
    required this.exerciseName,
    this.imageUrl,
    required this.orderIndex,
    this.notes,
  });
}
