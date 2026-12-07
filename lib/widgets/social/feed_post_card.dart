import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/feed_reactions.dart';
import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/cardio_format.dart';
import '../../core/utils/feed_personal_record.dart';
import '../../core/utils/milestone_badge.dart';
import '../../core/utils/player_level_badge.dart';
import '../../core/utils/quantity_format.dart';
import '../../core/utils/unit_converter.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n_extensions.dart';
import '../../models/feed_post_content.dart';
import '../../models/feed_reaction.dart';
import '../../models/profile.dart';
import '../../models/social.dart';
import '../../providers/app_providers.dart';
import '../profile_avatar.dart';
import '../route_silhouette.dart';
import 'feed_photo_carousel.dart';
import 'feed_reaction_picker.dart';
import 'feed_routine_attachment.dart';

const _cardRadius = 20.0;
const _panelRadius = 16.0;

/// Publicación del feed: cabecera, contenido según el tipo y barra de
/// reacciones. La usan el feed y el detalle.
class FeedPostCard extends ConsumerStatefulWidget {
  const FeedPostCard({
    super.key,
    required this.post,
    required this.currentUserId,
    this.postId,
    this.onOpen,
    this.onComment,
    this.onDeleted,
    this.detailRouteId,
    this.expandText = false,
  });

  final FeedPost post;
  final String? currentUserId;

  /// Id de `feed_posts` para reaccionar y borrar. Por defecto, el de la metadata.
  final String? postId;

  /// Abre el detalle. En el propio detalle va a null.
  final VoidCallback? onOpen;
  final VoidCallback? onComment;
  final VoidCallback? onDeleted;

  /// Detalle abierto que hay que refrescar tras reaccionar.
  final String? detailRouteId;

  final bool expandText;

  @override
  ConsumerState<FeedPostCard> createState() => _FeedPostCardState();
}

class _FeedPostCardState extends ConsumerState<FeedPostCard> {
  late FeedReactionSummary _reactions = widget.post.reactions;
  int _burstCount = 0;
  String? _burstEmoji;

  SocialNotification get _item => widget.post.notification;

  String? get _postId {
    final id = widget.postId ?? _item.feedPostId;
    return id == null || id.isEmpty ? null : id;
  }

  bool get _isOwn => _item.isOwnPost(widget.currentUserId);

