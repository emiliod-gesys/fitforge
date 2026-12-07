import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/subscription/subscription_features.dart';
import '../../l10n/l10n_extensions.dart';
import '../../models/profile.dart';
import '../../providers/app_providers.dart';
import '../subscription/plan_upgrade_sheet.dart';

/// Publicar a mano es de Gymrat y Gymrat Pro. En gratis el feed comparte solo
/// la tarjeta del entreno y los logros.
abstract final class FeedPlanGate {
  static Future<UserProfile?> _profile(WidgetRef ref) async {
    try {
      return await ref.read(profileProvider.future);
    } catch (_) {
      return ref.read(profileProvider).valueOrNull;
    }
  }

  /// `true` si puede publicar; si no, muestra los planes.
  static Future<bool> ensureCanPost(BuildContext context, WidgetRef ref) async {
    final profile = await _profile(ref);
    if (profile?.canCreateFeedPosts ?? false) return true;
    if (context.mounted) await showUpsell(context);
    return false;
  }

  static Future<void> showUpsell(BuildContext context) {
    final l10n = context.l10n;
    return PlanUpgradeSheet.show(
      context,
      title: l10n.feedPlanGateTitle,
      subtitle: l10n.feedPlanGateSubtitle,
    );
  }
}
