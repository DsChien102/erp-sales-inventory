import 'dart:ui';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/sales/data/sales_draft_repository.dart';
import 'package:erp/features/sales/logic/sales_draft_list_item_vm.dart';
import 'package:erp/features/sales/logic/sales_draft_list_state.dart';
import 'package:erp/features/sales/presentation/navigation/sales_typed_routes.dart';
import 'package:erp/features/sales/presentation/widgets/drafts/sales_draft_list_wide.dart';
import 'package:erp/features/sales/presentation/widgets/sales_draft_discard_dialog.dart';
import 'package:erp/features/sales/presentation/widgets/web/sales_confirm_dialog_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../iam/support/iam_test_session.dart';
import '../../support/fake_sales_draft_repository.dart';
import '../../support/t5f1_sample_drafts.dart';

void main() {
  Widget wrapWide(
    WidgetTester tester, {
    required SalesDraftListState state,
    Size size = const Size(1280, 800),
    ValueChanged<SalesDraftListItemVm>? onOpen,
    ValueChanged<SalesDraftListItemVm>? onDiscard,
    ValueChanged<SalesDraftScopeFilter>? onScope,
    VoidCallback? onClearSearch,
    VoidCallback? onRetry,
    VoidCallback? onLoadMore,
  }) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sc = TextEditingController(text: state.query ?? '');
    final scroll = ScrollController();
    addTearDown(sc.dispose);
    addTearDown(scroll.dispose);

    return MaterialApp(
      theme: VTheme.lightTheme,
      home: SalesDraftListWide(
        state: state,
        searchController: sc,
        scrollController: scroll,
        now: t5f1Now,
        onBack: () {},
        onCreate: () {},
        onOpen: onOpen ?? (_) {},
        onDiscard: onDiscard ?? (_) {},
        onScope: onScope ?? (_) {},
        onSearchChanged: (_) {},
        onClearSearch: onClearSearch ?? () {},
        onRetry: onRetry ?? () {},
        onLoadMore: onLoadMore ?? () {},
        onRefresh: () async {},
      ),
    );
  }

  testWidgets('head, tabs with counts, foot', (tester) async {
    await tester.pumpWidget(
      wrapWide(
        tester,
        state: SalesDraftListLoaded(
          items: t5f1MineDrafts(),
          isDefaultEmpty: false,
          totalCount: 6,
          counts: t5f1Counts,
        ),
      ),
    );
    expect(find.text('4 đơn nháp'), findsOneWidget);
    expect(find.text('Đơn của tôi'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Tất cả đơn nháp'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('Hiển thị 4 / 4 đơn nháp'), findsOneWidget);
  });

  testWidgets('row cells', (tester) async {
    await tester.pumpWidget(
      wrapWide(
        tester,
        state: SalesDraftListLoaded(
          items: t5f1MineDrafts(),
          isDefaultEmpty: false,
          totalCount: 6,
          counts: t5f1Counts,
        ),
      ),
    );
    expect(find.text('NH'), findsOneWidget);
    expect(find.text('Nguyễn Văn Hùng'), findsOneWidget);
    expect(find.text('0912345678'), findsOneWidget);
    expect(find.text('Giao trước 16:00, gọi trước khi tới'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('437.000đ'), findsOneWidget);
    expect(find.text('10:24'), findsOneWidget);
    expect(find.text('—'), findsWidgets);
  });

  testWidgets('needs check badge in note column', (tester) async {
    await tester.pumpWidget(
      wrapWide(
        tester,
        state: SalesDraftListLoaded(
          items: t5f1MineDrafts(),
          isDefaultEmpty: false,
          totalCount: 6,
          counts: t5f1Counts,
        ),
      ),
    );
    expect(find.widgetWithText(VBadge, 'Cần kiểm tra'), findsOneWidget);
    expect(find.text('Báo giá lại pate trước khi chốt'), findsOneWidget);
  });

  testWidgets('delete shows on hover only', (tester) async {
    SalesDraftListItemVm? discarded;
    SalesDraftListItemVm? opened;
    await tester.pumpWidget(
      wrapWide(
        tester,
        state: SalesDraftListLoaded(
          items: t5f1MineDrafts(),
          isDefaultEmpty: false,
          totalCount: 6,
          counts: t5f1Counts,
        ),
        onOpen: (i) => opened = i,
        onDiscard: (i) => discarded = i,
      ),
    );

    final delFinder = find.byKey(const Key('btn_sales_draft_delete_d1'));
    final opacityBefore = tester.widget<Opacity>(
      find.ancestor(of: delFinder, matching: find.byType(Opacity)).first,
    );
    expect(opacityBefore.opacity, 0);

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(find.byKey(const Key('card_sales_draft_d1'))));
    await tester.pump();

    final opacityAfter = tester.widget<Opacity>(
      find.ancestor(of: delFinder, matching: find.byType(Opacity)).first,
    );
    expect(opacityAfter.opacity, 1);

    await tester.tap(delFinder);
    await tester.pump();
    expect(discarded?.draftId, 'd1');
    expect(opened, isNull);
  });

  testWidgets('enter opens row', (tester) async {
    SalesDraftListItemVm? opened;
    await tester.pumpWidget(
      wrapWide(
        tester,
        state: SalesDraftListLoaded(
          items: t5f1MineDrafts(),
          isDefaultEmpty: false,
          totalCount: 6,
          counts: t5f1Counts,
        ),
        onOpen: (i) => opened = i,
      ),
    );

    final rowNode = Focus.of(
      tester.element(
        find.descendant(
          of: find.byKey(const Key('card_sales_draft_d1')),
          matching: find.byType(InkWell),
        ),
      ),
    );
    rowNode.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(opened?.draftId, 'd1');
  });

  testWidgets('discard dialog 480', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final d4 = t5f1SampleDrafts()[3];
    bool? confirmed;
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                confirmed = await showSalesDraftDiscardDialog(
                  context,
                  item: d4,
                  now: t5f1Now,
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

    expect(find.text('Đơn nháp này sẽ bị xóa và không thể khôi phục.'), findsOneWidget);
    expect(find.text('Trần Thị Mai'), findsOneWidget);
    expect(find.text('36.000đ'), findsOneWidget);
    expect(find.text('2 mặt hàng · 18/11'), findsOneWidget);
    expect(tester.getSize(find.byType(SalesConfirmDialogFrame)).width, 480);

    await tester.tap(find.byKey(const Key('btn_delete_draft_confirm')));
    await tester.pumpAndSettle();
    expect(confirmed, isTrue);
  });

  testWidgets('search footer uses filtered count', (tester) async {
    await tester.pumpWidget(
      wrapWide(
        tester,
        state: SalesDraftListLoaded(
          items: [t5f1SampleDrafts().first],
          isDefaultEmpty: false,
          query: 'hùng',
          totalCount: 6,
          counts: const SalesDraftCounts(mine: 4, all: 6, filtered: 1),
        ),
      ),
    );
    expect(find.text('4 đơn nháp'), findsOneWidget);
    expect(find.text('Hiển thị 1 / 1 đơn nháp'), findsOneWidget);
  });

  testWidgets('1024 and 840 do not overflow', (tester) async {
    await tester.pumpWidget(
      wrapWide(
        tester,
        size: const Size(1024, 768),
        state: SalesDraftListLoaded(
          items: t5f1MineDrafts(),
          isDefaultEmpty: false,
          totalCount: 6,
          counts: t5f1Counts,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Ghi chú'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      wrapWide(
        tester,
        size: const Size(840, 768),
        state: SalesDraftListLoaded(
          items: t5f1MineDrafts(),
          isDefaultEmpty: false,
          totalCount: 6,
          counts: t5f1Counts,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Ghi chú'), findsNothing);
    expect(find.widgetWithText(VBadge, 'Cần kiểm tra'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('toast centered 560', (tester) async {
    await GetIt.instance.reset();
    final fake = FakeSalesDraftRepository()..listEntries = t5f1SampleEntries();
    GetIt.instance.registerSingleton<SalesDraftRepository>(fake);
    GetIt.instance.registerSingleton<SessionController>(
      testSessionController(tenantId: 't1', userId: 'user-demo', activeStoreId: 'store-demo'),
    );
    addTearDown(GetIt.instance.reset);

    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(initialLocation: '/sales/drafts', routes: [...$appRoutes]);
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router));
    await tester.pumpAndSettle();

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(find.byKey(const Key('card_sales_draft_d1'))));
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_sales_draft_delete_d1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_delete_draft_confirm')));
    await tester.pumpAndSettle();

    // Phần toast nhìn thấy rộng 560 (t5.css:863); VToast tự có lề ngang VSpacing.space4.
    final toastRect = tester.getRect(find.byType(VToast));
    expect(toastRect.width - 2 * VSpacing.space4, 560);
    expect(toastRect.center.dx, 640);
  });
}
