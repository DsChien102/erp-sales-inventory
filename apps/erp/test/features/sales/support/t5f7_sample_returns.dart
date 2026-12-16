import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_session_state.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_settlement_state.dart';
import 'package:erp/features/sales/presentation/models/shared/sales_sellable_product_vm.dart';

/// Dữ liệu mẫu DH-000130 khớp prototype `app/returns.js` (T5-F7 Task 4 / 5 / 7).
abstract final class T5f7Samples {
  static const orderNumber = 'DH-000130';
  static const customerName = 'Nguyễn Văn Hùng';

  static List<ReturnableOrderLineDto> returnableLines({
    Map<String, int> prior = const {},
  }) {
    final base = [
      (
        id: 'l1',
        pid: 'p-amox',
        sku: 'AMOX-500',
        name: 'Amoxicillin 500mg',
        uid: 'u-box',
        unitCode: 'BOX',
        unitName: 'Hộp',
        bought: 2,
        price: 125000,
      ),
      (
        id: 'l2',
        pid: 'p-pate',
        sku: 'PATE-85',
        name: 'Pate cho mèo vị cá ngừ 85g',
        uid: 'u-can',
        unitCode: 'CAN',
        unitName: 'Lon',
        bought: 6,
        price: 16000,
      ),
      (
        id: 'l3',
        pid: 'p-oil',
        sku: 'OIL-250',
        name: 'Dầu tắm trị ve rận cho chó mèo 250ml',
        uid: 'u-btl',
        unitCode: 'BTL',
        unitName: 'Chai',
        bought: 1,
        price: 95000,
      ),
    ];
    return [
      for (final b in base)
        ReturnableOrderLineDto(
          salesOrderLineId: b.id,
          product: ProductSnapshotDto(
            productId: b.pid,
            sku: b.sku,
            displayName: b.name,
          ),
          unit: ProductUnitSnapshotDto(
            productUnitId: b.uid,
            unitCode: b.unitCode,
            unitName: b.unitName,
          ),
          soldQuantity: QuantityDto(quantityMicros: b.bought * QuantityDto.scale),
          returnableQuantity: QuantityDto(
            quantityMicros:
                ((b.bought - (prior[b.id] ?? 0)).clamp(0, b.bought)) * QuantityDto.scale,
          ),
          originalUnitPrice: MoneyDto(amountMinor: b.price, currencyCode: 'VND'),
        ),
    ];
  }

  static const exchangeFrontline = SalesExchangeLineEdit(
    productId: 'p-fl',
    productUnitId: 'u-fl-tube',
    productName: 'Frontline Plus cho chó 10–20kg',
    sku: 'FL-1020',
    unitLabel: 'Tuýp',
    unitPrice: MoneyDto(amountMinor: 148000, currencyCode: 'VND'),
    quantityMicros: QuantityDto.scale,
  );

  static const pickerItems = <SalesProductSelection>[
    SalesProductSelection(
      productId: 'p-fl',
      productUnitId: 'u-fl-tube',
      productName: 'Frontline Plus cho chó 10–20kg',
      sku: 'FL-1020',
      unitLabel: 'Tuýp',
      unitPrice: MoneyDto(amountMinor: 148000, currencyCode: 'VND'),
      stockQuantity: 3,
    ),
    SalesProductSelection(
      productId: 'p-food',
      productUnitId: 'u-food-bag',
      productName: 'Thức ăn hạt cho chó con 1,5kg',
      sku: 'FOOD-15',
      unitLabel: 'Túi',
      unitPrice: MoneyDto(amountMinor: 289000, currencyCode: 'VND'),
      stockQuantity: 15,
    ),
    SalesProductSelection(
      productId: 'p-pate',
      productUnitId: 'u-pate-can',
      productName: 'Pate cho mèo vị cá ngừ 85g',
      sku: 'PATE-85',
      unitLabel: 'Lon',
      unitPrice: MoneyDto(amountMinor: 18000, currencyCode: 'VND'),
      stockQuantity: 120,
    ),
    SalesProductSelection(
      productId: 'p-pate',
      productUnitId: 'u-pate-pack6',
      productName: 'Pate cho mèo vị cá ngừ 85g',
      sku: 'PATE-85-6',
      unitLabel: 'Lốc 6 lon',
      unitPrice: MoneyDto(amountMinor: 102000, currencyCode: 'VND'),
      stockQuantity: 20,
    ),
  ];

  static final offsetCandidates = <ReturnExchangeOffsetCandidateDto>[
    ReturnExchangeOffsetCandidateDto(
      salesOrderId: 'o18',
      orderCode: 'DH-000118',
      completedAt: DateTime.utc(2026, 11, 10),
      outstandingMinor: 60000,
      offsetAmountMinor: 60000,
      dueDate: DateTime.utc(2026, 11, 21),
      overdueDays: 5,
      settlementVersion: 1,
    ),
    ReturnExchangeOffsetCandidateDto(
      salesOrderId: 'o22',
      orderCode: 'DH-000122',
      completedAt: DateTime.utc(2026, 11, 15),
      outstandingMinor: 35000,
      offsetAmountMinor: 35000,
      dueDate: DateTime.utc(2026, 11, 30),
      overdueDays: 0,
      settlementVersion: 1,
    ),
  ];