  @override
  void didUpdateWidget(covariant FeedPostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.post.reactions, widget.post.reactions)) {
      _reactions = widget.post.reactions;
    }
  }

  Future<void> _toggle(String emoji) async {
    final postId = _postId;
    if (postId == null) return;
    final before = _reactions;
    setState(() => _reactions = before.toggled(emoji));
    HapticFeedback.selectionClick();
    try {
      await ref.read(socialServiceProvider).toggleFeedReaction(postId: postId, emoji: emoji);
      ref.invalidate(socialFeedProvider);
      final detailRouteId = widget.detailRouteId;
      if (detailRouteId != null) ref.invalidate(feedPostDetailProvider(detailRouteId));
    } catch (e) {
      if (!mounted) return;
      setState(() => _reactions = before);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.errorGeneric('$e'))),
      );
    }
  }

  Future<void> _pickReaction() async {
    final emoji = await FeedReactionPicker.pick(context, selectedEmoji: _reactions.myEmoji);
    if (emoji == null || !mounted) return;
    await _toggle(emoji);
  }

  void _quickReact() {
    if (_postId == null) return;
    final emoji = _reactions.myEmoji ?? FeedReactions.emojis.first;
    if (_reactions.myEmoji == null) _toggle(emoji);
    setState(() {
      _burstCount++;
      _burstEmoji = emoji;
    });
  }

  Future<void> _confirmDelete() async {
    final postId = _postId;
    if (postId == null) return;
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.feedDeletePostTitle),
        content: Text(l10n.feedDeletePostBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete, style: const TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(socialServiceProvider).deleteFeedPost(postId);
      ref.invalidate(socialFeedProvider);
      messenger.showSnackBar(SnackBar(content: Text(l10n.feedPostDeleted)));
      widget.onDeleted?.call();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric('$e'))));
    }
  }

  void _openProfile() {
    if (_item.actorId.isEmpty) return;
    if (_isOwn) {
      context.push('/profile');
    } else {
      context.push('/social/friend/${_item.actorId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final unitSystem = ref.watch(unitSystemProvider);
    final item = _item;
    final canReact = _postId != null;

    final Widget body;
    if (item.isWorkoutCompleted) {
      body = _WorkoutBody(
        item: item,
        images: widget.post.images,
        unitSystem: unitSystem,
        onOpen: widget.onOpen,
        onDoubleTap: canReact ? _quickReact : null,
      );
    } else if (item.isMilestoneUnlock || item.isLevelUp || item.isPrUnlock) {
      body = _AchievementBody(
        item: item,
        isOwn: _isOwn,
        unitSystem: unitSystem,
        onOpen: widget.onOpen,
        onDoubleTap: canReact ? _quickReact : null,
      );
    } else {
      body = _UserPostBody(
        item: item,
        images: widget.post.images,
        isOwn: _isOwn,
        expandText: widget.expandText,
        unitSystem: unitSystem,
        onOpen: widget.onOpen,
        onDoubleTap: canReact ? _quickReact : null,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(_cardRadius),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.8)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(
            item: item,
            onOpenProfile: _openProfile,
            onDelete: _isOwn && canReact ? _confirmDelete : null,
          ),
          Stack(
            children: [
              body,
              if (_burstEmoji != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Center(
                      child: Text(_burstEmoji!, style: const TextStyle(fontSize: 88))
                          .animate(key: ValueKey(_burstCount))
                          .scale(
                            begin: const Offset(0.3, 0.3),
                            end: const Offset(1.1, 1.1),
                            duration: 280.ms,
                            curve: Curves.easeOutBack,
                          )
                          .then(delay: 220.ms)
                          .fadeOut(duration: 260.ms),
                    ),
                  ),
                ),
            ],
          ),
          _ActionBar(
            reactions: _reactions,
            commentCount: widget.post.commentCount,
            canReact: canReact,
            onReact: _pickReaction,
            onEmojiTap: _toggle,
            onComment: widget.onComment ?? widget.onOpen,
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.item,
    required this.onOpenProfile,
    required this.onDelete,
  });

  final SocialNotification item;
  final VoidCallback onOpenProfile;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final actor = item.actor;
    final name = actor?.label ?? l10n.user;
    final levelBadge = actor == null ? null : PlayerLevelBadge.assetForLevel(actor.level);

    return Padding(
      padding: EdgeInsets.fromLTRB(14, 12, onDelete == null ? 14 : 2, 10),
      child: Row(
        children: [
          GestureDetector(
            onTap: onOpenProfile,
            child: ProfileAvatar(avatarUrl: actor?.avatarUrl, radius: 20, fallbackLetter: name),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: onOpenProfile,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                      ),
                      if (levelBadge != null) ...[
                        const SizedBox(width: 6),
                        Image.asset(
                          levelBadge,
                          width: 18,
                          height: 18,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    l10n.timeAgo(item.createdAt),
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          if (onDelete != null)
            PopupMenuButton<void>(
              tooltip: l10n.feedPostMenuTooltip,
              color: AppColors.cardElevated,
              icon: const Icon(Icons.more_horiz_rounded, color: AppColors.textMuted),
              itemBuilder: (_) => [
                PopupMenuItem<void>(
                  onTap: onDelete,
                  child: Row(
                    children: [
                      const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 20),
                      const SizedBox(width: 10),
                      Text(l10n.feedDeletePostTitle, style: const TextStyle(color: AppColors.error)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _WorkoutStat {
  const _WorkoutStat(this.label, this.value);

  final String label;
  final String value;
}

String _durationLabel(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h > 0) return m > 0 ? '$h h $m min' : '$h h';
  return '$m min';
}

List<_WorkoutStat> _workoutStats(
  FeedWorkoutStats stats,
  String unitSystem,
  AppLocalizations l10n,
) {
  final duration = stats.durationMinutes == null
      ? null
      : _WorkoutStat(l10n.runnerTime, _durationLabel(stats.durationMinutes!));
  final calories = stats.calories == null
      ? null
      : _WorkoutStat(l10n.caloriesBurned, QuantityFormat.kcal(stats.calories!));
  final exercises = stats.exerciseCount == null
      ? null
      : _WorkoutStat(l10n.feedStatExercises, '${stats.exerciseCount}');

  final candidates = switch (stats.mode) {
    FeedWorkoutMode.runner => [
        if (stats.distanceMeters != null)
          _WorkoutStat(l10n.runnerDistance, CardioFormat.distance(stats.distanceMeters, unitSystem)),
        if (stats.paceSecPerKm != null)
          _WorkoutStat(l10n.feedStatPace, CardioFormat.pace(stats.paceSecPerKm, unitSystem)),
        duration,
        calories,
      ],
    FeedWorkoutMode.hyrox => [duration, calories, exercises],
    FeedWorkoutMode.gym => [
        duration,
        if (stats.volumeKg != null)
          _WorkoutStat(l10n.volume, UnitConverter.formatVolume(stats.volumeKg!, unitSystem)),
        exercises,
        if (stats.setCount != null) _WorkoutStat(l10n.feedStatSets, '${stats.setCount}'),
        calories,
      ],
  };
  return candidates.whereType<_WorkoutStat>().take(3).toList();
}

class _WorkoutBody extends StatelessWidget {
  const _WorkoutBody({
    required this.item,
    required this.images,
    required this.unitSystem,
    required this.onOpen,
    required this.onDoubleTap,
  });

  final SocialNotification item;
  final List<FeedImage> images;
  final String unitSystem;
  final VoidCallback? onOpen;
  final VoidCallback? onDoubleTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = context.accentColor;
    final stats = item.feedWorkoutStats;
    final name = item.feedWorkoutName ?? item.message;
    final entries = _workoutStats(stats, unitSystem, l10n);
    final (modeIcon, modeLabel) = switch (stats.mode) {
      FeedWorkoutMode.runner => (Icons.directions_run_rounded, l10n.feedWorkoutModeRun),
      FeedWorkoutMode.hyrox => (Icons.bolt_rounded, l10n.feedWorkoutModeHyrox),
      FeedWorkoutMode.gym => (Icons.fitness_center_rounded, l10n.feedWorkoutModeGym),
    };

    if (images.isNotEmpty) {
      return Stack(
        children: [
          FeedPhotoCarousel(images: images.take(1).toList(), onDoubleTap: onDoubleTap),
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.35, 1],
                    colors: [Color(0x00000000), Color(0xD9000000)],
                  ),
                ),
              ),
            ),
          ),
          if (stats.hasRoute)
            Positioned(
              top: 12,
              right: 12,
              width: 64,
              height: 64,
              child: IgnorePointer(
                child: RouteSilhouette(shape: stats.routeShape, strokeWidth: 2.5),
              ),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: IgnorePointer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ModeLabel(icon: modeIcon, label: modeLabel, color: Colors.white),
                  const SizedBox(height: 4),
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                      shadows: [Shadow(color: Color(0x99000000), blurRadius: 10)],
                    ),
                  ),
                  if (entries.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _StatRow(entries: entries, onPhoto: true),
                  ],
                ],
              ),
            ),
          ),
        ],
      );
    }

    return GestureDetector(
      onTap: onOpen,
      onDoubleTap: onDoubleTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 0),
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_panelRadius),
          gradient: _glowGradient(accent, strength: 0.2),
          border: Border.all(color: accent.withValues(alpha: 0.22)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ModeLabel(icon: modeIcon, label: modeLabel, color: accent),
                      const SizedBox(height: 4),
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ),
                if (stats.hasRoute) ...[
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: RouteSilhouette(shape: stats.routeShape, strokeWidth: 3, color: accent),
                  ),
                ],
              ],
            ),
            if (entries.isNotEmpty) ...[
              const SizedBox(height: 14),
              _StatRow(entries: entries),
            ],
          ],
        ),
      ),
    );
  }
}

