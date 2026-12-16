import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/return_settlement_preview.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_session_state.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_settlement_state.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_view.dart';
import 'package:erp/features/sales/presentation/models/return_exchange_order/sales_return_exchange_settlement_vm.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ReturnableOrderLineDto _line({
    String id = 'l1',
    int bought = 2,
    int remaining = 1,
    int priceMinor = 125000,
  }) {
    return ReturnableOrderLineDto(
      salesOrderLineId: id,
      product: const ProductSnapshotDto(
        productId: 'p1',
        sku: 'SKU-1',
        displayName: 'Amoxicillin 500mg',
      ),
      unit: const ProductUnitSnapshotDto(
        productUnitId: 'u1',
        unitCode: 'BOX',
        unitName: 'Hộp',
      ),
      soldQuantity: QuantityDto(quantityMicros: bought * QuantityDto.scale),
      returnableQuantity: QuantityDto(quantityMicros: remaining * QuantityDto.scale),
      originalUnitPrice: MoneyDto(amountMinor: priceMinor, currencyCode: 'VND'),
    );
  }

  SalesReturnExchangeSettlementState _collectState({
    int collect = 23000,
    int? settledNow,
    DateTime? dueDate,
    SalesPaymentMethod method = SalesPaymentMethod.cash,
  }) {
    return SalesReturnExchangeSettlementState(
      orderId: 'o1',
      returnExchangeId: 'r1',
      orderNumber: 'DH-000130',
      customerDisplayName: 'Nguyễn Văn Hùng',
      status: SalesReturnExchangeSettlementStatus.ready,
      settledNowMinor: settledNow,
      paymentDueDate: dueDate,
      paymentMethod: method,
      settlement: SalesReturnExchangeSettlementVm(
        returnExchangeId: 'r1',
        currencyCode: 'VND',
        netDifferenceMinor: collect,
        storeRefundMinor: 0,
        customerCollectMinor: collect,
        receivableCreateMinor: 0,
        receivableReverseMinor: 0,
        sourceOrderVersion: 1,
        sourceSettlementVersion: 1,
      ),
    );
  }

  SalesReturnExchangeSettlementState _offsetState() {
    final plan = ReturnExchangeSettlementPlanDto(
      currencyCode: 'VND',
      netDifferenceMinor: -95000,
      collectAmountMinor: 0,
      refundAmountMinor: 95000,
      receivableCreateAmountMinor: 0,
      receivableReverseAmountMinor: 0,
      processedCollectMinor: 0,
      processedRefundMinor: 0,
      pendingReceivableCreateMinor: 0,
      pendingReceivableReverseMinor: 0,
      remainderCollectMinor: 0,
      remainderRefundMinor: 95000,
      sourceOrderVersion: 1,
      sourceSettlementVersion: 1,
      offsetCandidates: [
        ReturnExchangeOffsetCandidateDto(
          salesOrderId: 'o18',
          orderCode: 'DH-000118',
          completedAt: DateTime.utc(2026, 11, 10),
          outstandingMinor: 60000,
          offsetAmountMinor: 60000,
          overdueDays: 5,
          settlementVersion: 1,
        ),
        ReturnExchangeOffsetCandidateDto(
          salesOrderId: 'o22',
          orderCode: 'DH-000122',
          completedAt: DateTime.utc(2026, 11, 15),
          outstandingMinor: 35000,
          offsetAmountMinor: 35000,
          overdueDays: 0,
          settlementVersion: 1,
        ),
      ],
    );
    return SalesReturnExchangeSettlementState(
      orderId: 'o1',
      returnExchangeId: 'r1',
      orderNumber: 'DH-000130',
      customerDisplayName: 'Nguyễn Văn Hùng',
      status: SalesReturnExchangeSettlementStatus.ready,
      selectedOffsetOrderIds: const {'o18', 'o22'},
      valuation: ReturnExchangeValuationDto(
        returnValue: const MoneyDto(amountMinor: 95000, currencyCode: 'VND'),
        exchangeValue: const MoneyDto(amountMinor: 0, currencyCode: 'VND'),
        settlementDifference: const MoneyDto(amountMinor: -95000, currencyCode: 'VND'),
        settlementPlan: plan,
        sourceOrderVersion: 1,
      ),
    );
  }

  test('returnLineView sub texts', () {
    final open = returnLineView(
      _line(bought: 2, remaining: 1, priceMinor: 125000),
      const SalesReturnLineEdit(
        salesOrderLineId: 'l1',
        quantityMicros: QuantityDto.scale,
      ),
    );
    expect(open.bought, 2);
    expect(open.remaining, 1);
    expect(open.qty, 1);
    expect(open.done, isFalse);
    expect(open.sub, 'Mua 2 · Còn trả 1');
    expect(open.valueMinor, 125000);

    final done = returnLineView(
      _line(id: 'l3', bought: 1, remaining: 0, priceMinor: 95000),
      null,
    );
    expect(done.bought, 1);
    expect(done.remaining, 0);
    expect(done.qty, 0);
    expect(done.done, isTrue);
    expect(done.sub, 'Mua 1 · Đã trả hết');
    expect(done.valueMinor, 0);
  });

  test('expected summary', () {
    final collect = expectedSummary(
      SalesReturnExchangeSessionState(
        orderId: 'o1',
        returnableLines: [_line(id: 'l1', bought: 2, remaining: 2, priceMinor: 125000)],
        returnEdits: const [
          SalesReturnLineEdit(salesOrderLineId: 'l1', quantityMicros: QuantityDto.scale),
        ],
        exchangeEdits: const [
          SalesExchangeLineEdit(
            productId: 'pe',
            productUnitId: 'ue',
            productName: 'Frontline',
            sku: 'SKU-E',
            unitLabel: 'Tuýp',
            unitPrice: MoneyDto(amountMinor: 148000, currencyCode: 'VND'),
            quantityMicros: QuantityDto.scale,
          ),
        ],
      ),
    );
    expect(collect.returnMinor, 125000);
    expect(collect.exchangeMinor, 148000);
    expect(collect.diffMinor, 23000);
    expect(collect.tone, ReturnDiffTone.warning);

    final refund = expectedSummary(
      SalesReturnExchangeSessionState(
        orderId: 'o1',
        returnableLines: [_line(id: 'l3', bought: 1, remaining: 1, priceMinor: 95000)],
        returnEdits: const [
          SalesReturnLineEdit(salesOrderLineId: 'l3', quantityMicros: QuantityDto.scale),
        ],
      ),
    );
    expect(refund.returnMinor, 95000);
    expect(refund.exchangeMinor, 0);
    expect(refund.diffMinor, -95000);
    expect(refund.tone, ReturnDiffTone.success);

    final neutral = expectedSummary(const SalesReturnExchangeSessionState(orderId: 'o1'));
    expect(neutral.diffMinor, 0);
    expect(neutral.tone, ReturnDiffTone.neutral);
  });

  test('signed diff narrow uses minus sign', () {
    expect(signedDiffNarrow(23000), '+23.000đ');
    expect(signedDiffNarrow(-95000), '−95.000đ'); // U+2212
    expect(signedDiffNarrow(0), '0đ');
  });

  test('signed money web uses hyphen', () {
    expect(signedMoneyWeb(23000), '+23.000đ');
    expect(signedMoneyWeb(-95000), '-95.000đ'); // U+002D
    expect(signedMoneyWeb(0), '0đ');
  });

  test('picker stock label', () {
    expect(pickerStockLabel(3), (text: 'Còn 3', low: true));
    expect(pickerStockLabel(15), (text: '15', low: false));
    expect(pickerStockLabel(0), (text: '0', low: false));
    expect(pickerStockLabel(null), (text: '', low: false));
  });

  test('entitled parts', () {
    final refundOnly = entitledParts(
      const ReturnSettlementPreview(
        reduceOwnDebtMinor: 0,
        distributableMinor: 95000,
        offsets: [],
        offsetTotalMinor: 0,
        refundMinor: 95000,
        showOffsetBlock: false,
      ),
    );
    expect(refundOnly, [(key: 'refund', label: 'Hoàn cho khách', amount: 95000)]);

    final ownDebtOnly = entitledParts(
      const ReturnSettlementPreview(
        reduceOwnDebtMinor: 95000,
        distributableMinor: 0,
        offsets: [],
        offsetTotalMinor: 0,
        refundMinor: 0,
        showOffsetBlock: false,
      ),
    );
    expect(ownDebtOnly, [(key: 'own', label: 'Giảm nợ đơn này', amount: 95000)]);

    final offsetAll = entitledParts(
      const ReturnSettlementPreview(
        reduceOwnDebtMinor: 0,
        distributableMinor: 95000,
        offsets: [
          ReturnOffsetShare(salesOrderId: 'o18', orderCode: 'DH-000118', amountMinor: 60000),
          ReturnOffsetShare(salesOrderId: 'o22', orderCode: 'DH-000122', amountMinor: 35000),
        ],
        offsetTotalMinor: 95000,
        refundMinor: 0,
        showOffsetBlock: true,
      ),
    );
    expect(offsetAll, [(key: 'offset', label: 'Cấn trừ vào đơn khác', amount: 95000)]);
  });

  test('confirm copy collect partial', () {
    final s = _collectState(
      collect: 23000,
      settledNow: 10000,
      dueDate: DateTime(2026, 11, 30),
    );
    final narrow = returnConfirmCopy(s, wide: false);
    expect(narrow.message, 'Thu thêm 10.000đ từ khách và ghi nhận công nợ 13.000đ.');
    expect(narrow.recapLine, 'Thu ngay 10.000đ (Tiền mặt) · Ghi nợ 13.000đ, hẹn 30/11/2026');
    expect(narrow.bullets, isEmpty);

    final wide = returnConfirmCopy(s, wide: true);
    expect(wide.message, 'Thu thêm 10.000đ từ khách và ghi nhận công nợ 13.000đ.');
    expect(wide.cells, [
      ('Thu ngay', '10.000đ'),
      ('Phương thức thu', 'Tiền mặt'),
      ('Ghi nợ', '13.000đ, hẹn 30/11/2026'),
    ]);
  });

  test('confirm copy collect full', () {
    final s = _collectState(collect: 23000, settledNow: 23000);
    final narrow = returnConfirmCopy(s, wide: false);
    expect(narrow.message, 'Thu thêm 23.000đ từ khách.');
    expect(narrow.recapLine, 'Thu ngay 23.000đ (Tiền mặt)');

    final wide = returnConfirmCopy(s, wide: true);
    expect(wide.cells, [
      ('Thu ngay', '23.000đ'),
      ('Phương thức thu', 'Tiền mặt'),
      ('Ghi nợ', '0đ'),
    ]);
  });

  test('confirm copy settled zero capitalizes', () {
    final s = _collectState(
      collect: 23000,
      settledNow: 0,
      dueDate: DateTime(2026, 11, 30),
    );
    final copy = returnConfirmCopy(s, wide: false);
    expect(copy.message, 'Ghi nhận công nợ 23.000đ.');
  });

  test('confirm copy offset narrow uses đ and wide uses ₫', () {
    final s = _offsetState();
    final narrow = returnConfirmCopy(s, wide: false);
    expect(narrow.message, isNull);
    expect(narrow.bullets, [
      'Cấn trừ 60.000đ vào đơn DH-000118',
      'Cấn trừ 35.000đ vào đơn DH-000122',
    ]);

    final wide = returnConfirmCopy(s, wide: true);
    expect(wide.message, isNull);
    expect(wide.bullets, [
      'Cấn trừ 60.000 ₫ vào đơn DH-000118',
      'Cấn trừ 35.000 ₫ vào đơn DH-000122',
    ]);
    expect(wide.cells, [
      ('Khách được hưởng', '95.000đ'),
      ('Cấn trừ', '95.000đ'),
      ('Hoàn cho khách', '0đ'),
    ]);
  });

  test('confirm copy zero', () {
    final s = _collectState(collect: 0);
    final copy = returnConfirmCopy(s, wide: false);
    expect(copy.message, 'Xác nhận đổi/trả hàng không phát sinh chênh lệch.');
    expect(copy.recapLine, isNull);
    expect(copy.cells, isEmpty);
    expect(copy.bullets, isEmpty);
  });
}
