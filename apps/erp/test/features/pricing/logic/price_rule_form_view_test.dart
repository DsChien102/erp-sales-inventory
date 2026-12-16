import 'package:erp/features/pricing/logic/price_rule_form_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('signedDiff', () {
    expect(signedDiff(-10741, 115741), '−10.741đ (−9,3%)');
    expect(signedDiff(14259, 90741), '+14.259đ (+15,7%)');
    expect(signedDiff(0, 100), '0đ (0,0%)');
    expect(signedDiff(5000, 0), '+5.000đ');
    expect(signedDiff(5000, null), '+5.000đ');
  });

  test('dotted amount', () {
    expect(dottedAmount(105000), '105.000');
    expect(dottedAmount(0), '0');
    expect(dottedAmount(2147483647), '2.147.483.647');
    expect(parseDottedAmount('105.000'), 105000);
    expect(parseDottedAmount(''), isNull);
  });

  test('month grid monday start', () {
    final nov2026 = monthGridCells(2026, 11);
    expect(nov2026.take(6).every((e) => e == null), isTrue);
    expect(nov2026[6], 1);
    expect(nov2026.last, 30);
    expect(nov2026.length, 6 + 30);

    final jun2026 = monthGridCells(2026, 6);
    expect(jun2026.first, 1);
    expect(jun2026.last, 30);
    expect(jun2026.length, 30);
  });

  test('isLongValue', () {
    expect(isLongValue('12345678901234567890'), isFalse);
    expect(isLongValue('123456789012345678901'), isTrue);
  });

  test('last updated text', () {
    expect(
      priceRuleLastUpdatedText('Nguyễn Thị Lan', DateTime(2026, 10, 5, 10, 21)),
      'Nguyễn Thị Lan · 05/10/2026 · 10:21',
    );
  });

  test('priceRuleDatesChanged compares UTC calendar dates', () {
    expect(
      priceRuleDatesChanged(
        fromA: DateTime.utc(2026, 11, 22),
        toA: null,
        fromB: DateTime.utc(2026, 11, 22, 10),
        toB: null,
      ),
      isFalse,
    );
    expect(
      priceRuleDatesChanged(
        fromA: DateTime.utc(2026, 11, 22),
        toA: null,
        fromB: DateTime.utc(2026, 11, 23),
        toB: null,
      ),
      isTrue,
    );
    expect(
      priceRuleDatesChanged(
        fromA: DateTime.utc(2026, 11, 22),
        toA: null,
        fromB: DateTime.utc(2026, 11, 22),
        toB: DateTime.utc(2026, 12, 31),
      ),
      isTrue,
    );
  });
}
