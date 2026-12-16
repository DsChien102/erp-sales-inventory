// Dữ liệu mẫu theo prototype detail.js:17-64 & subpages.js:38-125 cho test / golden T5-F6.
import 'package:erp/features/sales/presentation/models/sales_order/sales_order_actions_vm.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_order_detail_vm.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_order_history_vm.dart';
import 'package:erp/features/sales/presentation/models/sales_order_cancellation/sales_order_cancellation_vm.dart';
import 'package:erp/features/sales/presentation/models/sales_order_settlement/sales_order_payment_vm.dart';

const List<SalesOrderDetailItemVm> t5f6Lines = [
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
    productName: 'Pate cho mèo vị cá ngừ 85g',
    unitName: 'Lon',
    quantity: 6,
    unitPriceMinor: 16000,
    originalUnitPriceMinor: 18000,
    totalAmountMinor: 96000,
  ),
  SalesOrderDetailItemVm(
    lineId: 'l3',
    productName: 'Dầu tắm trị ve rận cho chó mèo 250ml',
    unitName: 'Chai',
    quantity: 1,
    unitPriceMinor: 95000,
    totalAmountMinor: 95000,
  ),
];

const List<SalesOrderDetailItemVm> t5f6CurrentLines = [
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
    productName: 'Pate cho mèo vị cá ngừ 85g',
    unitName: 'Lon',
    quantity: 6,
    unitPriceMinor: 16000,
    originalUnitPriceMinor: 18000,
    totalAmountMinor: 96000,
  ),
  SalesOrderDetailItemVm(
    lineId: 'c3',
    productName: 'Frontline Plus cho chó 10–20kg',
    unitName: 'Tuýp',
    quantity: 1,
    unitPriceMinor: 148000,
    totalAmountMinor: 148000,
  ),
];

final SalesReturnExchangeSlipItemVm t5f6Slip12 = SalesReturnExchangeSlipItemVm(
  returnExchangeId: 'r1',
  slipNumber: 'DT-000012',
  typeText: 'Đổi/trả',
  dateFormatted: '24/11/2026 09:15',
  statusText: 'Hoàn tất',
  diffText: 'Hoàn lại 95.000đ',
  differenceMinor: -95000,
  completedAt: DateTime.utc(2026, 11, 24, 2, 15),
);

final SalesReturnExchangeSlipItemVm t5f6Slip14 = SalesReturnExchangeSlipItemVm(
  returnExchangeId: 'r2',
  slipNumber: 'DT-000014',
  typeText: 'Đổi/trả',
  dateFormatted: '26/11/2026 14:02',
  statusText: 'Hoàn tất',
  diffText: 'Khách trả thêm 23.000đ',
  differenceMinor: 23000,
  completedAt: DateTime.utc(2026, 11, 26, 7, 2),
);

List<SalesReturnExchangeSlipItemVm> get t5f6OrderReturnSlips => [
  t5f6Slip14,
  t5f6Slip12,
];

SalesOrderDetailVm t5f6OrderO1({bool returned = false}) => SalesOrderDetailVm(
  orderId: 'o1',
  orderNumber: 'DH-000130',
  orderVersion: 1,
  createdAtFormatted: '22/11/2026 10:32',
  customerName: 'Nguyễn Văn Hùng',
  customerPhone: '0912345678',
  customerId: 'c2',
  storeName: 'Cửa hàng 1',
  sellerName: 'Phạm Thu Hà',
  totalAmountMinor: 441000,
  paidAmountMinor: returned ? 369000 : 441000,
  lifecycleStatus: SalesOrderLifecycleStatus.committed,
  settlementStatus: SalesSettlementStatus.fullyPaid,
  eInvoiceStatus: SalesEInvoiceStatus.notIssued,
  items: t5f6Lines,
  currentItems: returned ? t5f6CurrentLines : const [],
  timeline: const [],
  returnExchangeSlips: returned ? t5f6OrderReturnSlips : const [],
  currentReceiptId: 'receipt-1',
);

