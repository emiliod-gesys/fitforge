import 'package:flutter/foundation.dart';

import 'supabase_service.dart';

/// Aviso de XP ganado al cumplir la meta de comida del día.
final foodXpAwardNotice = ValueNotifier<FoodXpAwardNotice?>(null);

class FoodXpAwardNotice {
  final int xp;
  final bool leveledUp;

  const FoodXpAwardNotice({required this.xp, required this.leveledUp});
}

class FoodXpService {
  final _client = SupabaseService.client;

  /// Otorga o revierte el XP del día local de [instant].
  Future<void> syncForInstant(DateTime instant) async {
    if (_client.auth.currentUser == null) return;
    final local = instant.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    final offset = DateTime(day.year, day.month, day.day, 12).timeZoneOffset.inMinutes;
    final date =
        '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

    try {
      final raw = await _client.rpc(
        'sync_food_day_xp',
        params: {
          'p_day': date,
          'p_offset_minutes': offset,
        },
      );
      if (raw is! Map) return;
      final delta = (raw['xp_delta'] as num?)?.toInt() ?? 0;
      if (delta <= 0) return;
      foodXpAwardNotice.value = FoodXpAwardNotice(
        xp: delta,
        leveledUp: raw['leveled_up'] == true,
      );
    } catch (error, stack) {
      debugPrint('Food XP sync failed: $error\n$stack');
    }
  }
}
