import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/train_suggestion_resolver.dart';
import '../../core/utils/workout_muscle_groups.dart';
import '../../l10n/l10n_extensions.dart';
import '../../models/routine.dart';
import '../../models/workout.dart';
import '../../providers/app_providers.dart';
import '../../widgets/ff/ff_animated_appear.dart';
import '../../widgets/fitforge_loading_indicator.dart';
import '../../widgets/muscle_recovery_map.dart';
import '../../widgets/train/today_command_card.dart';
import '../../widgets/train/train_hero_card.dart';
import '../../widgets/train/train_start_sheet.dart';
import '../../widgets/workout_tile.dart';
import 'workout_start_helper.dart';
import 'workout_summary_helper.dart';
import '../../core/theme/app_accent.dart';
import '../../core/tutorials/tutorial_targets.dart';

class WorkoutTodayTab extends ConsumerWidget {
  const WorkoutTodayTab({super.key});

  static const _previewCount = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final recentAsync = ref.watch(recentWorkoutsProvider);
    final activeAsync = ref.watch(activeWorkoutProvider);
    final recoveryAsync = ref.watch(muscleRecoveryProvider);
    final routinesAsync = ref.watch(routinesProvider);
    final statsAsync = ref.watch(workoutWeeklyStatsProvider);
    final catalog = ref.watch(exercisesProvider).valueOrNull ?? [];
    final online = ref.watch(isOnlineProvider).valueOrNull ?? true;

    Future<void> onRefresh() async {
      HapticFeedback.lightImpact();
      ref.invalidate(recentWorkoutsProvider);
      ref.invalidate(activeWorkoutProvider);
      ref.invalidate(muscleRecoveryProvider);
      ref.invalidate(completedWorkoutDatesProvider);
      ref.invalidate(workoutWeeklyStatsProvider);
      ref.invalidate(routinesProvider);
      ref.invalidate(dailyNutritionProvider);
      ref.invalidate(waterEntriesProvider);
    }

    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final routinesReady = routinesAsync.hasValue || routinesAsync.hasError;
    final currentRoutines = routinesAsync.valueOrNull ?? const <Routine>[];
    final currentRecent = recentAsync.valueOrNull ?? const <Workout>[];
    final currentRecovery =
        recoveryAsync.valueOrNull ?? fullMuscleRecoveryMap();
    final activeSuggestion = TrainSuggestionResolver.resolve(
      routines: currentRoutines,
      recentWorkouts: currentRecent,
      recovery: currentRecovery,
      catalog: catalog,
    );

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomPad),
        children: [
          activeAsync.when(
            data: (active) {
              if (active != null) {
                return _ActiveWorkoutBanner(
                  key: TutorialTargets.trainStartKey,
                  workout: active,
                );
              }
              return TrainHeroCard(
                stats: statsAsync.valueOrNull,
                isLoading: statsAsync.isLoading,
                canStartWorkout: routinesReady,
                onStartWorkout: () => showTrainStartSheet(context, ref),
              );
            },
            loading: () => _HeroSkeleton(),
            error: (_, __) => TrainHeroCard(
              stats: statsAsync.valueOrNull,
              isLoading: statsAsync.isLoading,
              canStartWorkout: routinesReady,
              onStartWorkout: () => showTrainStartSheet(context, ref),
            ),
          ),
          if (online) ...[
            const SizedBox(height: 16),
            FfAnimatedAppear(
              index: 1,
              child: TodayCommandCard(
                suggestedRoutine: activeAsync.valueOrNull == null
                    ? activeSuggestion?.routine
                    : null,
                onStartSuggested: activeSuggestion == null
                    ? null
                    : () => startWorkoutFromRoutine(
                          context,
                          ref,
                          activeSuggestion.routine,
                        ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          recoveryAsync.when(
            data: (recovery) => MuscleRecoveryMap(
              recovery: recovery,
              compact: true,
            ),
            loading: () => MuscleRecoveryMap(
              recovery: fullMuscleRecoveryMap(),
              compact: true,
              isLoading: true,
            ),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 20),
          Text(l10n.trainRecentWorkouts, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          recentAsync.when(
            data: (workouts) {
              if (workouts.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      online ? l10n.noWorkoutsYet : l10n.offlineRecentWorkoutsEmpty,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: online ? null : AppColors.textMuted,
                      ),
                    ),
                  ),
                );
              }
              final completed = workouts.where((w) => !w.isActive).toList();
              final preview = completed.take(_previewCount).toList();
              final hasMore = completed.length > _previewCount;
              final topVolume = preview.fold<double>(
                  0, (max, w) => w.totalVolume > max ? w.totalVolume : max);

              return Column(
                children: [
                  ...preview.map(
                    (workout) => WorkoutTile(
                      workout: workout,
                      unitSystem: ref.watch(unitSystemProvider),
                      muscleGroups: trainedMuscleGroupsForWorkout(workout, catalog),
                      showTopVolumeBadge: workout.totalVolume > 0 &&
                          workout.totalVolume >= topVolume,
                      enableSwipeRepeat: true,
                      onRepeat: () => _repeatWorkout(context, ref, workout, routinesAsync.valueOrNull ?? []),
                      onTap: () => openCompletedWorkoutSummary(context, ref, workout.id),
                    ),
                  ),
                  if (hasMore) ...[
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => context.push('/workouts/history'),
                        icon: const Icon(Icons.history),
                        label: Text(l10n.viewFullHistory),
                      ),
                    ),
                  ],
                ],
              );
            },
            loading: () => const FitForgeLoadingScreen(),
            error: (_, __) => Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Text(
                  online ? l10n.trainRecentWorkoutsUnavailable : l10n.offlineRecentWorkoutsEmpty,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _repeatWorkout(
    BuildContext context,
    WidgetRef ref,
    Workout workout,
    List<Routine> routines,
  ) async {
    final routineId = workout.routineId;
    if (routineId != null) {
      for (final routine in routines) {
        if (routine.id == routineId) {
          await startWorkoutFromRoutine(context, ref, routine);
          return;
        }
      }
    }

    await startWorkoutAndNavigate(
      context,
      ref,
      name: workout.name,
      routineId: routineId,
    );
  }
}

class _ActiveWorkoutBanner extends StatelessWidget {
  final Workout workout;

  const _ActiveWorkoutBanner({super.key, required this.workout});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Card(
      color: context.accentColor.withValues(alpha: 0.12),
      child: ListTile(
        leading: Icon(Icons.play_circle_fill, size: 40, color: context.accentColor),
        title: Text(
          l10n.workoutDisplayName(workout.name),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(l10n.activeWorkout),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/workout/active'),
      ),
    );
  }
}

class _HeroSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.cardElevated,
      highlightColor: AppColors.card,
      child: Container(
        height: 210,
        decoration: BoxDecoration(
          color: AppColors.cardElevated,
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}
