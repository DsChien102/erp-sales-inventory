import 'package:erp/features/inventory/data/stock_policy/stock_policy_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StockPolicyModels', () {
    test('product_reads_lots', () {
      final p = StockPolicyProduct.fromJson({
        'product_id': 'nob',
        'name': 'Nobivac DHPPi',
        'code': 'SP-000184',
        'base_uom': 'hộp',
        'is_lot_tracked': true,
        'available': 120,
        'has_expired': false,
        'has_near_expiry': true,
        'reorder_threshold': 30,
        'target_level': 80,
        'near_expiry_days': 60,
        'lots': [
          {
            'lot_id': 'lot-dh2509',
            'lot_code': 'DH2509',
            'expiry_date': '2026-12-30',
            'expiry_precision': 'DAY',
            'physical': 50,
            'is_expired': false,
            'is_near_expiry': true,
            'days_to_expiry': 29,
          },
          {
            'lot_id': 'lot-dh2507',
            'lot_code': 'DH2507',
            'expiry_date': '2027-11-30',
            'expiry_precision': 'DAY',
            'physical': 70,
            'is_expired': false,
            'is_near_expiry': false,
            'days_to_expiry': 364,
          },
        ],
      });

      expect(p.lots, hasLength(2));
      expect(p.lots[0].code, 'DH2509');
      expect(p.lots[0].daysToExpiry, 29);
      expect(p.lots[0].isNearExpiry, isTrue);
      expect(p.lots[1].code, 'DH2507');

      final missingLots = StockPolicyProduct.fromJson({
        'product_id': 'amx',
        'name': 'Amox 500',
        'code': 'SP-000066',
        'base_uom': 'hộp',
        'is_lot_tracked': false,
        'available': 41,
        'has_expired': false,
        'has_near_expiry': false,
      });
      expect(missingLots.lots, isEmpty);
    });
  });
}