SalesOrderDetailVm t5f6OrderO2() => const SalesOrderDetailVm(
  orderId: 'o2',
  orderNumber: 'DH-000129',
  orderVersion: 1,
  createdAtFormatted: '22/11/2026 09:48',
  customerName: 'Trần Thị Mai',
  customerPhone: '0987654321',
  customerId: 'c4',
  storeName: 'Cửa hàng 1',
  sellerName: 'Phạm Thu Hà',
  totalAmountMinor: 441000,
  paidAmountMinor: 0,
  lifecycleStatus: SalesOrderLifecycleStatus.committed,
  settlementStatus: SalesSettlementStatus.unpaid,
  eInvoiceStatus: SalesEInvoiceStatus.notIssued,
  items: t5f6Lines,
  timeline: [],
);

SalesOrderDetailVm t5f6OrderO3() => const SalesOrderDetailVm(
  orderId: 'o3',
  orderNumber: 'DH-000128',
  orderVersion: 1,
  createdAtFormatted: '21/11/2026 17:40',
  customerName: 'Công ty TNHH Thú y An Phát',
  customerPhone: '0283 822 4567',
  customerId: 'c1',
  storeName: 'Cửa hàng 1',
  sellerName: 'Phạm Thu Hà',
  totalAmountMinor: 2350000,
  paidAmountMinor: 1500000,
  lifecycleStatus: SalesOrderLifecycleStatus.committed,
  settlementStatus: SalesSettlementStatus.partiallyPaid,
  eInvoiceStatus: SalesEInvoiceStatus.notIssued,
  items: [
    SalesOrderDetailItemVm(
      lineId: 'a1',
      productName: 'Amoxicillin 500mg',
      unitName: 'Hộp',
      quantity: 10,
      unitPriceMinor: 125000,
      totalAmountMinor: 1250000,
    ),
    SalesOrderDetailItemVm(
      lineId: 'a2',
      productName: 'Dầu tắm trị ve rận cho chó mèo 250ml',
      unitName: 'Chai',
      quantity: 10,
      unitPriceMinor: 95000,
      totalAmountMinor: 950000,
    ),
    SalesOrderDetailItemVm(
      lineId: 'a3',
      productName: 'Pate cho mèo vị cá ngừ 85g',
      unitName: 'Lon',
      quantity: 10,
      unitPriceMinor: 15000,
      originalUnitPriceMinor: 18000,
      totalAmountMinor: 150000,
    ),
  ],
  timeline: [],
);

SalesOrderDetailVm t5f6OrderWalkIn() => const SalesOrderDetailVm(
  orderId: 'walkIn',
  orderNumber: 'DH-000127',
  orderVersion: 1,
  createdAtFormatted: '21/11/2026 16:05',
  customerName: 'Khách lẻ',
  customerPhone: '',
  customerId: null,
  storeName: 'Cửa hàng 1',
  sellerName: 'Phạm Thu Hà',
  totalAmountMinor: 125000,
  paidAmountMinor: 125000,
  lifecycleStatus: SalesOrderLifecycleStatus.committed,
  settlementStatus: SalesSettlementStatus.fullyPaid,
  eInvoiceStatus: SalesEInvoiceStatus.notIssued,
  items: [
    SalesOrderDetailItemVm(
      lineId: 'w1',
      productName: 'Amoxicillin 500mg',
      unitName: 'Hộp',
      quantity: 1,
      unitPriceMinor: 125000,
      totalAmountMinor: 125000,
    ),
  ],
  timeline: [],
);

SalesOrderDetailVm t5f6OrderO5() => const SalesOrderDetailVm(
  orderId: 'o5',
  orderNumber: 'DH-000126',
  orderVersion: 2,
  createdAtFormatted: '21/11/2026 11:20',
  customerName: 'Đại lý Thuốc thú y Minh Tâm',
  customerPhone: '0905112233',
  customerId: 'c3',
  storeName: 'Cửa hàng 1',
  sellerName: 'Phạm Thu Hà',
  totalAmountMinor: 6840000,
  paidAmountMinor: 0,
  lifecycleStatus: SalesOrderLifecycleStatus.cancelled,
  settlementStatus: SalesSettlementStatus.noBalance,
  eInvoiceStatus: SalesEInvoiceStatus.notIssued,
  items: [
    SalesOrderDetailItemVm(
      lineId: 'o5-1',
      productName: 'Amoxicillin 500mg',
      unitName: 'Hộp',
      quantity: 24,
      unitPriceMinor: 125000,
      totalAmountMinor: 3000000,
    ),
    SalesOrderDetailItemVm(
      lineId: 'o5-2',
      productName: 'Dầu tắm trị ve rận cho chó mèo 250ml',
      unitName: 'Chai',
      quantity: 24,
      unitPriceMinor: 95000,
      totalAmountMinor: 2280000,
    ),
    SalesOrderDetailItemVm(
      lineId: 'o5-3',
      productName: 'Pate cho mèo vị cá ngừ 85g',
      unitName: 'Lon',
      quantity: 104,
      unitPriceMinor: 15000,
      originalUnitPriceMinor: 18000,
      totalAmountMinor: 1560000,
    ),
  ],
  timeline: [],
);

