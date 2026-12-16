import 'dart:async';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/data/sales_checkout_repository.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:erp/features/sales/presentation/pages/sales_checkout_page.dart';
import 'package:erp/features/sales/presentation/widgets/checkout/sales_checkout_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/checkout/sales_checkout_wide.dart';
import 'package:erp/features/sales/presentation/widgets/web/sales_confirm_dialog_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../iam/support/iam_test_session.dart';
import '../../support/fake_sales_checkout_repository.dart';
import '../../support/sales_contract_error.dart';

void main() {
  late FakeSalesCheckoutRepository checkoutRepo;

  setUp(() async {
    await GetIt.instance.reset();
    checkoutRepo = FakeSalesCheckoutRepository(precheckResult: _readyResult());
    GetIt.instance
      ..registerSingleton<SalesCheckoutRepository>(checkoutRepo)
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

  void setSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('two columns', (tester) async {
    setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(
      MaterialApp(
        home: SalesCheckoutPage(args: _draftArgsWithLines()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SalesCheckoutWide), findsOneWidget);
    expect(find.text('Đơn hàng'), findsOneWidget);
    expect(find.text('Tổng tiền hàng (9 sản phẩm)'), findsOneWidget);
    expect(find.text('-12.000đ'), findsOneWidget);
    expect(find.text('Khách phải trả'), findsOneWidget);
    expect(find.text('Thuốc A'), findsOneWidget);
    expect(find.text('Thuốc B'), findsOneWidget);
    expect(find.text('Thuốc C'), findsOneWidget);
  });

  testWidgets('totals hidden when mismatch', (tester) async {
    setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(
      MaterialApp(
        home: SalesCheckoutPage(
          args: _draftArgsWithLines(
            totals: const SalesComposeTotals(
              itemCount: 9,
              merchandiseAmountMinor: 500000,
              discountMinor: 12000,
              netAmountMinor: 488000, // differs from 441000
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Tổng tiền hàng'), findsNothing);
    expect(find.text('Khách phải trả'), findsOneWidget);
  });

  testWidgets('type amount directly', (tester) async {
    setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(
      MaterialApp(home: SalesCheckoutPage(args: _draftArgsWithLines())),
    );
    await tester.pumpAndSettle();

    final cashField = find.descendant(
      of: find.byKey(const Key('input_sg05_cash_amount')),
      matching: find.byType(TextField),
    );
    await tester.enterText(cashField, '200000');
    await tester.pumpAndSettle();

    expect(find.text('241.000đ'), findsOneWidget);
    expect(find.byKey(const Key('input_sg05_receivable_due_date')), findsOneWidget);
    expect(find.text('Nhập số tiền mặt'), findsNothing);
  });

  testWidgets('mixed has no percent', (tester) async {
    setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(
      MaterialApp(home: SalesCheckoutPage(args: _draftArgsWithLines())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('card_sg05_method_mixed')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('btn_sg05_percent_0')), findsNothing);
    expect(find.byKey(const Key('btn_sg05_percent_50')), findsNothing);
    expect(find.byKey(const Key('btn_sg05_percent_100')), findsNothing);
  });

  testWidgets('walk in fields read only', (tester) async {
    setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(
      MaterialApp(
        home: SalesCheckoutPage(args: _draftArgsWithLines(isWalkIn: true)),
      ),
    );
    await tester.pumpAndSettle();

    final tf = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('input_sg05_cash_amount')),
        matching: find.byType(TextField),
      ),
    );
    expect(tf.readOnly, isTrue);
  });

  testWidgets('confirm dialog 420', (tester) async {
    setSize(tester, const Size(1280, 800));
    await tester.pumpWidget(
      MaterialApp(home: SalesCheckoutPage(args: _draftArgsWithLines())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_sg05_finalize')));
    await tester.pumpAndSettle();

    expect(find.text('Hoàn tất đơn?'), findsOneWidget);
    final dialogSize = tester.getSize(find.byType(SalesConfirmDialogFrame));
    expect(dialogSize.width, closeTo(420, 2));
  });

  testWidgets('1024 and 840', (tester) async {
    setSize(tester, const Size(1024, 800));
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(1024, 800),
          textScaler: TextScaler.linear(1.3),
        ),
        child: MaterialApp(home: SalesCheckoutPage(args: _draftArgsWithLines())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SalesCheckoutWide), findsOneWidget);

    setSize(tester, const Size(840, 800));
    await tester.pumpWidget(
      MaterialApp(home: SalesCheckoutPage(args: _draftArgsWithLines())),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SalesCheckoutNarrow), findsOneWidget);
  });

  testWidgets('browser navigation blocked while submitting', (tester) async {
    setSize(tester, const Size(1280, 800));
    final completer = Completer<CheckoutResultDto>();
    final slowRepo = _SlowFinalizeRepo(
      precheckResult: _readyResult(),
      finalizeFuture: completer.future,
    );
    GetIt.instance.unregister<SalesCheckoutRepository>();
    GetIt.instance.registerSingleton<SalesCheckoutRepository>(slowRepo);

    final router = GoRouter(
      initialLocation: '/sales/checkout',
      routes: [
        GoRoute(path: '/sales/compose', builder: (_, _) => const Text('COMPOSE')),
        $salesCheckoutRoute,
        GoRoute(
          path: '/sales/result/:orderId',
          builder: (_, _) => const Text('RESULT'),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
      ),
    );
    router.go('/sales/checkout', extra: _draftArgsWithLines());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_sg05_finalize')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_sg05_finalize_confirm')));
    await tester.pump();
    await tester.pump();

    router.go('/sales/compose');
    await tester.pump();
    expect(router.state.uri.path, '/sales/checkout');

    completer.complete(
      CheckoutResultDto(
        idempotencyKey: 'k-1',
        salesOrderId: 'order-1',
        salesOrderVersion: 1,
        status: CheckoutResultStatus.succeeded,
      ),
    );
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/sales/result/order-1');
  });

  testWidgets('unknown browser navigation blocked', (tester) async {
    setSize(tester, const Size(1280, 800));
    checkoutRepo.finalizeError = salesContractError('UNCERTAIN_RESULT', message: 'timeout');
    checkoutRepo.getResultError = salesContractError(
      'CHECKOUT_RESULT_NOT_FOUND',
      message: 'missing',
    );
    final router = GoRouter(
      initialLocation: '/sales/checkout',
      routes: [
        GoRoute(path: '/sales/compose', builder: (_, _) => const Text('COMPOSE')),
        $salesCheckoutRoute,
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.go('/sales/checkout', extra: _draftArgsWithLines());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_sg05_finalize')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_sg05_finalize_confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Chưa xác định được kết quả'), findsOneWidget);
    router.go('/sales/compose');
    await tester.pump();
    expect(router.state.uri.path, '/sales/checkout');
  });
}

final class _SlowFinalizeRepo extends FakeSalesCheckoutRepository {
  _SlowFinalizeRepo({
    required super.precheckResult,
    required this.finalizeFuture,
  });

  final Future<CheckoutResultDto> finalizeFuture;

  @override
  Future<CheckoutResultDto> finalize(request) {
    finalizeCalls.add(request);
    return finalizeFuture;
  }
}

SalesCheckoutDraftArgs _draftArgsWithLines({
  bool isWalkIn = false,
  SalesComposeTotals? totals,
}) {
  return SalesCheckoutDraftArgs(
    runtimeDraftId: 'draft-1',
    customerId: isWalkIn ? null : 'cust-1',
    customerDisplayName: isWalkIn ? 'Khách lẻ' : 'Nguyễn Văn Hùng',
    customerPhone: isWalkIn ? null : '0912345678',
    isWalkIn: isWalkIn,
    currencyCode: 'VND',
    provisionalTotalAmountMinor: 441000,
    totals: totals ??
        const SalesComposeTotals(
          itemCount: 9,
          merchandiseAmountMinor: 453000,
          discountMinor: 12000,
          netAmountMinor: 441000,
        ),
    lines: const [
      CheckoutLineInput(
        productId: 'p1',
        productUnitId: 'u1',
        quantity: QuantityDto(quantityMicros: 2000000),
        unitPrice: MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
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
          : const CustomerSnapshotDto(
              customerId: 'cust-1',
              displayName: 'Nguyễn Văn Hùng',
              phoneNumber: '0912345678',
            ),
      lines: const [
        SalesReceiptLineDto(
          lineId: 'l1',
          product: ProductSnapshotDto(productId: 'p1', sku: 'S1', displayName: 'Thuốc A'),
          unit: ProductUnitSnapshotDto(productUnitId: 'u1', unitCode: 'H', unitName: 'Hộp'),
          quantity: QuantityDto(quantityMicros: 2000000),
          unitPrice: MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
          discountTotal: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
          lineTotal: MoneyDto(amountMinor: 250000, currencyCode: 'VND'),
        ),
        SalesReceiptLineDto(
          lineId: 'l2',
          product: ProductSnapshotDto(productId: 'p2', sku: 'S2', displayName: 'Thuốc B'),
          unit: ProductUnitSnapshotDto(productUnitId: 'u2', unitCode: 'L', unitName: 'Lọ'),
          quantity: QuantityDto(quantityMicros: 3000000),
          unitPrice: MoneyDto(amountMinor: 50000, currencyCode: 'VND'),
          discountTotal: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
          lineTotal: MoneyDto(amountMinor: 150000, currencyCode: 'VND'),
        ),
        SalesReceiptLineDto(
          lineId: 'l3',
          product: ProductSnapshotDto(productId: 'p3', sku: 'S3', displayName: 'Thuốc C'),
          unit: ProductUnitSnapshotDto(productUnitId: 'u3', unitCode: 'G', unitName: 'Gói'),
          quantity: QuantityDto(quantityMicros: 4000000),
          unitPrice: MoneyDto(amountMinor: 10250, currencyCode: 'VND'),
          discountTotal: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
          lineTotal: MoneyDto(amountMinor: 41000, currencyCode: 'VND'),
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