  static SalesReturnExchangeSessionState createState({
    SalesReturnExchangeSessionStatus status = SalesReturnExchangeSessionStatus.ready,
    Map<String, int> qty = const {},
    Map<String, int> prior = const {},
    bool withExchange = false,
    String? screenError,
    List<SalesBlockerDto> blockers = const [],
  }) {
    return SalesReturnExchangeSessionState(
      orderId: 'o1',
      orderNumber: orderNumber,
      customerDisplayName: customerName,
      sourceOrderVersion: 7,
      status: status,
      returnableLines: returnableLines(prior: prior),
      returnEdits: [
        for (final entry in qty.entries)
          if (entry.value > 0)
            SalesReturnLineEdit(
              salesOrderLineId: entry.key,
              quantityMicros: entry.value * QuantityDto.scale,
            ),
      ],
      exchangeEdits: withExchange ? const [exchangeFrontline] : const [],
      screenError: screenError,
      blockers: blockers,
    );
  }

  static SalesReturnExchangeSettlementState settleCollectState({
    SalesReturnExchangeSettlementStatus status = SalesReturnExchangeSettlementStatus.ready,
    int collect = 23000,
    int? settledNow,
    DateTime? dueDate,
    SalesPaymentMethod method = SalesPaymentMethod.cash,
    bool walkIn = false,
    bool priceChanged = false,
    String? screenError,
  }) {
    final plan = ReturnExchangeSettlementPlanDto(
      currencyCode: 'VND',
      netDifferenceMinor: collect,
      collectAmountMinor: collect,
      refundAmountMinor: 0,
      receivableCreateAmountMinor: 0,
      receivableReverseAmountMinor: 0,
      processedCollectMinor: 0,
      processedRefundMinor: 0,
      pendingReceivableCreateMinor: 0,
      pendingReceivableReverseMinor: 0,
      remainderCollectMinor: collect,
      remainderRefundMinor: 0,
      sourceOrderVersion: 7,
      sourceSettlementVersion: 3,
    );
    return SalesReturnExchangeSettlementState(
      orderId: 'o1',
      returnExchangeId: 'r2',
      orderNumber: walkIn ? 'DH-000127' : orderNumber,
      customerDisplayName: walkIn ? 'Khách lẻ' : customerName,
      isWalkIn: walkIn,
      status: status,
      settledNowMinor: settledNow,
      paymentDueDate: dueDate,
      paymentMethod: method,
      priceChanged: priceChanged,
      screenError: screenError,
      valuation: ReturnExchangeValuationDto(
        returnValue: const MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
        exchangeValue: MoneyDto(amountMinor: 125000 + collect, currencyCode: 'VND'),
        settlementDifference: MoneyDto(amountMinor: collect, currencyCode: 'VND'),
        settlementPlan: plan,
        sourceOrderVersion: 7,
      ),
    );
  }

  static SalesReturnExchangeSettlementState settleEntitledState({
    int entitled = 95000,
    int reduceOwnDebt = 0,
    List<ReturnExchangeOffsetCandidateDto> candidates = const [],
    Set<String> selectedIds = const {},
    String? orderNum,
    String? cusName,
  }) {
    final distributable = entitled - reduceOwnDebt;
    final plan = ReturnExchangeSettlementPlanDto(
      currencyCode: 'VND',
      netDifferenceMinor: -entitled,
      collectAmountMinor: 0,
      refundAmountMinor: distributable,
      receivableCreateAmountMinor: 0,
      receivableReverseAmountMinor: reduceOwnDebt,
      processedCollectMinor: 0,
      processedRefundMinor: 0,
      pendingReceivableCreateMinor: 0,
      pendingReceivableReverseMinor: reduceOwnDebt,
      remainderCollectMinor: 0,
      remainderRefundMinor: distributable,
      sourceOrderVersion: 7,
      sourceSettlementVersion: 3,
      offsetCandidates: candidates,
    );
    return SalesReturnExchangeSettlementState(
      orderId: 'o1',
      returnExchangeId: 'r2',
      orderNumber: orderNum ?? orderNumber,
      customerDisplayName: cusName ?? customerName,
      status: SalesReturnExchangeSettlementStatus.ready,
      selectedOffsetOrderIds: selectedIds,
      valuation: ReturnExchangeValuationDto(
        returnValue: MoneyDto(amountMinor: entitled, currencyCode: 'VND'),
        exchangeValue: const MoneyDto(amountMinor: 0, currencyCode: 'VND'),
        settlementDifference: MoneyDto(amountMinor: -entitled, currencyCode: 'VND'),
        settlementPlan: plan,
        sourceOrderVersion: 7,
      ),
    );
  }
}
