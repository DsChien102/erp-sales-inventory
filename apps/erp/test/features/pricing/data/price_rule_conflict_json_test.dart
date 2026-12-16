import 'package:erp/features/pricing/data/mappers/customer_price_rule_json.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('priceRuleConflictFromDetails', () {
    test('parses conflicting rule', () {
      final dto = priceRuleConflictFromDetails({
        'conflictingRuleId': 'r-old-1',
        'reason': 'overwriteRequired',
        'conflictingRule': {
          'id': 'r-old-1',
          'rulePriceMinor': 100000,
          'currencyCode': 'VND',
          'effectiveFrom': '2026-07-01',
          'effectiveTo': null,
          'derivedStatus': 'applying',
        },
      });

      expect(
        dto,
        PriceRuleConflictDto(
          id: 'r-old-1',
          priceMinor: 100000,
          currencyCode: 'VND',
          effectiveFrom: DateTime.utc(2026, 7, 1),
          effectiveTo: null,
          derivedStatus: CustomerPriceRuleDerivedStatus.applying,
        ),
      );
    });

    test('not_yet_effective and disabled', () {
      final notYet = priceRuleConflictFromDetails({
        'conflictingRule': {
          'id': 'r-ny',
          'rulePriceMinor': 95000,
          'currencyCode': 'VND',
          'effectiveFrom': '2026-12-01',
          'effectiveTo': '2026-12-31',
          'derivedStatus': 'not_yet_effective',
        },
      });
      expect(notYet?.derivedStatus, CustomerPriceRuleDerivedStatus.notYetEffective);
      expect(notYet?.effectiveTo, DateTime.utc(2026, 12, 31));

      final disabled = priceRuleConflictFromDetails({
        'conflictingRule': {
          'id': 'r-dis',
          'rulePriceMinor': 98000,
          'currencyCode': 'VND',
          'effectiveFrom': '2026-01-01',
          'effectiveTo': null,
          'derivedStatus': 'disabled',
        },
      });
      expect(disabled?.derivedStatus, CustomerPriceRuleDerivedStatus.disabled);
    });

    test('missing or malformed returns null', () {
      expect(priceRuleConflictFromDetails(null), isNull);
      expect(priceRuleConflictFromDetails(const {}), isNull);
      expect(
        priceRuleConflictFromDetails(const {'conflictingRule': 'x'}),
        isNull,
      );
      expect(
        priceRuleConflictFromDetails(const {
          'conflictingRule': {
            'id': 'r1',
            'currencyCode': 'VND',
            'effectiveFrom': '2026-07-01',
            'derivedStatus': 'applying',
          },
        }),
        isNull,
      );
      expect(
        priceRuleConflictFromDetails(const {
          'conflictingRule': {
            'id': 'r1',
            'rulePriceMinor': 100000,
            'currencyCode': 'VND',
            'effectiveFrom': 'not-a-date',
            'derivedStatus': 'applying',
          },
        }),
        isNull,
      );
      expect(
        priceRuleConflictFromDetails(const {
          'conflictingRule': {
            'id': 'r1',
            'rulePriceMinor': 100000,
            'currencyCode': 'VND',
            'effectiveFrom': '2026-07-01',
            'derivedStatus': 'unknown_status',
          },
        }),
        isNull,
      );
    });
  });
}
