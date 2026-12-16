import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f4_samples.dart';

void main() {
  group('receipt_view', () {
    test('date_label', () {
      expect(receiptDateLabel('2026-12-01'), '01/12/2026');
      expect(receiptDateLabel('x'), 'x');
    });

    test('date_box', () {
      expect(receiptDateBox('2026-12-01'), (day: '01', month: 'Th12'));
      expect(receiptDateBox('2026-11-20'), (day: '20', month: 'Th11'));
      expect(receiptDateBox('2026-03-05'), (day: '05', month: 'Th3'));
    });

    test('short_supplier', () {
      expect(shortSupplierName('Công ty TNHH Thú y An Việt'), 'Thú y An Việt');
      expect(
        shortSupplierName('Công ty CP Dược thú y Phương Nam'),
        'Dược thú y Phương Nam',
      );
      expect(
        shortSupplierName('Đại lý Thuốc thú y Minh Dũng'),
        'Thuốc thú y Minh Dũng',
      );
      expect(shortSupplierName('Mua lẻ / khác'), 'Mua lẻ / khác');
    });

    test('lots_label', () {
      expect(receiptLotsLabel(3, 2), '3 dòng · 2 lô');
      expect(receiptLotsLabel(1, 0), '1 dòng · không theo lô');
    });

    test('offer_text', () {
      expect(
        receiptOfferText(t7f4DetailPn01.lines[0]),
        'Tính vào Chiết khấu đạt mốc · An Việt 2026',
      );
      const tierAndFree = ReceiptDetailLine(
        lineId: 'l1',
        lineNo: 1,
        productId: 'p1',
        productName: 'Frontline',
        productCode: 'SP-1',
        baseUom: 'tuýp',
        unitName: 'tuýp',
        conversionRate: 1,
        paidQty: 10,
        freeQty: 2,
        unitPriceVnd: 100000,
        grossAmountVnd: 1000000,
        tierDiscountPercent: 3,
        tierDiscountVnd: 30000,
        purchaseAmountVnd: 970000,
        allocatedFreightVnd: 0,
        allocatedDiscountVnd: 0,
        landedAmountVnd: 970000,
        landedUnitCost: 80833,
        lots: [],
      );
      expect(receiptOfferText(tierAndFree), 'Giảm 3% · tặng 2 tuýp');
      expect(receiptOfferText(t7f4DetailPn01.lines[1]), isNull);
    });

    test('signed_amount_zero_no_sign', () {
      expect(signedAmount(0, '−'), '0');
      expect(signedAmount(0, '+'), '0');
      expect(signedAmount(116984, '−'), '−116.984');
      expect(signedAmount(257000, '+'), '+257.000');
    });

    test('detail_lot_count_skips_untracked', () {
      expect(t7f4DetailPn02.lotCount, 3);
      expect(t7f4DetailPn01.lotCount, 2);
    });
  });
}
