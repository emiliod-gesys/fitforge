import '../../models/profile.dart';

enum BillingCycle { monthly, annual }

/// IDs de producto en Play Console / App Store Connect.
///
/// Las suscripciones mensuales (`$4.99` / `$9.99`, compare-at `$7.99` / `$11.99`)
/// son las canónicas; el ciclo anual ofrece ahorro para usuarios recurrentes
/// con respaldo automático al mensual si el SKU anual aún no está publicado.
abstract final class BillingProducts {
  static const gymratMonthly = 'forgen.gymrat.monthly';
  static const gymratProMonthly = 'forgen.gymrat_pro.monthly';
  static const gymratAnnual = 'forgen.gymrat.annual';
  static const gymratProAnnual = 'forgen.gymrat_pro.annual';

  /// Precio de lista mensual (USD), alineado con los planes básicos de Play.
  static const gymratMonthlyPrice = r'$4.99';
  static const gymratProMonthlyPrice = r'$9.99';

  /// Precio tachado de anclaje mensual (percepción de oferta de lanzamiento).
  static const gymratCompareAtPrice = r'$7.99';
  static const gymratProCompareAtPrice = r'$11.99';

  /// Precio anual (USD) — ~33 % de ahorro frente a 12 meses.
  static const gymratAnnualPrice = r'$39.99';
  static const gymratProAnnualPrice = r'$79.99';
  static const gymratAnnualCompareAtPrice = r'$59.88';
  static const gymratProAnnualCompareAtPrice = r'$119.88';

  static const androidPackage = 'forgen.app';
  static const iosBundleId = 'io.fitforge.app';

  static const ids = {
    gymratMonthly,
    gymratProMonthly,
    gymratAnnual,
    gymratProAnnual,
  };

  static String monthlyPriceLabel(SubscriptionTier tier) => switch (tier) {
        SubscriptionTier.free => r'$0',
        SubscriptionTier.gymrat => gymratMonthlyPrice,
        SubscriptionTier.gymratPro => gymratProMonthlyPrice,
      };

  static String priceLabelFor(
    SubscriptionTier tier, {
    BillingCycle cycle = BillingCycle.monthly,
  }) {
    if (tier == SubscriptionTier.free) return r'$0';
    if (cycle == BillingCycle.annual) {
      return tier == SubscriptionTier.gymrat
          ? gymratAnnualPrice
          : gymratProAnnualPrice;
    }
    return monthlyPriceLabel(tier);
  }

  static String? compareAtFor(
    SubscriptionTier tier, {
    BillingCycle cycle = BillingCycle.monthly,
  }) {
    if (tier == SubscriptionTier.free) return null;
    if (cycle == BillingCycle.annual) {
      return tier == SubscriptionTier.gymrat
          ? gymratAnnualCompareAtPrice
          : gymratProAnnualCompareAtPrice;
    }
    return tier == SubscriptionTier.gymrat
        ? gymratCompareAtPrice
        : gymratProCompareAtPrice;
  }

  static String? productIdFor(
    SubscriptionTier tier, {
    BillingCycle cycle = BillingCycle.monthly,
  }) {
    return switch ((tier, cycle)) {
      (SubscriptionTier.gymrat, BillingCycle.monthly) => gymratMonthly,
      (SubscriptionTier.gymratPro, BillingCycle.monthly) => gymratProMonthly,
      (SubscriptionTier.gymrat, BillingCycle.annual) => gymratAnnual,
      (SubscriptionTier.gymratPro, BillingCycle.annual) => gymratProAnnual,
      (SubscriptionTier.free, _) => null,
    };
  }

  static bool isAnnualProduct(String productId) =>
      productId == gymratAnnual || productId == gymratProAnnual;

  static SubscriptionTier? tierForProduct(String productId) {
    return switch (productId) {
      gymratMonthly || gymratAnnual => SubscriptionTier.gymrat,
      gymratProMonthly || gymratProAnnual => SubscriptionTier.gymratPro,
      _ => null,
    };
  }

  static int rank(SubscriptionTier tier) => switch (tier) {
        SubscriptionTier.free => 0,
        SubscriptionTier.gymrat => 1,
        SubscriptionTier.gymratPro => 2,
      };
}
