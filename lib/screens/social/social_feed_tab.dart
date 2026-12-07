import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/subscription/subscription_features.dart';
import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../l10n/l10n_extensions.dart';
import '../../models/feed_reaction.dart';
import '../../models/social.dart';
import '../../providers/app_providers.dart';
import '../../widgets/ff/ff_animated_appear.dart';
import '../../widgets/ff/ff_button.dart';
import '../../widgets/ff/ff_empty_state.dart';
import '../../widgets/profile_avatar.dart';
import '../../widgets/social/feed_plan_gate.dart';
import '../../widgets/social/feed_post_card.dart';
import '../../widgets/social/social_filter_chip.dart';
import 'feed_composer_screen.dart';

enum _FeedFilter { all, workouts, achievements, posts }

extension on _FeedFilter {
  bool matches(SocialNotification item) => switch (this) {
        _FeedFilter.all => true,
        _FeedFilter.workouts => item.isWorkoutCompleted,
        _FeedFilter.achievements => item.isMilestoneUnlock || item.isLevelUp || item.isPrUnlock,
        _FeedFilter.posts => item.isUserPost,
      };
}

class SocialFeedTab extends ConsumerStatefulWidget {
  const SocialFeedTab({
    super.key,
    required this.onRefresh,
    this.onFindFriends,
  });

  final Future<void> Function() onRefresh;
  final VoidCallback? onFindFriends;

  @override
  ConsumerState<SocialFeedTab> createState() => _SocialFeedTabState();
}

class _SocialFeedTabState extends ConsumerState<SocialFeedTab> {
  _FeedFilter _filter = _FeedFilter.all;

  /// Publicaciones que ya entraron con animación; al volver a verlas no se repite.
  final _appeared = <String>{};

  void _compose([FeedComposerAction? action]) {
    FeedComposerScreen.open(context, ref, action: action);
  }

  void _openPost(FeedPost post) {
    final id = post.notification.feedPostId ?? post.notification.id;
    context.push('/social/post/$id');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentUserId = ref.watch(authStateProvider).valueOrNull?.session?.user.id;
    final canPost = ref.watch(profileProvider).valueOrNull?.canCreateFeedPosts ?? false;
    final feedAsync = ref.watch(socialFeedProvider);
    final padding = AppTokens.pagePaddingWithBottomInset(
      context,
      base: const EdgeInsets.fromLTRB(16, 12, 16, 24),
    );
    final horizontal = EdgeInsets.symmetric(horizontal: padding.left);

    final List<Widget> content = feedAsync.when(
      skipLoadingOnReload: true,
      loading: () => [
        SliverPadding(
          padding: horizontal,
          sliver: SliverList.separated(
            itemCount: 3,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (_, i) => _FeedPostSkeleton(withMedia: i != 1),
          ),
        ),
      ],
      error: (e, _) => [
        SliverFillRemaining(
          hasScrollBody: false,
          child: FfEmptyState(
            icon: Icons.cloud_off_rounded,
            title: l10n.feedLoadFailed,
            subtitle: l10n.errorGeneric('$e'),
            actionLabel: l10n.feedRetry,
            onAction: () => ref.invalidate(socialFeedProvider),
          ),
        ),
      ],
      data: (items) {
        if (items.isEmpty) {
          return [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FfEmptyState(
                    icon: Icons.dynamic_feed_rounded,
                    title: l10n.emptyFeedTitle,
                    subtitle: l10n.emptyFeedSubtitle,
                    actionLabel: canPost ? l10n.feedEmptyCreatePost : null,
                    onAction: canPost ? _compose : null,
                  ),
                  if (widget.onFindFriends != null) ...[
                    const SizedBox(height: AppTokens.space12),
                    FfButton(
                      label: l10n.feedEmptyFindFriends,
                      variant: canPost ? FfButtonVariant.secondary : FfButtonVariant.primary,
                      icon: Icons.person_search_outlined,
                      onPressed: widget.onFindFriends,
                    ),
                  ],
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ];
        }

        final visible = items.where((post) => _filter.matches(post.notification)).toList();
        if (visible.isEmpty) {
          return [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 80),
                child: Center(
                  child: Text(
                    l10n.feedFilterEmpty,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                  ),
                ),
              ),
            ),
          ];
        }

