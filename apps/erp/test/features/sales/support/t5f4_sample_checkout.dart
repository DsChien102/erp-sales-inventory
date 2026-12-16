import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_checkout_state.dart';
import 'package:erp/features/sales/logic/sales_transaction_result_state.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_checkout_draft_args.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_checkout_vm.dart';
import 'package:erp/features/sales/presentation/models/sales_order_draft/sales_compose_totals.dart';

/// Mốc cố định cho golden test T5-F4: 22/11/2026 10:30 ICT.
final DateTime t5f4Now = DateTime(2026, 11, 22, 10, 30);

const int t5f4Total = 441000;

const StoreSnapshotDto t5f4Store = StoreSnapshotDto(
  storeId: 'store-1',
  storeCode: 'HCM-01',
  displayName: 'Cửa hàng thú y PetCare',
);

const ActorSnapshotDto t5f4Seller = ActorSnapshotDto(
  actorId: 'actor-1',
  displayName: 'An Nguyễn',
);

const CustomerSnapshotDto t5f4Customer = CustomerSnapshotDto(
  customerId: 'cust-1',
  displayName: 'Nguyễn Văn Hùng',
  phoneNumber: '0912345678',
);

const List<SalesReceiptLineDto> t5f4ReceiptLines = [
  SalesReceiptLineDto(
    lineId: 'l1',
    product: ProductSnapshotDto(
      productId: 'p1',
      sku: 'SKU-1',
      displayName: 'Dầu tắm trị ve rận cho chó mèo 250ml',
    ),
    unit: ProductUnitSnapshotDto(productUnitId: 'u1', unitCode: 'CHAI', unitName: 'Chai'),
    quantity: QuantityDto(quantityMicros: 2000000),
    unitPrice: MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
    discountTotal: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
    lineTotal: MoneyDto(amountMinor: 250000, currencyCode: 'VND'),
  ),
  SalesReceiptLineDto(
    lineId: 'l2',
    product: ProductSnapshotDto(
      productId: 'p2',
      sku: 'SKU-2',
      displayName: 'Hạt dinh dưỡng Royal Canin 1kg',
    ),
    unit: ProductUnitSnapshotDto(productUnitId: 'u2', unitCode: 'GOI', unitName: 'Gói'),
    quantity: QuantityDto(quantityMicros: 1000000),
    unitPrice: MoneyDto(amountMinor: 138000, currencyCode: 'VND'),
    discountTotal: MoneyDto(amountMinor: 12000, currencyCode: 'VND'),
    lineTotal: MoneyDto(amountMinor: 126000, currencyCode: 'VND'),
  ),
  SalesReceiptLineDto(
    lineId: 'l3',
    product: ProductSnapshotDto(
      productId: 'p3',
      sku: 'SKU-3',
      displayName: 'Vitamin tổng hợp cho mèo 60 viên',
    ),
    unit: ProductUnitSnapshotDto(productUnitId: 'u3', unitCode: 'HOP', unitName: 'Hộp'),
    quantity: QuantityDto(quantityMicros: 1000000),
    unitPrice: MoneyDto(amountMinor: 65000, currencyCode: 'VND'),
    discountTotal: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
    lineTotal: MoneyDto(amountMinor: 65000, currencyCode: 'VND'),
  ),
];

const List<SalesOrderLineDto> t5f4OrderLines = [
  SalesOrderLineDto(
    lineId: 'l1',
    product: ProductSnapshotDto(
      productId: 'p1',
      sku: 'SKU-1',
      displayName: 'Dầu tắm trị ve rận cho chó mèo 250ml',
    ),
    unit: ProductUnitSnapshotDto(productUnitId: 'u1', unitCode: 'CHAI', unitName: 'Chai'),
    quantity: QuantityDto(quantityMicros: 2000000),
    unitPrice: MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
    lineTotal: MoneyDto(amountMinor: 250000, currencyCode: 'VND'),
  ),
  SalesOrderLineDto(
    lineId: 'l2',
    product: ProductSnapshotDto(
      productId: 'p2',
      sku: 'SKU-2',
      displayName: 'Hạt dinh dưỡng Royal Canin 1kg',
    ),
    unit: ProductUnitSnapshotDto(productUnitId: 'u2', unitCode: 'GOI', unitName: 'Gói'),
    quantity: QuantityDto(quantityMicros: 1000000),
    unitPrice: MoneyDto(amountMinor: 126000, currencyCode: 'VND'),
    lineTotal: MoneyDto(amountMinor: 126000, currencyCode: 'VND'),
  ),
  SalesOrderLineDto(
    lineId: 'l3',
    product: ProductSnapshotDto(
      productId: 'p3',
      sku: 'SKU-3',
      displayName: 'Vitamin tổng hợp cho mèo 60 viên',
    ),
    unit: ProductUnitSnapshotDto(productUnitId: 'u3', unitCode: 'HOP', unitName: 'Hộp'),
    quantity: QuantityDto(quantityMicros: 1000000),
    unitPrice: MoneyDto(amountMinor: 65000, currencyCode: 'VND'),
    lineTotal: MoneyDto(amountMinor: 65000, currencyCode: 'VND'),
  ),
];