class _ModeLabel extends StatelessWidget {
  const _ModeLabel({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 5),
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.entries, this.onPhoto = false});

  final List<_WorkoutStat> entries;
  final bool onPhoto;

  @override
  Widget build(BuildContext context) {
    final valueColor = onPhoto ? Colors.white : AppColors.textPrimary;
    final labelColor = onPhoto ? const Color(0xCCFFFFFF) : AppColors.textMuted;
    final shadows = onPhoto ? const [Shadow(color: Color(0x99000000), blurRadius: 8)] : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, entry) in entries.indexed) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 24,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomLeft,
                    child: Text(
                      entry.value,
                      maxLines: 1,
                      style: TextStyle(
                        color: valueColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        shadows: shadows,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  entry.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: labelColor, fontSize: 11.5, shadows: shadows),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Fondo de los paneles: el color se mezcla sobre el panel para que no se
/// vea un corte donde termina la transparencia.
LinearGradient _glowGradient(Color glow, {double strength = 0.24}) {
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: const [0, 0.55, 1],
    colors: [
      Color.alphaBlend(glow.withValues(alpha: strength), AppColors.cardElevated),
      Color.alphaBlend(glow.withValues(alpha: strength * 0.3), AppColors.cardElevated),
      AppColors.cardElevated,
    ],
  );
}

