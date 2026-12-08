/// Decide si una compra de Play o App Store puede marcar de pago a esta cuenta.
///
/// Una suscripción del teléfono no se copia a quien inicie sesión. Solo entra
/// si se compró con esta cuenta, si esta cuenta ya era la dueña, o si acaba
/// de comprarse en esta sesión y la tienda todavía no devolvió el id.
abstract final class StoreEntitlement {
  static const freshPurchaseWindow = Duration(minutes: 15);

  static bool shouldClaim({
    required String? boundAccountId,
    required String userId,
    required bool profileAlreadyOwnsProduct,
    required bool launchedThisSession,
    required DateTime? purchasedAt,
    required DateTime now,
  }) {
    final bound = boundAccountId?.trim();
    if (bound != null && bound.isNotEmpty) {
      return bound == userId;
    }
    if (profileAlreadyOwnsProduct) return true;
    if (!launchedThisSession || purchasedAt == null) return false;
    final age = now.toUtc().difference(purchasedAt.toUtc()).abs();
    return age <= freshPurchaseWindow;
  }
}
