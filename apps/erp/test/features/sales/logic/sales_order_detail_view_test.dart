import 'package:erp/features/sales/logic/sales_order_detail_state.dart';
import 'package:erp/features/sales/logic/sales_order_detail_view.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_order_actions_vm.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_order_detail_vm.dart';
import 'package:erp/features/sales/presentation/models/sales_order_settlement/sales_order_payment_vm.dart';
import 'package:flutter_test/flutter_test.dart';

SalesOrderDetailVm _sampleVm({
  List<SalesOrderDetailItemVm>? items,
  List<SalesOrderDetailItemVm> currentItems = const [],
  int totalAmountMinor = 441000,
  SalesOrderLifecycleStatus lifecycleStatus = SalesOrderLifecycleStatus.committed,
}) {
  return SalesOrderDetailVm(
    orderId: 'o1',
    orderNumber: 'DH-000130',
    orderVersion: 1,
    createdAtFormatted: '22/11/2026 10:32',
    customerName: 'Nguyễn Văn Hùng',
    customerPhone: '0912345678',
    customerId: 'c2',
    storeName: 'Cửa hàng 1',
    sellerName: 'Phạm Thu Hà',
    totalAmountMinor: totalAmountMinor,
    paidAmountMinor: 0,
    lifecycleStatus: lifecycleStatus,
    settlementStatus: SalesSettlementStatus.fullyPaid,
    eInvoiceStatus: SalesEInvoiceStatus.notIssued,
    items: items ??
        const [
          SalesOrderDetailItemVm(
            lineId: 'l1',
            productName: 'Amoxicillin 500mg',
            unitName: 'Hộp',
            quantity: 2,
            unitPriceMinor: 125000,
            totalAmountMinor: 250000,
          ),
          SalesOrderDetailItemVm(
            lineId: 'l2',
            productName: 'Pate mèo 85g',
            unitName: 'Lon',
            quantity: 6,
            unitPriceMinor: 16000,
            originalUnitPriceMinor: 18000,
            totalAmountMinor: 96000,
          ),
          SalesOrderDetailItemVm(
            lineId: 'l3',
            productName: 'Dầu tắm 250ml',
            unitName: 'Chai',
            quantity: 1,
            unitPriceMinor: 95000,
            totalAmountMinor: 95000,
          ),
        ],
    currentItems: currentItems,
    timeline: const [],
  );
}

SalesOrderPaymentVm _samplePayment({
  int orderTotalMinor = 441000,
  int paidTotalMinor = 441000,
  int outstandingMinor = 0,
  SalesOrderPaymentOriginalBreakdownVm? original,
}) {
  return SalesOrderPaymentVm(
    orderTotalMinor: orderTotalMinor,
    paidTotalMinor: paidTotalMinor,
    outstandingMinor: outstandingMinor,
    paidCashAmountMinor: paidTotalMinor,
    paidBankAmountMinor: 0,
    settlementStatus: outstandingMinor > 0
        ? SalesSettlementStatus.partiallyPaid
        : SalesSettlementStatus.fullyPaid,
    transactions: const [],
    hasMoreTransactions: false,
    originalOrderBreakdown: original,
  );
}

