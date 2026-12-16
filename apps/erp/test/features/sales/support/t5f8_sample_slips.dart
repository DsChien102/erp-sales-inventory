import 'package:erp/features/sales/data/models.dart';

/// Sample return/exchange slips matching `returnview.js SLIPS` (test-only!).
SalesOrderDetailDto t5f8SampleOrderDetail({
  bool walkIn = false,
  SalesOrderReturnProjectionStatus? returnStatus =
      SalesOrderReturnProjectionStatus.partiallyReturned,
}) {
  return SalesOrderDetailDto(
    order: const SalesOrderDto(
      salesOrderId: 'o1',
      orderNumber: 'DH-000130',
      version: 7,
      lifecycleStatus: SalesOrderLifecycleStatus.completed,
      lockStatus: SalesOrderLockStatus.unlocked,
      total: MoneyDto(amountMinor: 437000, currencyCode: 'VND'),
    ),
    committedAt: DateTime.utc(2026, 11, 22, 3, 24),
    store: const StoreSnapshotDto(
      storeId: 's1',
      storeCode: 'CH-01',
      displayName: 'Mosaic Retail Demo',
    ),
    seller: const ActorSnapshotDto(actorId: 'a1', displayName: 'Phạm Thu Hà'),
    customer: walkIn
        ? null
        : const CustomerSnapshotDto(
            customerId: 'c1',
            displayName: 'Nguyễn Văn Hùng',
            phoneNumber: '0912345678',
          ),
    returnStatus: returnStatus,
    lines: const [],
  );
}

const _amoxLine = ReturnExchangeDetailLineDto(
  lineId: 'lr-1',
  kind: ReturnExchangeLineKind.returnLine,
  product: ProductSnapshotDto(
    productId: 'p1',
    sku: 'AMX-500',
    displayName: 'Amoxicillin 500mg',
  ),
  unit: ProductUnitSnapshotDto(
    productUnitId: 'u1',
    unitCode: 'HOP',
    unitName: 'Hộp',
  ),
  quantity: QuantityDto(quantityMicros: QuantityDto.scale),
  unitPrice: MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
  lineTotal: MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
  originalSalesOrderLineId: 'sol-1',
);

const _exchangeLine = ReturnExchangeDetailLineDto(
  lineId: 'le-1',
  kind: ReturnExchangeLineKind.exchangeLine,
  product: ProductSnapshotDto(
    productId: 'p2',
    sku: 'EXC-1',
    // Như prototype (detail.js:62): đổi 1 tuýp Frontline.
    displayName: 'Frontline Plus cho chó 10–20kg',
  ),
  unit: ProductUnitSnapshotDto(
    productUnitId: 'u2',
    unitCode: 'TUYP',
    unitName: 'Tuýp',
  ),
  quantity: QuantityDto(quantityMicros: QuantityDto.scale),
  unitPrice: MoneyDto(amountMinor: 148000, currencyCode: 'VND'),
  lineTotal: MoneyDto(amountMinor: 148000, currencyCode: 'VND'),
);

const _shampooLine = ReturnExchangeDetailLineDto(
  lineId: 'lr-2',
  kind: ReturnExchangeLineKind.returnLine,
  product: ProductSnapshotDto(
    productId: 'p3',
    sku: 'SHP-250',
    displayName: 'Dầu tắm trị ve rận cho chó mèo 250ml',
  ),
  unit: ProductUnitSnapshotDto(
    productUnitId: 'u3',
    unitCode: 'CHAI',
    unitName: 'Chai',
  ),
  quantity: QuantityDto(quantityMicros: QuantityDto.scale),
  unitPrice: MoneyDto(amountMinor: 95000, currencyCode: 'VND'),
  lineTotal: MoneyDto(amountMinor: 95000, currencyCode: 'VND'),
  originalSalesOrderLineId: 'sol-2',
);

ReturnExchangeDetailDto t5f8CollectSlip({
  ReturnExchangeStatus status = ReturnExchangeStatus.completed,
}) {
  final processed = status == ReturnExchangeStatus.processing ? 0 : 23000;
  final plan = ReturnExchangeSettlementPlanDto(
    currencyCode: 'VND',
    netDifferenceMinor: 23000,
    collectAmountMinor: 23000,
    refundAmountMinor: 0,
    receivableCreateAmountMinor: 0,
    receivableReverseAmountMinor: 0,
    processedCollectMinor: processed,
    processedRefundMinor: 0,
    pendingReceivableCreateMinor: 0,
    pendingReceivableReverseMinor: 0,
    remainderCollectMinor: 0,
    remainderRefundMinor: 0,
    sourceOrderVersion: 7,
    sourceSettlementVersion: 3,
  );
  return ReturnExchangeDetailDto(
    result: ReturnExchangeResultDto(
      returnExchangeId: 'r2',
      salesOrderId: 'o1',
      version: 2,
      status: status,
    ),
    referenceNumber: 'DT-000014',
    entrySource: ReturnExchangeEntrySource.standard,
    createdAt: DateTime.utc(2026, 11, 26, 7, 2),
    confirmedByActorId: 'a1',
    confirmedAt: DateTime.utc(2026, 11, 26, 7, 2),
    completedAt: status == ReturnExchangeStatus.completed
        ? DateTime.utc(2026, 11, 26, 7, 2)
        : null,
    lines: const [_amoxLine, _exchangeLine],
    valuation: ReturnExchangeValuationDto(
      returnValue: const MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
      exchangeValue: const MoneyDto(amountMinor: 148000, currencyCode: 'VND'),
      settlementDifference: const MoneyDto(amountMinor: 23000, currencyCode: 'VND'),
      settlementPlan: plan,
      sourceOrderVersion: 7,
    ),
    settlementPlan: plan,
    completionReady: false,
  );
}

