import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/runner/runner_standards.dart';
import '../../core/subscription/plan_upgrade.dart';
import '../../core/subscription/routine_limit_gate.dart';
import '../../core/subscription/subscription_features.dart';
import '../../core/workout/routine_group_layout.dart';
import '../../core/tutorials/tutorial_catalog.dart';
import '../../core/tutorials/tutorial_targets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n_extensions.dart';
import '../../models/profile.dart';
import '../../models/routine.dart';
import '../../models/routine_group.dart';
import '../../providers/app_providers.dart';
import '../../providers/tutorial_controller.dart';
import '../../services/routine_service.dart';
import '../../widgets/ai_routine_preview_card.dart';
import '../../widgets/edit_routine_dialog.dart';
import '../../widgets/ff/ff_empty_state.dart';
import '../../widgets/fitforge_loading_indicator.dart';
import '../../widgets/plan_limit_banner.dart';
import '../../widgets/routine_group_actions.dart';
import '../../widgets/routine_share_friend_sheet.dart';
import '../social/feed_composer_screen.dart';
import '../workouts/workout_start_helper.dart';
import '../../widgets/train/train_start_sheet.dart';
import 'smart_routine_screen.dart';
import '../../core/theme/app_accent.dart';

abstract final class RoutineListActions {
  static void showAiGenerator(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final musclesController = TextEditingController();
    var duration = 45;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(l10n.generateAiRoutineTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: musclesController,
                decoration: InputDecoration(labelText: l10n.targetMuscles),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: duration,
                decoration: InputDecoration(labelText: l10n.durationMin),
                items: [30, 45, 60, 90]
                    .map((d) => DropdownMenuItem(value: d, child: Text(l10n.minSuffix(d))))
                    .toList(),
                onChanged: (v) => setState(() => duration = v ?? 45),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                final muscleText = musclesController.text;
                final muscles = muscleText
                    .split(',')
                    .map((s) => s.trim())
                    .where((s) => s.isNotEmpty)
                    .toList();
                final profile = await ref.read(profileProvider.future);
                final workouts = await ref.read(workoutsProvider.future);
                final effectiveMuscles = muscles.isEmpty ? ['Pecho', 'Espalda'] : muscles;
                final routineLimit = await ref.read(routineLimitStatusProvider.future);
                final lang = ref.read(preferredLanguageProvider);
                final exerciseService = ref.read(exerciseServiceProvider);
                exerciseService.configure(language: lang);
                final catalog = await exerciseService.fetchAiCoachCatalog(
                  targetMuscles: effectiveMuscles,
                );
                final bodyMetrics = await ref.read(bodyMetricSnapshotsProvider.future);
                final weeklyStats = await ref.read(workoutWeeklyStatsProvider.future);
                final personalRecords = await ref.read(personalRecordsProvider.future);
                final routines = await ref.read(routinesProvider.future);
                final nutrition = await ref.read(coachNutritionServiceProvider).load(
                      profile: profile,
                      bodyMetrics: bodyMetrics,
                    );

                if (!context.mounted) return;

                final usageService = ref.read(coachUsageServiceProvider);
                final profileService = ref.read(profileServiceProvider);
                final canSend = await usageService.canSendMessage(profile, profileService);
                if (!canSend) {
                  if (!context.mounted) return;
                  final status =
                      await usageService.getStatus(profile, profileService);
                  if (!context.mounted) return;
                  PlanUpgrade.showLimitSnackBar(
                    context,
                    message: PlanUpgrade.coachMessage(
                      l10n,
                      profile?.subscriptionTier ?? SubscriptionTier.free,
                      status.limit ?? 0,
                    ),
                    canUpgrade: PlanUpgrade.canOfferStoreUpgrade(profile),
                  );
                  return;
                }

                try {
                  final routine = await FitForgeLoadingOverlay.run(
                    context,
                    message: l10n.generatingRoutine,
                    task: () => ref.read(aiCoachServiceProvider).generateRoutine(
                          targetMuscles: effectiveMuscles,
                          durationMinutes: duration,
                          profile: profile,
                          recentWorkouts: workouts,
                          catalog: catalog,
                          bodyMetrics: bodyMetrics,
                          weeklyStats: weeklyStats,
                          personalRecords: personalRecords,
                          routines: routines,
                          nutrition: nutrition,
                          userMessage: muscleText,
                          routineLimit: routineLimit,
                        ),
                  );

                  if (routine != null && context.mounted) {
                    await usageService.recordMessage();
                    ref.invalidate(coachUsageStatusProvider);
                    await showRoutinePreview(context, ref, routine);
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.errorGeneric('$e'))),
                    );
                  }
                }
              },
              child: Text(l10n.generate),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> openSmartRoutine(BuildContext context, WidgetRef ref) async {
    final profile = ref.read(profileProvider).valueOrNull;
    final allowed = profile?.subscriptionTier.hasSmartRoutine ?? false;
    if (!allowed) {
      await PlanUpgrade.openPlan(context);
      return;
    }

    if (!context.mounted) return;
    context.push('/routines/smart');
  }

  /// Returns true when the routine was saved.
  static Future<bool> showRoutinePreview(
    BuildContext context,
    WidgetRef ref,
    Routine routine, {
    String? title,
  }) async {
    final l10n = context.l10n;
    var preview = routine;
    var isSaving = false;

    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            title: Text(title ?? l10n.generateAiRoutineTitle),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Consumer(
                  builder: (_, ref, __) => AiRoutinePreviewCard(
                    routine: preview,
                    isSaved: false,
                    isDiscarded: false,
                    isSaving: isSaving,
                    onSave: () async {
                      if (isSaving) return;
                      final canCreate = await ensureCanCreateRoutine(context, ref);
                      if (!canCreate || !dialogContext.mounted) return;
                      setDialogState(() => isSaving = true);
                      try {
                        await ref.read(routineServiceProvider).createRoutine(preview);
                        ref.invalidate(routinesProvider);
                        ref.invalidate(routineLimitStatusProvider);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.routineSavedNamed(preview.name))),
                          );
                        }
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop(true);
                        }
                      } catch (e) {
                        if (dialogContext.mounted) {
                          setDialogState(() => isSaving = false);
                        }
                        if (context.mounted) {
                          showRoutineSaveErrorSnackBar(
                            context,
                            e,
                            profile: ref.read(profileProvider).valueOrNull,
                          );
                        }
                      }
                    },
                    onEdit: () async {
                      final updated = await EditRoutineDialog.show(context, preview);
                      if (updated != null && dialogContext.mounted) {
                        setDialogState(() => preview = updated);
                      }
                    },
                    onDiscard: () => Navigator.of(dialogContext).pop(false),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    return saved ?? false;
  }
}