const SalesOrderCancellationVm t5f6CancelReason = SalesOrderCancellationVm(
  cancellationId: 'cancel-1',
  reason: 'Khách đặt nhầm, sẽ lên đơn mới',
  statusLabel: 'Đã hủy',
  isProcessing: false,
  cancelledByActorId: 'u1',
  cancelledByActorName: 'Phạm Thu Hà',
  cancelledAtFormatted: '21/11/2026 15:40',
  netConfirmedCollectionFormatted: '0đ',
);

const SalesOrderCancellationVm t5f6CancelNoReason = SalesOrderCancellationVm(
  cancellationId: 'cancel-2',
  reason: '',
  statusLabel: 'Đã hủy',
  isProcessing: false,
  cancelledByActorId: 'u1',
  cancelledByActorName: 'Phạm Thu Hà',
  cancelledAtFormatted: '21/11/2026 15:40',
  netConfirmedCollectionFormatted: '0đ',
);

const SalesOrderPaymentVm t5f6PayPaid = SalesOrderPaymentVm(
  orderTotalMinor: 441000,
  paidTotalMinor: 441000,
  outstandingMinor: 0,
  paidCashAmountMinor: 441000,
  paidBankAmountMinor: 0,
  settlementStatus: SalesSettlementStatus.fullyPaid,
  hasMoreTransactions: false,
  transactions: [
    SalesOrderPaymentTransactionVm(
      transactionId: 'tx1',
      kindLabel: 'Thu tiền',
      methodLabel: 'Tiền mặt',
      amountMinor: 441000,
      recordedAtFormatted: '22/11/2026 10:32',
    ),
  ],
);

const SalesOrderPaymentVm t5f6PayDebt = SalesOrderPaymentVm(
  orderTotalMinor: 441000,
  paidTotalMinor: 0,
  outstandingMinor: 441000,
  paidCashAmountMinor: 0,
  paidBankAmountMinor: 0,
  dueDateFormatted: '05/12/2026',
  settlementStatus: SalesSettlementStatus.unpaid,
  hasMoreTransactions: false,
  transactions: [],
);

const SalesOrderPaymentVm t5f6PayPartial = SalesOrderPaymentVm(
  orderTotalMinor: 2350000,
  paidTotalMinor: 1500000,
  outstandingMinor: 850000,
  paidCashAmountMinor: 1000000,
  paidBankAmountMinor: 500000,
  dueDateFormatted: '30/11/2026',
  settlementStatus: SalesSettlementStatus.partiallyPaid,
  hasMoreTransactions: false,
  transactions: [
    SalesOrderPaymentTransactionVm(
      transactionId: 'txp1',
      kindLabel: 'Thu tiền',
      methodLabel: 'Tiền mặt',
      amountMinor: 1000000,
      recordedAtFormatted: '21/11/2026 17:40',
    ),
    SalesOrderPaymentTransactionVm(
      transactionId: 'txp2',
      kindLabel: 'Thu tiền',
      methodLabel: 'Chuyển khoản',
      amountMinor: 500000,
      recordedAtFormatted: '21/11/2026 17:41',
    ),
  ],
);

