import '../core/constants/feed_reactions.dart';
import 'social.dart';

class FeedReactionRow {
  final String postId;
  final String userId;
  final String emoji;

  const FeedReactionRow({
    required this.postId,
    required this.userId,
    required this.emoji,
  });

  factory FeedReactionRow.fromJson(Map<String, dynamic> json) {
    return FeedReactionRow(
      postId: json['post_id'] as String,
      userId: json['user_id'] as String,
      emoji: json['emoji'] as String,
    );
  }
}

class FeedCommentReactionRow {
  final String commentId;
  final String userId;
  final String emoji;

  const FeedCommentReactionRow({
    required this.commentId,
    required this.userId,
    required this.emoji,
  });

  factory FeedCommentReactionRow.fromJson(Map<String, dynamic> json) {
    return FeedCommentReactionRow(
      commentId: json['comment_id'] as String,
      userId: json['user_id'] as String,
      emoji: json['emoji'] as String,
    );
  }
}

class FeedReactionSummary {
  final Map<String, int> counts;
  final String? myEmoji;

  const FeedReactionSummary({
    this.counts = const {},
    this.myEmoji,
  });

  static const empty = FeedReactionSummary();

  bool get hasAny => counts.values.any((c) => c > 0);

  int get total => counts.values.fold(0, (sum, c) => sum + (c > 0 ? c : 0));

  /// Lo que se ve justo después de tocar [emoji], antes de que responda el servidor.
  FeedReactionSummary toggled(String emoji) {
    final next = Map<String, int>.from(counts);
    void bump(String key, int delta) {
      final value = (next[key] ?? 0) + delta;
      if (value > 0) {
        next[key] = value;
      } else {
        next.remove(key);
      }
    }

    if (myEmoji == emoji) {
      bump(emoji, -1);
      return FeedReactionSummary(counts: next);
    }
    if (myEmoji != null) bump(myEmoji!, -1);
    bump(emoji, 1);
    return FeedReactionSummary(counts: next, myEmoji: emoji);
  }

  List<MapEntry<String, int>> get sortedEntries {
    final entries = counts.entries.where((e) => e.value > 0).toList();
    entries.sort((a, b) {
      final orderA = FeedReactions.emojis.indexOf(a.key);
      final orderB = FeedReactions.emojis.indexOf(b.key);
      return orderA.compareTo(orderB);
    });
    return entries;
  }

  static Map<String, FeedReactionSummary> aggregate(
    List<FeedReactionRow> rows, {
    required String? currentUserId,
  }) {
    final grouped = <String, List<FeedReactionRow>>{};
    for (final row in rows) {
      grouped.putIfAbsent(row.postId, () => []).add(row);
    }

    return {
      for (final entry in grouped.entries)
        entry.key: _summaryFor(entry.value, currentUserId: currentUserId),
    };
  }

  static FeedReactionSummary _summaryFor(
    List<FeedReactionRow> rows, {
    required String? currentUserId,
  }) {
    final counts = <String, int>{};
    String? myEmoji;

    for (final row in rows) {
      counts[row.emoji] = (counts[row.emoji] ?? 0) + 1;
      if (currentUserId != null && row.userId == currentUserId) {
        myEmoji = row.emoji;
      }
    }

    return FeedReactionSummary(counts: counts, myEmoji: myEmoji);
  }

  static Map<String, FeedReactionSummary> aggregateComments(
    List<FeedCommentReactionRow> rows, {
    required String? currentUserId,
  }) {
    final grouped = <String, List<FeedCommentReactionRow>>{};
    for (final row in rows) {
      grouped.putIfAbsent(row.commentId, () => []).add(row);
    }

    return {
      for (final entry in grouped.entries)
        entry.key: _summaryForComment(entry.value, currentUserId: currentUserId),
    };
  }

  static FeedReactionSummary _summaryForComment(
    List<FeedCommentReactionRow> rows, {
    required String? currentUserId,
  }) {
    final counts = <String, int>{};
    String? myEmoji;

    for (final row in rows) {
      counts[row.emoji] = (counts[row.emoji] ?? 0) + 1;
      if (currentUserId != null && row.userId == currentUserId) {
        myEmoji = row.emoji;
      }
    }

    return FeedReactionSummary(counts: counts, myEmoji: myEmoji);
  }
}

/// Foto de una publicación. La ruta sirve de clave de caché: la URL firmada cambia.
class FeedImage {
  final String path;
  final String url;

  const FeedImage({required this.path, required this.url});
}

class FeedPost {
  final SocialNotification notification;
  final FeedReactionSummary reactions;
  final List<FeedImage> images;
  final int commentCount;

  const FeedPost({
    required this.notification,
    required this.reactions,
    this.images = const [],
    this.commentCount = 0,
  });
}
