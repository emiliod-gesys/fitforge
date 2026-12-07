import 'package:shared_preferences/shared_preferences.dart';

/// Recuerda que una cortesía con fecha terminó para ofrecer los planes una vez.
abstract final class TrialEndOfferStore {
  static String _key(String userId) => 'trial_end_offer_pending_$userId';

  static Future<void> markPending(String userId, DateTime expiredAt) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(userId), expiredAt.toUtc().toIso8601String());
  }

  /// Devuelve cuándo terminó la cortesía y borra la marca.
  static Future<DateTime?> take(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(userId));
    if (raw == null) return null;
    await prefs.remove(_key(userId));
    return DateTime.tryParse(raw) ?? DateTime.now().toUtc();
  }
}
