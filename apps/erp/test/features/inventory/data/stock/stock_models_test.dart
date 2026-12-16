import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StockOverviewItem', () {
    test('missing_new_keys_are_null', () {
      final item = StockOverviewItem.fromJson(const {
        'product_id': 'p1',
        'name': 'Amoxicillin 15%',
        'code': 'SP-000010',
        'base_uom': 'hộp',
        'is_lot_tracked': false,
        'physical': 41,
        'available': 41,
      });

      expect(item.targetLevel, isNull);
      expect(item.nearestLot, isNull);
    });

    test('overview_item_reads_nearest_lot', () {
      final item = StockOverviewItem.fromJson(const {
        'product_id': 'tylo',
        'name': 'Tylosin 20%',
        'code': 'SP-000122',
        'base_uom': 'lọ',
        'is_lot_tracked': true,
        'physical': 14,
        'available': 3,
        'has_expired': true,
        'reorder_threshold': 8,
        'target_level': 24,
        'nearest_lot': {
          'lot_id': 'lot-ty2408',
          'lot_code': 'TY2408',
          'expiry_date': '2026-10-31',
          'expiry_precision': 'DAY',
          'physical': 11,
          'is_expired': true,
          'is_near_expiry': false,
          'days_to_expiry': -31,
        },
      });

      expect(item.targetLevel, 24);
      expect(item.nearestLot, isNotNull);
      expect(item.nearestLot!.code, 'TY2408');
      expect(item.nearestLot!.isExpired, isTrue);
      expect(item.nearestLot!.expiry!.format(), '31/10/2026');
    });
  });

  group('StockDetail', () {
    test('detail_reads_near_expiry_days', () {
      final withDays = StockDetail.fromJson(const {
        'as_of': '2026-12-01T02:41:00Z',
        'warehouse_name': 'Kho chính',
        'is_owner': true,
        'financial_masked': false,
        'product': {
          'product_id': 'nob',
          'name': 'Nobivac DHPPi',
          'code': 'SP-000184',
          'base_uom': 'hộp',
          'is_lot_tracked': true,
        },
        'physical': 120,
        'available': 120,
        'expired_quantity': 0,
        'near_expiry_days': 60,
        'lots': [],
      });
      expect(withDays.nearExpiryDays, 60);

      final missing = StockDetail.fromJson(const {
        'as_of': '2026-12-01T02:41:00Z',
        'warehouse_name': 'Kho chính',
        'is_owner': true,
        'financial_masked': false,
        'product': {
          'product_id': 'oxy',
          'name': 'Oxytetracycline LA',
          'code': 'SP-000147',
          'base_uom': 'chai',
          'is_lot_tracked': false,
        },
        'physical': 11,
        'available': 11,
        'expired_quantity': 0,
        'lots': [],
      });
      expect(missing.nearExpiryDays, isNull);
    });
  });
}
