import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/profile_completeness.dart';
import '../core/content/fitness_daily_tips.dart';
import '../l10n/l10n_extensions.dart';
import '../models/profile.dart';
import '../providers/app_providers.dart';
import '../services/daily_tip_preferences.dart';
import '../services/trial_end_offer_store.dart';
import 'daily_tip_dialog.dart';
import 'profile/weight_update_dialog.dart';
import 'subscription/plan_upgrade_sheet.dart';

/// Muestra onboarding obligatorio o actualización de peso al abrir la app.
class ProfileGateListener extends ConsumerStatefulWidget {
  const ProfileGateListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ProfileGateListener> createState() => _ProfileGateListenerState();
}

class _ProfileGateListenerState extends ConsumerState<ProfileGateListener>
    with WidgetsBindingObserver {
  bool _gateRunning = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual<AsyncValue<UserProfile?>>(
      profileProvider,
      (previous, next) {
        next.whenData((profile) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _runGates(profile);
          });
        });
      },
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    reconcileFoodSelectedDay(ref);
    final profile = ref.read(profileProvider).valueOrNull;
    if (profile == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runGates(profile);
    });
  }

  Future<void> _runGates(UserProfile? profile) async {
    if (_gateRunning || !mounted || profile == null) return;

    _gateRunning = true;
    try {
      var profile = ref.read(profileProvider).valueOrNull;
      if (profile == null) return;

      if (ProfileCompleteness.needsOnboarding(profile)) {
        return;
      }

      final lastWeightAt = await ref.read(profileServiceProvider).getLastWeightMeasuredAt();
      if (!mounted) return;

      if (!profile.isMinor && ProfileCompleteness.needsWeightUpdate(lastWeightAt)) {
        await _showWeightUpdate(profile);
        if (!mounted) return;
        profile = ref.read(profileProvider).valueOrNull;
        if (profile == null) return;
      }

      if (await _maybeShowTrialEndedOffer(profile)) return;
      await _maybeShowDailyTip(profile);
    } finally {
      _gateRunning = false;
    }
  }

  Future<bool> _maybeShowTrialEndedOffer(UserProfile profile) async {
    final endedAt = await TrialEndOfferStore.take(profile.id);
    if (endedAt == null || !profile.subscriptionTier.isFree || !mounted) {
      return false;
    }
    var workouts = 0;
    try {
      workouts = await ref
          .read(profileServiceProvider)
          .completedWorkoutsInWeekBefore(endedAt);
    } catch (_) {}
    if (!mounted) return false;
    final l10n = context.l10n;
    await PlanUpgradeSheet.show(
      context,
      title: l10n.trialEndedTitle,
      subtitle: workouts > 0
          ? l10n.trialEndedSubtitleWorkouts(workouts)
          : l10n.trialEndedSubtitle,
    );
    return true;
  }

  Future<void> _showWeightUpdate(UserProfile profile) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (_) => PopScope(
        canPop: false,
        child: WeightUpdateDialog(profile: profile),
      ),
    );
  }

  Future<void> _maybeShowDailyTip(UserProfile profile) async {
    if (!await DailyTipPreferences.shouldShowToday()) return;
    if (!mounted) return;

    final tip = FitnessDailyTips.pickFor(
      date: DateTime.now(),
      userId: profile.id,
      fitnessGoal: profile.fitnessGoal,
      isYouth: profile.isMinor,
    );

    final languageCode = ref.read(preferredLanguageProvider);
    await showDailyTipDialog(
      context,
      tip: tip,
      languageCode: languageCode,
    );
    if (!mounted) return;
    await DailyTipPreferences.markShownToday();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
