import 'dart:ui';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/sales/data/sales_draft_repository.dart';
import 'package:erp/features/sales/logic/sales_draft_list_item_vm.dart';
import 'package:erp/features/sales/logic/sales_draft_list_state.dart';
import 'package:erp/features/sales/presentation/navigation/sales_draft_pick_result.dart';
import 'package:erp/features/sales/presentation/navigation/sales_typed_routes.dart';
import 'package:erp/features/sales/presentation/widgets/drafts/sales_draft_list_narrow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../iam/support/iam_test_session.dart';
import '../../support/fake_sales_draft_repository.dart';
import '../../support/t5f1_sample_drafts.dart';

void main() {
  Widget wrapNarrow(
    WidgetTester tester, {
    required SalesDraftListState state,
    TextEditingController? searchController,
    ScrollController? scrollController,
    VoidCallback? onBack,
    VoidCallback? onCreate,
    ValueChanged<SalesDraftListItemVm>? onOpen,
    ValueChanged<SalesDraftListItemVm>? onDiscard,
    ValueChanged<SalesDraftScopeFilter>? onScope,
    ValueChanged<String>? onSearchChanged,
    VoidCallback? onClearSearch,
    VoidCallback? onRetry,
    VoidCallback? onLoadMore,
    Future<void> Function()? onRefresh,
  }) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sc = searchController ?? TextEditingController(text: state.query ?? '');
    final scroll = scrollController ?? ScrollController();
    if (searchController == null) addTearDown(sc.dispose);
    if (scrollController == null) addTearDown(scroll.dispose);

    return MaterialApp(
      theme: VTheme.lightTheme,
      home: SalesDraftListNarrow(
        state: state,
        searchController: sc,
        scrollController: scroll,
        now: t5f1Now,
        onBack: onBack ?? () {},
        onCreate: onCreate ?? () {},
        onOpen: onOpen ?? (_) {},
        onDiscard: onDiscard ?? (_) {},
        onScope: onScope ?? (_) {},
        onSearchChanged: onSearchChanged ?? (_) {},
        onClearSearch: onClearSearch ?? () {},
        onRetry: onRetry ?? () {},
        onLoadMore: onLoadMore ?? () {},
        onRefresh: onRefresh ?? () async {},
      ),
    );
  }

  testWidgets('header and count', (tester) async {
    await tester.pumpWidget(
      wrapNarrow(
        tester,
        state: SalesDraftListLoaded(
          items: t5f1MineDrafts(),
          isDefaultEmpty: false,
          totalCount: 6,
          counts: t5f1Counts,
        ),
      ),
    );
    expect(find.text('Đơn nháp'), findsOneWidget);
    expect(find.text('4 đơn nháp'), findsOneWidget);

    await tester.pumpWidget(
      wrapNarrow(
        tester,
        state: SalesDraftListLoaded(
          items: t5f1SampleDrafts(),
          isDefaultEmpty: false,
          scope: SalesDraftScopeFilter.all,
          totalCount: 6,
          counts: t5f1Counts,
        ),
      ),
    );
    expect(find.text('6 đơn nháp'), findsOneWidget);

    await tester.pumpWidget(wrapNarrow(tester, state: const SalesDraftListBlocked()));
    expect(find.textContaining('đơn nháp'), findsWidgets);
    expect(find.text('4 đơn nháp'), findsNothing);
    expect(find.text('6 đơn nháp'), findsNothing);
  });

  testWidgets('row lines', (tester) async {
    await tester.pumpWidget(
      wrapNarrow(
        tester,
        state: SalesDraftListLoaded(
          items: t5f1MineDrafts(),
          isDefaultEmpty: false,
          totalCount: 6,
          counts: t5f1Counts,
        ),
      ),
    );
    expect(find.text('Nguyễn Văn Hùng'), findsOneWidget);
    expect(find.text('437.000đ'), findsOneWidget);
    expect(find.text('0912345678 · 3 mặt hàng'), findsOneWidget);
    expect(find.text('10:24'), findsOneWidget);
    expect(find.text('Giao trước 16:00, gọi trước khi tới'), findsOneWidget);
  });

  testWidgets('needs check dot', (tester) async {
    await tester.pumpWidget(
      wrapNarrow(
        tester,
        state: SalesDraftListLoaded(
          items: t5f1MineDrafts(),
          isDefaultEmpty: false,
          totalCount: 6,
          counts: t5f1Counts,
        ),
      ),
    );
    expect(find.text('Cần kiểm tra'), findsOneWidget);
    expect(find.text('Báo giá lại pate trước khi chốt'), findsOneWidget);
  });

  testWidgets('all tab shows created by', (tester) async {
    await tester.pumpWidget(
      wrapNarrow(
        tester,
        state: SalesDraftListLoaded(
          items: t5f1SampleDrafts(),
          isDefaultEmpty: false,
          scope: SalesDraftScopeFilter.all,
          totalCount: 6,
          counts: t5f1Counts,
        ),
      ),
    );
    expect(find.text('0905112233 · Tạo bởi: Lê Quốc Bảo · 8 mặt hàng'), findsOneWidget);
    expect(find.text('Không có số điện thoại · Tạo bởi: 0909123456 · 2 mặt hàng'), findsOneWidget);
  });

  testWidgets('segment changes scope', (tester) async {
    SalesDraftScopeFilter? selected;
    await tester.pumpWidget(
      wrapNarrow(
        tester,
        state: SalesDraftListLoaded(
          items: t5f1MineDrafts(),
          isDefaultEmpty: false,
          totalCount: 6,
          counts: t5f1Counts,
        ),
        onScope: (s) => selected = s,
      ),
    );
    final handle = tester.ensureSemantics();
    expect(tester.getSemantics(find.text('Đơn của tôi')).flagsCollection.isSelected, Tristate.isTrue);
    await tester.tap(find.text('Tất cả đơn nháp'));
    expect(selected, SalesDraftScopeFilter.all);
    handle.dispose();
  });

  testWidgets('swipe reveals delete 88', (tester) async {
    SalesDraftListItemVm? discarded;
    await tester.pumpWidget(
      wrapNarrow(
        tester,
        state: SalesDraftListLoaded(
          items: t5f1MineDrafts(),
          isDefaultEmpty: false,
          totalCount: 6,
          counts: t5f1Counts,
        ),
        onDiscard: (item) => discarded = item,
      ),
    );
    await tester.drag(find.byKey(const Key('card_sales_draft_d1')), const Offset(-120, 0));
    await tester.pumpAndSettle();

    final delFinder = find.descendant(
      of: find.byKey(const Key('card_sales_draft_d1')),
      matching: find.text('Xóa'),
    );
    expect(delFinder, findsOneWidget);
    final delBtn = tester.getSize(find.ancestor(of: delFinder, matching: find.byType(VButton)));
    expect(delBtn.width, 88);
    await tester.tap(delFinder);
    expect(discarded?.draftId, 'd1');
  });

  testWidgets('empty has no button', (tester) async {
    await tester.pumpWidget(
      wrapNarrow(
        tester,
        state: const SalesDraftListLoaded(items: [], isDefaultEmpty: true),
      ),
    );
    expect(find.text('Chưa có đơn nháp'), findsOneWidget);
    expect(find.descendant(of: find.byType(VEmptyState), matching: find.byType(VButton)), findsNothing);
  });

  testWidgets('no-result clears search', (tester) async {
    var cleared = false;
    await tester.pumpWidget(
      wrapNarrow(
        tester,
        state: const SalesDraftListLoaded(items: [], isDefaultEmpty: false, query: 'xyz'),
        onClearSearch: () => cleared = true,
      ),
    );
    expect(find.text("Không có đơn nháp phù hợp với 'xyz'."), findsOneWidget);
    await tester.tap(find.text('Xóa tìm kiếm'));
    expect(cleared, isTrue);
  });

  testWidgets('error retry', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      wrapNarrow(
        tester,
        state: const SalesDraftListError('Không thể tải danh sách đơn nháp'),
        onRetry: () => retried = true,
      ),
    );
    expect(find.text('Không thể tải đơn nháp'), findsOneWidget);
    expect(find.byType(VSearchBar), findsOneWidget);
    expect(find.byKey(const Key('tabs_sales_draft_scope')), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    expect(retried, isTrue);
  });

  testWidgets('blocked warning tone', (tester) async {
    await tester.pumpWidget(wrapNarrow(tester, state: const SalesDraftListBlocked()));
    expect(find.byKey(const Key('wgt_e01_u01_blocked')), findsOneWidget);
    expect(find.byKey(const Key('btn_create_sales_draft')), findsOneWidget);
  });

  testWidgets('load more error does not auto retry', (tester) async {
    var loadMoreCount = 0;
    final many = List.generate(
      15,
      (i) => t5f1SampleDrafts().first.copyWith(draftId: 'd$i', customerLabel: 'Khách $i'),
    );
    await tester.pumpWidget(
      wrapNarrow(
        tester,
        state: SalesDraftListLoaded(
          items: many,
          isDefaultEmpty: false,
          hasMore: true,
          nextCursor: '15',
          loadMoreError: 'Không thể tải thêm đơn nháp',
          counts: const SalesDraftCounts(mine: 20, all: 20, filtered: 20),
        ),
        onLoadMore: () => loadMoreCount++,
      ),
    );
    await tester.drag(find.byKey(const Key('list_sales_drafts_mine')), const Offset(0, -3000));
    await tester.pumpAndSettle();
    await tester.drag(find.byKey(const Key('list_sales_drafts_mine')), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(loadMoreCount, 0);

    await tester.tap(find.text('Không thể tải thêm đơn nháp · Thử lại'));
    expect(loadMoreCount, 1);
  });

  testWidgets('stale discard reloads', (tester) async {
    await GetIt.instance.reset();
    final fake = FakeSalesDraftRepository()
      ..listEntries = t5f1SampleEntries()
      ..cancelError = const AppException('STALE_DATA');
    GetIt.instance.registerSingleton<SalesDraftRepository>(fake);
    GetIt.instance.registerSingleton<SessionController>(
      testSessionController(tenantId: 't1', userId: 'user-demo', activeStoreId: 'store-demo'),
    );
    addTearDown(GetIt.instance.reset);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(initialLocation: '/sales/drafts', routes: [...$appRoutes]);
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router));
    await tester.pumpAndSettle();
    final beforeCalls = fake.listCalls.length;

    await tester.drag(find.byKey(const Key('card_sales_draft_d1')), const Offset(-120, 0));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('card_sales_draft_d1')),
        matching: find.text('Xóa'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_delete_draft_confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Đơn nháp đã thay đổi. Vui lòng tải lại danh sách.'), findsOneWidget);
    expect(fake.listCalls.length, beforeCalls + 1);
  });

  testWidgets('back pops without result', (tester) async {
    await GetIt.instance.reset();
    final fake = FakeSalesDraftRepository()..listEntries = t5f1SampleEntries();
    GetIt.instance.registerSingleton<SalesDraftRepository>(fake);
    GetIt.instance.registerSingleton<SessionController>(
      testSessionController(tenantId: 't1', userId: 'user-demo', activeStoreId: 'store-demo'),
    );
    addTearDown(GetIt.instance.reset);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var called = false;
    SalesDraftPickResult? result = const SalesDraftPickNew();
    final router = GoRouter(
      initialLocation: '/host',
      routes: [
        GoRoute(
          path: '/host',
          builder: (context, state) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await const SalesDraftsRoute().push<SalesDraftPickResult?>(context);
                called = true;
              },
              child: const Text('OPEN'),
            ),
          ),
        ),
        ...$appRoutes,
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_sales_drafts_back')));
    await tester.pumpAndSettle();

    expect(called, isTrue);
    expect(result, isNull);
  });
}
