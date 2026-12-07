/// Configuración del feed social (publicaciones efímeras).
abstract final class SocialFeed {
  static const maxAge = Duration(days: 7);

  static const feedTypes = [
    'workout_completed',
    'milestone_unlocked',
    'level_up',
    'pr_unlocked',
    'user_post',
  ];

  /// Tipos que aparecen en la campana de notificaciones (no en el feed).
  static const bellTypes = [
    'friend_request',
    'feed_comment',
    'feed_reaction',
    'feed_comment_reaction',
    'routine_share',
    'trainer_request',
  ];

  /// Publicaciones a mano, solo con plan de pago (lo valida también el servidor).
  static const maxPostLength = 500;

  /// Longitud como la cuenta Postgres (`char_length`): un emoji compuesto
  /// suma varios.
  static int postLength(String text) => text.runes.length;

  static const maxPostPhotos = 4;

  static const maxCommentLength = 300;

  static DateTime cutoffSince([DateTime? now]) {
    return (now ?? DateTime.now()).toUtc().subtract(maxAge);
  }
}