        return [
          SliverPadding(
            padding: horizontal,
            sliver: SliverList.separated(
              itemCount: visible.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, i) {
                final post = visible[i];
                final id = post.notification.id;
                return _AppearOnce(
                  key: ValueKey(id),
                  index: i,
                  animate: i < 6 && _appeared.add(id),
                  child: FeedPostCard(
                    post: post,
                    currentUserId: currentUserId,
                    onOpen: () => _openPost(post),
                  ),
                );
              },
            ),
          ),
        ];
      },
    );

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(padding.left, padding.top, padding.right, 0),
            sliver: SliverToBoxAdapter(child: _ComposerBar(onCompose: _compose)),
          ),
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.fromLTRB(padding.left, 12, padding.right, 12),
              child: Row(
                children: [
                  for (final filter in _FeedFilter.values)
                    SocialFilterChip(
                      label: switch (filter) {
                        _FeedFilter.all => l10n.feedFilterAll,
                        _FeedFilter.workouts => l10n.feedFilterWorkouts,
                        _FeedFilter.achievements => l10n.feedFilterAchievements,
                        _FeedFilter.posts => l10n.feedFilterPosts,
                      },
                      selected: filter == _filter,
                      onTap: () => setState(() => _filter = filter),
                    ),
                ],
              ),
            ),
          ),
          ...content,
          SliverToBoxAdapter(child: SizedBox(height: padding.bottom)),
        ],
      ),
    );
  }
}

class _AppearOnce extends StatefulWidget {
  const _AppearOnce({
    super.key,
    required this.index,
    required this.animate,
    required this.child,
  });

  final int index;
  final bool animate;
  final Widget child;

  @override
  State<_AppearOnce> createState() => _AppearOnceState();
}

class _AppearOnceState extends State<_AppearOnce> {
  late final bool _animate = widget.animate;

  @override
  Widget build(BuildContext context) {
    if (!_animate) return widget.child;
    return FfAnimatedAppear(index: widget.index, child: widget.child);
  }
}

class _ComposerBar extends ConsumerWidget {
  const _ComposerBar({required this.onCompose});

  final void Function([FeedComposerAction? action]) onCompose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final accent = context.accentColor;
    final profile = ref.watch(profileProvider).valueOrNull;
    final locked = profile != null && !profile.canCreateFeedPosts;
    final name = profile?.displayName ?? l10n.user;

    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: locked ? () => FeedPlanGate.showUpsell(context) : () => onCompose(),
        child: Container(
          padding: EdgeInsets.fromLTRB(12, 10, locked ? 12 : 4, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.8)),
          ),
          child: Row(
            children: [
              ProfileAvatar(avatarUrl: profile?.avatarUrl, radius: 19, fallbackLetter: name),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.feedComposerPrompt,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (locked) ...[
                      const SizedBox(height: 2),
                      Text(
                        l10n.feedComposerLockedSubtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
              if (locked)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: accent.withValues(alpha: 0.45)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lock_rounded, size: 13, color: accent),
                      const SizedBox(width: 5),
                      Text(
                        l10n.feedPlanBadge,
                        style: TextStyle(
                          color: accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                IconButton(
                  tooltip: l10n.feedComposePhoto,
                  onPressed: () => onCompose(FeedComposerAction.photos),
                  icon: Icon(Icons.photo_library_outlined, color: accent),
                ),
                IconButton(
                  tooltip: l10n.feedComposeRoutine,
                  onPressed: () => onCompose(FeedComposerAction.routine),
                  icon: Icon(Icons.fitness_center_rounded, color: accent),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedPostSkeleton extends StatelessWidget {
  const _FeedPostSkeleton({required this.withMedia});

  final bool withMedia;

  @override
  Widget build(BuildContext context) {
    Widget bone({double? width, required double height, double radius = 8}) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(radius),
          ),
        );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.8)),
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Shimmer.fromColors(
        baseColor: AppColors.cardElevated,
        highlightColor: AppColors.border,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                bone(width: 40, height: 40, radius: 20),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bone(width: 120, height: 12),
                    const SizedBox(height: 6),
                    bone(width: 60, height: 10),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (withMedia)
              AspectRatio(aspectRatio: 4 / 4.2, child: bone(height: double.infinity, radius: 14))
            else ...[
              bone(height: 12),
              const SizedBox(height: 8),
              bone(width: 220, height: 12),
              const SizedBox(height: 14),
              bone(height: 84, radius: 14),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                bone(width: 56, height: 32, radius: 16),
                const SizedBox(width: 8),
                bone(width: 56, height: 32, radius: 16),
                const Spacer(),
                bone(width: 48, height: 32, radius: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