/// Pantalla de rutina inteligente abierta por ruta, con vista previa al generar.
class SmartRoutinePage extends ConsumerWidget {
  const SmartRoutinePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SmartRoutineScreen(
      onBuilt: (routine) async {
        final saved = await RoutineListActions.showRoutinePreview(
          context,
          ref,
          routine,
          title: l10n.smartRoutine,
        );
        if (!saved || !context.mounted) return;
        // go() replaces the stack. pop() here can remove the last page when
        // the tutorial opened this screen as the only route above a dialog.
        context.go('/?tab=routines');
      },
    );
  }
}

class RoutinesTab extends ConsumerWidget {
  const RoutinesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final routinesAsync = ref.watch(routinesProvider);
    final groupsAsync = ref.watch(routineGroupsProvider);
    final limitAsync = ref.watch(routineLimitStatusProvider);

    return routinesAsync.when(
      data: (routines) {
        final limitStatus = limitAsync.valueOrNull;
        final atLimit = limitStatus != null && !limitStatus.canCreate;
        final profile = ref.watch(profileProvider).valueOrNull;
        final canUpgrade = PlanUpgrade.canOfferStoreUpgrade(profile);
        final smartRoutineAllowed = profile?.subscriptionTier.hasSmartRoutine ?? false;
        final groupsAllowed = profile?.canUseRoutineGroups ?? false;
        final groups = groupsAsync.valueOrNull ?? const <RoutineGroup>[];
        final tutorial = ref.watch(tutorialControllerProvider);
        final highlightingSmartButton =
            tutorial.activeTourId == TutorialCatalog.smartRoutine &&
                tutorial.activeStep?.targetId ==
                    TutorialTargets.smartRoutineButton;
        final showSmartButton =
            !atLimit || !smartRoutineAllowed || highlightingSmartButton;

        if (routines.isEmpty) {
          return Column(
            children: [
              Expanded(
                child: FfEmptyState(
                  icon: Icons.fitness_center_rounded,
                  title: l10n.emptyRoutinesTitle,
                  subtitle: limitStatus != null && atLimit
                      ? PlanUpgrade.routinesMessage(
                          l10n,
                          limitStatus.tier,
                          limitStatus.limit,
                        )
                      : limitStatus != null
                          ? '${l10n.emptyRoutinesSubtitle}\n${l10n.routineLimitUsage(limitStatus.used, limitStatus.limit)}'
                          : l10n.emptyRoutinesSubtitle,
                  actionLabel: atLimit
                      ? (canUpgrade ? l10n.subscriptionSeePlans : null)
                      : l10n.emptyRoutinesAction,
                  onAction: atLimit
                      ? (canUpgrade ? () => PlanUpgrade.openPlan(context) : null)
                      : () async {
                          if (await ensureCanCreateRoutine(context, ref)) {
                            if (context.mounted) context.push('/routines/new');
                          }
                        },
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 0, 24, 10),
                child: _WeeklyPlanButton(),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
                child: _NewRoutineGroupButton(enabled: groupsAllowed),
              ),
              if (showSmartButton)
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                    child: OutlinedButton.icon(
                      key: TutorialTargets.smartRoutineButtonKey,
                      onPressed: () => RoutineListActions.openSmartRoutine(context, ref),
                      icon: Icon(
                        smartRoutineAllowed
                            ? Icons.auto_awesome_outlined
                            : Icons.lock_outline,
                      ),
                      label: Text(l10n.smartRoutine),
                      style: _planFeatureButtonStyle(
                        context,
                        enabled: smartRoutineAllowed,
                      ),
                    ),
                  ),
                ),
            ],
          );
        }
        final layout = layoutRoutineList(routines: routines, groups: groups);
        final favoriteCount = routines.where((r) => r.isFavorite).length;
        return ListView(
          padding: AppTokens.pagePaddingWithBottomInset(
            context,
            base: const EdgeInsets.all(16),
          ),
          children: [
            if (limitStatus != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: atLimit
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: PlanLimitBanner(
                          message: PlanUpgrade.routinesMessage(
                            l10n,
                            limitStatus.tier,
                            limitStatus.limit,
                          ),
                          canUpgrade: canUpgrade,
                          emphasized: true,
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                        ),
                      )
                    : Text(
                        l10n.routineLimitUsage(
                          limitStatus.used,
                          limitStatus.limit,
                        ),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
              ),
            const _WeeklyPlanButton(),
            const SizedBox(height: 8),
            _NewRoutineGroupButton(enabled: groupsAllowed),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: atLimit
                  ? (canUpgrade ? () => PlanUpgrade.openPlan(context) : null)
                  : () async {
                      if (await ensureCanCreateRoutine(context, ref)) {
                        if (context.mounted) context.push('/routines/new');
                      }
                    },
              icon: Icon(atLimit ? Icons.workspace_premium_outlined : Icons.add),
              label: Text(
                atLimit && canUpgrade
                    ? l10n.subscriptionSeePlans
                    : l10n.newRoutine,
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: Size.fromHeight(48),
                foregroundColor: context.accentColor,
                side: BorderSide(color: context.accentColor),
              ),
            ),
            if (showSmartButton) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: TutorialTargets.smartRoutineButtonKey,
                onPressed: () => RoutineListActions.openSmartRoutine(context, ref),
                icon: Icon(
                  smartRoutineAllowed ? Icons.auto_awesome_outlined : Icons.lock_outline,
                ),
                label: Text(l10n.smartRoutine),
                style: _planFeatureButtonStyle(
                  context,
                  enabled: smartRoutineAllowed,
                ),
              ),
            ],
            const SizedBox(height: 16),
            ...layout.system.map((routine) => _RoutineCard(
                  routine: routine,
                  favoriteCount: favoriteCount,
                )),
            for (final section in layout.sections) ...[
              if (section.group != null || groups.isNotEmpty)
                _RoutineGroupHeader(
                  title: section.group?.name ?? l10n.routineGroupUngrouped,
                  group: section.group,
                  canManage: groupsAllowed,
                ),
              if (section.group != null && section.routines.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    l10n.routineGroupEmpty,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ),
              ...section.routines.map((routine) => _RoutineCard(
                    routine: routine,
                    favoriteCount: favoriteCount,
                  )),
            ],
          ],
        );
      },
      loading: () => const FitForgeLoadingScreen(),
      error: (e, _) => Center(child: Text(l10n.errorGeneric('$e'))),
    );
  }
}

