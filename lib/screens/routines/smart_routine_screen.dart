import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/subscription/plan_upgrade.dart';
import '../../core/subscription/routine_limit_gate.dart';
import '../../core/subscription/subscription_features.dart';
import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/workout/gym_equipment_profile.dart';
import '../../core/workout/smart_routine_builder.dart';
import '../../core/workout/smart_routine_catalog.dart';
import '../../core/tutorials/tutorial_targets.dart';
import '../../l10n/l10n_extensions.dart';
import '../../models/routine.dart';
import '../../models/workout.dart';
import '../../providers/app_providers.dart';
import '../../widgets/fitforge_app_bar.dart';

class SmartRoutineScreen extends ConsumerStatefulWidget {
  /// When set, the caller shows the preview. Otherwise the routine is popped.
  final Future<void> Function(Routine routine)? onBuilt;

  const SmartRoutineScreen({super.key, this.onBuilt});

  @override
  ConsumerState<SmartRoutineScreen> createState() => _SmartRoutineScreenState();
}

class _SmartRoutineScreenState extends ConsumerState<SmartRoutineScreen> {
  final Set<String> _selected = {};
  final _gymStore = GymEquipmentProfileStore();
  GymEquipmentPreset _equipmentPreset = GymEquipmentPreset.fullGym;
  bool _building = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadPreset());
  }

  Future<void> _loadPreset() async {
    final loaded = await _gymStore.loadActive();
    if (mounted) setState(() => _equipmentPreset = loaded);
  }

  Future<void> _generate() async {
    final l10n = context.l10n;
    if (_selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.smartRoutineNeedSelection)),
      );
      return;
    }
    if (_building) return;
    final profile = ref.read(profileProvider).valueOrNull;
    if (!(profile?.subscriptionTier.hasSmartRoutine ?? false)) {
      await PlanUpgrade.openPlan(context);
      return;
    }
    final canCreate = await ensureCanCreateRoutine(context, ref);
    if (!canCreate || !mounted) return;

    setState(() => _building = true);
    try {
      final lang = ref.read(preferredLanguageProvider);
      final fullCatalog = await ref.read(exercisesProvider.future);
      final filteredCatalog = fullCatalog
          .where((ex) => _equipmentPreset.allowsExercise(ex))
          .toList();
      final catalog = filteredCatalog.isNotEmpty ? filteredCatalog : fullCatalog;
      final workouts = await ref.read(workoutsProvider.future);
      final byId = {
        for (final target in SmartRoutineCatalog.targets) target.id: target,
      };
      final targets = [
        for (final id in _selected)
          if (byId[id] != null) byId[id]!,
      ];
      final routine = SmartRoutineBuilder.build(
        targets: targets,
        catalog: catalog,
        recent: _recentExercises(workouts),
        languageCode: lang,
        namePrefix: l10n.smartRoutine,
      );
      if (!mounted) return;
      if (routine.exercises.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.smartRoutineNoExercises)),
        );
        return;
      }
      final onBuilt = widget.onBuilt;
      if (onBuilt != null) {
        await onBuilt(routine);
      } else if (mounted) {
        Navigator.of(context).pop(routine);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorGeneric('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _building = false);
    }
  }

  List<RecentExerciseRef> _recentExercises(List<Workout> workouts) {
    final sorted = [...workouts]..sort((a, b) {
        final aDate = a.completedAt ?? a.startedAt;
        final bDate = b.completedAt ?? b.startedAt;
        return bDate.compareTo(aDate);
      });
    final seen = <String>{};
    final recent = <RecentExerciseRef>[];
    for (final workout in sorted) {
      if (workout.completedAt == null) continue;
      for (final exercise in workout.exercises) {
        if (!seen.add(exercise.exerciseId)) continue;
        recent.add(
          RecentExerciseRef(id: exercise.exerciseId, name: exercise.exerciseName),
        );
      }
    }
    return recent;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = ref.watch(preferredLanguageProvider);
    final groups = SmartRoutineCatalog.groupOrder(lang);

    return Scaffold(
      appBar: FitForgeAppBar(title: l10n.smartRoutine),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Text(
                  l10n.smartRoutineHint,
                  style: const TextStyle(color: AppColors.textMuted, height: 1.35),
                ),
                const SizedBox(height: 14),
                Text(
                  lang == 'en' ? 'Gym profile' : 'Equipo disponible',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final preset in GymEquipmentPreset.values)
                      ChoiceChip(
                        label: Text(preset.label(lang)),
                        selected: _equipmentPreset == preset,
                        onSelected: (_) {
                          setState(() => _equipmentPreset = preset);
                          unawaited(_gymStore.saveActive(preset));
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                for (var index = 0; index < groups.length; index++)
                  _MuscleGroup(
                    key: index == 0
                        ? TutorialTargets.smartRoutineMusclesKey
                        : null,
                    title: groups[index],
                    targets: SmartRoutineCatalog.inGroup(groups[index], lang),
                    languageCode: lang,
                    selected: _selected,
                    onToggle: (id, selected) {
                      setState(() {
                        if (selected) {
                          _selected.add(id);
                        } else {
                          _selected.remove(id);
                        }
                      });
                    },
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton(
                key: TutorialTargets.smartRoutineGenerateKey,
                onPressed: _building ? null : _generate,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  backgroundColor: context.accentColor,
                ),
                child: _building
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.smartRoutineGenerate),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MuscleGroup extends StatelessWidget {
  final String title;
  final List<SmartMuscleTarget> targets;
  final String languageCode;
  final Set<String> selected;
  final void Function(String id, bool selected) onToggle;

  const _MuscleGroup({
    super.key,
    required this.title,
    required this.targets,
    required this.languageCode,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final target in targets)
                FilterChip(
                  label: Text(target.label(languageCode)),
                  selected: selected.contains(target.id),
                  selectedColor: context.accentColor.withValues(alpha: 0.22),
                  checkmarkColor: context.accentColor,
                  onSelected: (value) => onToggle(target.id, value),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
