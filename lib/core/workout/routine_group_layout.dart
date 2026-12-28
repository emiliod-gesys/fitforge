import '../../models/routine.dart';
import '../../models/routine_group.dart';

class RoutineListSection {
  final RoutineGroup? group;
  final List<Routine> routines;
  final bool ungrouped;

  const RoutineListSection({
    this.group,
    required this.routines,
    this.ungrouped = false,
  });
}

int compareRoutinesForList(Routine a, Routine b) {
  final aSystem = a.isHyroxSystem || a.isRunnerSystem;
  final bSystem = b.isHyroxSystem || b.isRunnerSystem;
  if (aSystem != bSystem) return aSystem ? -1 : 1;
  if (a.isHyroxSystem && b.isHyroxSystem) {
    final ao = a.hyroxLevel?.index ?? 0;
    final bo = b.hyroxLevel?.index ?? 0;
    return ao.compareTo(bo);
  }
  if (a.isRunnerSystem && b.isRunnerSystem) {
    final ao = a.runnerType?.index ?? 0;
    final bo = b.runnerType?.index ?? 0;
    return ao.compareTo(bo);
  }
  if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
  return b.updatedAt.compareTo(a.updatedAt);
}

/// Separa las rutinas de sistema y arma las secciones de grupos.
({List<Routine> system, List<RoutineListSection> sections}) layoutRoutineList({
  required List<Routine> routines,
  required List<RoutineGroup> groups,
}) {
  final sorted = [...routines]..sort(compareRoutinesForList);
  final system = sorted
      .where((routine) => routine.isHyroxSystem || routine.isRunnerSystem)
      .toList();
  final library = sorted
      .where((routine) => !routine.isHyroxSystem && !routine.isRunnerSystem)
      .toList();

  if (groups.isEmpty) {
    return (
      system: system,
      sections: [
        RoutineListSection(routines: library, ungrouped: true),
      ],
    );
  }

  final orderedGroups = [...groups]
    ..sort((a, b) {
      final order = a.sortOrder.compareTo(b.sortOrder);
      if (order != 0) return order;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
  final knownIds = orderedGroups.map((group) => group.id).toSet();
  final sections = <RoutineListSection>[
    for (final group in orderedGroups)
      RoutineListSection(
        group: group,
        routines: library.where((routine) => routine.groupId == group.id).toList(),
      ),
    RoutineListSection(
      ungrouped: true,
      routines: library
          .where(
            (routine) =>
                routine.groupId == null || !knownIds.contains(routine.groupId),
          )
          .toList(),
    ),
  ];
  return (system: system, sections: sections);
}

/// Nombre libre para un grupo: "Plan semanal", luego "Plan semanal 2", etc.
String nextAvailableGroupName(String base, Iterable<String> existing) {
  final clean = base.trim();
  final taken = existing.map((name) => name.trim().toLowerCase()).toSet();
  if (!taken.contains(clean.toLowerCase())) return clean;
  var index = 2;
  while (taken.contains('$clean $index'.toLowerCase())) {
    index++;
  }
  return '$clean $index';
}