const SalesComposeTotals t5f4Totals = SalesComposeTotals(
  itemCount: 4,
  merchandiseAmountMinor: 453000,
  discountMinor: 12000,
  netAmountMinor: 441000,
);

SalesCheckoutDraftArgs t5f4DraftArgs({
  int total = t5f4Total,
  bool isWalkIn = false,
}) => SalesCheckoutDraftArgs(
  runtimeDraftId: 'draft-1',
  customerId: isWalkIn ? null : 'cust-1',
  customerDisplayName: isWalkIn ? 'Khách lẻ' : 'Nguyễn Văn Hùng',
  customerPhone: isWalkIn ? null : '0912345678',
  isWalkIn: isWalkIn,
  currencyCode: 'VND',
  provisionalTotalAmountMinor: total,
  totals: total == t5f4Total ? t5f4Totals : null,
  lines: const [
    CheckoutLineInput(
      productId: 'p1',
      productUnitId: 'u1',
      quantity: QuantityDto(quantityMicros: 2000000),
      unitPrice: MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
    ),
  ],
  commercialSnapshot: SalesCommercialSnapshotInput(
    store: t5f4Store,
    seller: t5f4Seller,
    customer: isWalkIn ? null : t5f4Customer,
    lines: t5f4ReceiptLines,
  ),
);

SalesCheckoutState t5f4CheckoutState(String caseName) {
  SalesCheckoutState make({
    SalesPaymentMode mode = SalesPaymentMode.cash,
    int total = t5f4Total,
    int cash = 0,
    int bank = 0,
    bool walkIn = false,
    String? code,
    DateTime? dueDate,
    SalesCheckoutStatus status = SalesCheckoutStatus.ready,
    SalesCheckoutAttemptStatus attemptStatus = SalesCheckoutAttemptStatus.idle,
    String? errorMessage,
    String? attemptErrorMessage,
  }) {
    return SalesCheckoutState(
      status: status,
      attemptStatus: attemptStatus,
      errorMessage: errorMessage,
      attemptErrorMessage: attemptErrorMessage,
      vm: SalesCheckoutVm(
        runtimeDraftId: 'draft-1',
        provisionalTotalAmountMinor: total,
        customerName: walkIn ? 'Khách lẻ' : 'Nguyễn Văn Hùng',
        customerPhone: walkIn ? null : '0912345678',
        isWalkIn: walkIn,
        paymentMode: mode,
        cashPaidMinor: cash,
        bankPaidMinor: bank,
        transactionCode: code,
        dueDate: dueDate,
      ),
    );
  }

  return switch (caseName) {
    'checkout__cash' => make(cash: t5f4Total),
    'checkout__walk-in' => make(cash: t5f4Total, walkIn: true),
    'checkout__bank' => make(mode: SalesPaymentMode.bankTransfer, bank: t5f4Total),
    'checkout__bank-code' => make(
      mode: SalesPaymentMode.bankTransfer,
      bank: t5f4Total,
      code: 'FT26326123456',
    ),
    'checkout__mixed' => make(mode: SalesPaymentMode.mixed, cash: t5f4Total, bank: 0),
    'checkout__mixed-big' => make(
      mode: SalesPaymentMode.mixed,
      total: 4850000,
      cash: 2000000,
      bank: 2850000,
    ),
    'checkout__walk-in-bank' => make(
      mode: SalesPaymentMode.bankTransfer,
      bank: t5f4Total,
      walkIn: true,
    ),
    'checkout__debt' => make(cash: 220500),
    'checkout__debt-dated' => make(cash: 220500, dueDate: DateTime(2026, 11, 30)),
    'checkout__debt-zero' => make(cash: 0, dueDate: DateTime(2026, 12, 5)),
    'checkout__over' => make(cash: 500000),
    'checkout__prechecking' => make(
      cash: t5f4Total,
      status: SalesCheckoutStatus.prechecking,
    ),
    'checkout__precheck-error' => make(
      cash: t5f4Total,
      status: SalesCheckoutStatus.failure,
      errorMessage: 'Kiểm tra kết nối rồi thử lại.',
    ),
    'checkout__finalizing' => make(
      cash: t5f4Total,
      attemptStatus: SalesCheckoutAttemptStatus.submitting,
    ),
    'checkout__recovering' => make(
      cash: t5f4Total,
      attemptStatus: SalesCheckoutAttemptStatus.recovering,
    ),
    'checkout__unknown' => make(
      cash: t5f4Total,
      attemptStatus: SalesCheckoutAttemptStatus.unknown,
    ),
    'checkout__blocked-finalize' => make(
      cash: t5f4Total,
      status: SalesCheckoutStatus.blocked,
      attemptStatus: SalesCheckoutAttemptStatus.blocked,
      attemptErrorMessage:
          'Sản phẩm "Dầu tắm trị ve rận cho chó mèo 250ml" đã ngừng bán. Đơn chưa được tạo và chưa thu tiền.',
    ),
    _ => make(cash: t5f4Total),
  };
}

