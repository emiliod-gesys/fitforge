import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

import '../core/subscription/subscription_features.dart';
import '../models/profile.dart';
import 'profile_service.dart';
import 'supabase_service.dart';

/// Estado de uso diario del Coach IA.
class CoachUsageStatus {
  const CoachUsageStatus({
    required this.used,
    required this.limit,
    required this.hasUserOwnedApiKey,
  });

  final int used;
  final int? limit;
  final bool hasUserOwnedApiKey;

  bool get isUnlimited => limit == null;

  int get remaining {
    if (isUnlimited) return 999999;
    return (limit! - used).clamp(0, limit!);
  }

  bool get canSend => isUnlimited || remaining > 0;
}

/// Cuenta mensajes del Coach IA por día (sincronizado con servidor + espejo local offline).
class CoachUsageService {
  static const _countKey = 'coach_daily_message_count';
  static const _dateKey = 'coach_daily_message_date';

  Future<bool> hasUserOwnedApiKey(
    UserProfile? profile,
    ProfileService profileService,
  ) async {
    if (profile == null) return false;
    final provider = profile.aiProvider;
    if (provider == AiProvider.none) return false;
    final stored = await profileService.getUserStoredApiKey(provider);
    return stored != null && stored.isNotEmpty;
  }

  int? effectiveDailyLimit(
    UserProfile? profile, {
    required bool hasUserOwnedApiKey,
  }) {
    final tier = profile?.subscriptionTier ?? SubscriptionTier.free;
    if (tier.isFree && hasUserOwnedApiKey) return null;
    return tier.coachDailyMessageLimit;
  }

  Future<CoachUsageStatus> getStatus(
    UserProfile? profile,
    ProfileService profileService,
  ) async {
    final ownsKey = await hasUserOwnedApiKey(profile, profileService);
    final limit = effectiveDailyLimit(profile, hasUserOwnedApiKey: ownsKey);
    if (limit == null) {
      return CoachUsageStatus(used: 0, limit: null, hasUserOwnedApiKey: ownsKey);
    }

    final localUsed = await _todayCount();
    final remoteUsed = await _fetchServerCount(increment: false);
    final effectiveUsed = remoteUsed != null
        ? math.max(localUsed, remoteUsed)
        : localUsed;
    if (effectiveUsed > localUsed) {
      await _setLocalTodayCount(effectiveUsed);
    }
    return CoachUsageStatus(
      used: effectiveUsed,
      limit: limit,
      hasUserOwnedApiKey: ownsKey,
    );
  }

  Future<bool> canSendMessage(
    UserProfile? profile,
    ProfileService profileService,
  ) async {
    final status = await getStatus(profile, profileService);
    return status.canSend;
  }

  Future<void> recordMessage() async {
    final localCount = await _todayCount() + 1;
    await _setLocalTodayCount(localCount);
    final remoteCount = await _fetchServerCount(increment: true);
    if (remoteCount != null && remoteCount > localCount) {
      await _setLocalTodayCount(remoteCount);
    }
  }

  Future<int?> _fetchServerCount({required bool increment}) async {
    if (!SupabaseService.isAuthenticated) return null;
    try {
      final result = await SupabaseService.client.rpc(
        'get_or_increment_coach_usage',
        params: {'p_increment': increment},
      );
      if (result is Map) {
        final used = (result['used'] as num?)?.toInt();
        return used;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _setLocalTodayCount(int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dateKey, _todayKey());
    await prefs.setInt(_countKey, count);
  }

  Future<int> _todayCount() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    final storedDate = prefs.getString(_dateKey);
    if (storedDate != today) return 0;
    return prefs.getInt(_countKey) ?? 0;
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
