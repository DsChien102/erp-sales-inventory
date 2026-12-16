import 'package:erp/features/sales/logic/sales_price_adjust.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parse money', () {
    expect(parsePriceAdjustInput('16.000', SalesPriceAdjustMode.unitPrice), 16000);
    expect(parsePriceAdjustInput('16 000', SalesPriceAdjustMode.amountOff), 16000);
    expect(parsePriceAdjustInput('0', SalesPriceAdjustMode.unitPrice), 0);
    expect(parsePriceAdjustInput('', SalesPriceAdjustMode.unitPrice), isNull);
    expect(parsePriceAdjustInput('abc', SalesPriceAdjustMode.unitPrice), isNull);
  });

  test('parse percent', () {
    expect(parsePriceAdjustInput('10', SalesPriceAdjustMode.percentOff), 1000);
    expect(parsePriceAdjustInput('12,5', SalesPriceAdjustMode.percentOff), 1250);
    expect(parsePriceAdjustInput('12.5', SalesPriceAdjustMode.percentOff), 1250);
    expect(parsePriceAdjustInput('100', SalesPriceAdjustMode.percentOff), 10000);
    expect(parsePriceAdjustInput('101', SalesPriceAdjustMode.percentOff), isNull);
    expect(parsePriceAdjustInput('1,234', SalesPriceAdjustMode.percentOff), isNull);
    expect(parsePriceAdjustInput('', SalesPriceAdjustMode.percentOff), isNull);
  });

  test('preview', () {
    expect(
      previewManualUnitPriceMinor(
        mode: SalesPriceAdjustMode.percentOff,
        input: 1000,
        listMinor: 120000,
      ),
      108000,
    );
    expect(
      previewManualUnitPriceMinor(
        mode: SalesPriceAdjustMode.percentOff,
        input: 1000,
        listMinor: 18000,
      ),
      16200,
    );
    expect(
      previewManualUnitPriceMinor(
        mode: SalesPriceAdjustMode.percentOff,
        input: 1050,
        listMinor: 18000,
      ),
      16110,
    );
    expect(
      previewManualUnitPriceMinor(
        mode: SalesPriceAdjustMode.percentOff,
        input: 1000,
        listMinor: 999,
      ),
      899,
    );
    expect(
      previewManualUnitPriceMinor(
        mode: SalesPriceAdjustMode.amountOff,
        input: 3000,
        listMinor: 18000,
      ),
      15000,
    );
    expect(
      previewManualUnitPriceMinor(
        mode: SalesPriceAdjustMode.amountOff,
        input: 18000,
        listMinor: 18000,
      ),
      0,
    );
    expect(
      previewManualUnitPriceMinor(
        mode: SalesPriceAdjustMode.amountOff,
        input: 20000,
        listMinor: 18000,
      ),
      isNull,
    );
    expect(
      previewManualUnitPriceMinor(
        mode: SalesPriceAdjustMode.unitPrice,
        input: 20000,
        listMinor: 18000,
      ),
      20000,
    );
    expect(
      previewManualUnitPriceMinor(
        mode: SalesPriceAdjustMode.unitPrice,
        input: null,
        listMinor: 18000,
      ),
      isNull,
    );
  });

  test('blocked message', () {
    expect(
      salesManualPriceBlockedMessage('MANUAL_PRICE_INVALID'),
      'Giá điều chỉnh không hợp lệ.',
    );
    expect(
      salesManualPriceBlockedMessage('CUSTOMER_INVALID'),
      'Khách hàng không còn hợp lệ để áp giá.',
    );
    expect(
      salesManualPriceBlockedMessage('PRODUCT_PRICE_INVALID'),
      'Sản phẩm hoặc đơn vị không còn bán được.',
    );
    expect(
      salesManualPriceBlockedMessage('OTHER'),
      'Không thể áp dụng giá này.',
    );
    expect(
      salesManualPriceBlockedMessage(null),
      'Không thể áp dụng giá này.',
    );
  });
}
