import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';

import '../core/subscription/billing_products.dart';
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

  Future<BillingFlowResult> purchase(
    SubscriptionTier tier, {
    BillingCycle cycle = BillingCycle.monthly,
  }) async {
    if (!isSupported) {
      return const BillingFlowResult(BillingOutcome.unavailable);
    }
    ensureListening();
    final primaryId = BillingProducts.productIdFor(tier, cycle: cycle);
    if (primaryId == null) {
      return const BillingFlowResult(BillingOutcome.error);
    }

    final available = await InAppPurchase.instance.isAvailable();
    if (!available) {
      return const BillingFlowResult(BillingOutcome.unavailable);
    }

    var targetId = primaryId;
    var response = await InAppPurchase.instance.queryProductDetails({targetId});
    // Si el SKU anual aún no fue publicado en la tienda, cae de forma limpia al mensual.
    if (response.productDetails.isEmpty && cycle == BillingCycle.annual) {
      final monthlyFallback =
          BillingProducts.productIdFor(tier, cycle: BillingCycle.monthly);
      if (monthlyFallback != null) {
        targetId = monthlyFallback;
        response =
            await InAppPurchase.instance.queryProductDetails({targetId});
      }
    }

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
    if (defaultTargetPlatform == TargetPlatform.android &&
        details is GooglePlayProductDetails) {
      return GooglePlayPurchaseParam(
        productDetails: details,
        offerToken: details.offerToken,
      );
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final profile = await _profileService.getProfile();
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
    SubscriptionTier? best;
    String? bestProduct;
    String? bestTransactionDate;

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
          if (tier != null &&
              (best == null ||
                  BillingProducts.rank(tier) > BillingProducts.rank(best))) {
            best = tier;
            bestProduct = purchase.productID;
            bestTransactionDate = purchase.transactionDate;
          }
          finish(BillingFlowResult(BillingOutcome.success, tier: tier));
      }

      if (purchase.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(purchase);
      }
    }

    if (best != null && bestProduct != null) {
      await _applyStoreTier(
        best,
        bestProduct,
        transactionDate: bestTransactionDate,
      );
    }
  }

  DateTime? _estimateExpiry(String productId, String? transactionDate) {
    final millis = transactionDate != null ? int.tryParse(transactionDate) : null;
    final start = millis != null && millis > 0
        ? DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true)
        : DateTime.now().toUtc();
    final window = BillingProducts.isAnnualProduct(productId)
        ? const Duration(days: 367)
        : const Duration(days: 33);
    final candidate = start.add(window);
    if (candidate.isBefore(DateTime.now().toUtc())) {
      return DateTime.now().toUtc().add(window);
    }
    return candidate;
  }

  Future<void> _applyStoreTier(
    SubscriptionTier tier,
    String productId, {
    String? transactionDate,
  }) async {
    final profile = await _profileService.getProfile();
    if (profile == null) return;
    if (profile.subscriptionSource == SubscriptionSource.courtesy) return;
    final expiresAt = _estimateExpiry(productId, transactionDate);
    await _profileService.updateProfile({
      'subscription_tier': tier.code,
      'subscription_source': SubscriptionSource.iap.code,
      'subscription_product_id': productId,
      if (expiresAt != null)
        'subscription_expires_at': expiresAt.toIso8601String(),
    });
  }

  void dispose() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    _listening = false;
  }
}
