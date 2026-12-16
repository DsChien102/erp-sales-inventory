import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('goods_receipt_models', () {
    test('lot_expiry_label', () {
      const dayLot = ReceiptDetailLot(
        lotCode: 'DH2507',
        expiryDate: '2027-11-30',
        expiryPrecision: 'DAY',
        quantity: 35,
      );
      expect(dayLot.expiryPrecision, 'DAY');
      expect(dayLot.expiryLabel, '30/11/2027');

      const monthLot = ReceiptDetailLot(
        lotCode: 'TY2511',
        expiryDate: '2027-11-01',
        expiryPrecision: 'MONTH',
        quantity: 3,
      );
      expect(monthLot.expiryLabel, '11/2027');

      const yearLot = ReceiptDetailLot(
        lotCode: 'YR25',
        expiryDate: '2028-01-01',
        expiryPrecision: 'YEAR',
        quantity: 1,
      );
      expect(yearLot.expiryLabel, '2028');

      const noExp = ReceiptDetailLot(lotCode: 'NOEXP', quantity: 5);
      expect(noExp.expiryLabel, isNull);
    });

    test('line_received_and_tracked', () {
      const tracked = ReceiptDetailLine(
        lineId: 'l1',
        lineNo: 1,
        productId: 'p1',
        productName: 'Nobivac',
        productCode: 'SP-1',
        baseUom: 'hộp',
        unitName: 'hộp',
        conversionRate: 1,
        paidQty: 10,
        freeQty: 2,
        unitPriceVnd: 100000,
        grossAmountVnd: 1000000,
        tierDiscountVnd: 0,
        purchaseAmountVnd: 1000000,
        allocatedFreightVnd: 0,
        allocatedDiscountVnd: 0,
        landedAmountVnd: 1000000,
        landedUnitCost: 83333,
        lots: [
          ReceiptDetailLot(lotCode: 'L1', quantity: 12),
        ],
      );
      expect(tracked.receivedQty, 12);
      expect(tracked.isLotTracked, isTrue);

      const untracked = ReceiptDetailLine(
        lineId: 'l2',
        lineNo: 2,
        productId: 'p2',
        productName: 'Amox',
        productCode: 'SP-2',
        baseUom: 'hộp',
        unitName: 'hộp',
        conversionRate: 1,
        paidQty: 5,
        freeQty: 0,
        unitPriceVnd: 50000,
        grossAmountVnd: 250000,
        tierDiscountVnd: 0,
        purchaseAmountVnd: 250000,
        allocatedFreightVnd: 0,
        allocatedDiscountVnd: 0,
        landedAmountVnd: 250000,
        landedUnitCost: 50000,
        lots: [
          ReceiptDetailLot(quantity: 5),
        ],
      );
      expect(untracked.receivedQty, 5);
      expect(untracked.isLotTracked, isFalse);
    });

    test('supplier_option_reads_recent_and_program', () {
      final full = ReceiptSupplierOption.fromJson({
        'partner_id': 's1',
        'display_name': 'An Việt',
        'is_system': false,
        'last_receipt_date': '2026-12-01',
        'program_status': 'REACHED',
      });
      expect(full.lastReceiptDate, '2026-12-01');
      expect(full.programStatus, 'REACHED');

      final minimal = ReceiptSupplierOption.fromJson({
        'partner_id': 's2',
        'display_name': 'Mua lẻ / khác',
      });
      expect(minimal.lastReceiptDate, isNull);
      expect(minimal.programStatus, isNull);
    });
  });
}
