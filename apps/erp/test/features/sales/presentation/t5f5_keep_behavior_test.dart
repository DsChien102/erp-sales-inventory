import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/sales/data/models.dart' as app;
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/presentation/pages/sales_order_list_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../iam/support/iam_test_session.dart';
import '../support/fake_sales_order_repository.dart';
import '../support/sales_contract_error.dart';

app.SalesOrderListItemDto _order({
  required String id,
  required String orderNumber,
  String? customerName = 'Trần Thị Mai',
  String? customerPhone = '0987654321',
  int totalMinor = 441000,
  app.SalesOrderLifecycleStatus lifecycleStatus = app.SalesOrderLifecycleStatus.completed,
  app.SalesSettlementStatus settlementStatus = app.SalesSettlementStatus.unpaid,
}) {
  return app.SalesOrderListItemDto(
    salesOrderId: id,
    orderNumber: orderNumber,
    sourceVersion: 1,
    committedAt: DateTime.utc(2026, 11, 22, 2, 48),
    store: const app.StoreSnapshotDto(
      storeId: 'store-1',
      storeCode: 'HCM',
      displayName: 'CN HCM',
    ),
    customer: customerName == null
        ? null
        : app.CustomerSnapshotDto(
            customerId: 'cust-$id',
            displayName: customerName,
            phoneNumber: customerPhone,
          ),
    total: app.MoneyDto(amountMinor: totalMinor, currencyCode: 'VND'),
    lifecycleStatus: lifecycleStatus,
    lockStatus: app.SalesOrderLockStatus.unlocked,
    settlementStatus: settlementStatus,
    returnStatus: app.SalesOrderReturnProjectionStatus.none,
    eInvoiceStatus: app.IntegrationDeliveryStatus.notRequired,
  );
}

app.PagedSalesOrderListDto _page({
  required List<app.SalesOrderListItemDto> items,
  int? totalMatching,
  app.SalesOrderListFacetsDto? facets,
}) {
  return app.PagedSalesOrderListDto(
    page: app.OpaqueCursorPageDto<app.SalesOrderListItemDto>(
      items: items,
      hasMore: false,
    ),
    totalMatching: totalMatching ?? items.length,
    facets: facets,
  );
}

void main() {
  late FakeSalesOrderRepository orderRepo;

  setUp(() async {
    await GetIt.instance.reset();
    orderRepo = FakeSalesOrderRepository()
      ..listResult = _page(
        items: [_order(id: 'o1', orderNumber: 'DH-000129')],
        totalMatching: 1,
      )
      ..searchResult = _page(
        items: [_order(id: 'o1', orderNumber: 'DH-000129')],
        totalMatching: 1,
      );

    GetIt.instance.registerSingleton<SalesOrderRepository>(orderRepo);
    GetIt.instance.registerSingleton<SessionController>(
      testSessionController(activeStoreId: 'store-1'),
    );
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  Future<GoRouter> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/orders',
      routes: [
        GoRoute(
          path: '/orders',
          builder: (_, _) => const SalesOrderListPage(),
        ),
        GoRoute(
          path: '/orders/:orderId',
          builder: (_, state) => Scaffold(
            body: Center(child: Text('DETAIL:${state.pathParameters['orderId']}')),
          ),
        ),
        GoRoute(
          path: '/sales/compose',
          builder: (_, _) => const Scaffold(
            body: Center(child: Text('COMPOSE')),
          ),
        ),
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(
            body: Center(child: Text('HOME')),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        theme: VTheme.lightTheme,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('search debounces 400ms', (tester) async {
    await pumpPage(tester);

    final input = find.descendant(
      of: find.byKey(const Key('input_sales_order_search')),
      matching: find.byType(TextField),
    );
    await tester.enterText(input, 'mai');
    await tester.pump(const Duration(milliseconds: 250));
    expect(orderRepo.searchCalls, isEmpty);

    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(orderRepo.searchCalls, hasLength(1));
    expect(orderRepo.searchCalls.single.searchText, 'mai');
  });

  testWidgets('submit searches now', (tester) async {
    await pumpPage(tester);

    final input = find.descendant(
      of: find.byKey(const Key('input_sales_order_search')),
      matching: find.byType(TextField),
    );
    await tester.enterText(input, '0987');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(orderRepo.searchCalls, hasLength(1));
    expect(orderRepo.searchCalls.single.searchText, '0987');
  });

  testWidgets('preset chip selects', (tester) async {
    await pumpPage(tester);
    final before = orderRepo.listCalls.length;

    await tester.tap(
      find.byKey(const Key('chip_sales_saved_search_outstandingReceivable')),
    );
    await tester.pumpAndSettle();

    expect(orderRepo.listCalls.length, greaterThan(before));
    final lastPageCall = orderRepo.listCalls.firstWhere(
      (c) => c.pageSize == 50 && c.filter?.hasOutstandingReceivable == true,
      orElse: () => orderRepo.listCalls.last,
    );
    expect(lastPageCall.filter?.hasOutstandingReceivable, isTrue);

    final countAfterSelect = orderRepo.listCalls.length;
    await tester.tap(
      find.byKey(const Key('chip_sales_saved_search_outstandingReceivable')),
    );
    await tester.pumpAndSettle();
    expect(orderRepo.listCalls.length, countAfterSelect);
  });

  testWidgets('filter sheet apply passes selections', (tester) async {
    await pumpPage(tester);
    final before = orderRepo.listCalls.length;

    await tester.tap(find.byKey(const Key('btn_sales_order_filter')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('opt_sales_order_filter_time_today')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('opt_sales_order_filter_lifecycle_completed')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_sales_order_filter_apply')));
    await tester.pumpAndSettle();

    expect(orderRepo.listCalls.length, greaterThan(before));
    final applied = orderRepo.listCalls.last;
    expect(applied.filter?.completedFrom, isNotNull);
    expect(applied.filter?.lifecycleStatus, app.SalesOrderLifecycleStatus.completed);
  });

  testWidgets('retry calls refresh', (tester) async {
    orderRepo.listError = salesContractError('TRANSPORT_ERROR', message: 'net');
    await pumpPage(tester);

    expect(find.byKey(const Key('wgt_e03_u01_error')), findsOneWidget);
    final before = orderRepo.listCalls.length;

    orderRepo.listError = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();

    expect(orderRepo.listCalls.length, before + 1);
    expect(find.byKey(const Key('card_sales_order_o1')), findsOneWidget);
  });

  testWidgets('tap row pushes detail', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.byKey(const Key('card_sales_order_o1')));
    await tester.pumpAndSettle();

    expect(find.text('DETAIL:o1'), findsOneWidget);
  });

  testWidgets('fab pushes compose', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.byKey(const Key('btn_sales_create_order')));
    await tester.pumpAndSettle();

    expect(find.text('COMPOSE'), findsOneWidget);
  });

  testWidgets('blocked back goes home', (tester) async {
    orderRepo.listError = salesContractError('PERMISSION_DENIED');
    await pumpPage(tester);

    expect(find.byKey(const Key('wgt_e03_u01_scn07_blocked')), findsOneWidget);
    await tester.tap(find.text('Quay lại'));
    await tester.pumpAndSettle();

    expect(find.text('HOME'), findsOneWidget);
  });
}
