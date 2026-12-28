import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/subscription/routine_limit_gate.dart';
import '../../core/subscription/subscription_features.dart';
import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/workout/routine_group_layout.dart';
import '../../core/workout/training_plan.dart';
import '../../core/workout/training_plan_builder.dart';
import '../../l10n/l10n_extensions.dart';
import '../../models/routine.dart';
import '../../models/routine_group.dart';
import '../../providers/app_providers.dart';
import '../../widgets/fitforge_app_bar.dart';
import '../../widgets/routine_group_actions.dart';
import '../../widgets/training_plan/routine_cleanup_dialog.dart';
import '../../widgets/training_plan/training_plan_pickers.dart';

/// Arma un plan semanal desde Rutinas: días, prioridad, equipo y vista previa.
class TrainingPlanScreen extends ConsumerStatefulWidget {
  const TrainingPlanScreen({super.key});

  @override
  ConsumerState<TrainingPlanScreen> createState() => _TrainingPlanScreenState();
}

class _TrainingPlanScreenState extends ConsumerState<TrainingPlanScreen> {
  static const _pageCount = 5;

  final _pageController = PageController();
  final _store = TrainingPlanSetupStore();
  final _groupNameController = TextEditingController();
  int _page = 0;
  int? _days;
  TrainingFocus? _focus;
  TrainingEquipment? _equipment;
  Set<GymKit> _kits = {};
  SessionLength? _length;
  PlanCardio? _cardio;
  List<Routine> _plan = const [];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadLast());
  }

  @override
  void dispose() {
    _pageController.dispose();
    _groupNameController.dispose();
    super.dispose();
  }

  Future<void> _loadLast() async {
    final last = await _store.load();
    if (last == null || !mounted) return;
    setState(() {
      _days ??= last.daysPerWeek;
      _focus ??= last.focus;
      _equipment ??= last.equipment;
      if (_kits.isEmpty) _kits = {...last.customKits};
      _length ??= SessionLength.fromMinutes(last.minutesPerDay);
      _cardio ??= last.cardio;
    });
  }

  TrainingPlanSetup get _setup => TrainingPlanSetup(
        daysPerWeek: _days ?? TrainingPlanSetup.defaults.daysPerWeek,
        focus: _focus ?? TrainingPlanSetup.defaults.focus,
        equipment: _equipment ?? TrainingPlanSetup.defaults.equipment,
        customKits: _kits,
        minutesPerDay: _length?.minutes,
        cardio: _cardio,
      );

  Future<void> _goTo(int page) async {
    await _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _next() async {
    final l10n = context.l10n;
    switch (_page) {
      case 0:
        if (_days == null) return _toast(l10n.trainingPlanSelectDays);
        await _goTo(1);
      case 1:
        if (_focus == null) return _toast(l10n.trainingPlanSelectFocus);
        await _goTo(2);
      case 2:
        if (_equipment == null) return _toast(l10n.trainingPlanSelectEquipment);
        await _goTo(3);
      case 3:
        if (_length == null) return _toast(l10n.trainingPlanSelectSession);
        if (_cardio == null) return _toast(l10n.trainingPlanSelectCardio);
        await _generate();
      default:
        await _save();
    }
  }

  Future<void> _generate() async {
    setState(() => _busy = true);
    try {
      await ref.read(exercisesProvider.future);
      final catalog = await ref.read(exerciseServiceProvider).fetchCompleteCatalog();
      final profile = ref.read(profileProvider).valueOrNull;
      final plan = TrainingPlanBuilder.build(
        setup: _setup,
        catalog: catalog,
        languageCode: ref.read(preferredLanguageProvider),
        fitnessGoal: profile?.fitnessGoal,
        experienceLevel: profile?.experienceLevel,
      );
      if (!mounted) return;
      if (plan.isEmpty) return _toast(context.l10n.trainingPlanEmpty);
      await _suggestGroupName();
      if (!mounted) return;
      setState(() => _plan = plan);
      await _goTo(4);
    } catch (e) {
      if (mounted) _toast(context.l10n.errorGeneric('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _suggestGroupName() async {
    if (_groupNameController.text.trim().isNotEmpty) return;
    final profile = await ref.read(profileProvider.future);
    if (!(profile?.canUseRoutineGroups ?? false)) return;
    final groups = await ref.read(routineGroupsProvider.future);
    if (!mounted) return;
    _groupNameController.text = nextAvailableGroupName(
      context.l10n.trainingPlanGroupName,
      groups.map((group) => group.name),
    );
  }

  Future<void> _save() async {
    if (_busy || _plan.isEmpty) return;
    final l10n = context.l10n;
    final profile = await ref.read(profileProvider.future);
    final canGroup = profile?.canUseRoutineGroups ?? false;
    final groupName = _groupNameController.text.trim();
    if (canGroup && groupName.isEmpty) {
      return _toast(l10n.routineGroupNameRequired);
    }
    if (canGroup) {
      try {
        final existing = await ref.read(routineServiceProvider).getRoutineGroups();
        final taken = existing.any(
          (group) => group.name.trim().toLowerCase() == groupName.toLowerCase(),
        );
        if (taken) return _toast(l10n.routineGroupDuplicateName);
      } catch (e) {
        if (mounted) _toast(l10n.errorGeneric('$e'));
        return;
      }
    }
    if (!mounted) return;
    setState(() => _busy = true);
    RoutineGroup? createdGroup;
    try {
      ref.invalidate(routinesProvider);
      final hasRoom = await RoutineCleanupDialog.ensureRoom(
        context,
        ref,
        incoming: _plan.length,
      );
      if (!hasRoom || !mounted) return;
      final service = ref.read(routineServiceProvider);
      if (canGroup) {
        createdGroup = await service.createRoutineGroup(groupName);
      }
      // Al revés para que el día 1 quede arriba en la lista.
      for (final routine in _plan.reversed) {
        await service.createRoutine(
          createdGroup == null
              ? routine
              : routine.copyWith(groupId: createdGroup.id),
        );
      }
      unawaited(_store.save(_setup));
      ref.invalidate(routinesProvider);
      ref.invalidate(routineGroupsProvider);
      ref.invalidate(routineLimitStatusProvider);
      if (!mounted) return;
      _toast(l10n.trainingPlanSaved(_plan.length));
      context.go('/?tab=routines');
    } catch (e) {
      if (createdGroup != null) {
        try {
          await ref
              .read(routineServiceProvider)
              .deleteRoutineGroupsIfEmpty([createdGroup.id]);
        } catch (_) {}
      }
      ref.invalidate(routinesProvider);
      ref.invalidate(routineGroupsProvider);
      ref.invalidate(routineLimitStatusProvider);
      if (mounted) {
        final text = '$e';
        if (text.contains('routine_groups_user_name_uidx') ||
            text.contains('duplicate key') ||
            text.contains('routine_group_limit') ||
            text.contains('routine_groups_require_plan')) {
          showRoutineGroupError(context, e);
        } else {
          showRoutineSaveErrorSnackBar(context, e, profile: ref.read(profileProvider).valueOrNull);
        }
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = context.accentColor;
    final lang = ref.watch(preferredLanguageProvider);
    final profile = ref.watch(profileProvider).valueOrNull;
    final beginner = (profile?.experienceLevel ?? '').toLowerCase().contains('principiante');

    final primaryLabel = switch (_page) {
      3 => l10n.trainingPlanSeePlan,
      4 => l10n.trainingPlanSave(_plan.length),
      _ => l10n.onboardingNext,
    };

    return Scaffold(
      appBar: FitForgeAppBar(title: l10n.trainingPlanTitle),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: (_page + 1) / _pageCount,
                backgroundColor: AppColors.border.withValues(alpha: 0.45),
                color: accent,
                minHeight: 5,
              ),
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (page) => setState(() => _page = page),
              children: [
                _Step(
                  title: l10n.trainingDaysTitle,
                  subtitle: l10n.trainingDaysSubtitle,
                  child: TrainingDaysPicker(
                    l10n: l10n,
                    accent: accent,
                    days: _days,
                    recommended: beginner ? 3 : 4,
                    onChanged: (days) => setState(() => _days = days),
                  ),
                ),
                _Step(
                  title: l10n.trainingFocusTitle,
                  subtitle: l10n.trainingFocusSubtitle,
                  child: TrainingFocusPicker(
                    l10n: l10n,
                    accent: accent,
                    languageCode: lang,
                    focus: _focus,
                    gender: profile?.gender,
                    onChanged: (focus) => setState(() => _focus = focus),
                  ),
                ),
                _Step(
                  title: l10n.trainingEquipmentTitle,
                  subtitle: l10n.trainingEquipmentSubtitle,
                  child: TrainingEquipmentPicker(
                    l10n: l10n,
                    accent: accent,
                    languageCode: lang,
                    equipment: _equipment,
                    customKits: _kits,
                    onChanged: (equipment) => setState(() => _equipment = equipment),
                    onKitsChanged: (kits) => setState(() => _kits = kits),
                  ),
                ),
                _Step(
                  title: l10n.trainingSessionTitle,
                  subtitle: l10n.trainingSessionSubtitle,
                  child: TrainingSessionPicker(
                    l10n: l10n,
                    accent: accent,
                    languageCode: lang,
                    length: _length,
                    cardio: _cardio,
                    onLength: (length) => setState(() => _length = length),
                    onCardio: (cardio) => setState(() => _cardio = cardio),
                  ),
                ),
                _Step(
                  title: l10n.trainingPlanPreviewTitle(_plan.length),
                  subtitle: l10n.trainingPlanPreviewSubtitle,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (profile?.canUseRoutineGroups ?? false) ...[
                        TextField(
                          controller: _groupNameController,
                          maxLength: 40,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            labelText: l10n.trainingPlanGroupNameLabel,
                            helperText: l10n.trainingPlanGroupNameHint,
                            helperMaxLines: 2,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      for (final routine in _plan) _PlanDayCard(routine: routine, accent: accent),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Row(
                children: [
                  if (_page > 0)
                    TextButton(
                      onPressed: _busy ? null : () => _goTo(_page - 1),
                      child: Text(l10n.onboardingBack),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _busy ? null : _next,
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(148, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _busy
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(primaryLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _Step({required this.title, required this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
        ),
        const SizedBox(height: 8),
        Text(subtitle, style: const TextStyle(color: AppColors.textMuted, height: 1.45)),
        const SizedBox(height: 20),
        child,
      ],
    );
  }
}

String _doseLabel(RoutineExercise exercise) {
  final warmups = exercise.targetSetDetails.where((set) => set.isWarmup).length;
  final working = exercise.targetSets - warmups;
  if (warmups <= 0) return '${exercise.targetSets} × ${exercise.targetReps}';
  return '$warmups W + $working × ${exercise.targetReps}';
}

class _PlanDayCard extends StatelessWidget {
  final Routine routine;
  final Color accent;

  const _PlanDayCard({required this.routine, required this.accent});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              routine.name,
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: accent),
            ),
            const SizedBox(height: 4),
            Text(
              routine.targetMuscles.join(' · '),
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 10),
            for (final exercise in routine.exercises)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 108,
                      child: Text(
                        exercise.targetDurationSeconds != null
                            ? l10n.minSuffix(exercise.targetDurationSeconds! ~/ 60)
                            : _doseLabel(exercise),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(exercise.exerciseName, style: const TextStyle(fontSize: 13)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
