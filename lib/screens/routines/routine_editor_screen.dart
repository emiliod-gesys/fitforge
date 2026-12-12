import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../core/subscription/routine_limit_gate.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/exercise_load.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_accent.dart';
import '../../core/utils/superset_groups.dart';
import '../../core/utils/unit_converter.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n_extensions.dart';
import '../../models/exercise.dart';
import '../../models/routine.dart';
import '../../models/workout.dart';
import '../../providers/app_providers.dart';
import '../../providers/onboarding_progress_provider.dart';
import '../../providers/tutorial_controller.dart';
import '../../core/tutorials/tutorial_catalog.dart';
import '../../core/tutorials/tutorial_targets.dart';
import '../../widgets/exercise_picker_sheet.dart';
import '../../widgets/similar_exercise_picker_sheet.dart';
import '../../widgets/fitforge_app_bar.dart';
import '../../widgets/exercise_thumbnail.dart';
import '../../widgets/fitforge_loading_indicator.dart';
import '../../widgets/localized_exercise_name.dart';
import '../../widgets/routine_exercise_target_fields.dart';
import '../../widgets/rest_time_selector.dart';
import '../../widgets/superset_rounds_sheet.dart';

class RoutineEditorScreen extends ConsumerStatefulWidget {
  final String? routineId;
  final String? studentId;
  final bool onboardingMode;
  final Routine? draft;

  const RoutineEditorScreen({
    super.key,
    this.routineId,
    this.studentId,
    this.onboardingMode = false,
    this.draft,
  });

  bool get isStudentRoutine => studentId != null && studentId!.isNotEmpty;

  @override
  ConsumerState<RoutineEditorScreen> createState() => _RoutineEditorScreenState();
}

