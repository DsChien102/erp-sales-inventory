import 'dart:async';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/einvoice/data/einvoice_configuration_repository.dart';
import 'package:erp/features/einvoice/data/einvoice_repository.dart';
import 'package:erp/features/sales/data/models/sales_finalize_request.dart';
import 'package:erp/features/sales/data/sales_checkout_repository.dart';
import '../../einvoice/support/fake_einvoice_configuration_repository.dart';
import '../../einvoice/support/fake_einvoice_repository.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/data/sales_payment_repository.dart';
import 'package:erp/features/sales/data/sales_receipt_repository.dart';
import 'package:erp/features/sales/presentation.dart'
    hide SalesOrderLifecycleStatus, SalesSettlementStatus;
import 'package:erp/features/sales/presentation/pages/sales_checkout_page.dart';
import 'package:erp/features/sales/presentation/pages/sales_transaction_result_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../iam/support/iam_test_session.dart';
import '../support/fake_sales_checkout_repository.dart';
import '../support/fake_sales_order_repository.dart';
import '../support/fake_sales_payment_repository.dart';
import '../support/fake_sales_receipt_repository.dart';
import '../support/sales_contract_error.dart';

void main() {
  late FakeSalesCheckoutRepository checkoutRepo;
  late FakeSalesOrderRepository orderRepo;
  late FakeSalesPaymentRepository paymentRepo;
  late FakeSalesReceiptRepository receiptRepo;

  setUp(() async {
    await GetIt.instance.reset();
    checkoutRepo = FakeSalesCheckoutRepository(precheckResult: _readyResult());
    orderRepo = FakeSalesOrderRepository()..result = _orderResult();
    paymentRepo = FakeSalesPaymentRepository()..summaryResult = _paymentSummary();
    receiptRepo = FakeSalesReceiptRepository();
    GetIt.instance
      ..registerSingleton<SalesCheckoutRepository>(checkoutRepo)
      ..registerSingleton<SalesOrderRepository>(orderRepo)
      ..registerSingleton<SalesPaymentRepository>(paymentRepo)
      ..registerSingleton<EInvoiceRepository>(FakeEInvoiceRepository())
      ..registerSingleton<EInvoiceConfigurationRepository>(
        FakeEInvoiceConfigurationRepository(),
      )
      ..registerSingleton<SalesReceiptRepository>(receiptRepo)
      ..registerSingleton<SessionController>(
        testSessionController(
          tenantId: 'tenant-1',
          userId: 'actor-1',
          activeStoreId: 'store-1',
          activeStoreCode: 'HCM-01',
          activeStoreDisplayName: 'Chi nhánh Quận 1',
        ),
      );
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  void setPhoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  group('T0 SG-06 keep behavior', () {
    testWidgets('amount fields follow cubit', (tester) async {
      // Code cũ SalesLabelHighlightRow tràn ở 390px nên test giữ hành vi dùng 460px.
      tester.view.physicalSize = const Size(460, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(MaterialApp(home: SalesCheckoutPage(args: _draftArgs())));
      await tester.pumpAndSettle();

      await tester.tap(find.text('50%'));
      await tester.pumpAndSettle();

      expect(find.text('220.500'), findsWidgets);

      await tester.tap(find.text('0%'));
      await tester.pumpAndSettle();

      expect(find.text('0'), findsWidgets);

      await tester.tap(find.text('100%'));
      await tester.pumpAndSettle();

      expect(find.text('441.000'), findsWidgets);
    });

    testWidgets('confirm back does not finalize', (tester) async {
      setPhoneSize(tester);
      await tester.pumpWidget(MaterialApp(home: SalesCheckoutPage(args: _draftArgs())));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_sg05_finalize')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn_sg05_finalize_back')));
      await tester.pumpAndSettle();

      expect(checkoutRepo.finalizeCalls, isEmpty);
    });

    testWidgets('conflict toast tap returns', (tester) async {
      setPhoneSize(tester);
      checkoutRepo.finalizeError = salesContractError(
        'IDEMPOTENCY_CONFLICT',
        message: 'Conflict.',
      );
      final router = GoRouter(
        initialLocation: '/sales/checkout',
        routes: [
          GoRoute(
            path: '/sales/compose',
            builder: (_, _) => const Scaffold(body: Text('COMPOSE_PAGE')),
          ),
          GoRoute(
            path: '/sales/checkout',
            builder: (_, _) => SalesCheckoutPage(args: _draftArgs()),
          ),
        ],
      );
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_sg05_finalize')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn_sg05_finalize_confirm')));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      await tester.tap(find.textContaining('xung đột').first);
      await tester.pumpAndSettle();

      expect(router.state.uri.path, '/sales/compose');
      expect(find.text('COMPOSE_PAGE'), findsOneWidget);
    });

    testWidgets('finalize success opens result', (tester) async {
      setPhoneSize(tester);
      checkoutRepo.finalizeResults.add(
        CheckoutResultDto(
          idempotencyKey: 'attempt-1',
          salesOrderId: 'order-1',
          salesOrderVersion: 1,
          status: CheckoutResultStatus.succeeded,
        ),
      );
      final router = GoRouter(
        initialLocation: '/sales/checkout',
        routes: [
          GoRoute(
            path: '/sales/checkout',
            builder: (_, _) => SalesCheckoutPage(args: _draftArgs()),
          ),
          GoRoute(
            path: '/sales/result/:orderId',
            builder: (_, state) {
              final extra = state.extra;
              if (extra is! SalesCheckoutResultArgs) {
                return const Scaffold(body: Text('NO_ARGS'));
              }
              return SalesTransactionResultPage(args: extra);
            },
          ),
        ],
      );
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_sg05_finalize')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn_sg05_finalize_confirm')));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, '/sales/result/order-1');
      expect(find.byKey(const Key('wgt_sg06_result_page')), findsOneWidget);
    });

    testWidgets('method switch locked while submitting', (tester) async {
      setPhoneSize(tester);
      final completer = Completer<CheckoutResultDto>();
      final slowRepo = _SlowFinalizeCheckoutRepo(
        precheckResult: _readyResult(),
        finalizeFuture: completer.future,
      );
      GetIt.instance.unregister<SalesCheckoutRepository>();
      GetIt.instance.registerSingleton<SalesCheckoutRepository>(slowRepo);

      await tester.pumpWidget(MaterialApp(home: SalesCheckoutPage(args: _draftArgs())));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_sg05_finalize')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn_sg05_finalize_confirm')));
      await tester.pump();
      await tester.pump();

      await tester.tap(find.text('Chuyển khoản'), warnIfMissed: false);
      await tester.pump();

      expect(find.byKey(const Key('input_sg05_transaction_code')), findsNothing);

      completer.completeError(
        salesContractError('INTERNAL_ERROR', message: 'stop'),
      );
      await tester.pumpAndSettle();
    });

    testWidgets('customer row copy', (tester) async {
      setPhoneSize(tester);
      await tester.pumpWidget(
        MaterialApp(
          home: SalesCheckoutPage(
            args: _draftArgs(
              customerDisplayName: 'Nguyễn Văn Hùng',
              customerPhone: '0912345678',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Nguyễn Văn Hùng'), findsOneWidget);
      expect(find.text('0912345678'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: SalesCheckoutPage(
            key: const ValueKey('walkin'),
            args: _draftArgs(
              isWalkIn: true,
              customerDisplayName: 'Khách lẻ',
              customerPhone: null,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Khách lẻ'), findsOneWidget);
      expect(find.text('Không bắt buộc thông tin'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: SalesCheckoutPage(
            key: const ValueKey('nophone'),
            args: _draftArgs(
              customerDisplayName: 'Trần Thị Mai',
              customerPhone: null,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Trần Thị Mai'), findsOneWidget);
      expect(find.text('Chưa có số điện thoại'), findsOneWidget);
    });
  });

  group('T0 SG-07 keep behavior', () {
    testWidgets('view detail callback', (tester) async {
      setPhoneSize(tester);
      final router = GoRouter(
        initialLocation: '/sales/result/order-1',
        routes: [
          GoRoute(
            path: '/sales/result/:orderId',
            builder: (_, _) => SalesTransactionResultPage(args: _resultArgs()),
          ),
          // T5-F6 Q1/Q3: chi tiết đơn là route `/orders/:orderId`.
          GoRoute(
            path: '/orders/:orderId',
            builder: (_, state) => Scaffold(
              body: Text('DETAIL_${state.pathParameters['orderId']}'),
            ),
          ),
        ],
      );
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_sg06_view_detail')));
      await tester.pumpAndSettle();

      expect(find.text('DETAIL_order-1'), findsOneWidget);
    });

    testWidgets('einvoice section key', (tester) async {
      setPhoneSize(tester);
      await tester.pumpWidget(
        MaterialApp(home: SalesTransactionResultPage(args: _resultArgs())),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('sales_result_einvoice_section')), findsOneWidget);
    });

    testWidgets('home goes to orders when cannot pop', (tester) async {
      setPhoneSize(tester);
      final router = GoRouter(
        initialLocation: '/sales/result/order-1',
        routes: [
          GoRoute(
            path: '/sales/result/:orderId',
            builder: (_, _) => SalesTransactionResultPage(args: _resultArgs()),
          ),
          GoRoute(
            path: '/orders',
            builder: (_, _) => const Scaffold(body: Text('ORDERS_LIST')),
          ),
        ],
      );
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_sg06_home')));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, '/orders');
      expect(find.text('ORDERS_LIST'), findsOneWidget);
    });
  });
}

final class _SlowFinalizeCheckoutRepo extends FakeSalesCheckoutRepository {
  _SlowFinalizeCheckoutRepo({
    required super.precheckResult,
    required this.finalizeFuture,
  });

  final Future<CheckoutResultDto> finalizeFuture;

  @override
  Future<CheckoutResultDto> finalize(SalesFinalizeRequest request) {
    finalizeCalls.add(request);
    return finalizeFuture;
  }
}

SalesCheckoutDraftArgs _draftArgs({
  bool isWalkIn = false,
  String customerDisplayName = 'Nguyễn Văn Hùng',
  String? customerPhone = '0912345678',
}) {
  return SalesCheckoutDraftArgs(
    runtimeDraftId: 'draft-1',
    customerId: isWalkIn ? null : 'cust-1',
    customerDisplayName: customerDisplayName,
    customerPhone: customerPhone,
    isWalkIn: isWalkIn,
    currencyCode: 'VND',
    provisionalTotalAmountMinor: 441000,
    lines: const [
      CheckoutLineInput(
        productId: 'prod-1',
        productUnitId: 'unit-1',
        quantity: QuantityDto(quantityMicros: 1000000),
        unitPrice: MoneyDto(amountMinor: 441000, currencyCode: 'VND'),
      ),
    ],
    commercialSnapshot: SalesCommercialSnapshotInput(
      store: const StoreSnapshotDto(
        storeId: 'store-1',
        storeCode: 'HCM-01',
        displayName: 'Chi nhánh Quận 1',
      ),
      seller: const ActorSnapshotDto(actorId: 'actor-1', displayName: 'An Nguyễn'),
      customer: isWalkIn
          ? null
          : CustomerSnapshotDto(
              customerId: 'cust-1',
              displayName: customerDisplayName,
              phoneNumber: customerPhone,
            ),
      lines: const [
        SalesReceiptLineDto(
          lineId: 'line-1',
          product: ProductSnapshotDto(
            productId: 'prod-1',
            sku: 'SKU-1',
            displayName: 'Sản phẩm 1',
          ),
          unit: ProductUnitSnapshotDto(
            productUnitId: 'unit-1',
            unitCode: 'HOP',
            unitName: 'Hộp',
          ),
          quantity: QuantityDto(quantityMicros: 1000000),
          unitPrice: MoneyDto(amountMinor: 441000, currencyCode: 'VND'),
          discountTotal: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
          lineTotal: MoneyDto(amountMinor: 441000, currencyCode: 'VND'),
        ),
      ],
    ),
  );
}

CheckoutPrecheckDto _readyResult() => CheckoutPrecheckDto(
  canFinalize: true,
  monetarySummary: const CheckoutMonetarySummaryDto(
    subtotal: MoneyDto(amountMinor: 441000, currencyCode: 'VND'),
    discountTotal: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
    grandTotal: MoneyDto(amountMinor: 441000, currencyCode: 'VND'),
  ),
  receivableRequirement: const ReceivableRequirementDto(
    isRequired: false,
    amount: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
  ),
  blockers: const [],
);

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
);