SalesTransactionResultState t5f4ResultState(String caseName) {
  final isMixed = caseName == 'result__mixed';
  final isWalkIn = caseName == 'result__walk-in';
  final isDebt = caseName == 'result__debt';
  final isUnpaid = caseName == 'result__unpaid';
  final isPartial = caseName == 'result__partial';
  final isGenerating = caseName == 'result__receipt-generating';
  final isReceiptError = caseName == 'result__receipt-error';
  final isLoading = caseName == 'result__loading';
  final isFailure = caseName == 'result__failure';
  final isHdBuyer = caseName == 'result__hd-buyer';

  if (isLoading) {
    return const SalesTransactionResultState(status: SalesTransactionResultStatus.loading);
  }
  if (isFailure) {
    return const SalesTransactionResultState(status: SalesTransactionResultStatus.failure);
  }

  final total = isMixed ? 4850000 : t5f4Total;
  final cash = isMixed ? 2000000 : (isDebt ? 220500 : (isUnpaid ? 0 : t5f4Total));
  final bank = isMixed ? 2850000 : 0;
  final paid = cash + bank;
  final outstanding = total > paid ? total - paid : 0;
  final dueAt = isDebt
      ? DateTime.utc(2026, 11, 30)
      : (isUnpaid ? DateTime.utc(2026, 12, 5) : null);

  final customer = isWalkIn
      ? null
      : (isHdBuyer
            ? const CustomerSnapshotDto(
                customerId: 'cust-2',
                displayName: 'Công ty CP Dược Thú y Sài Gòn',
              )
            : t5f4Customer);

  final order = SalesOrderResultDto(
    order: SalesOrderDto(
      salesOrderId: 'order-1',
      orderNumber: 'DH-000130',
      version: 1,
      lifecycleStatus: SalesOrderLifecycleStatus.completed,
      lockStatus: SalesOrderLockStatus.unlocked,
      total: MoneyDto(amountMinor: total, currencyCode: 'VND'),
    ),
    committedAt: DateTime.utc(2026, 11, 22, 3, 32),
    store: t5f4Store,
    seller: t5f4Seller,
    customer: customer,
  );

  final payment = isPartial
      ? null
      : SalesOrderPaymentSummaryDto(
          status: outstanding == 0
              ? SalesSettlementStatus.paid
              : (paid == 0 ? SalesSettlementStatus.unpaid : SalesSettlementStatus.partiallyPaid),
          orderTotal: MoneyDto(amountMinor: total, currencyCode: 'VND'),
          paidTotal: MoneyDto(amountMinor: paid, currencyCode: 'VND'),
          outstandingTotal: MoneyDto(amountMinor: outstanding, currencyCode: 'VND'),
          dueAt: dueAt,
          originalOrder: SalesOrderPaymentOriginalBreakdownDto(
            orderTotal: MoneyDto(amountMinor: total, currencyCode: 'VND'),
            paidCash: MoneyDto(amountMinor: cash, currencyCode: 'VND'),
            paidBank: MoneyDto(amountMinor: bank, currencyCode: 'VND'),
            outstanding: MoneyDto(amountMinor: outstanding, currencyCode: 'VND'),
          ),
        );

  final receipt = isGenerating
      ? const SalesReceiptOperationState(status: SalesReceiptOperationStatus.generating)
      : (isReceiptError
            ? const SalesReceiptOperationState(status: SalesReceiptOperationStatus.error)
            : const SalesReceiptOperationState());

  return SalesTransactionResultState(
    status: isPartial
        ? SalesTransactionResultStatus.partial
        : SalesTransactionResultStatus.loaded,
    order: order,
    payment: payment,
    lines: isMixed ? const [] : t5f4OrderLines,
    receipt: receipt,
  );
}

SalesReceiptDto t5f4SampleReceipt({bool walkIn = false, bool debt = false}) => SalesReceiptDto(
  receiptId: 'r-1',
  salesOrderId: 'order-1',
  version: 1,
  status: SalesReceiptStatus.generated,
  generatedAt: DateTime.utc(2026, 11, 22, 3, 32),
  document: SalesReceiptDocumentDto(
    receiptNumber: 'PBH-000130',
    orderNumber: 'DH-000130',
    soldAt: DateTime.utc(2026, 11, 22, 3, 32),
    store: t5f4Store,
    seller: t5f4Seller,
    customer: walkIn ? null : t5f4Customer,
    lines: t5f4ReceiptLines,
    subtotal: const MoneyDto(amountMinor: 453000, currencyCode: 'VND'),
    discountTotal: const MoneyDto(amountMinor: 12000, currencyCode: 'VND'),
    orderTotal: const MoneyDto(amountMinor: t5f4Total, currencyCode: 'VND'),
    paidTotal: MoneyDto(amountMinor: debt ? 220500 : t5f4Total, currencyCode: 'VND'),
    outstandingTotal: MoneyDto(amountMinor: debt ? 220500 : 0, currencyCode: 'VND'),
    dueAt: debt ? DateTime.utc(2026, 11, 30) : null,
    payments: const [],
  ),
);
