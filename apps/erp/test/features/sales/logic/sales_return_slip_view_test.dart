import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_return_slip_view.dart';
import 'package:erp/features/sales/presentation/models/return_exchange_order/sales_return_exchange_detail_vm.dart';
import 'package:flutter_test/flutter_test.dart';

ReturnExchangeSettlementPlanDto _plan({
  int net = 0,
  int collect = 0,
  int refund = 0,
  int offset = 0,
  int receivableCreate = 0,
  int receivableReverse = 0,
  List<ReturnExchangeOffsetCandidateDto> offsets = const [],
}) {
  return ReturnExchangeSettlementPlanDto(
    currencyCode: 'VND',
    netDifferenceMinor: net,
    collectAmountMinor: collect,
    refundAmountMinor: refund,
    receivableCreateAmountMinor: receivableCreate,
    receivableReverseAmountMinor: receivableReverse,
    processedCollectMinor: collect,
    processedRefundMinor: refund,
    pendingReceivableCreateMinor: 0,
    pendingReceivableReverseMinor: 0,
    remainderCollectMinor: 0,
    remainderRefundMinor: 0,
    sourceOrderVersion: 1,
    sourceSettlementVersion: 1,
    offsetAmountMinor: offset,
    offsetCandidates: offsets,
  );
}

SalesReturnExchangeDetailVm _vm({
  DateTime? createdAt,
  DateTime? confirmedAt,
  DateTime? completedAt,
  List<ReturnExchangeDetailLineDto> lines = const [],
}) {
  final plan = _plan();
  return SalesReturnExchangeDetailVm(
    returnExchangeId: 'r-1',
    salesOrderId: 'o-1',
    referenceNumber: 'DT-1',
    status: ReturnExchangeStatus.completed,
    version: 1,
    createdAt: createdAt,
    confirmedAt: confirmedAt,
    completedAt: completedAt,
    lines: lines,
    valuation: ReturnExchangeValuationDto(
      returnValue: const MoneyDto(amountMinor: 0, currencyCode: 'VND'),
      exchangeValue: const MoneyDto(amountMinor: 0, currencyCode: 'VND'),
      settlementDifference: const MoneyDto(amountMinor: 0, currencyCode: 'VND'),
      settlementPlan: plan,
      sourceOrderVersion: 1,
    ),
    settlementPlan: plan,
    completionReady: false,
  );
}

ReturnExchangeDetailLineDto _line({
  required String id,
  required ReturnExchangeLineKind kind,
  required String name,
  required String unitName,
  required int qtyMicros,
  required int unitPrice,
  required int total,
}) {
  return ReturnExchangeDetailLineDto(
    lineId: id,
    kind: kind,
    product: ProductSnapshotDto(productId: 'p-$id', sku: 'S-$id', displayName: name),
    unit: ProductUnitSnapshotDto(productUnitId: 'u-$id', unitCode: 'U', unitName: unitName),
    quantity: QuantityDto(quantityMicros: qtyMicros),
    unitPrice: MoneyDto(amountMinor: unitPrice, currencyCode: 'VND'),
    lineTotal: MoneyDto(amountMinor: total, currencyCode: 'VND'),
  );
}

