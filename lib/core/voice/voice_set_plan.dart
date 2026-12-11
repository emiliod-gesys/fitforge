import '../../models/workout.dart';

class VoicePlannedLoad {
  const VoicePlannedLoad({this.weightKg, required this.reps, this.rir});

  final double? weightKg;
  final int reps;
  final int? rir;
}

class VoiceSetPlanResult {
  const VoiceSetPlanResult({
    required this.logged,
    this.renumbered = const [],
  });

  /// Series que la persona pidió anotar o agregar.
  final List<WorkoutSet> logged;

  /// Series que ya estaban y solo cambian de número.
  final List<WorkoutSet> renumbered;

  /// Primero las que bajan de puesto, para no pisar el número de arriba.
  List<WorkoutSet> get saves {
    final shifted = [...renumbered]
      ..sort((a, b) => b.setNumber.compareTo(a.setNumber));
    return [...shifted, ...logged];
  }
}

/// Llena las series abiertas de ese tipo. Las de aproximación quedan arriba
/// de las demás; el resto se crea al final.
abstract final class VoiceSetPlan {
  static VoiceSetPlanResult apply({
    required List<WorkoutSet> existing,
    required WorkoutSetType type,
    required List<VoicePlannedLoad> spoken,
  }) {
    if (spoken.isEmpty) return const VoiceSetPlanResult(logged: []);
    final sorted = [...existing]..sort((a, b) => a.setNumber.compareTo(b.setNumber));
    if (type == WorkoutSetType.warmup) {
      return _warmups(sorted, spoken, completed: true, fillOpen: true);
    }
    return VoiceSetPlanResult(logged: _append(sorted, type, spoken));
  }

  /// Series de aproximación vacías, siempre por encima de las que ya hay.
  static VoiceSetPlanResult addBlankWarmups({
    required List<WorkoutSet> existing,
    required int count,
  }) {
    if (count <= 0) return const VoiceSetPlanResult(logged: []);
    final sorted = [...existing]..sort((a, b) => a.setNumber.compareTo(b.setNumber));
    return _warmups(
      sorted,
      [for (var i = 0; i < count; i++) const VoicePlannedLoad(reps: 0)],
      completed: false,
      fillOpen: false,
    );
  }

  static VoiceSetPlanResult _warmups(
    List<WorkoutSet> sorted,
    List<VoicePlannedLoad> spoken, {
    required bool completed,
    required bool fillOpen,
  }) {
    final warmups = [
      for (final set in sorted)
        if (set.setType == WorkoutSetType.warmup) set,
    ];
    final rest = [
      for (final set in sorted)
        if (set.setType != WorkoutSetType.warmup) set,
    ];
    final open = fillOpen
        ? [
            for (final set in warmups)
              if (!set.completed && !set.isCardio) set,
          ]
        : const <WorkoutSet>[];

    final replacements = <String, WorkoutSet>{};
    final created = <WorkoutSet>[];
    for (var i = 0; i < spoken.length; i++) {
      final load = spoken[i];
      if (i < open.length) {
        replacements[open[i].id] = _fill(open[i], load, completed: completed);
        continue;
      }
      created.add(
        WorkoutSet(
          id: '',
          setNumber: 0,
          weight: load.weightKg,
          reps: load.reps,
          rir: load.rir,
          completed: completed,
          setType: WorkoutSetType.warmup,
        ),
      );
    }

    final ordered = <WorkoutSet>[
      for (final set in warmups) replacements[set.id] ?? set,
      ...created,
      ...rest,
    ];
    final logged = <WorkoutSet>[];
    final renumbered = <WorkoutSet>[];
    for (var i = 0; i < ordered.length; i++) {
      final set = ordered[i];
      final number = i + 1;
      final placed = set.setNumber == number ? set : set.copyWith(setNumber: number);
      if (set.id.isEmpty || replacements.containsKey(set.id)) {
        logged.add(placed);
      } else if (number != set.setNumber) {
        renumbered.add(placed);
      }
    }
    return VoiceSetPlanResult(logged: logged, renumbered: renumbered);
  }

  static List<WorkoutSet> _append(
    List<WorkoutSet> sorted,
    WorkoutSetType type,
    List<VoicePlannedLoad> spoken,
  ) {
    final open = [
      for (final set in sorted)
        if (set.setType == type && !set.completed && !set.isCardio) set,
    ];
    var nextNumber = sorted.isEmpty ? 1 : sorted.last.setNumber + 1;
    final planned = <WorkoutSet>[];
    for (var i = 0; i < spoken.length; i++) {
      final load = spoken[i];
      if (i < open.length) {
        planned.add(_fill(open[i], load, completed: true));
        continue;
      }
      planned.add(
        WorkoutSet(
          id: '',
          setNumber: nextNumber,
          weight: load.weightKg,
          reps: load.reps,
          rir: load.rir,
          completed: true,
          setType: type,
        ),
      );
      nextNumber++;
    }
    return planned;
  }

  static WorkoutSet _fill(
    WorkoutSet set,
    VoicePlannedLoad load, {
    required bool completed,
  }) {
    var filled = set.copyWith(reps: load.reps, completed: completed, setType: set.setType);
    if (load.weightKg != null) {
      filled = filled.copyWith(weight: load.weightKg);
    }
    if (load.rir != null) {
      filled = filled.copyWith(rir: load.rir);
    }
    return filled;
  }
}