Color _milestoneTierColor(int tier) => switch (tier.clamp(1, 8)) {
      1 => const Color(0xFFCD8B5A),
      2 => const Color(0xFFC9CED6),
      3 => AppColors.prHighlight,
      4 => const Color(0xFF8FD3E8),
      5 => AppColors.info,
      6 => const Color(0xFFB085F5),
      7 => AppColors.error,
      _ => const Color(0xFFFFB74D),
    };

class _AchievementBody extends StatelessWidget {
  const _AchievementBody({
    required this.item,
    required this.isOwn,
    required this.unitSystem,
    required this.onOpen,
    required this.onDoubleTap,
  });

  final SocialNotification item;
  final bool isOwn;
  final String unitSystem;
  final VoidCallback? onOpen;
  final VoidCallback? onDoubleTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = context.accentColor;

    late final String overline;
    late final String title;
    String? subtitle;
    late final Widget visual;
    late final Color glow;

    if (item.isMilestoneUnlock) {
      final tier = item.milestoneTier ?? 1;
      final category = item.milestoneCategory;
      overline = l10n.feedAchievementMilestone;
      title = l10n.milestoneTierName(tier);
      subtitle = category == null ? null : l10n.milestoneCategoryLabel(category);
      glow = _milestoneTierColor(tier);
      visual = Image.asset(
        MilestoneBadge.assetPathForTier(tier),
        width: 76,
        height: 76,
        errorBuilder: (_, __, ___) => Icon(Icons.emoji_events_rounded, size: 52, color: glow),
      );
    } else if (item.isLevelUp) {
      final level = item.levelReached ?? item.actor?.level ?? 1;
      final asset = PlayerLevelBadge.assetForLevel(level);
      overline = isOwn ? l10n.feedAchievementLevelUpSelf : l10n.feedAchievementLevelUp;
      title = l10n.playerLevelTitle(level);
      glow = accent;
      visual = asset == null
          ? Icon(Icons.trending_up_rounded, size: 52, color: accent)
          : Image.asset(
              asset,
              width: 76,
              height: 76,
              errorBuilder: (_, __, ___) => Icon(Icons.trending_up_rounded, size: 52, color: accent),
            );
    } else {
      final record = item.feedPersonalRecord;
      overline = l10n.feedAchievementPr;
      title = record?.exerciseName ?? item.message;
      subtitle = record == null ? null : FeedPersonalRecord.formatValue(record, unitSystem);
      glow = AppColors.prHighlight;
      visual = Container(
        width: 76,
        height: 76,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: glow.withValues(alpha: 0.14),
          border: Border.all(color: glow.withValues(alpha: 0.45)),
        ),
        child: Icon(Icons.emoji_events_rounded, size: 40, color: glow),
      );
    }

    return GestureDetector(
      onTap: onOpen,
      onDoubleTap: onDoubleTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_panelRadius),
          gradient: _glowGradient(glow),
          border: Border.all(color: glow.withValues(alpha: 0.28)),
        ),
        child: Row(
          children: [
            visual
                .animate()
                .scale(
                  begin: const Offset(0.85, 0.85),
                  end: const Offset(1, 1),
                  duration: 420.ms,
                  curve: Curves.easeOutBack,
                )
                .fadeIn(duration: 240.ms),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    overline.toUpperCase(),
                    style: TextStyle(
                      color: Color.lerp(glow, Colors.white, 0.15),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, height: 1.15),
                  ),
                  if (subtitle != null && subtitle.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserPostBody extends StatelessWidget {
  const _UserPostBody({
    required this.item,
    required this.images,
    required this.isOwn,
    required this.expandText,
    required this.unitSystem,
    required this.onOpen,
    required this.onDoubleTap,
  });

  final SocialNotification item;
  final List<FeedImage> images;
  final bool isOwn;
  final bool expandText;
  final String unitSystem;
  final VoidCallback? onOpen;
  final VoidCallback? onDoubleTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = item.feedPostText;
    final routine = item.feedRoutine;
    final record = item.feedAttachedPersonalRecord;
    final hasAttachments = images.isNotEmpty || routine != null || record != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (text != null)
          GestureDetector(
            onTap: onOpen,
            onDoubleTap: onDoubleTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, hasAttachments ? 12 : 4),
              child: _ExpandableText(text: text, expanded: expandText),
            ),
          ),
        if (images.isNotEmpty) FeedPhotoCarousel(images: images, onDoubleTap: onDoubleTap),
        if (routine != null)
          Padding(
            padding: EdgeInsets.fromLTRB(12, images.isNotEmpty ? 12 : 0, 12, 0),
            child: FeedRoutineAttachment(
              routine: routine,
              onOpen: () => FeedRoutineSheet.show(
                context,
                routine: routine,
                authorName: item.actor?.label ?? l10n.user,
                isOwn: isOwn,
              ),
            ),
          ),
        if (record != null)
          Padding(
            padding: EdgeInsets.fromLTRB(
              12,
              images.isNotEmpty || routine != null ? 10 : 0,
              12,
              0,
            ),
            child: FeedRecordChip(record: record, unitSystem: unitSystem),
          ),
      ],
    );
  }
}

