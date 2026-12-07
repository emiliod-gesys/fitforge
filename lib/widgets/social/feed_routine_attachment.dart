import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/subscription/routine_limit_gate.dart';
import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/cardio_format.dart';
import '../../l10n/l10n_extensions.dart';
import '../../models/routine.dart';
import '../../providers/app_providers.dart';
import '../exercise_thumbnail.dart';

String _exerciseName(WidgetRef ref, RoutineExercise ex) {
  return ref.watch(exercisesProvider).maybeWhen(
        data: (_) => ref.read(exerciseServiceProvider).localizedName(
              exerciseId: ex.exerciseId,
              fallback: ex.exerciseName,
            ),
        orElse: () => ex.exerciseName,
      );
}

String _exerciseTarget(RoutineExercise ex, String unitSystem) {
  if (!ex.isCardio) return '${ex.targetSets}×${ex.targetReps}';
  final parts = [
    if (ex.targetDurationSeconds != null) CardioFormat.duration(ex.targetDurationSeconds),
    if (ex.targetDistanceMeters != null) CardioFormat.distance(ex.targetDistanceMeters, unitSystem),
  ];
  return parts.join(' · ');
}

/// Rutina adjunta en una publicación o en el editor.
class FeedRoutineAttachment extends ConsumerWidget {
  const FeedRoutineAttachment({
    super.key,
    required this.routine,
    this.onOpen,
    this.onRemove,
  });

  final Routine routine;
  final VoidCallback? onOpen;
  final VoidCallback? onRemove;

  static const _previewCount = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final accent = context.accentColor;
    final unitSystem = ref.watch(unitSystemProvider);
    final exercises = routine.exercises;
    final muscles = routine.targetMuscles.take(4).toList();

    return Material(
      color: AppColors.cardElevated,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: accent.withValues(alpha: 0.32)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.fitness_center_rounded, size: 18, color: accent),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.feedRoutineLabel.toUpperCase(),
                          style: TextStyle(
                            color: accent,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                        Text(
                          routine.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                  if (onRemove != null)
                    IconButton(
                      tooltip: l10n.feedComposeRemove,
                      onPressed: onRemove,
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                ],
              ),
              if (muscles.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  muscles.join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                ),
              ],
              if (exercises.isNotEmpty) const SizedBox(height: 10),
              for (final ex in exercises.take(_previewCount))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8, right: 6),
                  child: Row(
                    children: [
                      ExerciseThumbnail(
                        exerciseId: ex.exerciseId,
                        exerciseName: ex.exerciseName,
                        width: 34,
                        height: 34,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _exerciseName(ref, ex),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _exerciseTarget(ex, unitSystem),
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              if (exercises.length > _previewCount || onOpen != null)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Row(
                    children: [
                      Text(
                        exercises.length > _previewCount
                            ? l10n.feedRoutineMore(exercises.length - _previewCount)
                            : l10n.shareStoryExerciseCount(exercises.length),
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                      ),
                      const Spacer(),
                      if (onOpen != null) ...[
                        Text(
                          l10n.feedRoutineView,
                          style: TextStyle(
                            color: accent,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, size: 18, color: accent),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rutina completa de una publicación, con opción de guardarla.
abstract final class FeedRoutineSheet {
  static Future<void> show(
    BuildContext context, {
    required Routine routine,
    required String authorName,
    required bool isOwn,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _FeedRoutineSheetBody(
        routine: routine,
        authorName: authorName,
        isOwn: isOwn,
      ),
    );
  }
}

class _FeedRoutineSheetBody extends ConsumerStatefulWidget {
  const _FeedRoutineSheetBody({
    required this.routine,
    required this.authorName,
    required this.isOwn,
  });

  final Routine routine;
  final String authorName;
  final bool isOwn;

  @override
  ConsumerState<_FeedRoutineSheetBody> createState() => _FeedRoutineSheetBodyState();
}

class _FeedRoutineSheetBodyState extends ConsumerState<_FeedRoutineSheetBody> {
  bool _saving = false;
  bool _saved = false;

  Future<void> _save() async {
    if (_saving || _saved) return;
    final l10n = context.l10n;
    final canCreate = await ensureCanCreateRoutine(context, ref);
    if (!canCreate || !mounted) return;

    setState(() => _saving = true);
    try {
      await ref.read(routineServiceProvider).copyRoutineToCurrentUser(widget.routine);
      ref.invalidate(routinesProvider);
      ref.invalidate(routineLimitStatusProvider);
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      setState(() {
        _saving = false;
        _saved = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.routineSavedNamed(widget.routine.name))),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showRoutineSaveErrorSnackBar(
        context,
        e,
        profile: ref.read(profileProvider).valueOrNull,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = context.accentColor;
    final unitSystem = ref.watch(unitSystemProvider);
    final routine = widget.routine;
    final description = routine.description?.trim() ?? '';

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 10, bottom: 6),
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Expanded(
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              children: [
                Text(
                  l10n.feedRoutineLabel.toUpperCase(),
                  style: TextStyle(
                    color: accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  routine.name,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, height: 1.15),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.isOwn
                      ? l10n.feedRoutineOwnHint
                      : l10n.feedRoutineByAuthor(widget.authorName),
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 13.5),
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(description, style: const TextStyle(fontSize: 14, height: 1.4)),
                ],
                if (routine.targetMuscles.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final muscle in routine.targetMuscles)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            muscle,
                            style: TextStyle(
                              color: accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 18),
                Text(
                  l10n.shareStoryExerciseCount(routine.exercises.length),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                for (final (i, ex) in routine.exercises.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 22,
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        ExerciseThumbnail(
                          exerciseId: ex.exerciseId,
                          exerciseName: ex.exerciseName,
                          width: 48,
                          height: 48,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _exerciseName(ref, ex),
                                style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _exerciseTarget(ex, unitSystem),
                                style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (!widget.isOwn)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _saving || _saved ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(_saved ? Icons.check_rounded : Icons.bookmark_add_outlined),
                    label: Text(_saved ? l10n.routineSaved : l10n.feedRoutineSave),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
