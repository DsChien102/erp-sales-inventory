import 'package:erp/features/sales/data/models.dart' as app;
import 'package:erp/features/sales/presentation.dart';
import 'package:flutter_test/flutter_test.dart';

app.MoneyDto _m(int v) => app.MoneyDto(amountMinor: v, currencyCode: 'VND');

app.SalesPaymentTransactionDto _tx(
  String id,
  app.SalesPaymentTransactionType type,
  String code,
  String orderId,
) => app.SalesPaymentTransactionDto(
  transactionId: id,
  method: app.SalesPaymentMethod.offset,
  amount: _m(500000),
  status: app.SalesPaymentStatus.confirmed,
  recordedAt: DateTime.utc(2026, 11, 19),
  transactionType: type,
  direction: type == app.SalesPaymentTransactionType.refund
      ? app.SalesPaymentDirection.outflow
      : app.SalesPaymentDirection.inflow,
  counterpartOrderCode: code,
  counterpartSalesOrderId: orderId,
);

SalesOrderPaymentVm _vm(
  List<app.SalesPaymentTransactionDto> txs, {
  int collectedOffset = 0,
  int refundedOffset = 0,
}) => SalesOrderDetailMapper.toPaymentVm(
  summary: app.SalesOrderPaymentSummaryDto(
    status: app.SalesSettlementStatus.partiallyPaid,
    orderTotal: _m(4000000),
    paidTotal: _m(4000000),
    outstandingTotal: _m(0),
    collectedOffset: _m(collectedOffset),
    refundedOffset: _m(refundedOffset),
  ),
  settlement: app.SalesOrderSettlementDto(
    settlementId: 's',
    salesOrderId: 'o1',
    version: 1,
    status: app.SalesSettlementStatus.partiallyPaid,
    orderTotal: _m(4000000),
    paidTotal: _m(4000000),
    refundedTotal: _m(0),
    outstanding: _m(0),
  ),
  transactions: app.SalesPaymentTransactionsDto(
    page: app.OpaqueCursorPageDto<app.SalesPaymentTransactionDto>(items: txs, hasMore: false),
  ),
);

void main() {
  test('offset transactions get Cấn trừ labels and counterpart', () {
    final vm = _vm([
      _tx('t1', app.SalesPaymentTransactionType.refund, 'DH-002', 'o2'),
      _tx('t2', app.SalesPaymentTransactionType.collection, 'DH-001', 'o1'),
    ]);
    expect(vm.transactions[0].methodLabel, 'Cấn trừ · sang DH-002');
    expect(vm.transactions[0].kindLabel, isNull);
    expect(vm.transactions[0].counterpartSalesOrderId, 'o2');
    expect(vm.transactions[1].methodLabel, 'Cấn trừ · từ DH-001');
  });

  test('offsetMinor sums collected and refunded offsets; cash rows unchanged', () {
    expect(_vm(const [], refundedOffset: 500000).offsetMinor, 500000);
    expect(_vm(const [], collectedOffset: 200000).offsetMinor, 200000);
    expect(_vm(const []).offsetMinor, 0);
  });

  test('timeline maps offset event and keeps customer-collection description', () {
    final history = SalesOrderDetailMapper.toHistoryVm(
      timeline: app.SalesOrderTimelineDto(
        salesOrderId: 'o1',
        entries: [
          app.SalesOrderTimelineEntryDto(
            eventId: 'e1',
            eventType: 'receivable_offset_recorded.v1',
            occurredAt: DateTime.utc(2026, 11, 19),
            sourceVersion: 1,
          ),
          app.SalesOrderTimelineEntryDto(
            eventId: 'e2',
            eventType: 'sales_payment_recorded.v1',
            occurredAt: DateTime.utc(2026, 11, 19),
            sourceVersion: 1,
            description: 'Ghi nhận thu nợ theo khách',
          ),
        ],
      ),
      returns: app.SalesOrderReturnSummaryDto(salesOrderId: 'o1', returns: []),
    );
    expect(history.timeline[0].title, 'Cấn trừ công nợ');
    expect(history.timeline[1].title, 'Ghi nhận thu nợ theo khách');
  });

  test('return slip difference + completedAt', () {
    final completedAt = DateTime.utc(2026, 11, 26, 7, 2);
    final history = SalesOrderDetailMapper.toHistoryVm(
      timeline: app.SalesOrderTimelineDto(salesOrderId: 'o1', entries: const []),
      returns: app.SalesOrderReturnSummaryDto(
        salesOrderId: 'o1',
        returns: [
          app.ReturnExchangeSummaryDto(
            returnExchangeId: 'r2',
            referenceNumber: 'DT-000014',
            completedAt: completedAt,
            status: app.ReturnExchangeStatus.completed,
            settlementDifference: _m(23000),
          ),
        ],
      ),
    );
    final slip = history.returns.single;
    expect(slip.differenceMinor, 23000);
    expect(slip.completedAt, completedAt);
    expect(slip.completedAt?.isUtc, isTrue);
  });

  test('timeline eventCode + kind', () {
    app.SalesOrderTimelineEntryDto e(String id, String type) =>
        app.SalesOrderTimelineEntryDto(
          eventId: id,
          eventType: type,
          occurredAt: DateTime.utc(2026, 11, 22),
          sourceVersion: 1,
        );
    final history = SalesOrderDetailMapper.toHistoryVm(
      timeline: app.SalesOrderTimelineDto(
        salesOrderId: 'o1',
        entries: [
          e('1', 'sales_order_finalized.v1'),
          e('2', 'sales_payment_recorded.v1'),
          e('3', 'sales_refund_recorded.v1'),
          e('4', 'return_exchange_completed.v1'),
          e('5', 'sales_order_cancelled.v1'),
          e('6', 'sales_reporting_cancellation_recorded.v1'),
        ],
      ),
      returns: app.SalesOrderReturnSummaryDto(salesOrderId: 'o1', returns: const []),
    );
    expect(history.timeline[0].eventCode, 'SALES_ORDER_FINALIZED');
    expect(history.timeline[0].kind, SalesTimelineKind.finalized);
    expect(history.timeline[1].kind, SalesTimelineKind.payment);
    expect(history.timeline[2].kind, SalesTimelineKind.refund);
    expect(history.timeline[3].kind, SalesTimelineKind.returnExchange);
    expect(history.timeline[4].kind, SalesTimelineKind.cancelled);
    expect(history.timeline[5].kind, SalesTimelineKind.other);
  });
}
