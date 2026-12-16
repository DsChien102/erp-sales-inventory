import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_order_list_filters.dart';
import 'package:erp/features/sales/logic/sales_order_list_item_vm.dart';
import 'package:erp/features/sales/logic/sales_order_list_mapper.dart';
import 'package:erp/features/sales/logic/sales_order_list_state.dart';
import 'package:erp/features/sales/logic/sales_order_list_view.dart';
import 'package:erp/features/sales/logic/sales_order_saved_search_preset.dart';
import 'package:erp/features/sales/presentation/widgets/orders/sales_order_list_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/orders/sales_order_list_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime.utc(2026, 11, 22, 3, 30); // 10:30 ICT

SalesOrderListItemVm _item({
  required String id,
  required String number,
  String customer = 'Nguyễn Văn Hùng',
  String? phone = '0912345678',
  int total = 441000,
  DateTime? completedAt,
  SalesOrderLifecycleStatus lifecycle = SalesOrderLifecycleStatus.completed,
  SalesSettlementStatus settlement = SalesSettlementStatus.paid,
}) {
  return SalesOrderListItemVm(
    salesOrderId: id,
    orderNumber: number,
    sourceVersion: 1,
    completedAt: completedAt ?? DateTime.utc(2026, 11, 22, 3, 32), // 10:32 ICT
    customerLabel: customer,
    customerPhone: phone,
    total: MoneyDto(amountMinor: total, currencyCode: 'VND'),
    lifecycleStatus: lifecycle,
    lockStatus: SalesOrderLockStatus.unlocked,
    settlementStatus: settlement,
  );
}