ReturnExchangeDetailDto t5f8RefundSlip() {
  const plan = ReturnExchangeSettlementPlanDto(
    currencyCode: 'VND',
    netDifferenceMinor: -95000,
    collectAmountMinor: 0,
    refundAmountMinor: 95000,
    receivableCreateAmountMinor: 0,
    receivableReverseAmountMinor: 0,
    processedCollectMinor: 0,
    processedRefundMinor: 95000,
    pendingReceivableCreateMinor: 0,
    pendingReceivableReverseMinor: 0,
    remainderCollectMinor: 0,
    remainderRefundMinor: 0,
    sourceOrderVersion: 7,
    sourceSettlementVersion: 3,
  );
  return ReturnExchangeDetailDto(
    result: const ReturnExchangeResultDto(
      returnExchangeId: 'r1',
      salesOrderId: 'o1',
      version: 2,
      status: ReturnExchangeStatus.completed,
    ),
    referenceNumber: 'DT-000012',
    entrySource: ReturnExchangeEntrySource.standard,
    createdAt: DateTime.utc(2026, 11, 24, 2, 15),
    confirmedByActorId: 'a1',
    confirmedAt: DateTime.utc(2026, 11, 24, 2, 15),
    completedAt: DateTime.utc(2026, 11, 24, 2, 15),
    lines: const [_shampooLine],
    valuation: const ReturnExchangeValuationDto(
      returnValue: MoneyDto(amountMinor: 95000, currencyCode: 'VND'),
      exchangeValue: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
      settlementDifference: MoneyDto(amountMinor: -95000, currencyCode: 'VND'),
      settlementPlan: plan,
      sourceOrderVersion: 7,
    ),
    settlementPlan: plan,
    completionReady: false,
  );
}

ReturnExchangeDetailDto t5f8OffsetSlip() {
  final plan = ReturnExchangeSettlementPlanDto(
    currencyCode: 'VND',
    netDifferenceMinor: -95000,
    collectAmountMinor: 0,
    refundAmountMinor: 0,
    receivableCreateAmountMinor: 0,
    receivableReverseAmountMinor: 0,
    processedCollectMinor: 0,
    processedRefundMinor: 0,
    pendingReceivableCreateMinor: 0,
    pendingReceivableReverseMinor: 0,
    remainderCollectMinor: 0,
    remainderRefundMinor: 0,
    sourceOrderVersion: 7,
    sourceSettlementVersion: 3,
    offsetAmountMinor: 95000,
    offsetCandidates: [
      ReturnExchangeOffsetCandidateDto(
        salesOrderId: 'o-118',
        orderCode: 'DH-000118',
        completedAt: DateTime.utc(2026, 11, 1),
        outstandingMinor: 60000,
        offsetAmountMinor: 60000,
        overdueDays: 0,
        settlementVersion: 1,
      ),
      ReturnExchangeOffsetCandidateDto(
        salesOrderId: 'o-122',
        orderCode: 'DH-000122',
        completedAt: DateTime.utc(2026, 11, 5),
        outstandingMinor: 35000,
        offsetAmountMinor: 35000,
        overdueDays: 0,
        settlementVersion: 1,
      ),
    ],
  );
  return ReturnExchangeDetailDto(
    result: const ReturnExchangeResultDto(
      returnExchangeId: 'r3',
      salesOrderId: 'o1',
      version: 2,
      status: ReturnExchangeStatus.completed,
    ),
    referenceNumber: 'DT-000015',
    entrySource: ReturnExchangeEntrySource.standard,
    createdAt: DateTime.utc(2026, 11, 26, 9, 20),
    confirmedByActorId: 'a1',
    confirmedAt: DateTime.utc(2026, 11, 26, 9, 20),
    completedAt: DateTime.utc(2026, 11, 26, 9, 20),
    lines: const [_shampooLine],
    valuation: ReturnExchangeValuationDto(
      returnValue: const MoneyDto(amountMinor: 95000, currencyCode: 'VND'),
      exchangeValue: const MoneyDto(amountMinor: 0, currencyCode: 'VND'),
      settlementDifference: const MoneyDto(amountMinor: -95000, currencyCode: 'VND'),
      settlementPlan: plan,
      sourceOrderVersion: 7,
    ),
    settlementPlan: plan,
    completionReady: false,
  );
}
