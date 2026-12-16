import 'dart:async';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/data/sales_checkout_repository.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/data/sales_payment_repository.dart';
import 'package:erp/features/sales/data/sales_receipt_repository.dart';
import 'package:erp/features/sales/logic/sales_transaction_result_cubit.dart';
import 'package:erp/features/sales/logic/sales_transaction_result_state.dart';
import 'package:erp/features/sales/presentation/pages/sales_transaction_result_page.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_checkout_result_args.dart';
import 'package:erp/features/sales/presentation/widgets/result/sales_receipt_dialog.dart';
import 'package:erp/features/sales/presentation/widgets/result/sales_result_receipt_actions.dart';
import 'package:erp/features/sales/presentation/widgets/sales_transaction_result_action_bar.dart';
import 'package:erp/features/sales/presentation/widgets/sales_transaction_result_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../support/fake_sales_checkout_repository.dart';
import '../../support/fake_sales_order_repository.dart';
import '../../support/fake_sales_payment_repository.dart';
import '../../support/fake_sales_receipt_repository.dart';
import '../../support/sales_contract_error.dart';

void main() {
  late FakeSalesCheckoutRepository checkout;
  late FakeSalesOrderRepository orders;
  late FakeSalesPaymentRepository payments;
  late FakeSalesReceiptRepository receipts;

  setUp(() async {
    await GetIt.instance.reset();
    checkout = FakeSalesCheckoutRepository();
    orders = FakeSalesOrderRepository()
      ..result = _orderResult()
      ..detailResult = _orderDetail(_sampleLines());
    payments = FakeSalesPaymentRepository()..summaryResult = _paymentSummary();
    receipts = FakeSalesReceiptRepository()
      ..getResult = _sampleReceipt()
      ..generateResult = _sampleReceipt();
    GetIt.instance
      ..registerSingleton<SalesCheckoutRepository>(checkout)
      ..registerSingleton<SalesOrderRepository>(orders)
      ..registerSingleton<SalesPaymentRepository>(payments)
      ..registerSingleton<SalesReceiptRepository>(receipts);
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  void setSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  SalesTransactionResultCubit makeCubit() => SalesTransactionResultCubit(
    idempotencyKey: 'attempt-1',
    storeId: 'store-1',
    salesOrderId: 'order-1',
    checkoutRepository: checkout,
    orderRepository: orders,
    paymentRepository: payments,
    receiptRepository: receipts,
    recoveryBackoff: const [Duration.zero],
  );

  group('T5-F4 Task 5 cubit & narrow', () {
    test('lines loaded from detail', () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.status, SalesTransactionResultStatus.loaded);
      expect(cubit.state.lines, hasLength(3));
    });

    test('detail failure keeps loaded', () async {
      orders.detailError = salesContractError('INTERNAL_ERROR', message: 'fail');
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.status, SalesTransactionResultStatus.loaded);
      expect(cubit.state.lines, isEmpty);
      expect(cubit.state.issues, isEmpty);
    });

    test('receipt emit keeps lines', () async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.lines, hasLength(3));
      await cubit.ensureReceipt();
      expect(cubit.state.lines, hasLength(3));
    });

    testWidgets('uncertain shows loading', (tester) async {
      setSize(tester, const Size(390, 844));
      final cubit = makeCubit();
      addTearDown(cubit.close);
      cubit.emit(
        const SalesTransactionResultState(
          status: SalesTransactionResultStatus.uncertain,
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: Scaffold(
              body: SalesTransactionResultBody(onViewOrderDetail: () {}),
            ),
          ),
        ),
      );
      expect(find.text('Đang tải kết quả bán hàng...'), findsOneWidget);
      expect(find.text('Khách lẻ'), findsNothing);
    });

    testWidgets('partial shows order total only', (tester) async {
      setSize(tester, const Size(390, 844));
      payments.summaryError = salesContractError('INTERNAL_ERROR', message: 'pay err');
      await tester.pumpWidget(
        MaterialApp(home: SalesTransactionResultPage(args: _resultArgs())),
      );
      await tester.pumpAndSettle();

      expect(find.text('441.000đ'), findsOneWidget);
      expect(find.text('Đã thanh toán'), findsNothing);
      expect(find.text('0đ'), findsNothing);
    });

    testWidgets('success strip and slip', (tester) async {
      setSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        MaterialApp(home: SalesTransactionResultPage(args: _resultArgs())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Đã hoàn tất đơn'), findsOneWidget);
      expect(find.textContaining('DH-000130 ·'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('btn_sg06_view_detail')),
          matching: find.text('Chi tiết'),
        ),
        findsOneWidget,
      );
      expect(find.text('Tiền thừa'), findsNothing);
    });

    testWidgets('view receipt generates then opens', (tester) async {
      final cubit = makeCubit();
      addTearDown(cubit.close);
      await cubit.load();
      SalesReceiptDto? opened;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => viewSalesReceipt(
                context,
                cubit,
                open: (r) => opened = r,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(receipts.generateCalls, hasLength(1));
      expect(opened, isNotNull);
    });

    testWidgets('double print generates once', (tester) async {
      final completer = Completer<SalesReceiptDto>();
      final slowReceipts = _SlowGenerateReceiptRepo(completer.future);
      final cubit = SalesTransactionResultCubit(
        idempotencyKey: 'attempt-1',
        storeId: 'store-1',
        salesOrderId: 'order-1',
        checkoutRepository: checkout,
        orderRepository: orders,
        paymentRepository: payments,
        receiptRepository: slowReceipts,
      );
      addTearDown(cubit.close);
      await cubit.load();

      final f1 = cubit.printReceipt((_) async {});
      final f2 = cubit.printReceipt((_) async {});
      completer.complete(_sampleReceipt());
      await Future.wait([f1, f2]);
      expect(slowReceipts.generateCount, 1);
    });

    testWidgets('print failure toast', (tester) async {
      setSize(tester, const Size(390, 844));
      receipts.generateError = salesContractError('INTERNAL_ERROR', message: 'boom');
      await tester.pumpWidget(
        MaterialApp(home: SalesTransactionResultPage(args: _resultArgs())),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_sg06_print_receipt')));
      await tester.pumpAndSettle();

      expect(
        find.text('Không tạo được phiếu bán hàng. Vui lòng thử lại.'),
        findsOneWidget,
      );
    });

    testWidgets('receipt error row', (tester) async {
      setSize(tester, const Size(390, 844));
      receipts.generateError = salesContractError('INTERNAL_ERROR', message: 'boom');
      await tester.pumpWidget(
        MaterialApp(home: SalesTransactionResultPage(args: _resultArgs())),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_sg06_print_receipt')));
      await tester.pumpAndSettle();

      expect(find.text('Tạo lại phiếu bán hàng'), findsOneWidget);
      expect(
        find.textContaining('Đơn hàng đã hoàn tất. Chưa thể tạo phiếu bán hàng.'),
        findsOneWidget,
      );
    });
  });

  group('T5-F4 Task 6 SG-07 web & SG-16 dialog', () {
    testWidgets('card 600 with lines', (tester) async {
      setSize(tester, const Size(1280, 800));
      await tester.pumpWidget(
        MaterialApp(home: SalesTransactionResultPage(args: _resultArgs())),
      );
      await tester.pumpAndSettle();

      expect(find.text('2 × 125.000đ'), findsOneWidget);
      expect(find.text('Tổng đơn'), findsOneWidget);
      expect(find.text('Xem chi tiết đơn'), findsOneWidget);
      expect(find.byType(SalesTransactionResultActionBar), findsNothing);
    });

    testWidgets('lines hidden when sum mismatch', (tester) async {
      setSize(tester, const Size(1280, 800));
      orders.detailResult = _orderDetail(_sampleLines().take(1).toList());
      await tester.pumpWidget(
        MaterialApp(home: SalesTransactionResultPage(args: _resultArgs())),
      );
      await tester.pumpAndSettle();

      expect(find.text('2 × 125.000đ'), findsNothing);
      expect(find.text('Tổng đơn'), findsOneWidget);
    });

    testWidgets('three receipt buttons', (tester) async {
      setSize(tester, const Size(1280, 800));
      await tester.pumpWidget(
        MaterialApp(home: SalesTransactionResultPage(args: _resultArgs())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Xem phiếu'), findsOneWidget);
      expect(find.text('In phiếu'), findsOneWidget);
      expect(find.text('Chia sẻ phiếu'), findsOneWidget);
    });

    testWidgets('foot in card and failure retry', (tester) async {
      setSize(tester, const Size(1280, 800));
      checkout.getResultError = salesContractError('NO_PERMISSION', message: 'denied');
      await tester.pumpWidget(
        MaterialApp(home: SalesTransactionResultPage(args: _resultArgs())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Về trang chủ'), findsOneWidget);
      expect(find.text('Thử tải lại'), findsWidgets);
      expect(find.byType(SalesTransactionResultActionBar), findsNothing);
    });

    testWidgets('receipt dialog 900', (tester) async {
      setSize(tester, const Size(1280, 800));
      final doc = _sampleReceipt().document;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showSalesReceiptDialog(
                  context,
                  document: doc,
                  onPrint: () async {},
                  onShare: () async {},
                  preview: (_) => const Text('FAKE_PDF'),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('FAKE_PDF'), findsOneWidget);
      expect(find.text('Số phiếu'), findsOneWidget);
      expect(find.text('Đơn hàng'), findsOneWidget);
      expect(find.text('Ngày bán'), findsOneWidget);
      expect(find.text('Khách hàng'), findsOneWidget);
      expect(find.text('PBH-000130'), findsOneWidget);

      await tester.tap(find.byKey(const Key('btn_receipt_dialog_close')));
      await tester.pumpAndSettle();
      expect(find.text('FAKE_PDF'), findsNothing);
    });

    testWidgets('short window scrolls', (tester) async {
      setSize(tester, const Size(1280, 600));
      await tester.pumpWidget(
        MaterialApp(home: SalesTransactionResultPage(args: _resultArgs())),
      );
      await tester.pumpAndSettle();
      expect(find.text('Đã hoàn tất đơn'), findsOneWidget);
    });
  });
}

final class _SlowGenerateReceiptRepo extends FakeSalesReceiptRepository {
  _SlowGenerateReceiptRepo(this.future);
  final Future<SalesReceiptDto> future;
  int generateCount = 0;

  @override
  Future<SalesReceiptDto> generate({
    required String salesOrderId,
    required int expectedVersion,
  }) {
    generateCount++;
    return future;
  }
}

SalesCheckoutResultArgs _resultArgs() => SalesCheckoutResultArgs(
  storeId: 'store-1',
  result: CheckoutResultDto(
    idempotencyKey: 'attempt-1',
    salesOrderId: 'order-1',
    salesOrderVersion: 1,
    status: CheckoutResultStatus.succeeded,
  ),
);

SalesOrderResultDto _orderResult() => SalesOrderResultDto(
  order: SalesOrderDto(
    salesOrderId: 'order-1',
    orderNumber: 'DH-000130',
    version: 1,
    lifecycleStatus: SalesOrderLifecycleStatus.completed,
    lockStatus: SalesOrderLockStatus.unlocked,
    total: const MoneyDto(amountMinor: 441000, currencyCode: 'VND'),
  ),
  committedAt: DateTime.utc(2026, 11, 22, 3, 32),
  store: const StoreSnapshotDto(
    storeId: 'store-1',
    storeCode: 'HCM-01',
    displayName: 'Chi nhánh Quận 1',
  ),
  seller: const ActorSnapshotDto(actorId: 'actor-1', displayName: 'An Nguyễn'),
  customer: const CustomerSnapshotDto(
    customerId: 'cust-1',
    displayName: 'Nguyễn Văn Hùng',
    phoneNumber: '0912345678',
  ),
);

SalesOrderPaymentSummaryDto _paymentSummary() => SalesOrderPaymentSummaryDto(
  status: SalesSettlementStatus.paid,
  orderTotal: const MoneyDto(amountMinor: 441000, currencyCode: 'VND'),
  paidTotal: const MoneyDto(amountMinor: 441000, currencyCode: 'VND'),
  outstandingTotal: const MoneyDto(amountMinor: 0, currencyCode: 'VND'),
  originalOrder: const SalesOrderPaymentOriginalBreakdownDto(
    orderTotal: MoneyDto(amountMinor: 441000, currencyCode: 'VND'),
    paidCash: MoneyDto(amountMinor: 441000, currencyCode: 'VND'),
    paidBank: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
    outstanding: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
  ),
);

List<SalesOrderLineDto> _sampleLines() => const [
  SalesOrderLineDto(
    lineId: 'l1',
    product: ProductSnapshotDto(productId: 'p1', sku: 'S1', displayName: 'Thuốc A'),
    unit: ProductUnitSnapshotDto(productUnitId: 'u1', unitCode: 'H', unitName: 'Hộp'),
    quantity: QuantityDto(quantityMicros: 2000000),
    unitPrice: MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
    lineTotal: MoneyDto(amountMinor: 250000, currencyCode: 'VND'),
  ),
  SalesOrderLineDto(
    lineId: 'l2',
    product: ProductSnapshotDto(productId: 'p2', sku: 'S2', displayName: 'Thuốc B'),
    unit: ProductUnitSnapshotDto(productUnitId: 'u2', unitCode: 'L', unitName: 'Lọ'),
    quantity: QuantityDto(quantityMicros: 3000000),
    unitPrice: MoneyDto(amountMinor: 50000, currencyCode: 'VND'),
    lineTotal: MoneyDto(amountMinor: 150000, currencyCode: 'VND'),
  ),
  SalesOrderLineDto(
    lineId: 'l3',
    product: ProductSnapshotDto(productId: 'p3', sku: 'S3', displayName: 'Thuốc C'),
    unit: ProductUnitSnapshotDto(productUnitId: 'u3', unitCode: 'G', unitName: 'Gói'),
    quantity: QuantityDto(quantityMicros: 4000000),
    unitPrice: MoneyDto(amountMinor: 10250, currencyCode: 'VND'),
    lineTotal: MoneyDto(amountMinor: 41000, currencyCode: 'VND'),
  ),
];

SalesOrderDetailDto _orderDetail(List<SalesOrderLineDto> lines) => SalesOrderDetailDto(
  order: _orderResult().order,
  committedAt: _orderResult().committedAt,
  store: _orderResult().store,
  seller: _orderResult().seller,
  customer: _orderResult().customer,
  lines: lines,
);

SalesReceiptDto _sampleReceipt() => SalesReceiptDto(
  receiptId: 'r-1',
  salesOrderId: 'order-1',
  version: 1,
  status: SalesReceiptStatus.generated,
  generatedAt: DateTime.utc(2026, 11, 22, 3, 32),
  document: SalesReceiptDocumentDto(
    receiptNumber: 'PBH-000130',
    orderNumber: 'DH-000130',
    soldAt: DateTime.utc(2026, 11, 22, 3, 32),
    store: _orderResult().store,
    seller: _orderResult().seller,
    customer: _orderResult().customer,
    lines: const [],
    subtotal: const MoneyDto(amountMinor: 441000, currencyCode: 'VND'),
    discountTotal: const MoneyDto(amountMinor: 0, currencyCode: 'VND'),
    orderTotal: const MoneyDto(amountMinor: 441000, currencyCode: 'VND'),
    paidTotal: const MoneyDto(amountMinor: 441000, currencyCode: 'VND'),
    outstandingTotal: const MoneyDto(amountMinor: 0, currencyCode: 'VND'),
    payments: const [],
  ),
);
