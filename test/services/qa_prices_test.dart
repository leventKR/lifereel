import 'package:flutter_test/flutter_test.dart';
import 'package:lifereel/src/services/qa_plus.dart';
import 'package:lifereel/src/services/qa_prices.dart';

void main() {
  test('QA prices are off unless the build sets QA_PRICES', () {
    expect(qaPricesEnabled, isFalse);
    expect(qaPriceFor('yearly', countryCode: 'US'), isNull);
  });

  test('QA Plus is off unless the build sets QA_PLUS', () {
    expect(qaPlusEnabled, isFalse);
  });

  test('every region prices all three plans', () {
    for (final table in qaPriceTable.values) {
      expect(table.keys, containsAll(['yearly', 'monthly', 'lifetime']));
    }
  });
}