const SalesOrderPaymentVm t5f6PayReturned = SalesOrderPaymentVm(
  orderTotalMinor: 369000,
  paidTotalMinor: 369000,
  outstandingMinor: 0,
  paidCashAmountMinor: 369000,
  paidBankAmountMinor: 0,
  settlementStatus: SalesSettlementStatus.fullyPaid,
  hasMoreTransactions: false,
  originalOrderBreakdown: SalesOrderPaymentOriginalBreakdownVm(
    orderTotalMinor: 441000,
    paidCashMinor: 441000,
    paidBankMinor: 0,
    outstandingMinor: 0,
  ),
  returnSlipBreakdowns: [
    SalesOrderPaymentReturnSlipBreakdownVm(
      slipNumber: 'DT-000012',
      customerPaysExtraMinor: 0,
      netDifferenceMinor: -95000,
    ),
    SalesOrderPaymentReturnSlipBreakdownVm(
      slipNumber: 'DT-000014',
      customerPaysExtraMinor: 23000,
      netDifferenceMinor: 23000,
    ),
  ],
  transactions: [
    SalesOrderPaymentTransactionVm(
      transactionId: 'txr1',
      kindLabel: 'Thu tiền',
      methodLabel: 'Tiền mặt',
      amountMinor: 441000,
      recordedAtFormatted: '22/11/2026 10:32',
    ),
    SalesOrderPaymentTransactionVm(
      transactionId: 'txr2',
      kindLabel: 'Hoàn tiền',
      methodLabel: 'Tiền mặt',
      amountMinor: 95000,
      recordedAtFormatted: '24/11/2026 09:15',
    ),
    SalesOrderPaymentTransactionVm(
      transactionId: 'txr3',
      kindLabel: 'Thu tiền',
      methodLabel: 'Tiền mặt',
      amountMinor: 23000,
      recordedAtFormatted: '26/11/2026 14:02',
    ),
  ],
);

const SalesOrderPaymentVm t5f6PayOffset = SalesOrderPaymentVm(
  orderTotalMinor: 441000,
  paidTotalMinor: 0,
  outstandingMinor: 321000,
  paidCashAmountMinor: 0,
  paidBankAmountMinor: 0,
  offsetMinor: 120000,
  dueDateFormatted: '05/12/2026',
  settlementStatus: SalesSettlementStatus.partiallyPaid,
  hasMoreTransactions: false,
  transactions: [
    SalesOrderPaymentTransactionVm(
      transactionId: 'txo1',
      kindLabel: null,
      methodLabel: 'Cấn trừ · từ DH-000118',
      amountMinor: 120000,
      recordedAtFormatted: '22/11/2026 09:50',
      counterpartSalesOrderId: 'o118',
    ),
  ],
);

const SalesOrderPaymentVm t5f6PayWalkIn = SalesOrderPaymentVm(
  orderTotalMinor: 125000,
  paidTotalMinor: 125000,
  outstandingMinor: 0,
  paidCashAmountMinor: 125000,
  paidBankAmountMinor: 0,
  settlementStatus: SalesSettlementStatus.fullyPaid,
  hasMoreTransactions: false,
  transactions: [
    SalesOrderPaymentTransactionVm(
      transactionId: 'txw1',
      kindLabel: 'Thu tiền',
      methodLabel: 'Tiền mặt',
      amountMinor: 125000,
      recordedAtFormatted: '21/11/2026 16:05',
    ),
  ],
);

const SalesOrderPaymentVm t5f6PayCancelled = SalesOrderPaymentVm(
  orderTotalMinor: 6840000,
  paidTotalMinor: 0,
  outstandingMinor: 0,
  paidCashAmountMinor: 0,
  paidBankAmountMinor: 0,
  settlementStatus: SalesSettlementStatus.noBalance,
  hasMoreTransactions: false,
  transactions: [],
);

const SalesOrderActionsVm t5f6ActionsCanCancel = SalesOrderActionsVm(
  canReturnExchange: true,
  canCancel: true,
);

const SalesOrderActionsVm t5f6ActionsPaid = SalesOrderActionsVm(
  canReturnExchange: true,
  canCancel: false,
);

