import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';

import '../core/subscription/billing_products.dart';
import '../core/subscription/store_entitlement.dart';
import '../models/profile.dart';
import 'profile_service.dart';

enum BillingOutcome {
  success,
  cancelled,
  pending,
  unavailable,
  error,
  restored,
  none,
}

class BillingFlowResult {
  const BillingFlowResult(this.outcome, {this.tier, this.message});

  final BillingOutcome outcome;
  final SubscriptionTier? tier;
  final String? message;
}

/// Play Billing / StoreKit. Las cortesías (`courtesy`) no se pisan.
/// Un Pro por referidos (`referral`) sí lo reemplaza una compra de tienda.
/// Una compra del teléfono solo marca la cuenta que la compró.
class BillingService {
  BillingService(this._profileService);

  final ProfileService _profileService;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final Map<String, Completer<BillingFlowResult>> _pending = {};
  bool _listening = false;

  static bool get isSupported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  void ensureListening() {
    if (_listening || !isSupported) return;
    _listening = true;
    _subscription = InAppPurchase.instance.purchaseStream.listen(
      (purchases) => unawaited(_onPurchases(purchases)),
      onError: (_) {},
    );
  }

  Future<void> startForUser() async {
    if (!isSupported) return;
    ensureListening();
    await _syncAndroidPurchases();
    await _syncIosEntitlements();
  }

  Future<BillingFlowResult> purchase(SubscriptionTier tier) async {
    if (!isSupported) {
      return const BillingFlowResult(BillingOutcome.unavailable);
    }
    ensureListening();
    final targetId = BillingProducts.productIdFor(tier);
    if (targetId == null) {
      return const BillingFlowResult(BillingOutcome.error);
    }

    final available = await InAppPurchase.instance.isAvailable();
    if (!available) {
      return const BillingFlowResult(BillingOutcome.unavailable);
    }

    final response = await InAppPurchase.instance.queryProductDetails({targetId});

    if (response.productDetails.isEmpty) {
      return const BillingFlowResult(
        BillingOutcome.unavailable,
        message: 'product_missing',
      );
    }

    final completer = Completer<BillingFlowResult>();
    _pending[targetId] = completer;
    final started = await InAppPurchase.instance.buyNonConsumable(
      purchaseParam: await _purchaseParam(response.productDetails.first),
    );
    if (!started) {
      _pending.remove(targetId);
      return const BillingFlowResult(BillingOutcome.error);
    }
    return completer.future.timeout(
      const Duration(minutes: 3),
      onTimeout: () {
        _pending.remove(targetId);
        return const BillingFlowResult(BillingOutcome.cancelled);
      },
    );
  }

