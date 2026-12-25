import 'package:erp/features/pricing/data/mappers/price_rule_product_option_json.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('priceRuleProductOptionsFromJson', () {
    test('parses products with units', () {
      const payload = {
        'items': [
          {
            'product_id': 'sp1',
            'product_name': 'Amoxicillin 500mg',
            'currency_code': 'VND',
            'units': [
              {
                'product_unit_id': 'u1',
                'unit_name': 'Hộp',
                'is_base_unit': true,
                'list_price_minor': 115741,
                'floor_price_minor': 90741,
                'floor_price_hidden': false,
              },
              {
                'product_unit_id': 'u4',
                'unit_name': 'Thùng (20 hộp)',
                'is_base_unit': false,
                'list_price_minor': 2200000,
                'floor_price_minor': null,
                'floor_price_hidden': true,
              },
            ],
          },
        ],
      };

      final result = priceRuleProductOptionsFromJson(payload);

      expect(result, hasLength(1));
      final p = result.single;
      expect(p, isA<PriceRuleProductOption>());
      expect(p.productId, 'sp1');
      expect(p.productName, 'Amoxicillin 500mg');
      expect(p.currencyCode, 'VND');
      expect(p.units, hasLength(2));
      expect(p.baseUnit?.unitName, 'Hộp');
      expect(p.baseUnit?.listPriceMinor, 115741);
      expect(p.baseUnit?.floorPriceMinor, 90741);
      expect(p.baseUnit?.floorPriceHidden, isFalse);

      final barrel = p.units[1];
      expect(barrel.productUnitId, 'u4');
      expect(barrel.isBase, isFalse);
      expect(barrel.listPriceMinor, 2200000);
      expect(barrel.floorPriceMinor, isNull);
      expect(barrel.floorPriceHidden, isTrue);
    });

    test('product without units kept', () {
      const payload = {
        'items': [
          {
            'product_id': 'sp5',
            'product_name': 'Men tiêu hoá Bio-Pet',
            'currency_code': 'VND',
            'units': <Object?>[],
          },
        ],
      };

      final result = priceRuleProductOptionsFromJson(payload);

      expect(result, hasLength(1));
      expect(result.single.productId, 'sp5');
      expect(result.single.units, isEmpty);
      expect(result.single.baseUnit, isNull);
    });

    test('pending zero price band treated as no price band', () {
      Map<String, Object?> unit(String id, {required bool floorHidden}) => {
        'product_unit_id': id,
        'unit_name': id,
        'is_base_unit': false,
        'list_price_minor': 0,
        'floor_price_minor': floorHidden ? null : 0,
        'floor_price_hidden': floorHidden,
      };
      final result = priceRuleProductOptionsFromJson({
        'items': [
          {
            'product_id': 'sp1',
            'product_name': 'Dây dắt',
            'currency_code': 'VND',
            'units': [
              unit('u1', floorHidden: false),
              unit('u2', floorHidden: true),
            ],
          },
        ],
      });

      expect(result.single.units, hasLength(2));
      for (final u in result.single.units) {
        expect(u.hasPriceBand, isFalse);
        expect(u.listPriceMinor, isNull);
        expect(u.floorPriceMinor, isNull);
        expect(u.floorPriceHidden, isFalse);
      }
    });

    test('malformed entries skipped', () {
      expect(priceRuleProductOptionsFromJson(null), isEmpty);
      expect(priceRuleProductOptionsFromJson({'items': 'x'}), isEmpty);

      const payload = {
        'items': [
          {'product_name': 'Thiếu id', 'units': <Object?>[]},
          {'product_id': 'sp-no-name', 'units': <Object?>[]},
          {
            'product_id': 'sp1',
            'product_name': 'Amoxicillin 500mg',
            'currency_code': 'VND',
            'units': [
              {'product_unit_id': 'u-no-name', 'is_base_unit': true},
              {
                'product_unit_id': 'u1',
                'unit_name': 'Hộp',
                'is_base_unit': true,
                'list_price_minor': 115741.0,
                'floor_price_minor': 90741.0,
                'floor_price_hidden': false,
              },
            ],
          },
        ],
      };

      final result = priceRuleProductOptionsFromJson(payload);
      expect(result, hasLength(1));
      expect(result.single.units, hasLength(1));
      expect(result.single.units.single.listPriceMinor, 115741);
      expect(result.single.units.single.floorPriceMinor, 90741);
    });
  });
}
