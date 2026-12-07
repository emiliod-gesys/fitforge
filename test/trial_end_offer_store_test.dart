import 'package:fitforge/services/trial_end_offer_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the offer is handed out once per user', () async {
    final ended = DateTime.utc(2026, 12, 11, 6);
    await TrialEndOfferStore.markPending('a', ended);

    expect(await TrialEndOfferStore.take('b'), isNull);
    expect(await TrialEndOfferStore.take('a'), ended);
    expect(await TrialEndOfferStore.take('a'), isNull);
  });
}
