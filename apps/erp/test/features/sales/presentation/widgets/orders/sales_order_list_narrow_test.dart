import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_order_list_filters.dart';
import 'package:erp/features/sales/logic/sales_order_list_item_vm.dart';
import 'package:erp/features/sales/logic/sales_order_list_state.dart';
import 'package:erp/features/sales/logic/sales_order_saved_search_preset.dart';
import 'package:erp/features/sales/presentation/widgets/orders/sales_order_filter_sheet.dart';
import 'package:erp/features/sales/presentation/widgets/orders/sales_order_list_narrow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

final _now = DateTime.utc(2026, 11, 22, 3, 30); // 10:30 ICT

SalesOrderListItemVm _item({
  required String id,
  required String number,
  String customer = 'Trần Thị Mai',
  int total = 441000,
  DateTime? completedAt,
  SalesOrderLifecycleStatus lifecycle = SalesOrderLifecycleStatus.completed,
  SalesSettlementStatus settlement = SalesSettlementStatus.paid,
}) {
  return SalesOrderListItemVm(
    salesOrderId: id,
    orderNumber: number,
    sourceVersion: 1,
    completedAt: completedAt ?? DateTime.utc(2026, 11, 22, 2, 48), // 09:48 ICT
    customerLabel: customer,
    total: MoneyDto(amountMinor: total, currencyCode: 'VND'),
    lifecycleStatus: lifecycle,
    lockStatus: SalesOrderLockStatus.unlocked,
    settlementStatus: settlement,
  );
}