class _RoutineEditorScreenState extends ConsumerState<RoutineEditorScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final List<RoutineExercise> _exercises = [];
  final List<String> _targetMuscles = [];
  bool _loading = true;
  bool _saving = false;
  bool _seededTutorialExercises = false;

  @override
  void initState() {
    super.initState();
    if (widget.routineId != null) {
      _loadRoutine();
    } else {
      final draft = widget.draft;
      if (draft != null) {
        _nameController.text = draft.name;
        _descController.text = draft.description ?? '';
        final sorted = [...draft.exercises]
          ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
        _exercises.addAll(sorted);
        _targetMuscles.addAll(draft.targetMuscles);
      }
      _loading = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _seedTutorialExercisesIfNeeded();
      });
    }
  }

  Future<void> _loadRoutine() async {
    Routine? routine;
    if (widget.isStudentRoutine) {
      routine = await ref.read(routineServiceProvider).getRoutineById(
            widget.routineId!,
            forStudentId: widget.studentId,
          );
    } else {
      final routines = await ref.read(routinesProvider.future);
      for (final r in routines) {
        if (r.id == widget.routineId) {
          routine = r;
          break;
        }
      }
    }
    if (routine != null) {
      _nameController.text = routine.name;
      _descController.text = routine.description ?? '';
      final sorted = [...routine.exercises]..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
      _exercises.addAll(sorted);
      _targetMuscles.addAll(routine.targetMuscles);
    }
    setState(() => _loading = false);
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty || _saving) return;
    setState(() => _saving = true);

    _normalizeOrderIndices();

    final exercises = _exercises.map((e) => e.withSyncedLegacyFields()).toList();

    final routine = Routine(
      id: widget.routineId ?? '',
      userId: widget.studentId ?? '',
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      targetMuscles: _targetMuscles,
      exercises: exercises,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      final service = ref.read(routineServiceProvider);
      if (widget.routineId != null) {
        await service.updateRoutine(
          routine.copyWithId(widget.routineId!),
          forStudentId: widget.isStudentRoutine ? widget.studentId : null,
        );
      } else if (widget.isStudentRoutine) {
        await service.createRoutine(routine, forUserId: widget.studentId);
      } else {
        await service.createRoutine(routine);
      }

      if (widget.isStudentRoutine) {
        ref.invalidate(studentRoutinesProvider(widget.studentId!));
      } else {
        ref.invalidate(routinesProvider);
        ref.invalidate(routineLimitStatusProvider);
      }

      if (!mounted) return;
      if (widget.onboardingMode) {
        ref.read(onboardingProgressProvider.notifier).markRoutineCompleted();
        context.pop(true);
      } else {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        showRoutineSaveErrorSnackBar(
          context,
          e,
          profile: ref.read(profileProvider).valueOrNull,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _seedTutorialExercisesIfNeeded() {
    if (!mounted || _seededTutorialExercises || widget.routineId != null) return;
    if (widget.draft != null) return;
    if (_exercises.isNotEmpty) return;
    final tutorial = ref.read(tutorialControllerProvider);
    if (tutorial.activeTourId != TutorialCatalog.supersets) return;

    final catalog = ref.read(exercisesProvider).valueOrNull ?? const <Exercise>[];
    final picks = catalog.where((exercise) => !exercise.isCardio).take(2).toList();
    setState(() {
      _seededTutorialExercises = true;
      if (picks.length >= 2) {
        _exercises.add(_tutorialDemoExercise(picks[0], 0, catalog));
        _exercises.add(_tutorialDemoExercise(picks[1], 1, catalog));
      } else {
        _exercises.add(_tutorialFallbackExercise('tutorial-demo-a', 'Bench press', 0));
        _exercises.add(_tutorialFallbackExercise('tutorial-demo-b', 'Barbell row', 1));
      }
      _normalizeOrderIndices();
    });
  }

  RoutineExercise _tutorialDemoExercise(
    Exercise exercise,
    int orderIndex,
    Iterable<Exercise> catalog,
  ) {
    final defaultSets = List.generate(
      AppConstants.defaultSets,
      (_) => const RoutineSetTarget(reps: AppConstants.defaultReps),
    );
    return RoutineExercise(
      id: const Uuid().v4(),
      exerciseId: exercise.id,
      exerciseName: exercise.name,
      orderIndex: orderIndex,
      imageUrl: exercise.isUserCustom ? null : exercise.imageUrl,
      loggingType: exercise.loggingType,
      targetSets: defaultSets.length,
      targetReps: AppConstants.defaultReps,
      targetSetDetails: defaultSets,
      perArmWeight: ExerciseLoad.resolvePerArmWeight(
        exerciseId: exercise.id,
        catalog: catalog,
        exerciseName: exercise.name,
      ),
    );
  }

  RoutineExercise _tutorialFallbackExercise(
    String exerciseId,
    String name,
    int orderIndex,
  ) {
    final defaultSets = List.generate(
      AppConstants.defaultSets,
      (_) => const RoutineSetTarget(reps: AppConstants.defaultReps),
    );
    return RoutineExercise(
      id: exerciseId,
      exerciseId: exerciseId,
      exerciseName: name,
      orderIndex: orderIndex,
      targetSets: defaultSets.length,
      targetReps: AppConstants.defaultReps,
      targetSetDetails: defaultSets,
    );
  }

  void _ensureTutorialSupersetJoined() {
    if (_exercises.length < 2) return;
    final blocks = SupersetGroups.routineBlocks(_exercises);
    if (blocks.isEmpty || blocks.first.length >= 2) return;
    if (!SupersetGroups.canJoinRoutineBlockWithNext(_exercises, 0)) return;
    _joinBlock(0);
  }

  Future<void> _addExercise() async {
    final exercises = await ref.read(exercisesProvider.future);
    if (!mounted) return;

    final selectedIds = _exercises.map((e) => e.exerciseId).toSet();

    final selected = await showModalBottomSheet<Exercise>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, __) => ExercisePickerSheet(
          exercises: exercises,
          selectedExerciseIds: selectedIds,
        ),
      ),
    );

    if (selected != null) {
      final alreadyAdded = _exercises.any((e) => e.exerciseId == selected.id);
      if (alreadyAdded) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.alreadyInRoutine(selected.name))),
          );
        }
        return;
      }

      setState(() {
        final defaultSets = List.generate(
          AppConstants.defaultSets,
          (_) => const RoutineSetTarget(reps: AppConstants.defaultReps),
        );
        _exercises.add(RoutineExercise(
          id: const Uuid().v4(),
          exerciseId: selected.id,
          exerciseName: selected.name,
          orderIndex: _exercises.length,
          imageUrl: selected.isUserCustom ? null : selected.imageUrl,
          loggingType: selected.loggingType,
          targetSets: defaultSets.length,
          targetReps: AppConstants.defaultReps,
          targetSetDetails: defaultSets,
          perArmWeight: ExerciseLoad.resolvePerArmWeight(
            exerciseId: selected.id,
            catalog: exercises,
            exerciseName: selected.name,
          ),
          targetDurationSeconds: selected.isCardio ? 1200 : null,
          targetDistanceMeters: selected.isCardio ? 3000 : null,
        ));
        _normalizeOrderIndices();
        for (final m in selected.muscles) {
          if (!_targetMuscles.contains(m)) _targetMuscles.add(m);
        }
      });
    }
  }

  void _normalizeOrderIndices() {
    final updated = SupersetGroups.reindexRoutine(_exercises);
    _exercises
      ..clear()
      ..addAll(updated);
  }

  void _reorderBlocks(int oldIndex, int newIndex) {
    if (oldIndex == newIndex) return;
    setState(() {
      final updated = SupersetGroups.reorderRoutineBlocks(_exercises, oldIndex, newIndex);
      _exercises
        ..clear()
        ..addAll(updated);
    });
  }

  void _removeExercise(String exerciseId) {
    setState(() {
      _exercises.removeWhere((e) => e.id == exerciseId);
      _normalizeOrderIndices();
    });
  }

  void _updateExercise(String exerciseId, RoutineExercise updated) {
    final index = _exercises.indexWhere((e) => e.id == exerciseId);
    if (index < 0) return;
    setState(() => _exercises[index] = updated);
  }

  Future<void> _swapExercise(RoutineExercise ex) async {
    final excludeIds = _exercises
        .where((other) => other.id != ex.id)
        .map((other) => other.exerciseId)
        .toSet();
    final picked = await SimilarExercisePickerSheet.show(
      context,
      current: WorkoutExercise(
        id: ex.id,
        exerciseId: ex.exerciseId,
        exerciseName: ex.exerciseName,
        imageUrl: ex.imageUrl,
        orderIndex: ex.orderIndex,
      ),
      excludeExerciseIds: excludeIds,
    );
    if (picked == null || !mounted) return;

    final catalog = ref.read(exercisesProvider).valueOrNull ?? const <Exercise>[];
    final keepSets = !picked.isCardio && !ex.isCardio;
    final details = keepSets
        ? ex.resolvedSetDetails
        : picked.isCardio
            ? const <RoutineSetTarget>[]
            : List.generate(
                AppConstants.defaultSets,
                (_) => const RoutineSetTarget(reps: AppConstants.defaultReps),
              );

    _updateExercise(
      ex.id,
      RoutineExercise(
        id: ex.id,
        exerciseId: picked.id,
        exerciseName: picked.name,
        orderIndex: ex.orderIndex,
        targetSets: details.isEmpty ? ex.targetSets : details.length,
        targetReps: details.isEmpty ? ex.targetReps : details.first.reps,
        targetWeight: details.isEmpty ? null : details.first.weight,
        restSeconds: ex.restSeconds,
        imageUrl: picked.isUserCustom ? null : picked.imageUrl,
        loggingType: picked.loggingType,
        targetDurationSeconds: picked.isCardio ? (ex.isCardio ? ex.targetDurationSeconds : 1200) : null,
        targetDistanceMeters: picked.isCardio ? (ex.isCardio ? ex.targetDistanceMeters : 3000) : null,
        targetInclinePercent: picked.isCardio ? ex.targetInclinePercent : null,
        targetSteps: picked.isCardio ? ex.targetSteps : null,
        perArmWeight: ExerciseLoad.resolvePerArmWeight(
          exerciseId: picked.id,
          catalog: catalog,
          exerciseName: picked.name,
        ),
        targetSetDetails: details,
        supersetGroupId: ex.supersetGroupId,
        supersetSlot: ex.supersetSlot,
      ),
    );
  }

  void _joinBlock(int blockIndex) {
    setState(() {
      final updated = SupersetGroups.joinRoutineBlockWithNext(
        _exercises,
        blockIndex,
        newGroupId: const Uuid().v4(),
      );
      _exercises
        ..clear()
        ..addAll(updated);
    });
  }

  void _leaveSuperset(String exerciseId) {
    setState(() {
      final updated = SupersetGroups.leaveRoutineSuperset(_exercises, exerciseId);
      _exercises
        ..clear()
        ..addAll(updated);
    });
  }

  void _setGroupRounds(String groupId, int rounds) {
    setState(() {
      final updated = SupersetGroups.setRoutineGroupRoundCount(
        _exercises,
        groupId,
        rounds,
      );
      _exercises
        ..clear()
        ..addAll(updated);
    });
  }

  Future<void> _pickGroupRounds(String groupId, int selected) async {
    final rounds = await SupersetRoundsSheet.show(
      context,
      selected: selected,
    );
    if (rounds == null || !mounted) return;
    _setGroupRounds(groupId, rounds);
  }

  void _moveSlot(String groupId, int oldSlotIndex, int newSlotIndex) {
    setState(() {
      final updated = SupersetGroups.reorderRoutineSlots(
        _exercises,
        groupId,
        oldSlotIndex,
        newSlotIndex,
      );
      _exercises
        ..clear()
        ..addAll(updated);
    });
  }

  Widget _buildBlock({
    required int blockIndex,
    required List<RoutineExercise> block,
    required String unitSystem,
    required Iterable<Exercise> catalog,
    required AppLocalizations l10n,
    required bool showDragHandle,
  }) {
    if (block.length < 2) {
      return _buildExerciseCard(
        key: ValueKey(block.first.id),
        joinTutorialKey:
            blockIndex == 0 ? TutorialTargets.routineJoinKey : null,
        dragIndex: blockIndex,
        ex: block.first,
        unitSystem: unitSystem,
        catalog: catalog,
        l10n: l10n,
        showDragHandle: showDragHandle,
        canJoin: SupersetGroups.canJoinRoutineBlockWithNext(_exercises, blockIndex),
        onJoin: () => _joinBlock(blockIndex),
      );
    }
    return _buildSupersetBlock(
      blockIndex: blockIndex,
      block: block,
      unitSystem: unitSystem,
      catalog: catalog,
      l10n: l10n,
      showDragHandle: showDragHandle,
    );
  }

  Widget _buildSupersetBlock({
    required int blockIndex,
    required List<RoutineExercise> block,
    required String unitSystem,
    required Iterable<Exercise> catalog,
    required AppLocalizations l10n,
    required bool showDragHandle,
  }) {
    final gid = block.first.supersetGroupId ?? block.first.id;
    final canJoin = SupersetGroups.canJoinRoutineBlockWithNext(_exercises, blockIndex);
    final rounds = block.first.resolvedSetDetails.length;
    return Card(
      key: ValueKey('superset-$gid'),
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: context.accentColor.withValues(alpha: 0.55)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (showDragHandle)
                  ReorderableDragStartListener(
                    index: blockIndex,
                    child: const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child: Icon(Icons.drag_handle, color: AppColors.textMuted),
                    ),
                  ),
                Chip(
                  key: TutorialTargets.routineSupersetKindKey,
                  visualDensity: VisualDensity.compact,
                  label: Text(l10n.groupedSetKind(block.length)),
                  side: BorderSide(color: context.accentColor.withValues(alpha: 0.4)),
                  backgroundColor: context.accentColor.withValues(alpha: 0.12),
                ),
                const Spacer(),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 8, 0),
              child: Row(
                children: [
                  ActionChip(
                    key: TutorialTargets.routineSupersetRoundsKey,
                    avatar: Icon(
                      Icons.repeat,
                      size: 16,
                      color: context.accentColor,
                    ),
                    label: Text(l10n.supersetRoundsCount(rounds <= 0 ? 1 : rounds)),
                    onPressed: () => _pickGroupRounds(gid, rounds <= 0 ? 3 : rounds),
                  ),
                  const Spacer(),
                  RestTimeSelector(
                    selectedSeconds: block.first.restSeconds,
                    onChanged: (seconds) {
                      setState(() {
                        final updated = SupersetGroups.setRoutineGroupRestSeconds(
                          _exercises,
                          gid,
                          seconds,
                        );
                        _exercises
                          ..clear()
                          ..addAll(updated);
                      });
                    },
                  ),
                ],
              ),
            ),
            for (var i = 0; i < block.length; i++) ...[
              if (i > 0) const Divider(height: 16),
              _buildGroupedMember(
                ex: block[i],
                slotIndex: i,
                memberCount: block.length,
                groupId: gid,
                unitSystem: unitSystem,
                catalog: catalog,
                l10n: l10n,
              ),
            ],
            if (canJoin)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _joinBlock(blockIndex),
                  icon: const Icon(Icons.link, size: 18),
                  label: Text(l10n.joinSuperset),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupedMember({
    required RoutineExercise ex,
    required int slotIndex,
    required int memberCount,
    required String groupId,
    required String unitSystem,
    required Iterable<Exercise> catalog,
    required AppLocalizations l10n,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: context.accentColor.withValues(alpha: 0.18),
                child: Text(
                  SupersetGroups.slotLetter(slotIndex + 1),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: context.accentColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ExerciseThumbnail(
                exerciseId: ex.exerciseId,
                exerciseName: ex.exerciseName,
                width: 44,
                height: 44,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: LocalizedExerciseName(
                    ex.exerciseName,
                    exerciseId: ex.exerciseId,
                  ),
                ),
              ),
              if (slotIndex > 0)
                IconButton(
                  tooltip: l10n.previous,
                  icon: const Icon(Icons.keyboard_arrow_up),
                  onPressed: () => _moveSlot(groupId, slotIndex, slotIndex - 1),
                ),
              if (slotIndex < memberCount - 1)
                IconButton(
                  tooltip: l10n.next,
                  icon: const Icon(Icons.keyboard_arrow_down),
                  onPressed: () => _moveSlot(groupId, slotIndex, slotIndex + 1),
                ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz, color: AppColors.textMuted),
                onSelected: (value) {
                  switch (value) {
                    case 'swap':
                      _swapExercise(ex);
                    case 'leave':
                      _leaveSuperset(ex.id);
                    case 'delete':
                      _removeExercise(ex.id);
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'swap',
                    child: Text(l10n.swapSimilar),
                  ),
                  PopupMenuItem(
                    value: 'leave',
                    child: Text(l10n.leaveGroupedSet(memberCount)),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(l10n.remove),
                  ),
                ],
              ),
            ],
          ),
          if (ex.isCardio) ...[
            const SizedBox(height: 4),
            Text(
              _exerciseSubtitle(ex, unitSystem, l10n),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
            ),
          ] else ...[
            const SizedBox(height: 8),
            RoutineExerciseTargetFields(
              key: ValueKey('${ex.id}-${ex.resolvedSetDetails.length}'),
              exercise: ex,
              unitSystem: unitSystem,
              catalog: catalog,
              onChanged: (updated) => _updateExercise(ex.id, updated),
            ),
          ],
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _swapExercise(ex),
              icon: const Icon(Icons.swap_horiz, size: 18),
              label: Text(l10n.swapSimilar),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseCard({
    Key? key,
    Key? joinTutorialKey,
    required int dragIndex,
    required RoutineExercise ex,
    required String unitSystem,
    required Iterable<Exercise> catalog,
    required AppLocalizations l10n,
    required bool showDragHandle,
    required bool canJoin,
    required VoidCallback onJoin,
  }) {
    return Card(
      key: key,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showDragHandle)
                  ReorderableDragStartListener(
                    index: dragIndex,
                    child: const Padding(
                      padding: EdgeInsets.only(right: 4, top: 12),
                      child: Icon(Icons.drag_handle, color: AppColors.textMuted),
                    ),
                  ),
                ExerciseThumbnail(
                  exerciseId: ex.exerciseId,
                  exerciseName: ex.exerciseName,
                  width: 48,
                  height: 48,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: LocalizedExerciseName(
                      ex.exerciseName,
                      exerciseId: ex.exerciseId,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _removeExercise(ex.id),
                ),
              ],
            ),
            if (ex.isCardio) ...[
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  _exerciseSubtitle(ex, unitSystem, l10n),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textMuted,
                      ),
                ),
              ),
            ] else ...[
              const SizedBox(height: 12),
              RoutineExerciseTargetFields(
                exercise: ex,
                unitSystem: unitSystem,
                catalog: catalog,
                onChanged: (updated) => _updateExercise(ex.id, updated),
              ),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _swapExercise(ex),
                icon: const Icon(Icons.swap_horiz, size: 18),
                label: Text(l10n.swapSimilar),
              ),
            ),
            if (canJoin)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: joinTutorialKey,
                  onPressed: onJoin,
                  icon: const Icon(Icons.link, size: 18),
                  label: Text(l10n.joinSuperset),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    ref.listen(tutorialControllerProvider, (prev, next) {
      if (next.activeTourId != TutorialCatalog.supersets) return;
      final id = next.activeStep?.targetId;
      if (id == TutorialTargets.routineSupersetKind ||
          id == TutorialTargets.routineSupersetRounds) {
        _ensureTutorialSupersetJoined();
      }
    });

    if (_loading) {
      return Scaffold(body: FitForgeLoadingScreen());
    }

    final String unitSystem;
    if (widget.isStudentRoutine && widget.studentId != null) {
      unitSystem = ref.watch(studentProfileProvider(widget.studentId!)).valueOrNull?.profile.unitSystem ??
          ref.watch(unitSystemProvider);
    } else {
      unitSystem = ref.watch(unitSystemProvider);
    }
    final blocks = SupersetGroups.routineBlocks(_exercises);
    final canReorder = blocks.length > 1;
    final catalog = ref.watch(exercisesProvider).valueOrNull ?? const <Exercise>[];

    return Scaffold(
      appBar: FitForgeAppBar(
        title: widget.isStudentRoutine
            ? (widget.routineId != null ? l10n.studentRoutineEdit : l10n.studentRoutineNew)
            : (widget.routineId != null ? l10n.edit : l10n.newRoutine),
        actions: [
          TextButton(
            key: TutorialTargets.routineSaveKey,
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l10n.save),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                TextField(
                  key: TutorialTargets.routineNameKey,
                  controller: _nameController,
                  decoration: InputDecoration(labelText: l10n.routineName),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _descController,
                  decoration: InputDecoration(labelText: l10n.description),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: AppConstants.muscleGroups.map((m) {
                    final selected = _targetMuscles.contains(m);
                    return FilterChip(
                      label: Text(l10n.muscleLabel(m)),
                      selected: selected,
                      onSelected: (v) {
                        setState(() {
                          if (v) {
                            _targetMuscles.add(m);
                          } else {
                            _targetMuscles.remove(m);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(l10n.exercisesSection(_exercises.length), style: Theme.of(context).textTheme.titleMedium),
                    TextButton.icon(
                      key: TutorialTargets.routineAddExerciseKey,
                      onPressed: _addExercise,
                      icon: const Icon(Icons.add),
                      label: Text(l10n.add),
                    ),
                  ],
                ),
                if (canReorder) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.reorderExercise,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                  ),
                ],
                const SizedBox(height: 8),
              ]),
            ),
          ),
          if (canReorder)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverReorderableList(
                itemCount: blocks.length,
                onReorderItem: _reorderBlocks,
                itemBuilder: (context, index) => _buildBlock(
                  blockIndex: index,
                  block: blocks[index],
                  unitSystem: unitSystem,
                  catalog: catalog,
                  l10n: l10n,
                  showDragHandle: true,
                ),
              ),
            )
          else if (_exercises.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _buildBlock(
                    blockIndex: index,
                    block: blocks[index],
                    unitSystem: unitSystem,
                    catalog: catalog,
                    l10n: l10n,
                    showDragHandle: false,
                  ),
                  childCount: blocks.length,
                ),
              ),
            ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
        ],
      ),
    );
  }

  String _exerciseSubtitle(RoutineExercise ex, String unitSystem, AppLocalizations l10n) {
    if (ex.isCardio) {
      return l10n.restPeriod(ex.restSeconds);
    }
    final details = ex.resolvedSetDetails;
    if (details.length == 1) {
      final weightPart = details.first.weight != null
          ? ' · ${UnitConverter.formatMass(details.first.weight, unitSystem)}'
          : '';
      return '${details.first.reps}$weightPart · ${l10n.restPeriod(ex.restSeconds)}';
    }
    final repsSummary = details.map((s) => s.isWarmup ? 'W' : '${s.reps}').join('/');
    final weightPart = details.every((s) => s.weight == details.first.weight) &&
            details.first.weight != null
        ? ' · ${UnitConverter.formatMass(details.first.weight, unitSystem)}'
        : '';
    return '${details.length}× ($repsSummary)$weightPart · ${l10n.restPeriod(ex.restSeconds)}';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }
}

extension on Routine {
  Routine copyWithId(String id) => Routine(
        id: id,
        userId: userId,
        name: name,
        description: description,
        targetMuscles: targetMuscles,
        exercises: exercises,
        createdAt: createdAt,
        updatedAt: updatedAt,
        isAiGenerated: isAiGenerated,
      );
}