void main() {
  test('status copy for every status', () {
    expect(returnSlipStatus(ReturnExchangeStatus.completed), const ReturnSlipStatusView(
      title: 'Đã hoàn tất đổi/trả',
      label: 'Hoàn tất',
      tone: ReturnSlipTone.success,
      ok: true,
      busy: false,
    ));
    expect(returnSlipStatus(ReturnExchangeStatus.processing), const ReturnSlipStatusView(
      title: 'Đang xử lý đổi/trả',
      label: 'Đang xử lý',
      tone: ReturnSlipTone.primary,
      ok: false,
      busy: true,
    ));
    expect(returnSlipStatus(ReturnExchangeStatus.confirmed), const ReturnSlipStatusView(
      title: 'Đã ghi nhận đổi/trả',
      label: 'Đã xác nhận',
      tone: ReturnSlipTone.info,
      ok: true,
      busy: false,
    ));
    expect(returnSlipStatus(ReturnExchangeStatus.draft), const ReturnSlipStatusView(
      title: 'Phiếu nháp đổi/trả',
      label: 'Nháp',
      tone: ReturnSlipTone.neutral,
      ok: false,
      busy: false,
    ));
    expect(returnSlipStatus(ReturnExchangeStatus.cancelled), const ReturnSlipStatusView(
      title: 'Phiếu đổi/trả đã hủy',
      label: 'Đã hủy',
      tone: ReturnSlipTone.neutral,
      ok: false,
      busy: false,
    ));
    expect(returnSlipStatus(ReturnExchangeStatus.blocked), const ReturnSlipStatusView(
      title: 'Phiếu đổi/trả bị chặn',
      label: 'Bị chặn',
      tone: ReturnSlipTone.danger,
      ok: false,
      busy: false,
    ));
    expect(returnSlipStatus(ReturnExchangeStatus.failed), const ReturnSlipStatusView(
      title: 'Phiếu đổi/trả thất bại',
      label: 'Thất bại',
      tone: ReturnSlipTone.danger,
      ok: false,
      busy: false,
    ));
  });

  test('slip time prefers completedAt', () {
    final created = DateTime.utc(2026, 11, 26, 1);
    final confirmed = DateTime.utc(2026, 11, 26, 2);
    final completed = DateTime.utc(2026, 11, 26, 3);
    expect(
      returnSlipTime(_vm(createdAt: created, confirmedAt: confirmed, completedAt: completed)),
      completed,
    );
    expect(returnSlipTime(_vm(createdAt: created, confirmedAt: confirmed)), confirmed);
    expect(returnSlipTime(_vm(createdAt: created)), created);
    expect(returnSlipTime(_vm()), isNull);
  });

  test('slip lines returns before exchanges', () {
    final vm = _vm(
      lines: [
        _line(
          id: 'e1',
          kind: ReturnExchangeLineKind.exchangeLine,
          name: 'Hàng đổi',
          unitName: 'Hộp',
          qtyMicros: 1500000,
          unitPrice: 100000,
          total: 150000,
        ),
        _line(
          id: 'r1',
          kind: ReturnExchangeLineKind.returnLine,
          name: 'Hàng trả',
          unitName: 'Chai',
          qtyMicros: QuantityDto.scale,
          unitPrice: 95000,
          total: 95000,
        ),
      ],
    );
    final lines = returnSlipLines(vm);
    expect(lines.map((l) => l.kind).toList(), [ReturnSlipLineKind.ret, ReturnSlipLineKind.exc]);
    expect(lines[0].qtyText, '1');
    expect(lines[1].qtyText, '1,5');
    expect(lines[0].name, 'Hàng trả');
    expect(lines[0].unitName, 'Chai');
    expect(lines[0].unitPriceMinor, 95000);
    expect(lines[0].totalMinor, 95000);
  });

  test('source order status text', () {
    expect(sourceOrderStatusText(SalesOrderReturnProjectionStatus.partiallyReturned), 'Đã trả một phần');
    expect(sourceOrderStatusText(SalesOrderReturnProjectionStatus.fullyReturned), 'Đã trả hết');
    expect(sourceOrderStatusText(SalesOrderReturnProjectionStatus.none), isNull);
    expect(sourceOrderStatusText(null), isNull);
  });

  test('settlement lines wide collect', () {
    final lines = returnResultSettlementLines(_plan(net: 23000, collect: 23000), wide: true);
    expect(lines, [
      const ReturnResultSettlementLine(
        label: 'Thu thêm từ khách: 23.000đ',
        value: '',
        kind: ReturnResultSettlementKind.pay,
        warn: true,
      ),
      const ReturnResultSettlementLine(
        label: 'Không phát sinh công nợ',
        value: '',
        kind: ReturnResultSettlementKind.debt,
        warn: false,
      ),
    ]);
  });

  test('settlement lines wide offset only', () {
    final lines = returnResultSettlementLines(
      _plan(
        net: -95000,
        refund: 0,
        offset: 95000,
        offsets: [
          ReturnExchangeOffsetCandidateDto(
            salesOrderId: 'a',
            orderCode: 'DH-A',
            completedAt: DateTime.utc(2026, 11, 1),
            outstandingMinor: 60000,
            offsetAmountMinor: 60000,
            overdueDays: 0,
            settlementVersion: 1,
          ),
          ReturnExchangeOffsetCandidateDto(
            salesOrderId: 'b',
            orderCode: 'DH-B',
            completedAt: DateTime.utc(2026, 11, 2),
            outstandingMinor: 35000,
            offsetAmountMinor: 35000,
            overdueDays: 0,
            settlementVersion: 1,
          ),
          ReturnExchangeOffsetCandidateDto(
            salesOrderId: 'c',
            orderCode: 'DH-C',
            completedAt: DateTime.utc(2026, 11, 3),
            outstandingMinor: 10000,
            offsetAmountMinor: 0,
            overdueDays: 0,
            settlementVersion: 1,
          ),
        ],
      ),
      wide: true,
    );
    expect(lines.map((l) => l.label).toList(), [
      'Cấn trừ vào DH-A: 60.000đ',
      'Cấn trừ vào DH-B: 35.000đ',
      'Hoàn cho khách: 0đ',
      'Không phát sinh công nợ',
    ]);
    expect(lines[2].warn, isTrue);
    expect(lines[3].warn, isFalse);
  });

  test('settlement lines narrow offset only', () {
    final lines = returnResultSettlementLines(
      _plan(
        net: -95000,
        refund: 0,
        offset: 95000,
        offsets: [
          ReturnExchangeOffsetCandidateDto(
            salesOrderId: 'a',
            orderCode: 'DH-A',
            completedAt: DateTime.utc(2026, 11, 1),
            outstandingMinor: 60000,
            offsetAmountMinor: 60000,
            overdueDays: 0,
            settlementVersion: 1,
          ),
          ReturnExchangeOffsetCandidateDto(
            salesOrderId: 'b',
            orderCode: 'DH-B',
            completedAt: DateTime.utc(2026, 11, 2),
            outstandingMinor: 35000,
            offsetAmountMinor: 35000,
            overdueDays: 0,
            settlementVersion: 1,
          ),
        ],
      ),
      wide: false,
    );
    expect(lines, [
      const ReturnResultSettlementLine(
        label: 'Cấn trừ vào DH-A',
        value: '60.000đ',
        kind: ReturnResultSettlementKind.offset,
        warn: false,
      ),
      const ReturnResultSettlementLine(
        label: 'Cấn trừ vào DH-B',
        value: '35.000đ',
        kind: ReturnResultSettlementKind.offset,
        warn: false,
      ),
      const ReturnResultSettlementLine(
        label: 'Thu/hoàn tiền',
        value: 'Không phát sinh',
        kind: ReturnResultSettlementKind.pay,
        warn: false,
      ),
      const ReturnResultSettlementLine(
        label: 'Công nợ',
        value: 'Không phát sinh',
        kind: ReturnResultSettlementKind.debt,
        warn: false,
      ),
    ]);
  });

  test('settlement lines narrow receivable create warns', () {
    final lines = returnResultSettlementLines(
      _plan(net: 50000, collect: 0, receivableCreate: 50000),
      wide: false,
    );
    expect(lines.last, const ReturnResultSettlementLine(
      label: 'Ghi nợ khách',
      value: '50.000đ',
      kind: ReturnResultSettlementKind.debt,
      warn: true,
    ));
  });

  test('signed minus narrow', () {
    expect(signedMinusNarrow(-95000), '−95.000đ');
    expect(signedMinusNarrow(23000), '23.000đ');
    expect(signedMinusNarrow(0), '0đ');
  });

  test('detail amount', () {
    expect(
      returnDetailAmount(_plan(net: 23000, collect: 23000)),
      const ReturnDetailAmount(
        label: 'Khách trả thêm',
        amountMinor: 23000,
        kind: ReturnDetailAmountKind.collect,
      ),
    );
    expect(
      returnDetailAmount(_plan(net: -95000, refund: 95000)),
      const ReturnDetailAmount(
        label: 'Hoàn trả khách',
        amountMinor: 95000,
        kind: ReturnDetailAmountKind.refund,
      ),
    );
    expect(
      returnDetailAmount(_plan(net: -95000, refund: 0, offset: 95000)),
      const ReturnDetailAmount(
        label: 'Khách được hưởng',
        amountMinor: 95000,
        kind: ReturnDetailAmountKind.entitled,
      ),
    );
    expect(
      returnDetailAmount(_plan()),
      const ReturnDetailAmount(
        label: 'Không chênh lệch',
        amountMinor: 0,
        kind: ReturnDetailAmountKind.zero,
      ),
    );
  });
}
