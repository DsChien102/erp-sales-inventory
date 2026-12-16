import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/data/return_exchange_repository.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/presentation/pages/sales_return_exchange_detail_page.dart';
import 'package:erp/features/sales/presentation/pages/sales_return_exchange_result_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../iam/support/iam_test_session.dart';
import '../../support/fake_return_exchange_repository.dart';
import '../../support/fake_sales_order_repository.dart';

void main() {
  late FakeReturnExchangeRepository returnExchange;
  late FakeSalesOrderRepository orders;

  setUp(() async {
    await GetIt.instance.reset();
    returnExchange = FakeReturnExchangeRepository()..detailResult = _detail();
    orders = FakeSalesOrderRepository()
      ..detailResult = _orderDetail()
      ..returnSummaryResult = SalesOrderReturnSummaryDto(
        salesOrderId: 'order-1',
        returns: [],
      );
    GetIt.instance.registerSingleton<ReturnExchangeRepository>(returnExchange);
    GetIt.instance.registerSingleton<SalesOrderRepository>(orders);
    GetIt.instance.registerSingleton<SessionController>(
      testSessionController(tenantId: 'tenant-1', userId: 'actor-1'),
    );
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  testWidgets('result view slip pushes detail route', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/sales/orders/order-1/returns/r/result',
      routes: [
        GoRoute(
          path: '/sales/orders/:orderId/returns/:returnExchangeId/result',
          builder: (context, state) => SalesReturnExchangeResultPage(
            orderId: state.pathParameters['orderId']!,
            returnExchangeId: state.pathParameters['returnExchangeId']!,
          ),
        ),
        GoRoute(
          path: '/sales/orders/:orderId/returns/:returnExchangeId/detail',
          builder: (context, state) => Scaffold(
            body: Text('detail:${state.uri.path}'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_sg13_view_slip')));
    await tester.pumpAndSettle();

    expect(
      find.text('detail:/sales/orders/order-1/returns/r/detail'),
      findsOneWidget,
    );
  });

  testWidgets('source order tap returns to order detail', (tester) async {
    final router = GoRouter(
      initialLocation: '/sales/orders/order-1',
      routes: [
        GoRoute(
          name: 'sales.orders.detail',
          path: '/sales/orders/:orderId',
          builder: (context, state) => Scaffold(
            body: Center(
              child: TextButton(
                key: const Key('open_detail'),
                onPressed: () =>
                    context.push('/sales/orders/order-1/returns/r/detail'),
                child: const Text('order-detail-screen'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/sales/orders/:orderId/returns/:returnExchangeId/detail',
          builder: (context, state) => SalesReturnExchangeDetailPage(
            orderId: state.pathParameters['orderId']!,
            returnExchangeId: state.pathParameters['returnExchangeId']!,
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_detail')));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Đơn hàng nguồn SO-1'));
    await tester.pumpAndSettle();

    expect(find.text('order-detail-screen'), findsOneWidget);
  });

  testWidgets('receivable button only with offset', (tester) async {
    returnExchange.detailResult = _detail(offsetMinor: 0, refundMinor: 50000);
    await tester.pumpWidget(
      const MaterialApp(
        home: SalesReturnExchangeResultPage(
          orderId: 'order-1',
          returnExchangeId: 'r',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('btn_return_result_view_receivable')),
      findsNothing,
    );
  });
}

SalesOrderDetailDto _orderDetail() {
  return SalesOrderDetailDto(
    order: const SalesOrderDto(
      salesOrderId: 'order-1',
      orderNumber: 'SO-1',
      version: 7,
      lifecycleStatus: SalesOrderLifecycleStatus.completed,
      lockStatus: SalesOrderLockStatus.unlocked,
      total: MoneyDto(amountMinor: 1000000, currencyCode: 'VND'),
    ),
    committedAt: DateTime.utc(2026, 8, 12),
    store: const StoreSnapshotDto(
      storeId: 'store-1',
      storeCode: 'HCM-01',
      displayName: 'Chi nhánh 1',
    ),
    seller: const ActorSnapshotDto(
      actorId: 'actor-1',
      displayName: 'Minh',
    ),
    customer: const CustomerSnapshotDto(
      customerId: 'customer-1',
      displayName: 'Khách A',
    ),
    lines: const [],
  );
}

ReturnExchangeDetailDto _detail({
  int offsetMinor = 0,
  int refundMinor = 0,
}) {
  final plan = ReturnExchangeSettlementPlanDto(
    currencyCode: 'VND',
    netDifferenceMinor: -(offsetMinor + refundMinor),
    collectAmountMinor: 0,
    refundAmountMinor: refundMinor,
    receivableCreateAmountMinor: 0,
    receivableReverseAmountMinor: 0,
    processedCollectMinor: 0,
    processedRefundMinor: refundMinor,
    pendingReceivableCreateMinor: 0,
    pendingReceivableReverseMinor: 0,
    remainderCollectMinor: 0,
    remainderRefundMinor: 0,
    sourceOrderVersion: 7,
    sourceSettlementVersion: 3,
    offsetAmountMinor: offsetMinor,
    offsetCandidates: const [],
  );
  final valuation = ReturnExchangeValuationDto(
    returnValue: const MoneyDto(amountMinor: 100000, currencyCode: 'VND'),
    exchangeValue: const MoneyDto(amountMinor: 100000, currencyCode: 'VND'),
    settlementDifference: MoneyDto(
      amountMinor: plan.netDifferenceMinor,
      currencyCode: 'VND',
    ),
    settlementPlan: plan,
    sourceOrderVersion: 7,
  );
  return ReturnExchangeDetailDto(
    result: const ReturnExchangeResultDto(
      returnExchangeId: 'r',
      salesOrderId: 'order-1',
      version: 2,
      status: ReturnExchangeStatus.completed,
    ),
    referenceNumber: 'RE-1',
    entrySource: ReturnExchangeEntrySource.standard,
    createdAt: DateTime.utc(2026, 8, 13),
    confirmedByActorId: 'actor-1',
    confirmedAt: DateTime.utc(2026, 8, 13, 10),
    completedAt: DateTime.utc(2026, 8, 13, 11),
    lines: const [],
    valuation: valuation,
    settlementPlan: plan,
    completionReady: false,
  );
}
