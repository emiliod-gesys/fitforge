import 'package:fitforge/core/subscription/subscription_features.dart';
import 'package:fitforge/models/profile.dart';
import 'package:flutter_test/flutter_test.dart';

UserProfile _profile({
  SubscriptionTier tier = SubscriptionTier.free,
  AiProvider aiProvider = AiProvider.none,
  bool hasAiKey = false,
  SubscriptionSource source = SubscriptionSource.none,
  DateTime? expiresAt,
}) {
  return UserProfile(
    id: 'u1',
    createdAt: DateTime.utc(2026, 1, 1),
    aiProvider: aiProvider,
    hasAiKey: hasAiKey,
    subscriptionTier: tier,
    subscriptionSource: source,
    subscriptionExpiresAt: expiresAt,
  );
}

void main() {
  group('ProfileSubscriptionAccess', () {
    test('free without API key keeps AI features locked', () {
      final profile = _profile();

      expect(profile.hasUserOwnedApiKey, isFalse);
      expect(profile.canUseProactiveAi, isFalse);
      expect(profile.canUseFoodPhotoAi, isFalse);
    });

    test('free with own API key unlocks proactive AI and food photo', () {
      final profile = _profile(
        aiProvider: AiProvider.openai,
        hasAiKey: true,
      );

      expect(profile.hasUserOwnedApiKey, isTrue);
      expect(profile.canUseProactiveAi, isTrue);
      expect(profile.canUseFoodPhotoAi, isTrue);
    });

    test('gymrat keeps food photo locked without pro', () {
      final profile = _profile(
        tier: SubscriptionTier.gymrat,
        hasAiKey: true,
      );

      expect(profile.canUseProactiveAi, isTrue);
      expect(profile.canUseFoodPhotoAi, isFalse);
      expect(profile.canUseFoodBarcode, isTrue);
    });

    test('free locks barcode scan', () {
      final profile = _profile();
      expect(profile.canUseFoodBarcode, isFalse);
    });

    test('gymrat pro includes all AI features', () {
      final profile = _profile(tier: SubscriptionTier.gymratPro);

      expect(profile.canUseProactiveAi, isTrue);
      expect(profile.canUseFoodPhotoAi, isTrue);
      expect(profile.canUseFoodBarcode, isTrue);
    });
  });

  group('canCreateFeedPosts', () {
    test('free only shares automatic cards', () {
      expect(_profile().canCreateFeedPosts, isFalse);
    });

    test('paid plans can post', () {
      expect(_profile(tier: SubscriptionTier.gymrat).canCreateFeedPosts, isTrue);
      expect(_profile(tier: SubscriptionTier.gymratPro).canCreateFeedPosts, isTrue);
    });

    test('active courtesy can post', () {
      final profile = _profile(
        tier: SubscriptionTier.gymrat,
        source: SubscriptionSource.courtesy,
        expiresAt: DateTime.now().toUtc().add(const Duration(days: 3)),
      );
      expect(profile.canCreateFeedPosts, isTrue);
    });

    test('expired courtesy counts as free', () {
      final profile = _profile(
        tier: SubscriptionTier.gymratPro,
        source: SubscriptionSource.courtesy,
        expiresAt: DateTime.now().toUtc().subtract(const Duration(minutes: 1)),
      );
      expect(profile.canCreateFeedPosts, isFalse);
    });
  });
}