class _RoutineCard extends ConsumerWidget {
  final Routine routine;
  final int favoriteCount;

  const _RoutineCard({
    required this.routine,
    required this.favoriteCount,
  });

  Future<void> _toggleFavorite(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final next = !routine.isFavorite;
    if (next && favoriteCount >= RoutineService.maxFavoriteRoutines) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.routineFavoritesMax(RoutineService.maxFavoriteRoutines))),
      );
      return;
    }

    try {
      await ref.read(routineServiceProvider).setRoutineFavorite(routine.id, next);
      ref.invalidate(routinesProvider);
      ref.invalidate(friendFavoriteRoutinesProvider);
    } catch (e) {
      if (context.mounted) {
        final message = '$e'.contains('Maximum of 5')
            ? l10n.routineFavoritesMax(RoutineService.maxFavoriteRoutines)
            : l10n.saveFailed('$e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isHyrox = routine.isHyroxSystem;
    final isRunner = routine.isRunnerSystem;

    if (isHyrox || isRunner) {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: context.accentColor.withValues(alpha: 0.2),
                    child: Icon(Icons.directions_run, color: context.accentColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                l10n.routineDisplayName(routine),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: context.accentColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                isHyrox ? l10n.hyroxSystemBadge : l10n.runnerSystemBadge,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: context.accentColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.routineDisplaySubtitle(routine) ??
                              l10n.exercisesInRoutine(routine.exercises.length),
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.info_outline),
                    tooltip: isHyrox ? l10n.hyroxSystemLocked : l10n.runnerSystemLocked,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isHyrox ? l10n.hyroxSystemLocked : l10n.runnerSystemLocked,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => isRunner
                      ? startRunnerWorkoutFromRoutine(context, ref, routine)
                      : startWorkoutFromRoutine(context, ref, routine),
                  icon: const Icon(Icons.play_arrow, size: 26),
                  label: Text(
                    isRunner
                        ? l10n.routineDisplayName(routine)
                        : l10n.hyroxStartRace,
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: context.accentColor,
                    foregroundColor: Colors.black,
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/routines/${routine.id}/edit'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _RoutineListIcon(
                    accent: context.accentColor,
                    isAiGenerated: routine.isAiGenerated,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.routineDisplayName(routine),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 17,
                            height: 1.25,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _routineMetaLine(routine, l10n),
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                            height: 1.4,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Spacer(),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      routine.isFavorite ? Icons.star : Icons.star_border,
                      color: routine.isFavorite ? context.accentColor : AppColors.textMuted,
                    ),
                    tooltip: routine.isFavorite ? l10n.routineUnfavorite : l10n.routineFavorite,
                    onPressed: () => _toggleFavorite(context, ref),
                  ),
                  Tooltip(
                    message: l10n.startWorkout,
                    child: FilledButton(
                      onPressed: () => showRoutineStartChoices(context, ref, routine),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(44, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        backgroundColor: context.accentColor,
                        foregroundColor: Colors.black,
                      ),
                      child: const Icon(Icons.play_arrow, size: 22),
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: AppColors.textMuted),
                    padding: EdgeInsets.zero,
                    onSelected: (value) => _onRoutineMenuSelected(context, ref, value),
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
                      PopupMenuItem(value: 'duplicate', child: Text(l10n.duplicate)),
                      PopupMenuItem(value: 'group', child: Text(l10n.routineMoveToGroup)),
                      PopupMenuItem(value: 'share', child: Text(l10n.share)),
                      PopupMenuItem(value: 'post', child: Text(l10n.routinePostToFeed)),
                      PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onRoutineMenuSelected(
    BuildContext context,
    WidgetRef ref,
    String value,
  ) async {
    final l10n = context.l10n;
    if (value == 'edit') {
      context.push('/routines/${routine.id}/edit');
    } else if (value == 'duplicate') {
      if (!await ensureCanCreateRoutine(context, ref)) return;
      final clone = routine.copyForCurrentUser().copyWith(
            name: l10n.routineDuplicateName(routine.name),
          );
      try {
        final created = await ref.read(routineServiceProvider).createRoutine(clone);
        ref.invalidate(routinesProvider);
        ref.invalidate(routineLimitStatusProvider);
        ref.invalidate(friendFavoriteRoutinesProvider);
        if (context.mounted) {
          context.push('/routines/${created.id}/edit');
        }
      } catch (e) {
        if (context.mounted) {
          showRoutineSaveErrorSnackBar(
            context,
            e,
            profile: ref.read(profileProvider).valueOrNull,
          );
        }
      }
    } else if (value == 'group') {
      await moveRoutineToGroupFlow(context, ref, routine);
    } else if (value == 'share') {
      await RoutineShareFriendSheet.show(context, routine);
    } else if (value == 'post') {
      await FeedComposerScreen.open(context, ref, routine: routine);
    } else if (value == 'delete') {
      await ref.read(routineServiceProvider).deleteRoutine(routine.id);
      ref.invalidate(routinesProvider);
      ref.invalidate(friendFavoriteRoutinesProvider);
    }
  }
}

String _routineMetaLine(Routine routine, AppLocalizations l10n) {
  final count = l10n.exercisesInRoutine(routine.exercises.length);
  if (routine.targetMuscles.isEmpty) return count;
  return '$count · ${routine.targetMuscles.join(' · ')}';
}

ButtonStyle _planFeatureButtonStyle(
  BuildContext context, {
  required bool enabled,
}) {
  final color = enabled ? context.accentColor : AppColors.textMuted;
  final border = enabled ? context.accentColor : AppColors.border;
  return OutlinedButton.styleFrom(
    minimumSize: const Size.fromHeight(48),
    foregroundColor: color,
    side: BorderSide(color: border),
  );
}

class _NewRoutineGroupButton extends ConsumerWidget {
  const _NewRoutineGroupButton({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return OutlinedButton.icon(
      onPressed: () => createRoutineGroupFlow(context, ref),
      icon: Icon(enabled ? Icons.create_new_folder_outlined : Icons.lock_outline),
      label: Text(l10n.newRoutineGroup),
      style: _planFeatureButtonStyle(context, enabled: enabled),
    );
  }
}

class _RoutineGroupHeader extends ConsumerWidget {
  const _RoutineGroupHeader({
    required this.title,
    required this.group,
    required this.canManage,
  });

  final String title;
  final RoutineGroup? group;
  final bool canManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (group != null && canManage)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz, color: AppColors.textMuted),
              onSelected: (value) {
                if (value == 'rename') {
                  renameRoutineGroupFlow(context, ref, group!);
                } else if (value == 'delete') {
                  deleteRoutineGroupFlow(context, ref, group!);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'rename', child: Text(l10n.routineGroupRename)),
                PopupMenuItem(value: 'delete', child: Text(l10n.routineGroupDelete)),
              ],
            ),
        ],
      ),
    );
  }
}

class _WeeklyPlanButton extends StatelessWidget {
  const _WeeklyPlanButton();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = context.accentColor;
    return Material(
      color: accent.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => context.push('/routines/plan'),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: accent.withValues(alpha: 0.6)),
          ),
          child: Row(
            children: [
              Icon(Icons.calendar_month_rounded, color: accent, size: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.trainingPlanTitle,
                      style: TextStyle(fontWeight: FontWeight.w800, color: accent, fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.trainingPlanButtonSubtitle,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12, height: 1.3),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoutineListIcon extends StatelessWidget {
  const _RoutineListIcon({
    required this.accent,
    required this.isAiGenerated,
  });

  final Color accent;
  final bool isAiGenerated;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isAiGenerated ? 0.15 : 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        isAiGenerated ? Icons.auto_awesome_outlined : Icons.fitness_center_outlined,
        color: accent,
        size: 22,
      ),
    );
  }
}
