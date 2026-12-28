import 'package:fitforge/core/workout/routine_group_layout.dart';

import 'package:fitforge/models/routine.dart';
import 'package:fitforge/models/routine_group.dart';
import 'package:flutter_test/flutter_test.dart';

Routine _routine({
  required String id,
  String? groupId,
  bool favorite = false,
  bool hyrox = false,
}) {
  return Routine(
    id: id,
    userId: 'u1',
    name: id,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 2),
    isFavorite: favorite,
    isHyroxSystem: hyrox,
    groupId: groupId,
  );
}

void main() {
  test('without groups every library routine stays in one ungrouped section', () {
    final layout = layoutRoutineList(
      routines: [
        _routine(id: 'push'),
        _routine(id: 'hyrox', hyrox: true),
      ],
      groups: const [],
    );

    expect(layout.system.map((r) => r.id), ['hyrox']);
    expect(layout.sections, hasLength(1));
    expect(layout.sections.single.ungrouped, isTrue);
    expect(layout.sections.single.routines.map((r) => r.id), ['push']);
  });

  test('groups keep empty folders and leftover routines ungrouped', () {
    final groups = [
      RoutineGroup(
        id: 'g1',
        userId: 'u1',
        name: 'Piernas',
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
      ),
      RoutineGroup(
        id: 'g2',
        userId: 'u1',
        name: 'Torso',
        sortOrder: 1,
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
      ),
    ];

    final layout = layoutRoutineList(
      routines: [
        _routine(id: 'legs', groupId: 'g1'),
        _routine(id: 'arms'),
        _routine(id: 'orphan', groupId: 'missing'),
      ],
      groups: groups,
    );

    expect(layout.sections.map((s) => s.group?.name ?? 'none'), [
      'Piernas',
      'Torso',
      'none',
    ]);
    expect(layout.sections[0].routines.map((r) => r.id), ['legs']);
    expect(layout.sections[1].routines, isEmpty);
    expect(layout.sections[2].routines.map((r) => r.id), ['arms', 'orphan']);
  });

  test('weekly plan group names skip ones already taken', () {
    expect(nextAvailableGroupName('Plan semanal', const []), 'Plan semanal');
    expect(
      nextAvailableGroupName('Plan semanal', const ['Plan semanal']),
      'Plan semanal 2',
    );
    expect(
      nextAvailableGroupName(
        'Plan semanal',
        const ['Plan semanal', 'Plan semanal 2'],
      ),
      'Plan semanal 3',
    );
  });
}
