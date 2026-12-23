import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_scaffold.dart';
import '../l10n/l10n_extensions.dart';
import '../providers/app_providers.dart';
import '../services/food_xp_service.dart';

/// Muestra el XP de la meta de comida y refresca el nivel.
class FoodXpNoticeHost extends ConsumerStatefulWidget {
  const FoodXpNoticeHost({super.key});

  @override
  ConsumerState<FoodXpNoticeHost> createState() => _FoodXpNoticeHostState();
}

class _FoodXpNoticeHostState extends ConsumerState<FoodXpNoticeHost> {
  @override
  void initState() {
    super.initState();
    foodXpAwardNotice.addListener(_onAward);
  }

  @override
  void dispose() {
    foodXpAwardNotice.removeListener(_onAward);
    super.dispose();
  }

  void _onAward() {
    final notice = foodXpAwardNotice.value;
    if (notice == null || !mounted) return;
    foodXpAwardNotice.value = null;
    ref.invalidate(profileProvider);
    final l10n = context.l10n;
    final text = notice.leveledUp
        ? '${l10n.foodGoalXpEarned(notice.xp)} ${l10n.levelUp}'
        : l10n.foodGoalXpEarned(notice.xp);
    rootScaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
