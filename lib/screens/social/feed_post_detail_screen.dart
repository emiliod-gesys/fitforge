import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/social_feed.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/l10n_extensions.dart';
import '../../models/feed_comment.dart';
import '../../providers/app_providers.dart';
import '../../widgets/fitforge_app_bar.dart';
import '../../widgets/fitforge_loading_indicator.dart';
import '../../widgets/profile_avatar.dart';
import '../../widgets/social/feed_post_card.dart';
import '../../widgets/social/feed_reaction_picker.dart';

class FeedPostDetailScreen extends ConsumerStatefulWidget {
  const FeedPostDetailScreen({super.key, required this.postId});

  final String postId;

  @override
  ConsumerState<FeedPostDetailScreen> createState() => _FeedPostDetailScreenState();
}

class _FeedPostDetailScreenState extends ConsumerState<FeedPostDetailScreen> {
  final _commentController = TextEditingController();
  final _commentFocus = FocusNode();
  bool _submitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocus.dispose();
    super.dispose();
  }

  Future<void> _submitComment(FeedPostDetailData detail) async {
    final body = _commentController.text.trim();
    final postId = detail.commentPostId;
    if (body.isEmpty || _submitting || postId == null) return;

    final l10n = context.l10n;
    setState(() => _submitting = true);
    try {
      await ref.read(socialServiceProvider).addFeedComment(
            postId: postId,
            body: body,
          );
      _commentController.clear();
      ref.invalidate(feedPostDetailProvider(widget.postId));
      ref.invalidate(socialFeedProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.feedCommentFailed('$e'))),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _confirmDeleteComment(FeedComment comment) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.feedDeleteCommentTitle),
        content: Text(l10n.feedDeleteCommentBody),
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

    try {
      await ref.read(socialServiceProvider).deleteFeedComment(comment.id);
      ref.invalidate(feedPostDetailProvider(widget.postId));
      ref.invalidate(socialFeedProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.feedCommentDeleted)),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorGeneric('$e'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentUserId = ref.watch(authStateProvider).valueOrNull?.session?.user.id;
    final detailAsync = ref.watch(feedPostDetailProvider(widget.postId));

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: FitForgeAppBar(title: l10n.feedPostDetailTitle),
      body: detailAsync.when(
        skipLoadingOnReload: true,
        data: (detail) {
          if (detail == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  l10n.feedPostNotFound,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  children: [
                    FeedPostCard(
                      post: detail.post,
                      currentUserId: currentUserId,
                      postId: detail.commentPostId,
                      detailRouteId: widget.postId,
                      expandText: true,
                      onComment: detail.canComment ? _commentFocus.requestFocus : null,
                      onDeleted: () {
                        if (mounted) context.pop();
                      },
                    ),
                    const SizedBox(height: 22),
                    Text(
                      l10n.feedCommentsTitle(detail.comments.length),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    if (detail.comments.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 12),
                        child: Column(
                          children: [
                            Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 34,
                              color: AppColors.textMuted.withValues(alpha: 0.7),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              l10n.feedCommentsEmpty,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppColors.textMuted, height: 1.35),
                            ),
                          ],
                        ),
                      )
                    else
                      for (final comment in detail.comments)
                        _CommentTile(
                          comment: comment,
                          currentUserId: currentUserId,
                          postRouteId: widget.postId,
                          onDelete: () => _confirmDeleteComment(comment),
                        ),
                  ],
                ),
              ),
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.black,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                    child: detail.canComment
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _commentController,
                                  focusNode: _commentFocus,
                                  maxLength: SocialFeed.maxCommentLength,
                                  maxLines: 4,
                                  minLines: 1,
                                  enabled: !_submitting,
                                  textCapitalization: TextCapitalization.sentences,
                                  textInputAction: TextInputAction.send,
                                  onChanged: (_) => setState(() {}),
                                  onSubmitted: (_) => _submitComment(detail),
                                  decoration: InputDecoration(
                                    hintText: l10n.feedCommentHint,
                                    counterText: '',
                                    isDense: true,
                                    filled: true,
                                    fillColor: AppColors.card,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(22),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              IconButton.filled(
                                tooltip: l10n.feedCommentAction,
                                onPressed: _submitting || _commentController.text.trim().isEmpty
                                    ? null
                                    : () => _submitComment(detail),
                                icon: _submitting
                                    ? SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Theme.of(context).colorScheme.onPrimary,
                                        ),
                                      )
                                    : const Icon(Icons.arrow_upward_rounded),
                              ),
                            ],
                          )
                        : Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              l10n.feedCommentsUnavailable,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                            ),
                          ),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: FitForgeLoadingIndicator(size: 100)),
        error: (e, _) => Center(child: Text(l10n.errorGeneric('$e'))),
      ),
    );
  }
}

class _CommentTile extends ConsumerWidget {
  const _CommentTile({
    required this.comment,
    required this.currentUserId,
    required this.postRouteId,
    required this.onDelete,
  });

  final FeedComment comment;
  final String? currentUserId;
  final String postRouteId;
  final VoidCallback onDelete;

  bool get _isOwn => currentUserId != null && comment.userId == currentUserId;

  void _openProfile(BuildContext context) {
    if (comment.userId.isEmpty) return;
    if (_isOwn) {
      context.push('/profile');
    } else {
      context.push('/social/friend/${comment.userId}');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final authorName = comment.author?.label ?? l10n.user;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _openProfile(context),
            child: ProfileAvatar(
              avatarUrl: comment.author?.avatarUrl,
              radius: 17,
              fallbackLetter: authorName,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Material(
                  color: AppColors.card,
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                    topLeft: Radius.circular(4),
                  ),
                  child: InkWell(
                    onLongPress: () => FeedReactionPicker.show(
                      context,
                      ref,
                      commentId: comment.id,
                      selectedEmoji: comment.reactions.myEmoji,
                      refreshPostDetailId: postRouteId,
                    ),
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                      topLeft: Radius.circular(4),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () => _openProfile(context),
                            child: Text(
                              authorName,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(comment.body, style: const TextStyle(height: 1.38, fontSize: 14.5)),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 4, top: 2),
                  child: Row(
                    children: [
                      Text(
                        l10n.timeAgo(comment.createdAt),
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                      ),
                      const SizedBox(width: 4),
                      TextButton(
                        onPressed: () => FeedReactionPicker.show(
                          context,
                          ref,
                          commentId: comment.id,
                          selectedEmoji: comment.reactions.myEmoji,
                          refreshPostDetailId: postRouteId,
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textMuted,
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          minimumSize: const Size(0, 30),
                          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                        child: Text(l10n.feedReactAction),
                      ),
                      if (_isOwn)
                        TextButton(
                          onPressed: onDelete,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.textMuted,
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            minimumSize: const Size(0, 30),
                            textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                          child: Text(l10n.delete),
                        ),
                    ],
                  ),
                ),
                FeedReactionBar(
                  compact: true,
                  entries: comment.reactions.sortedEntries,
                  myEmoji: comment.reactions.myEmoji,
                  onEmojiTap: (emoji) async {
                    await ref.read(socialServiceProvider).toggleFeedCommentReaction(
                          commentId: comment.id,
                          emoji: emoji,
                        );
                    ref.invalidate(feedPostDetailProvider(postRouteId));
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