void main() {
  test('money per tab', () {
    final vm = _sampleVm(
      currentItems: const [
        SalesOrderDetailItemVm(
          lineId: 'c1',
          productName: 'Amoxicillin 500mg',
          unitName: 'Hộp',
          quantity: 1,
          unitPriceMinor: 125000,
          totalAmountMinor: 125000,
        ),
        SalesOrderDetailItemVm(
          lineId: 'c2',
          productName: 'Pate mèo 85g',
          unitName: 'Lon',
          quantity: 6,
          unitPriceMinor: 16000,
          totalAmountMinor: 96000,
        ),
        SalesOrderDetailItemVm(
          lineId: 'c3',
          productName: 'Frontline Plus',
          unitName: 'Tuýp',
          quantity: 1,
          unitPriceMinor: 148000,
          totalAmountMinor: 148000,
        ),
      ],
    );
    final payment = _samplePayment(
      orderTotalMinor: 369000,
      paidTotalMinor: 369000,
      outstandingMinor: 0,
      original: const SalesOrderPaymentOriginalBreakdownVm(
        orderTotalMinor: 441000,
        paidCashMinor: 441000,
        paidBankMinor: 0,
        outstandingMinor: 0,
      ),
    );

    final after = orderDetailMoney(
      vm: vm,
      payment: payment,
      showCurrentHoldings: true,
      hasReturns: true,
    );
    expect(after.total, 369000);
    expect(after.paid, 369000);
    expect(after.outstanding, 0);

    final original = orderDetailMoney(
      vm: vm,
      payment: payment,
      showCurrentHoldings: false,
      hasReturns: true,
    );
    expect(original.total, 441000);
    expect(original.paid, 441000);
    expect(original.outstanding, 0);

    final noPay = orderDetailMoney(
      vm: vm,
      payment: null,
      showCurrentHoldings: false,
      hasReturns: false,
    );
    expect(noPay.total, 441000);
    expect(noPay.paid, isNull);
    expect(noPay.outstanding, isNull);
  });

  test('đơn chưa đổi/trả: hiện số hiện tại, gồm thu nợ và cấn trừ sau bán', () {
    // Đơn 10tr: lúc bán trả 2tr, thu nợ 6tr, nhận cấn trừ 0,5tr.
    final money = orderDetailMoney(
      vm: _sampleVm(totalAmountMinor: 10000000),
      payment: _samplePayment(
        orderTotalMinor: 10000000,
        paidTotalMinor: 8500000,
        outstandingMinor: 1500000,
        original: const SalesOrderPaymentOriginalBreakdownVm(
          orderTotalMinor: 10000000,
          paidCashMinor: 2000000,
          paidBankMinor: 0,
          outstandingMinor: 8000000,
        ),
      ),
      showCurrentHoldings: false,
      hasReturns: false,
    );
    expect(money.total, 10000000);
    expect(money.paid, 8500000);
    expect(money.outstanding, 1500000);
  });

  test('sau đổi/trả: đã thanh toán trừ phần đã hoàn / cấn trừ đi', () {
    // Đơn 4tr đã trả đủ, trả hàng 0,5tr cấn trừ sang đơn khác.
    final money = orderDetailMoney(
      vm: _sampleVm(
        totalAmountMinor: 4000000,
        currentItems: const [
          SalesOrderDetailItemVm(
            lineId: 'c1',
            productName: 'Hàng công nợ',
            unitName: 'cái',
            quantity: 7,
            unitPriceMinor: 500000,
            totalAmountMinor: 3500000,
          ),
        ],
      ),
      payment: _samplePayment(
        orderTotalMinor: 3500000,
        paidTotalMinor: 4000000,
      ).copyWith(netPaidMinor: 3500000),
      showCurrentHoldings: true,
      hasReturns: true,
    );
    expect(money.total, 3500000);
    expect(money.paid, 3500000);
    expect(money.outstanding, 0);
  });

  test('foot state', () {
    final loading = orderDetailFoot(
      const SalesOrderDetailState(
        status: SalesOrderDetailStatus.loaded,
        actionsStatus: SalesOrderDetailSectionStatus.loading,
      ),
    );
    expect(loading.ready, isFalse);
    expect(loading.returnEnabled, isFalse);
    expect(loading.cancelEnabled, isFalse);

    final paid = orderDetailFoot(
      SalesOrderDetailState(
        status: SalesOrderDetailStatus.loaded,
        actionsStatus: SalesOrderDetailSectionStatus.loaded,
        actions: const SalesOrderActionsVm(
          canReturnExchange: true,
          canCancel: true,
        ),
        payment: _samplePayment(paidTotalMinor: 441000),
      ),
    );
    expect(paid.ready, isTrue);
    expect(paid.returnEnabled, isTrue);
    expect(paid.cancelEnabled, isFalse);
    expect(paid.hint, 'Hủy đơn: Đơn đã có thanh toán, vui lòng đổi/trả');

    final unpaid = orderDetailFoot(
      SalesOrderDetailState(
        status: SalesOrderDetailStatus.loaded,
        actionsStatus: SalesOrderDetailSectionStatus.loaded,
        actions: const SalesOrderActionsVm(
          canReturnExchange: true,
          canCancel: true,
        ),
        payment: _samplePayment(paidTotalMinor: 0, outstandingMinor: 441000),
      ),
    );
    expect(unpaid.ready, isTrue);
    expect(unpaid.cancelEnabled, isTrue);
    expect(unpaid.hint, isNull);

    final err = orderDetailFoot(
      const SalesOrderDetailState(
        status: SalesOrderDetailStatus.loaded,
        actionsStatus: SalesOrderDetailSectionStatus.error,
      ),
    );
    expect(err.ready, isTrue);
    expect(err.returnEnabled, isTrue);
    expect(err.cancelEnabled, isTrue);
  });

  test('returns summary', () {
    final s = returnsSummary([
      SalesReturnExchangeSlipItemVm(
        returnExchangeId: 'r1',
        slipNumber: 'DT-000012',
        typeText: 'Đổi/trả',
        dateFormatted: '24/11/2026 09:15',
        statusText: 'Hoàn tất',
        diffText: 'Hoàn lại 95.000đ',
        differenceMinor: -95000,
        completedAt: DateTime.utc(2026, 11, 24, 2, 15),
      ),
      SalesReturnExchangeSlipItemVm(
        returnExchangeId: 'r2',
        slipNumber: 'DT-000014',
        typeText: 'Đổi/trả',
        dateFormatted: '26/11/2026 14:02',
        statusText: 'Hoàn tất',
        diffText: 'Khách trả thêm 23.000đ',
        differenceMinor: 23000,
        completedAt: DateTime.utc(2026, 11, 26, 7, 2),
      ),
    ]);
    expect(s, '2 phiếu · Mới nhất 26/11');
  });

  test('diff + slip line', () {
    expect(returnDiffText(23000), 'Khách trả thêm 23.000đ');
    expect(slipMoneyLine(23000), (label: 'Khách trả thêm', amount: '+23.000đ'));
    expect(returnDiffText(-95000), 'Hoàn lại 95.000đ');
    expect(slipMoneyLine(-95000), (label: 'Hoàn cho khách', amount: '−95.000đ'));
    expect(returnDiffText(0), 'Không chênh lệch');
    expect(slipMoneyLine(0), (label: 'Không chênh lệch', amount: '0đ'));
  });

  test('cancel impact', () {
    final vm = _sampleVm();
    final imp = cancelImpact(vm.items, vm.totalAmountMinor);
    expect(imp.qty, 9);
    expect(imp.itemCount, 3);
    expect(imp.stockText, 'Hoàn lại 9 đơn vị · 3 mặt hàng');
    expect(imp.debtText, 'Giảm 441.000đ');
  });

  test('cancel reason text', () {
    expect(cancelReasonText(selectedChip: 0, otherText: ''), 'Khách yêu cầu hủy');
    expect(cancelReasonText(selectedChip: 1, otherText: ''), 'Tạo trùng đơn');
    expect(
      cancelReasonText(selectedChip: 2, otherText: '  Khách đặt nhầm '),
      'Khách đặt nhầm',
    );
    expect(cancelReasonText(selectedChip: 2, otherText: ''), '');
    expect(cancelReasonText(selectedChip: null, otherText: 'ignored'), '');
  });

  test('timeline newest first dedup hides internal', () {
    final rows = orderTimelineRows([
      const SalesOrderDetailTimelineVm(
        title: 'Hoàn tất đơn hàng',
        timestamp: '21/11/2026 11:20',
        actorName: 'Phạm Thu Hà',
        eventCode: 'SALES_ORDER_FINALIZED',
        kind: SalesTimelineKind.finalized,
      ),
      const SalesOrderDetailTimelineVm(
        title: 'Hủy đơn hàng',
        timestamp: '21/11/2026 15:40',
        actorName: 'Phạm Thu Hà',
        eventCode: 'SALES_ORDER_CANCELLATION_CONFIRMED',
        kind: SalesTimelineKind.cancelled,
      ),
      const SalesOrderDetailTimelineVm(
        title: 'Hủy đơn hàng',
        timestamp: '21/11/2026 15:40',
        actorName: 'Phạm Thu Hà',
        eventCode: 'SALES_ORDER_CANCELLED',
        kind: SalesTimelineKind.cancelled,
      ),
      const SalesOrderDetailTimelineVm(
        title: 'sales_reporting_cancellation_recorded.v1',
        timestamp: '21/11/2026 15:40',
        actorName: 'Phạm Thu Hà',
        eventCode: 'SALES_REPORTING_CANCELLATION_RECORDED',
        kind: SalesTimelineKind.other,
      ),
    ]);
    expect(rows.map((r) => r.title).toList(), ['Hủy đơn hàng', 'Hoàn tất đơn hàng']);
  });

  test('timeline actor fallback', () {
    expect(
      displayActorName(
        '550e8400-e29b-41d4-a716-446655440000',
        fallback: 'Phạm Thu Hà',
      ),
      'Phạm Thu Hà',
    );
    expect(displayActorName('', fallback: null), 'Nhân viên');
  });

  test('timeline description rules', () {
    final rows = orderTimelineRows([
      const SalesOrderDetailTimelineVm(
        title: 'Hoàn tất đơn hàng',
        timestamp: '22/11/2026 10:32',
        actorName: 'Phạm Thu Hà',
        description: 'Hoàn tất đơn hàng',
        eventCode: 'SALES_ORDER_FINALIZED',
        kind: SalesTimelineKind.finalized,
      ),
      const SalesOrderDetailTimelineVm(
        title: 'return_exchange_completed',
        timestamp: '24/11/2026 09:15',
        actorName: 'Lê Quốc Bảo',
        description: '#DT-000012',
        eventCode: 'RETURN_EXCHANGE_COMPLETED',
        kind: SalesTimelineKind.returnExchange,
      ),
    ]);
    expect(rows[0].title, 'Hoàn tất đổi/trả #DT-000012');
    expect(rows[0].description, isNull);
    expect(rows[1].description, isNull);
  });

  test('cumulative difference', () {
    final total = cumulativeDifference([
      const SalesReturnExchangeSlipItemVm(
        returnExchangeId: 'r1',
        slipNumber: 'DT-000014',
        typeText: 'Đổi/trả',
        dateFormatted: '26/11/2026 14:02',
        statusText: 'Hoàn tất',
        diffText: 'Khách trả thêm 23.000đ',
        differenceMinor: 23000,
      ),
      const SalesReturnExchangeSlipItemVm(
        returnExchangeId: 'r2',
        slipNumber: 'DT-000012',
        typeText: 'Đổi/trả',
        dateFormatted: '24/11/2026 09:15',
        statusText: 'Hoàn tất',
        diffText: 'Hoàn lại 95.000đ',
        differenceMinor: -95000,
      ),
    ]);
    expect(total, -72000);
  });

  test('at label', () {
    expect(orderDetailAtLabel('22/11/2026 10:32'), '22/11/2026 · 10:32');
  });
}