  Future<BillingFlowResult> restore() async {
    if (!isSupported) {
      return const BillingFlowResult(BillingOutcome.unavailable);
    }
    ensureListening();
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await _refreshIosWithAppleId();
    }
    await InAppPurchase.instance.restorePurchases();
    if (defaultTargetPlatform == TargetPlatform.android) {
      await _syncAndroidPurchases();
    }
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final after = await _profileService.getProfile();
    if (after != null && !after.subscriptionTier.isFree) {
      return BillingFlowResult(
        BillingOutcome.restored,
        tier: after.subscriptionTier,
      );
    }
    return const BillingFlowResult(BillingOutcome.none);
  }

  Future<PurchaseParam> _purchaseParam(ProductDetails details) async {
    final profile = await _profileService.getProfile();
    if (defaultTargetPlatform == TargetPlatform.android &&
        details is GooglePlayProductDetails) {
      return GooglePlayPurchaseParam(
        productDetails: details,
        applicationUserName: profile?.id,
        offerToken: details.offerToken,
      );
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return AppStorePurchaseParam(
        productDetails: details,
        applicationUserName: profile?.id,
      );
    }
    return PurchaseParam(productDetails: details);
  }

  Future<void> _syncAndroidPurchases() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final addition = InAppPurchase.instance
          .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
      final response = await addition.queryPastPurchases();
      if (response.error != null) return;
      await _onPurchases(response.pastPurchases);
    } catch (_) {}
  }

  /// Lee las compras ya guardadas en el dispositivo. No pide la contraseña de Apple.
  Future<void> _syncIosEntitlements() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    try {
      await InAppPurchase.instance.restorePurchases();
    } catch (_) {}
  }

  /// AppStore.sync() muestra el diálogo de la cuenta de Apple. Solo al restaurar a mano.
  Future<void> _refreshIosWithAppleId() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    try {
      final addition = InAppPurchase.instance
          .getPlatformAddition<InAppPurchaseStoreKitPlatformAddition>();
      await addition.sync();
    } catch (_) {}
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    final profile = await _profileService.getProfile();

    for (final purchase in purchases) {
      final completer = _pending.remove(purchase.productID);
      void finish(BillingFlowResult result) {
        if (completer != null && !completer.isCompleted) {
          completer.complete(result);
        }
      }

      switch (purchase.status) {
        case PurchaseStatus.pending:
          finish(const BillingFlowResult(BillingOutcome.pending));
        case PurchaseStatus.error:
          finish(
            BillingFlowResult(
              BillingOutcome.error,
              message: purchase.error?.message,
            ),
          );
        case PurchaseStatus.canceled:
          finish(const BillingFlowResult(BillingOutcome.cancelled));
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          final tier = BillingProducts.tierForProduct(purchase.productID);
          final ownsProduct = profile != null &&
              profile.subscriptionSource == SubscriptionSource.iap &&
              profile.subscriptionProductId == purchase.productID;
          final eligible = tier != null &&
              profile != null &&
              profile.subscriptionSource != SubscriptionSource.courtesy &&
              StoreEntitlement.shouldClaim(
                boundAccountId: _boundAccountId(purchase),
                userId: profile.id,
                profileAlreadyOwnsProduct: ownsProduct,
                launchedThisSession: completer != null,
                purchasedAt: _purchasedAt(purchase),
                now: DateTime.now(),
              );
          final claimed = eligible && await _claimPurchase(purchase);
          finish(
            claimed
                ? BillingFlowResult(BillingOutcome.success, tier: tier)
                : const BillingFlowResult(BillingOutcome.none),
          );
      }

      if (purchase.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(purchase);
      }
    }
  }

  String? _boundAccountId(PurchaseDetails purchase) {
    if (purchase is GooglePlayPurchaseDetails) {
      final id = purchase.billingClientPurchase.obfuscatedAccountId?.trim();
      if (id != null && id.isNotEmpty) return id;
    }
    if (purchase is SK2PurchaseDetails) {
      final id = purchase.appAccountToken?.trim();
      if (id != null && id.isNotEmpty) return id;
    }
    if (purchase is AppStorePurchaseDetails) {
      final id =
          purchase.skPaymentTransaction.payment.applicationUsername?.trim();
      if (id != null && id.isNotEmpty) return id;
    }
    return null;
  }

  DateTime? _purchasedAt(PurchaseDetails purchase) {
    final millis = int.tryParse(purchase.transactionDate ?? '');
    if (millis == null || millis <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
  }

  String? _purchaseToken(PurchaseDetails purchase) {
    if (purchase is GooglePlayPurchaseDetails) {
      final token = purchase.verificationData.serverVerificationData.trim();
      if (token.length >= 8) return token;
    }
    final id = purchase.purchaseID?.trim();
    if (id != null && id.length >= 8) return id;
    return null;
  }

  Future<bool> _claimPurchase(PurchaseDetails purchase) async {
    final token = _purchaseToken(purchase);
    if (token == null) return false;
    return _profileService.claimStoreEntitlement(
      purchaseToken: token,
      productId: purchase.productID,
      purchasedAt: _purchasedAt(purchase),
    );
  }

  void dispose() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    _listening = false;
  }
}