void main() {
  Future<void> pumpWide(
    WidgetTester tester, {
    required SalesOrderListState state,
    Size size = const Size(1280, 800),
    double sideWidth = 84,
    double textScale = 1.0,
    VoidCallback? onLoadMore,
    VoidCallback? onOpenFilters,
    ValueChanged<SalesOrderSavedSearchPreset>? onPreset,
    ValueChanged<SalesOrderListFilters>? onApplyFilters,
    Widget? filterButtonWrapper,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final c = TextEditingController(text: state.query);
    addTearDown(c.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: Row(
          children: [
            if (sideWidth > 0) SizedBox(width: sideWidth),
            Expanded(
              child: Navigator(
                onGenerateRoute: (_) => MaterialPageRoute<void>(
                  builder: (_) => SalesOrderListWide(
                    state: state,
                    now: _now,
                    searchController: c,
                    onSearchChanged: (_) {},
                    onSearchSubmitted: (_) {},
                    onClearSearch: () {},
                    onPreset: onPreset ?? (_) {},
                    onOpenFilters: onOpenFilters ?? () {},
                    onApplyFilters: onApplyFilters,
                    onRefresh: () async {},
                    onRetry: () {},
                    onLoadMore: onLoadMore ?? () {},
                    onClearFilters: () {},
                    onOpenOrder: (_) {},
                    onCreateOrder: () {},
                    onBlockedBack: () {},
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('head, tabs with counts, foot', (tester) async {
    await pumpWide(
      tester,
      state: SalesOrderListLoaded(
        items: List.generate(7, (i) => _item(id: 'o$i', number: 'DH-00013$i')),
        hasMore: true,
        nextCursor: 'c2',
        requestGeneration: 1,
        totalMatching: 128,
        tabCounts: const SalesOrderTabCounts(
          all: 128,
          outstanding: 7,
          eInvoicePending: 12,
        ),
      ),
    );

    expect(find.text('Tạo đơn bán hàng'), findsOneWidget);
    expect(find.text('128 đơn hàng'), findsOneWidget);
    expect(find.text('Tất cả'), findsOneWidget);
    expect(find.text('128'), findsOneWidget);
    expect(find.text('Còn phải thu'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('Chưa phát hành HĐĐT'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('Hiển thị 7 / 128 đơn hàng'), findsOneWidget);
  });

  testWidgets('tab counts hidden when null', (tester) async {
    await pumpWide(
      tester,
      state: SalesOrderListLoaded(
        items: [_item(id: 'o1', number: 'DH-000130')],
        hasMore: false,
        requestGeneration: 1,
        totalMatching: 1,
        tabCounts: null,
      ),
    );

    expect(find.text('Tất cả'), findsOneWidget);
    expect(find.text('1'), findsNothing);
  });

  testWidgets('row cells', (tester) async {
    await pumpWide(
      tester,
      state: SalesOrderListLoaded(
        items: [
          _item(
            id: 'o1',
            number: 'DH-000130',
            customer: 'Nguyễn Văn Hùng',
            phone: '0912345678',
          ),
          _item(
            id: 'o5',
            number: 'DH-000126',
            customer: 'Đại lý Thuốc thú y Minh Tâm',
            phone: '0905112233',
            lifecycle: SalesOrderLifecycleStatus.cancelled,
            settlement: SalesSettlementStatus.unpaid,
          ),
          _item(
            id: 'o4',
            number: 'DH-000127',
            customer: 'Khách Lẻ',
            phone: null,
          ),
        ],
        hasMore: false,
        requestGeneration: 1,
        totalMatching: 3,
      ),
    );

    expect(find.text('DH-000130'), findsOneWidget);
    expect(find.text('10:32'), findsWidgets);
    expect(find.text('NH'), findsOneWidget);
    expect(find.text('0912345678'), findsOneWidget);
    expect(find.text('Đã thanh toán'), findsWidgets);
    expect(find.text('Hoàn tất'), findsWidgets);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('Đã hủy'), findsOneWidget);
    expect(find.text('KL'), findsOneWidget);
    expect(find.text('Không có số điện thoại'), findsOneWidget);
  });

  testWidgets('filter button shows count', (tester) async {
    await pumpWide(
      tester,
      state: SalesOrderListLoaded(
        items: [_item(id: 'o1', number: 'DH-1')],
        hasMore: false,
        requestGeneration: 1,
        totalMatching: 1,
        timeFilter: SalesOrderListTimeFilter.today,
        lifecycleFilter: SalesOrderListLifecycleFilter.completed,
      ),
    );

    final btn = find.byKey(const Key('btn_sales_order_filter'));
    expect(find.descendant(of: btn, matching: find.text('Bộ lọc')), findsOneWidget);
    expect(find.descendant(of: btn, matching: find.text('2')), findsOneWidget);
  });

  testWidgets('filter panel apply and reset', (tester) async {
    SalesOrderListFilters? applied;
    await pumpWide(
      tester,
      state: SalesOrderListLoaded(
        items: [_item(id: 'o1', number: 'DH-1')],
        hasMore: false,
        requestGeneration: 1,
        totalMatching: 1,
      ),
      onApplyFilters: (f) => applied = f,
    );

    await tester.tap(find.byKey(const Key('btn_sales_order_filter')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sales_order_filter')), findsOneWidget);
    expect(find.text('Đang chọn 0 bộ lọc'), findsOneWidget);

    await tester.tap(find.byKey(const Key('opt_sales_order_filter_time_today')));
    await tester.pump();
    expect(find.text('Đang chọn 1 bộ lọc'), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_sales_order_filter_reset')));
    await tester.pumpAndSettle();
    expect(find.text('Đang chọn 0 bộ lọc'), findsOneWidget);
    expect(find.byKey(const Key('wgt_sales_order_filter')), findsOneWidget);

    await tester.tap(find.byKey(const Key('opt_sales_order_filter_time_today')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_sales_order_filter_apply')));
    await tester.pumpAndSettle();

    expect(applied?.time, SalesOrderListTimeFilter.today);
    expect(find.byKey(const Key('wgt_sales_order_filter')), findsNothing);

    // Chạm ngoài → đóng không áp.
    applied = null;
    await tester.tap(find.byKey(const Key('btn_sales_order_filter')));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(100, 100));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_sales_order_filter')), findsNothing);
    expect(applied, isNull);
  });

  testWidgets('filter panel stays inside 1024', (tester) async {
    await pumpWide(
      tester,
      size: const Size(1024, 768),
      sideWidth: 84,
      state: SalesOrderListLoaded(
        items: [_item(id: 'o1', number: 'DH-1')],
        hasMore: false,
        requestGeneration: 1,
        totalMatching: 1,
      ),
      onApplyFilters: (_) {},
    );

    await tester.tap(find.byKey(const Key('btn_sales_order_filter')));
    await tester.pumpAndSettle();

    final rect = tester.getRect(find.byKey(const Key('wgt_sales_order_filter')));
    expect(rect.width, 660);
    expect(rect.right, lessThanOrEqualTo(1024 - 16));
  });

  testWidgets('initial error hides tabs and tools', (tester) async {
    await pumpWide(
      tester,
      state: const SalesOrderListError('Không thể tải danh sách đơn hàng.'),
    );

    expect(find.byKey(const Key('wgt_e03_u01_error')), findsOneWidget);
    expect(find.byKey(const Key('chip_sales_saved_search_all')), findsNothing);
    expect(find.byKey(const Key('input_sales_order_search')), findsNothing);
  });

  testWidgets('no auto load more after error', (tester) async {
    var calls = 0;
    final items = List.generate(20, (i) => _item(id: 'o-$i', number: 'DH-$i'));
    await pumpWide(
      tester,
      state: SalesOrderListLoaded(
        items: items,
        hasMore: true,
        nextCursor: 'c2',
        loadMoreError: 'Không thể tải thêm đơn hàng. Vui lòng thử lại.',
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

  testWidgets('1024 no overflow, 1023 narrow', (tester) async {
    await pumpWide(
      tester,
      size: const Size(1024, 768),
      sideWidth: 84,
      state: SalesOrderListLoaded(
        items: [_item(id: 'o1', number: 'DH-000130')],
        hasMore: false,
        requestGeneration: 1,
        totalMatching: 1,
      ),
    );
    expect(find.text('Số đơn'), findsOneWidget);
    expect(find.text('Khách hàng'), findsOneWidget);
    expect(find.text('Tổng tiền'), findsOneWidget);
    expect(find.text('Thanh toán'), findsOneWidget);
    expect(find.text('Trạng thái'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await pumpWide(
      tester,
      size: const Size(1280, 800),
      sideWidth: 84,
      textScale: 1.3,
      state: SalesOrderListLoaded(
        items: [_item(id: 'o1', number: 'DH-000130')],
        hasMore: false,
        requestGeneration: 1,
        totalMatching: 1,
      ),
    );
    expect(tester.takeException(), isNull);

    expect(ordersUseWebLayout(const Size(1023, 800)), isFalse);
    tester.view.physicalSize = const Size(1023, 800);
    final c = TextEditingController();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: SalesOrderListNarrow(
          state: SalesOrderListLoaded(
            items: [_item(id: 'o1', number: 'DH-000130')],
            hasMore: false,
            requestGeneration: 1,
            totalMatching: 1,
          ),
          now: _now,
          searchController: c,
          onSearchChanged: (_) {},
          onSearchSubmitted: (_) {},
          onClearSearch: () {},
          onPreset: (_) {},
          onOpenFilters: () {},
          onRefresh: () async {},
          onRetry: () {},
          onLoadMore: () {},
          onClearFilters: () {},
          onOpenOrder: (_) {},
          onCreateOrder: () {},
          onBlockedBack: () {},
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(SalesOrderListNarrow), findsOneWidget);
  });
}