void main() {
  Future<void> pumpNarrow(
    WidgetTester tester, {
    required SalesOrderListState state,
    TextEditingController? controller,
    VoidCallback? onClearFilters,
    VoidCallback? onClearSearch,
    VoidCallback? onLoadMore,
    VoidCallback? onBlockedBack,
    VoidCallback? onRetry,
    VoidCallback? onOpenFilters,
    ValueChanged<SalesOrderSavedSearchPreset>? onPreset,
    ValueChanged<SalesOrderListItemVm>? onOpenOrder,
    VoidCallback? onCreateOrder,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final c = controller ?? TextEditingController(text: state.query);
    if (controller == null) addTearDown(c.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: SalesOrderListNarrow(
          state: state,
          now: _now,
          searchController: c,
          onSearchChanged: (_) {},
          onSearchSubmitted: (_) {},
          onClearSearch: onClearSearch ?? () {},
          onPreset: onPreset ?? (_) {},
          onOpenFilters: onOpenFilters ?? () {},
          onRefresh: () async {},
          onRetry: onRetry ?? () {},
          onLoadMore: onLoadMore ?? () {},
          onClearFilters: onClearFilters ?? () {},
          onOpenOrder: onOpenOrder ?? (_) {},
          onCreateOrder: onCreateOrder ?? () {},
          onBlockedBack: onBlockedBack ?? () {},
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('header count and rows', (tester) async {
    await pumpNarrow(
      tester,
      state: SalesOrderListLoaded(
        items: [
          _item(
            id: 'o2',
            number: 'DH-000129',
            customer: 'Trần Thị Mai',
            total: 441000,
            completedAt: DateTime.utc(2026, 11, 22, 2, 48), // 09:48 ICT
            settlement: SalesSettlementStatus.unpaid,
          ),
          _item(
            id: 'o3',
            number: 'DH-000128',
            customer: 'Công ty TNHH Thú y An Phát',
            total: 2350000,
            completedAt: DateTime.utc(2026, 11, 21, 10, 40), // 17:40 21/11 ICT
            settlement: SalesSettlementStatus.partiallyPaid,
          ),
        ],
        hasMore: false,
        requestGeneration: 1,
        totalMatching: 128,
      ),
    );

    expect(find.text('Đơn hàng'), findsOneWidget);
    expect(find.text('128 đơn hàng'), findsOneWidget);
    expect(find.text('Trần Thị Mai'), findsOneWidget);
    expect(find.text('441.000đ'), findsOneWidget);
    expect(find.text('DH-000129 · 09:48'), findsOneWidget);
    expect(find.text('Chưa thu'), findsOneWidget);
    expect(find.text('DH-000128 · 17:40 21/11'), findsOneWidget);
  });

  testWidgets('cancelled row', (tester) async {
    await pumpNarrow(
      tester,
      state: SalesOrderListLoaded(
        items: [
          _item(
            id: 'o5',
            number: 'DH-000126',
            total: 6840000,
            lifecycle: SalesOrderLifecycleStatus.cancelled,
            settlement: SalesSettlementStatus.unpaid,
          ),
        ],
        hasMore: false,
        requestGeneration: 1,
        totalMatching: 1,
      ),
    );

    expect(find.text('Đã hủy'), findsOneWidget);
    final totalText = tester.widget<Text>(find.text('6.840.000đ'));
    expect(totalText.style?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('walk in label', (tester) async {
    await pumpNarrow(
      tester,
      state: SalesOrderListLoaded(
        items: [_item(id: 'o4', number: 'DH-000127', customer: 'Khách Lẻ')],
        hasMore: false,
        requestGeneration: 1,
        totalMatching: 1,
      ),
    );

    expect(find.text('Khách Lẻ'), findsOneWidget);
  });

  testWidgets('count hidden on error and zero', (tester) async {
    await pumpNarrow(tester, state: const SalesOrderListError('err'));
    expect(find.textContaining('đơn hàng'), findsNothing);
    expect(find.text('0 đơn hàng'), findsNothing);

    await pumpNarrow(
      tester,
      state: const SalesOrderListLoaded(
        items: [],
        hasMore: false,
        requestGeneration: 1,
        totalMatching: 0,
        isDefaultScopeEmpty: true,
      ),
    );
    expect(find.text('0 đơn hàng'), findsNothing);
  });

  testWidgets('filter badge excludes preset', (tester) async {
    await pumpNarrow(
      tester,
      state: SalesOrderListLoaded(
        items: [_item(id: 'o1', number: 'DH-1')],
        hasMore: false,
        requestGeneration: 1,
        totalMatching: 1,
        preset: SalesOrderSavedSearchPreset.outstandingReceivable,
      ),
    );

    expect(
      find.descendant(
        of: find.byKey(const Key('btn_sales_order_filter')),
        matching: find.text('1'),
      ),
      findsNothing,
    );
  });

  testWidgets('empty has no button', (tester) async {
    await pumpNarrow(
      tester,
      state: const SalesOrderListLoaded(
        items: [],
        hasMore: false,
        requestGeneration: 1,
        isDefaultScopeEmpty: true,
      ),
    );

    final empty = find.byKey(const Key('wgt_e03_u01_scn05_empty'));
    expect(empty, findsOneWidget);
    expect(find.descendant(of: empty, matching: find.byType(VButton)), findsNothing);
  });

  testWidgets('no result filter clears filters', (tester) async {
    var cleared = 0;
    await pumpNarrow(
      tester,
      state: const SalesOrderListLoaded(
        items: [],
        hasMore: false,
        requestGeneration: 1,
        preset: SalesOrderSavedSearchPreset.outstandingReceivable,
      ),
      onClearFilters: () => cleared++,
    );

    expect(find.byKey(const Key('wgt_e03_u01_scn06_no_result')), findsOneWidget);
    await tester.tap(find.text('Xóa bộ lọc'));
    await tester.pump();
    expect(cleared, 1);
  });

  testWidgets('no result query clears search', (tester) async {
    var cleared = 0;
    final controller = TextEditingController(text: 'xyz');
    addTearDown(controller.dispose);

    await pumpNarrow(
      tester,
      controller: controller,
      state: const SalesOrderListLoaded(
        items: [],
        hasMore: false,
        requestGeneration: 1,
        query: 'xyz',
      ),
      onClearSearch: () => cleared++,
    );

    await tester.tap(find.text('Xóa tìm kiếm'));
    await tester.pump();
    expect(controller.text, isEmpty);
    expect(cleared, 1);
  });

  testWidgets('error copy', (tester) async {
    await pumpNarrow(tester, state: const SalesOrderListError('err'));

    expect(find.byKey(const Key('wgt_e03_u01_error')), findsOneWidget);
    expect(find.text('Không thể tải danh sách'), findsOneWidget);
    expect(find.text('Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
    expect(find.byKey(const Key('input_sales_order_search')), findsOneWidget);
    expect(find.byKey(const Key('chip_sales_saved_search_all')), findsOneWidget);
  });

  testWidgets('blocked', (tester) async {
    var backed = 0;
    await pumpNarrow(
      tester,
      state: const SalesOrderListBlocked(),
      onBlockedBack: () => backed++,
    );

    expect(find.byKey(const Key('wgt_e03_u01_scn07_blocked')), findsOneWidget);
    expect(find.byKey(const Key('input_sales_order_search')), findsNothing);
    expect(find.byKey(const Key('btn_sales_create_order')), findsNothing);
    await tester.tap(find.text('Quay lại'));
    await tester.pump();
    expect(backed, 1);
  });

  testWidgets('no auto load more after error', (tester) async {
    var calls = 0;
    final items = List.generate(
      20,
      (i) => _item(id: 'o-$i', number: 'DH-$i'),
    );
    await pumpNarrow(
      tester,
      state: SalesOrderListLoaded(
        items: items,
        hasMore: true,
        nextCursor: 'c2',
        loadMoreError: 'Không thể tải thêm đơn hàng.',
        requestGeneration: 1,
        totalMatching: 128,
      ),
      onLoadMore: () => calls++,
    );

    final list = find.byKey(const Key('list_sales_orders'));
    for (var i = 0; i < 3; i++) {
      await tester.drag(list, const Offset(0, -1000));
      await tester.pump();
    }
    expect(calls, 0);

    await tester.tap(find.byKey(const Key('btn_sales_order_list_retry_load_more')));
    await tester.pump();
    expect(calls, 1);
  });

  testWidgets('filter sheet reset keeps open', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                showSalesOrderFilterSheet(
                  context,
                  initial: const SalesOrderListFilters(
                    time: SalesOrderListTimeFilter.today,
                    lifecycle: SalesOrderListLifecycleFilter.completed,
                  ),
                  initialCount: 4,
                  count: (_) async => 128,
                );
              },
              child: const Text('OPEN'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_sales_order_filter_reset')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sales_order_filter')), findsOneWidget);
    final allTime = find.byKey(const Key('opt_sales_order_filter_time_all'));
    expect(
      tester.getSemantics(allTime).flagsCollection.isSelected,
      equals(Tristate.isTrue),
    );
  });

  testWidgets('filter sheet counts', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SalesOrderListFilters? applied;
    final completer = Completer<int?>();

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                applied = await showSalesOrderFilterSheet(
                  context,
                  initial: const SalesOrderListFilters.none(),
                  initialCount: 128,
                  count: (_) => completer.future,
                );
              },
              child: const Text('OPEN'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    expect(find.text('Xem 128 đơn hàng'), findsOneWidget);

    await tester.tap(find.byKey(const Key('opt_sales_order_filter_time_today')));
    await tester.pump();
    expect(find.text('Xem đơn hàng'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 310));
    completer.complete(4);
    await tester.pumpAndSettle();
    expect(find.text('Xem 4 đơn hàng'), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_sales_order_filter_apply')));
    await tester.pumpAndSettle();
    expect(applied?.time, SalesOrderListTimeFilter.today);
  });

  testWidgets('stale count ignored', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final c1 = Completer<int?>();
    final c2 = Completer<int?>();
    var call = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                showSalesOrderFilterSheet(
                  context,
                  initial: const SalesOrderListFilters.none(),
                  initialCount: 128,
                  count: (_) => (++call == 1) ? c1.future : c2.future,
                );
              },
              child: const Text('OPEN'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('opt_sales_order_filter_time_today')));
    await tester.pump(const Duration(milliseconds: 310));

    await tester.tap(find.byKey(const Key('opt_sales_order_filter_time_last7Days')));
    await tester.pump(const Duration(milliseconds: 310));

    c2.complete(4);
    await tester.pump();
    c1.complete(9);
    await tester.pumpAndSettle();

    expect(find.text('Xem 4 đơn hàng'), findsOneWidget);
  });

  testWidgets('sheet above bottom bar', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/orders',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => Scaffold(
            body: shell,
            bottomNavigationBar: const SizedBox(
              key: Key('fake_bottom_bar'),
              height: 56,
              child: Center(child: Text('BOTTOM_BAR')),
            ),
          ),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/orders',
                  builder: (context, _) => Scaffold(
                    body: Center(
                      child: ElevatedButton(
                        onPressed: () {
                          showSalesOrderFilterSheet(
                            context,
                            initial: const SalesOrderListFilters.none(),
                            initialCount: 128,
                            count: (_) async => 128,
                          );
                        },
                        child: const Text('OPEN'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        theme: VTheme.lightTheme,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sales_order_filter')), findsOneWidget);
    expect(find.byKey(const Key('fake_bottom_bar')), findsOneWidget);
    expect(find.text('BOTTOM_BAR'), findsOneWidget);
  });
}