SalesOrderHistoryVm t5f6HistoryDefault() => const SalesOrderHistoryVm(
  timeline: [
    SalesOrderDetailTimelineVm(
      title: 'Hoàn tất đơn hàng',
      timestamp: '22/11/2026 10:32',
      actorName: 'Phạm Thu Hà',
      eventCode: 'SALES_ORDER_FINALIZED',
      kind: SalesTimelineKind.finalized,
    ),
    SalesOrderDetailTimelineVm(
      title: 'Ghi nhận thanh toán',
      timestamp: '22/11/2026 10:32',
      actorName: 'Phạm Thu Hà',
      amountMinor: 441000,
      eventCode: 'SALES_PAYMENT_RECORDED',
      kind: SalesTimelineKind.payment,
    ),
  ],
  returns: [],
);

SalesOrderHistoryVm t5f6HistoryReturned() => SalesOrderHistoryVm(
  timeline: const [
    SalesOrderDetailTimelineVm(
      title: 'Hoàn tất đơn hàng',
      timestamp: '22/11/2026 10:32',
      actorName: 'Phạm Thu Hà',
      eventCode: 'SALES_ORDER_FINALIZED',
      kind: SalesTimelineKind.finalized,
    ),
    SalesOrderDetailTimelineVm(
      title: 'Ghi nhận thanh toán',
      timestamp: '22/11/2026 10:32',
      actorName: 'Phạm Thu Hà',
      amountMinor: 441000,
      eventCode: 'SALES_PAYMENT_RECORDED',
      kind: SalesTimelineKind.payment,
    ),
    SalesOrderDetailTimelineVm(
      title: 'Hoàn tất đổi/trả',
      timestamp: '24/11/2026 09:15',
      actorName: 'Lê Quốc Bảo',
      eventCode: 'RETURN_EXCHANGE_COMPLETED',
      kind: SalesTimelineKind.returnExchange,
    ),
    SalesOrderDetailTimelineVm(
      title: 'Ghi nhận hoàn tiền',
      timestamp: '24/11/2026 09:15',
      actorName: 'Lê Quốc Bảo',
      amountMinor: 95000,
      eventCode: 'SALES_REFUND_RECORDED',
      kind: SalesTimelineKind.refund,
    ),
    SalesOrderDetailTimelineVm(
      title: 'Hoàn tất đổi/trả',
      timestamp: '26/11/2026 14:02',
      actorName: 'Phạm Thu Hà',
      eventCode: 'RETURN_EXCHANGE_COMPLETED',
      kind: SalesTimelineKind.returnExchange,
    ),
    SalesOrderDetailTimelineVm(
      title: 'Ghi nhận thanh toán',
      timestamp: '26/11/2026 14:02',
      actorName: 'Phạm Thu Hà',
      amountMinor: 23000,
      eventCode: 'SALES_PAYMENT_RECORDED',
      kind: SalesTimelineKind.payment,
    ),
  ],
  returns: t5f6OrderReturnSlips,
);

SalesOrderHistoryVm t5f6HistoryCancelled() => const SalesOrderHistoryVm(
  timeline: [
    SalesOrderDetailTimelineVm(
      title: 'Hoàn tất đơn hàng',
      timestamp: '21/11/2026 11:20',
      actorName: 'Phạm Thu Hà',
      eventCode: 'SALES_ORDER_FINALIZED',
      kind: SalesTimelineKind.finalized,
    ),
    SalesOrderDetailTimelineVm(
      title: 'Hủy đơn hàng',
      timestamp: '21/11/2026 15:40',
      actorName: 'Phạm Thu Hà',
      eventCode: 'SALES_ORDER_CANCELLATION_CONFIRMED',
      kind: SalesTimelineKind.cancelled,
    ),
    SalesOrderDetailTimelineVm(
      title: 'Hủy đơn hàng',
      timestamp: '21/11/2026 15:40',
      actorName: 'Phạm Thu Hà',
      eventCode: 'SALES_ORDER_CANCELLED',
      kind: SalesTimelineKind.cancelled,
    ),
    SalesOrderDetailTimelineVm(
      title: 'sales_reporting_cancellation_recorded.v1',
      timestamp: '21/11/2026 15:40',
      actorName: 'Phạm Thu Hà',
      eventCode: 'SALES_REPORTING_CANCELLATION_RECORDED',
      kind: SalesTimelineKind.other,
    ),
  ],
  returns: [],
);
