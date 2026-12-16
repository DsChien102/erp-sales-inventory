import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/presentation/navigation/sales_typed_routes.dart';
import 'package:erp/features/sales/presentation/pages/sales_order_list_page.dart';
import 'package:erp/features/sales/presentation/routing/sales_order_detail_route.dart';
import 'package:erp/features/sales/presentation/routing/sales_subroute_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../iam/support/iam_test_session.dart';
import '../../support/fake_sales_order_repository.dart';

GoRouter _buildTestRouter({
  required GlobalKey<NavigatorState> rootKey,
  required String initialLocation,
  Widget Function(String orderId)? detailBuilder,
}) {
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    routes: [
      ShellRoute(
        builder: (_, _, child) => Scaffold(
          key: const Key('stub_shell'),
          body: child,
          bottomNavigationBar: const SizedBox(
            key: Key('stub_bottom_nav'),
            height: 56,
          ),
        ),
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (_, _, navigationShell) => navigationShell,
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: SalesNav.ordersList,
                    name: SalesNav.ordersListName,
                    builder: (_, _) => const SizedBox(
                      key: Key('stub_orders_list'),
                    ),
                    routes: [
                      GoRoute(
                        path: ':orderId',
                        name: 'sales.orders.detail',
                        parentNavigatorKey: rootKey,
                        pageBuilder: (_, state) => buildSalesOrderDetailRoutePage(
                          state,
                          child: detailBuilder?.call(
                                state.pathParameters['orderId']!,
                              ) ??
                              const _StubDetailPage(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/partner',
                    builder: (_, _) => const SizedBox(
                      key: Key('stub_partner_list'),
                    ),
                    routes: [
                      GoRoute(
                        path: ':id',
                        builder: (_, _) => const SizedBox(
                          key: Key('stub_partner_page'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/sales/orders/:orderId',
        redirect: (_, s) => '/orders/${s.pathParameters['orderId']}',
      ),
      GoRoute(
        path: '/sales/orders/:orderId/returns/new',
        builder: (_, _) => const Scaffold(
          key: Key('stub_return_new'),
          body: Text('Tạo đổi/trả'),
        ),
      ),
    ],
  );
}

class _StubDetailPage extends StatelessWidget {
  const _StubDetailPage();

  @override
  Widget build(BuildContext context) {
    final scope = SalesSubrouteScope.maybeOf(context);
    return ColoredBox(
      key: const Key('detail'),
      color: Colors.white,
      child: Column(
        children: [
          Text(scope?.isDialog == true ? 'dialog' : 'fullscreen'),
          Builder(
            builder: (btnCtx) => TextButton(
              key: const Key('btn_open_dialog_over_detail'),
              onPressed: () {
                showDialog<void>(
                  context: btnCtx,
                  useRootNavigator: true,
                  builder: (_) => const AlertDialog(
                    key: Key('child_dialog'),
                    content: Text('over'),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ],
      ),
    );
  }
}

void main() {
  testWidgets('location', (tester) async {
    expect(
      const SalesOrderDetailRoute(orderId: 'a b').location,
      '/orders/a%20b',
    );
  });

  testWidgets('legacy path redirects', (tester) async {
    final rootKey = GlobalKey<NavigatorState>();
    final router = _buildTestRouter(
      rootKey: rootKey,
      initialLocation: '/orders',
    );
    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    router.go('/sales/orders/o1');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/orders/o1');
    expect(find.byKey(const Key('detail')), findsOneWidget);
  });

  testWidgets('returns path not redirected', (tester) async {
    final rootKey = GlobalKey<NavigatorState>();
    final router = _buildTestRouter(
      rootKey: rootKey,
      initialLocation: '/orders',
    );
    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    router.go('/sales/orders/o1/returns/new');
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      '/sales/orders/o1/returns/new',
    );
    expect(find.byKey(const Key('stub_return_new')), findsOneWidget);
  });

  testWidgets('deep link shows orders behind on web', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final rootKey = GlobalKey<NavigatorState>();
    final router = _buildTestRouter(
      rootKey: rootKey,
      initialLocation: '/orders/o1',
    );
    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('stub_orders_list')), findsOneWidget);
    expect(find.byKey(const Key('detail')), findsOneWidget);
    expect(find.byKey(const Key('sales_subroute_scrim')), findsOneWidget);
    expect(find.text('dialog'), findsOneWidget);
  });

  testWidgets('push from other branch keeps it behind', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final rootKey = GlobalKey<NavigatorState>();
    final router = _buildTestRouter(
      rootKey: rootKey,
      initialLocation: '/partner/p1',
    );
    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    router.push('/sales/orders/o1');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('stub_partner_page')), findsOneWidget);
    expect(find.byKey(const Key('detail')), findsOneWidget);
  });

  testWidgets('narrow is full screen', (tester) async {
    tester.view.physicalSize = const Size(1023, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final rootKey = GlobalKey<NavigatorState>();
    final router = _buildTestRouter(
      rootKey: rootKey,
      initialLocation: '/orders/o1',
    );
    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('detail')), findsOneWidget);
    expect(find.text('fullscreen'), findsOneWidget);
    expect(find.byKey(const Key('sales_subroute_scrim')), findsNothing);
  });

  testWidgets('page has route name', (tester) async {
    final rootKey = GlobalKey<NavigatorState>();
    final router = _buildTestRouter(
      rootKey: rootKey,
      initialLocation: '/orders/o1',
    );
    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    final ctx = tester.element(find.byKey(const Key('detail')));
    expect(ModalRoute.of(ctx)?.settings.name, 'sales.orders.detail');
  });

  testWidgets('popUntil lands on detail', (tester) async {
    final rootKey = GlobalKey<NavigatorState>();
    final router = _buildTestRouter(
      rootKey: rootKey,
      initialLocation: '/orders',
    );
    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    router.push('/orders/o1');
    await tester.pumpAndSettle();
    router.push('/sales/orders/o1/returns/new');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('stub_return_new')), findsOneWidget);

    rootKey.currentState!.popUntil(
      (route) => SalesNav.isOrderDetailRoute(route, 'o1'),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('detail')), findsOneWidget);
    expect(find.byKey(const Key('stub_return_new')), findsNothing);
  });

  testWidgets('scrim tap and esc close', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final rootKey = GlobalKey<NavigatorState>();
    final router = _buildTestRouter(
      rootKey: rootKey,
      initialLocation: '/orders',
    );
    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    // Tap scrim closes
    router.push('/orders/o1');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('detail')), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('detail')), findsNothing);

    // Esc closes
    router.push('/orders/o1');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('detail')), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('detail')), findsNothing);
  });

  testWidgets('dialog over detail keeps it visible', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final rootKey = GlobalKey<NavigatorState>();
    final router = _buildTestRouter(
      rootKey: rootKey,
      initialLocation: '/orders/o1',
    );
    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_open_dialog_over_detail')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('child_dialog')), findsOneWidget);
    expect(find.byKey(const Key('detail')), findsOneWidget);
  });

  testWidgets('list refreshes after detail closes', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await GetIt.instance.reset();
    final repo = _CountingOrderListRepo();
    GetIt.instance.registerSingleton<SalesOrderRepository>(repo);
    GetIt.instance.registerSingleton<SessionController>(
      testSessionController(
        tenantId: 'tenant-demo',
        userId: 'user-demo',
        activeStoreId: 'store-1',
      ),
    );
    addTearDown(() async => GetIt.instance.reset());

    final rootKey = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: rootKey,
      initialLocation: '/orders',
      routes: [
        GoRoute(
          path: SalesNav.ordersList,
          builder: (_, _) => const SalesOrderListPage(),
          routes: [
            GoRoute(
              path: ':orderId',
              name: 'sales.orders.detail',
              parentNavigatorKey: rootKey,
              pageBuilder: (_, state) => buildSalesOrderDetailRoutePage(
                state,
                child: const _StubDetailPage(),
              ),
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    final callsBefore = repo.listCalls.length;
    await tester.tap(find.text('DH-000130'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('detail')), findsOneWidget);

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(repo.listCalls.length, greaterThan(callsBefore));
  });
}

final class _CountingOrderListRepo extends FakeSalesOrderRepository {
  @override
  PagedSalesOrderListDto? get listResult => PagedSalesOrderListDto(
        page: OpaqueCursorPageDto<SalesOrderListItemDto>(
          items: [
            SalesOrderListItemDto(
              salesOrderId: 'o1',
              orderNumber: 'DH-000130',
              sourceVersion: 1,
              committedAt: DateTime.utc(2026, 11, 22, 3, 32),
              store: const StoreSnapshotDto(
                storeId: 'store-1',
                storeCode: 'CH1',
                displayName: 'Cửa hàng 1',
              ),
              total: const MoneyDto(amountMinor: 441000, currencyCode: 'VND'),
              lifecycleStatus: SalesOrderLifecycleStatus.completed,
              lockStatus: SalesOrderLockStatus.unlocked,
              settlementStatus: SalesSettlementStatus.paid,
              returnStatus: SalesOrderReturnProjectionStatus.none,
              eInvoiceStatus: IntegrationDeliveryStatus.notRequired,
              customer: const CustomerSnapshotDto(
                customerId: 'c2',
                displayName: 'Nguyễn Văn Hùng',
                phoneNumber: '0912345678',
              ),
            ),
          ],
          hasMore: false,
        ),
        totalMatching: 1,
        facets: const SalesOrderListFacetsDto(
          all: 1,
          outstandingReceivable: 0,
          eInvoicePending: 0,
        ),
      );
}
