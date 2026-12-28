import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/workout/routine_group_layout.dart';
import '../../l10n/l10n_extensions.dart';
import '../../models/routine.dart';
import '../../models/routine_group.dart';
import '../../models/workout.dart';
import '../../providers/app_providers.dart';
import '../../screens/workouts/log_past_workout_screen.dart';
import '../../screens/workouts/workout_start_helper.dart';
import '../../widgets/fitforge_loading_indicator.dart';

bool _isGymRoutine(Routine routine) =>
    !routine.isHyroxSystem && !routine.isRunnerSystem;

Future<void> showRoutineStartChoices(
  BuildContext context,
  WidgetRef ref,
  Routine routine,
) async {
  if (routine.isRunnerSystem) {
    await startRunnerWorkoutFromRoutine(context, ref, routine);
    return;
  }
  if (routine.isHyroxSystem) {
    await startWorkoutFromRoutine(context, ref, routine);
    return;
  }

  final l10n = context.l10n;
  final parentContext = context;

  await showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  routine.name,
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.play_arrow_rounded, color: context.accentColor),
              title: Text(l10n.startWorkout),
              onTap: () async {
                Navigator.pop(ctx);
                if (!parentContext.mounted) return;
                await startWorkoutFromRoutine(parentContext, ref, routine);
              },
            ),
            ListTile(
              leading: Icon(Icons.history, color: context.accentColor),
              title: Text(l10n.logPastWorkout),
              subtitle: Text(l10n.logPastWorkoutSubtitle),
              onTap: () async {
                Navigator.pop(ctx);
                if (!parentContext.mounted) return;
                await openLogPastWorkout(
                  parentContext,
                  ref,
                  name: routine.name,
                  routineId: routine.id,
                  exercises: workoutExercisesFromRoutine(routine),
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}

Future<void> showTrainStartSheet(BuildContext context, WidgetRef ref) {
  final l10n = context.l10n;
  final parentContext = context;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.85;
      return Consumer(
        builder: (sheetContext, sheetRef, _) {
          final routinesAsync = sheetRef.watch(routinesProvider);
          final groupsAsync = sheetRef.watch(routineGroupsProvider);
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: Icon(Icons.history, color: parentContext.accentColor),
                      title: Text(l10n.logPastWorkout),
                      subtitle: Text(l10n.logPastWorkoutSubtitle),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        showLogPastStartSheet(parentContext, ref);
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.flash_on, color: parentContext.accentColor),
                      title: Text(l10n.freeWorkout),
                      onTap: () async {
                        Navigator.pop(sheetContext);
                        if (!parentContext.mounted) return;
                        await startWorkoutAndNavigate(
                          parentContext,
                          ref,
                          name: l10n.freeWorkout,
                        );
                      },
                    ),
                    const Divider(height: 1),
                    Flexible(
                      child: routinesAsync.when(
                        data: (routines) {
                          if (routines.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                l10n.noRoutines,
                                style: const TextStyle(color: AppColors.textMuted),
                              ),
                            );
                          }
                          if (groupsAsync.isLoading && !groupsAsync.hasValue) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 28),
                              child: Center(child: FitForgeLoadingIndicator(size: 48)),
                            );
                          }
                          return _GroupedRoutinePicker(
                            routines: routines,
                            groups: groupsAsync.valueOrNull ?? const <RoutineGroup>[],
                            onSelected: (routine) async {
                              Navigator.pop(sheetContext);
                              if (!parentContext.mounted) return;
                              await startWorkoutFromRoutine(parentContext, ref, routine);
                            },
                          );
                        },
                        loading: () => const Padding(
                          padding: EdgeInsets.symmetric(vertical: 28),
                          child: Center(child: FitForgeLoadingIndicator(size: 48)),
                        ),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

