import 'package:fitforge/core/subscription/store_entitlement.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 8, 20);
  const user = 'account-new';
  const other = 'account-payer';

  test('una compra atada a otra cuenta no se copia', () {
    expect(
      StoreEntitlement.shouldClaim(
        boundAccountId: other,
        userId: user,
        profileAlreadyOwnsProduct: false,
        launchedThisSession: true,
        purchasedAt: now,
        now: now,
      ),
      isFalse,
    );
  });

  test('una compra vieja del teléfono no marca una cuenta nueva', () {
    expect(
      StoreEntitlement.shouldClaim(
        boundAccountId: null,
        userId: user,
        profileAlreadyOwnsProduct: false,
        launchedThisSession: false,
        purchasedAt: DateTime.utc(2026, 11, 25),
        now: now,
      ),
      isFalse,
    );
  });

  test('la cuenta que ya pagó puede refrescar su misma compra', () {
    expect(
      StoreEntitlement.shouldClaim(
        boundAccountId: null,
        userId: user,
        profileAlreadyOwnsProduct: true,
        launchedThisSession: false,
        purchasedAt: DateTime.utc(2026, 11, 25),
        now: now,
      ),
      isTrue,
    );
  });

  test('una compra recién hecha en esta sesión sí se reconoce', () {
    expect(
      StoreEntitlement.shouldClaim(
        boundAccountId: null,
        userId: user,
        profileAlreadyOwnsProduct: false,
        launchedThisSession: true,
        purchasedAt: now.subtract(const Duration(minutes: 1)),
        now: now,
      ),
      isTrue,
    );
  });
}