/// Récord adjunto a una publicación.
class FeedRecordChip extends StatelessWidget {
  const FeedRecordChip({
    super.key,
    required this.record,
    required this.unitSystem,
    this.onRemove,
  });

  final PersonalRecord record;
  final String unitSystem;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const gold = AppColors.prHighlight;
    return Container(
      padding: EdgeInsets.fromLTRB(12, 10, onRemove == null ? 12 : 4, 10),
      decoration: BoxDecoration(
        color: gold.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: gold.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.emoji_events_rounded, size: 18, color: gold),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.exerciseName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                Text(
                  FeedPersonalRecord.formatValue(record, unitSystem),
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5),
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
    );
  }
}

class _ExpandableText extends StatefulWidget {
  const _ExpandableText({required this.text, required this.expanded});

  final String text;
  final bool expanded;

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  static const _collapsedLines = 6;
  late bool _expanded = widget.expanded;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 15, height: 1.42, color: AppColors.textPrimary);
    if (_expanded) return Text(widget.text, style: style);

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: _collapsedLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();
        if (!overflows) return Text(widget.text, style: style);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.text,
              style: style,
              maxLines: _collapsedLines,
              overflow: TextOverflow.ellipsis,
            ),
            GestureDetector(
              onTap: () => setState(() => _expanded = true),
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  context.l10n.feedSeeMore,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.reactions,
    required this.commentCount,
    required this.canReact,
    required this.onReact,
    required this.onEmojiTap,
    required this.onComment,
  });

  final FeedReactionSummary reactions;
  final int commentCount;
  final bool canReact;
  final VoidCallback onReact;
  final ValueChanged<String> onEmojiTap;
  final VoidCallback? onComment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = context.accentColor;
    final mine = reactions.myEmoji;
    final entries = reactions.sortedEntries;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
      child: Row(
        children: [
          if (canReact)
            _PillButton(
              onTap: onReact,
              highlighted: mine != null,
              semanticLabel: l10n.feedReactAction,
              child: mine != null
                  ? Text(mine, style: const TextStyle(fontSize: 16))
                  : const Icon(Icons.add_reaction_outlined, size: 19, color: AppColors.textMuted),
            ),
          if (entries.isNotEmpty) ...[
            const SizedBox(width: 6),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final entry in entries)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _PillButton(
                          onTap: canReact ? () => onEmojiTap(entry.key) : null,
                          highlighted: entry.key == mine,
                          child: Text(
                            '${entry.key} ${entry.value}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: entry.key == mine ? FontWeight.w800 : FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ] else
            const Spacer(),
          if (onComment != null)
            _PillButton(
              onTap: onComment,
              semanticLabel: l10n.feedCommentAction,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.chat_bubble_outline_rounded, size: 18, color: accent),
                  if (commentCount > 0) ...[
                    const SizedBox(width: 6),
                    Text(
                      '$commentCount',
                      style: TextStyle(color: accent, fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.child,
    required this.onTap,
    this.highlighted = false,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool highlighted;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final accent = context.accentColor;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: highlighted ? accent.withValues(alpha: 0.16) : AppColors.cardElevated,
        shape: StadiumBorder(
          side: BorderSide(
            color: highlighted ? accent.withValues(alpha: 0.55) : AppColors.border,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36, minWidth: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Center(widthFactor: 1, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