Future<void> showLogPastStartSheet(BuildContext context, WidgetRef ref) {
  final l10n = context.l10n;
  final parentContext = context;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.85;
      return Consumer(
        builder: (sheetContext, sheetRef, _) {
          final routinesAsync = sheetRef.watch(routinesProvider);
          final groupsAsync = sheetRef.watch(routineGroupsProvider);
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l10n.logPastWorkout,
                          style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ),
                    ListTile(
                      leading: Icon(Icons.flash_on, color: parentContext.accentColor),
                      title: Text(l10n.logPastFreeWorkout),
                      onTap: () async {
                        Navigator.pop(sheetContext);
                        if (!parentContext.mounted) return;
                        await openLogPastWorkout(
                          parentContext,
                          ref,
                          name: l10n.freeWorkout,
                          exercises: const [],
                        );
                      },
                    ),
                    const Divider(height: 1),
                    Flexible(
                      child: routinesAsync.when(
                        data: (routines) {
                          final gymRoutines = routines.where(_isGymRoutine).toList();
                          if (gymRoutines.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                l10n.logPastNoGymRoutines,
                                style: const TextStyle(color: AppColors.textMuted),
                              ),
                            );
                          }
                          if (groupsAsync.isLoading && !groupsAsync.hasValue) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 28),
                              child: Center(child: FitForgeLoadingIndicator(size: 48)),
                            );
                          }
                          return _GroupedRoutinePicker(
                            routines: gymRoutines,
                            groups: groupsAsync.valueOrNull ?? const <RoutineGroup>[],
                            onSelected: (routine) async {
                              Navigator.pop(sheetContext);
                              if (!parentContext.mounted) return;
                              await openLogPastWorkout(
                                parentContext,
                                ref,
                                name: routine.name,
                                routineId: routine.id,
                                exercises: workoutExercisesFromRoutine(routine),
                              );
                            },
                          );
                        },
                        loading: () => const Padding(
                          padding: EdgeInsets.symmetric(vertical: 28),
                          child: Center(child: FitForgeLoadingIndicator(size: 48)),
                        ),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

class _GroupedRoutinePicker extends StatelessWidget {
  const _GroupedRoutinePicker({
    required this.routines,
    required this.groups,
    required this.onSelected,
  });

  final List<Routine> routines;
  final List<RoutineGroup> groups;
  final Future<void> Function(Routine routine) onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final layout = layoutRoutineList(routines: routines, groups: groups);
    final children = <Widget>[
      for (final routine in layout.system)
        _RoutineStartTile(routine: routine, onSelected: onSelected),
    ];
    for (final section in layout.sections) {
      if (section.routines.isEmpty) continue;
      if (section.group != null || groups.isNotEmpty) {
        children.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              section.group?.name ?? l10n.routineGroupUngrouped,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
        );
      }
      for (final routine in section.routines) {
        children.add(_RoutineStartTile(routine: routine, onSelected: onSelected));
      }
    }
    return ListView(
      shrinkWrap: true,
      children: children,
    );
  }
}

class _RoutineStartTile extends StatelessWidget {
  const _RoutineStartTile({
    required this.routine,
    required this.onSelected,
  });

  final Routine routine;
  final Future<void> Function(Routine routine) onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListTile(
      leading: const Icon(Icons.list_alt),
      title: Text(routine.name),
      subtitle: Text(l10n.exercisesInRoutine(routine.exercises.length)),
      onTap: () => onSelected(routine),
    );
  }
}

Future<void> openLogPastWorkout(
  BuildContext context,
  WidgetRef ref, {
  required String name,
  String? routineId,
  required List<WorkoutExercise> exercises,
}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);

  final active = ref.read(activeWorkoutProvider).valueOrNull;
  if (active != null) {
    messenger?.showSnackBar(SnackBar(content: Text(l10n.logPastActiveWorkoutExists)));
    return;
  }

  try {
    final prepared = await FitForgeLoadingOverlay.run(
      context,
      message: l10n.loadingRoutines,
      task: () => ref.read(workoutServiceProvider).preparePastLogExercises(exercises),
    );
    if (!context.mounted) return;
    context.push(
      '/workout/log-past',
      extra: LogPastWorkoutArgs(
        name: name,
        routineId: routineId,
        exercises: prepared,
      ),
    );
  } catch (e) {
    messenger?.showSnackBar(SnackBar(content: Text(l10n.logPastSaveFailed('$e'))));
  }
}
