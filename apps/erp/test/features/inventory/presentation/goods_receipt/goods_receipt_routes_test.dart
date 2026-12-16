import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/stock/stock_repository.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_detail_dialog.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_list_page.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_list_wide.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_frame.dart';
import 'package:erp/features/inventory/presentation/stock/stock_detail_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_router_harness.dart';
import '../../support/t7f1_samples.dart';
import '../../support/t7f4_samples.dart';
import '../../support/t7f5_samples.dart';

class _StockRepoWithReceiptMovement extends Fake implements StockRepository {
  @override
  Future<StockOverview> loadOverview() async => t7f1Overview();

  @override
  Future<StockDetail> loadDetail(String productId) async => StockDetail(
        asOf: DateTime(2026, 12, 1, 9, 41),
        warehouseName: 'Kho chính',
        isOwner: true,
        productId: productId,
        name: 'Nobivac DHPPi',
        code: 'SP-000184',
        uom: 'hộp',
        isLotTracked: true,
        physical: 120,
        available: 120,
        expiredQuantity: 0,
        threshold: 30,
        target: 80,
        latestMovement: StockLatestMovement(
          kind: 'RECEIPT',
          intentType: 'GOODS_RECEIPT',
          intentId: kReceiptPn01,
          delta: 35,
          businessDate: DateTime(2026, 12, 1),
        ),
      );
}

void main() {
  late FakeGoodsReceiptRepository repo;

  setUp(() async {
    await setUpInventoryRouterTest();
    repo = FakeGoodsReceiptRepository();
    getIt.unregister<GoodsReceiptRepository>();
    getIt.registerSingleton<GoodsReceiptRepository>(repo);
  });

  tearDown(() async {
    await repo.dispose();
    await tearDownInventoryRouterTest();
  });

  group('GoodsReceiptRoutes', () {
    testWidgets('tab_route_wide_in_frame', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      expect(find.byType(WarehouseWebFrame), findsOneWidget);
      expect(find.byType(ReceiptListWide), findsOneWidget);
      expect(find.byType(VAppBar), findsNothing);
    });

    testWidgets('tab_route_narrow_app_bar', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      expect(find.byType(ReceiptListPage), findsOneWidget);
      expect(find.byType(VAppBar), findsOneWidget);
      expect(find.text('Phiếu nhận hàng'), findsOneWidget);
    });

    testWidgets('go_detail_opens_tab_and_box', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts/$kReceiptPn01',
      );
      await tester.pumpAndSettle();

      expect(find.byType(ReceiptListWide), findsOneWidget);
      expect(find.byType(ReceiptDetailDialog), findsOneWidget);
      expect(find.byKey(const Key('inventory_subroute_scrim')), findsOneWidget);
    });

    testWidgets('push_detail_from_stock_detail_stacks_960', (tester) async {
      getIt.unregister<StockRepository>();
      getIt.registerSingleton<StockRepository>(_StockRepoWithReceiptMovement());

      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock/nob',
      );
      await tester.pumpAndSettle();

      expect(find.byType(StockDetailWide), findsOneWidget);

      // Push receipt detail from StockDetail
      appRouter.push('/warehouse/receipts/$kReceiptPn01');
      await tester.pumpAndSettle();

      // Both 960 receipt dialog and 900 stock dialog are painted (not Offstage)
      expect(find.byType(ReceiptDetailDialog), findsOneWidget);
      expect(find.byType(StockDetailWide), findsOneWidget);
      final stockClose = find.byKey(const Key('stock_detail_close'));
      expect(stockClose.hitTestable(), findsNothing);
      expect(tester.getRect(stockClose).width, greaterThan(0));

      // Esc closes 960, 900 remains
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.byType(ReceiptDetailDialog), findsNothing);
      expect(find.byType(StockDetailWide), findsOneWidget);
      expect(stockClose.hitTestable(), findsOneWidget);
    });

    testWidgets('partner_style_push_detail', (tester) async {
      final pending = Completer<ReceiptDetail>();
      repo.detailPending = pending;

      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      appRouter.push('/warehouse/receipts/$kReceiptPn01');
      await tester.pump();
      await tester.pump();

      expect(find.text('Phiếu nhận hàng'), findsOneWidget);

      pending.complete(t7f4DetailPn01);
      await tester.pumpAndSettle();

      expect(
        find.text('Phiếu nhận PN-261201-01', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('result_without_extra_redirects_detail', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts/$kReceiptR2/result',
      );
      await tester.pumpAndSettle();

      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/warehouse/receipts/$kReceiptR2',
      );
      expect(find.byType(ReceiptDetailDialog), findsOneWidget);
      expect(find.byKey(const Key('inventory_top_toast_box')), findsNothing);
    });

    testWidgets('resize_detail_dialog_to_page', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts/$kReceiptPn01',
      );
      await tester.pumpAndSettle();

      expect(find.byType(ReceiptDetailDialog), findsOneWidget);
      expect(repo.getCallCount, 1);

      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();

      expect(find.byType(ReceiptDetailDialog), findsNothing);
      expect(find.text('PN-261201-01'), findsAtLeastNWidgets(1));
      expect(repo.getCallCount, 1);
    });

    testWidgets('deep_link_lines_empty_redirects_header', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts/new/lines',
      );
      await tester.pumpAndSettle();

      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/warehouse/receipts/new',
      );
    });

    testWidgets('deep_link_review_empty_redirects_header', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts/new/review',
      );
      await tester.pumpAndSettle();

      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/warehouse/receipts/new',
      );
    });

    testWidgets('leave_from_review_goes_tab_after_confirm', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(VButton, 'Lập phiếu nhận'));
      await tester.pumpAndSettle();

      // Bước 1: chọn NCC
      await tester.tap(find.text('Công ty TNHH Thú y An Việt'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(VButton, 'Tiếp tục: Hàng thực nhận'));
      await tester.pumpAndSettle();

      // Bước 2: thêm Amox
      await tester.enterText(find.byKey(const Key('add_product_search')), 'Amox');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      // Bấm crumb ở bước 2 → hỏi bỏ phiếu → Bỏ phiếu → về thẳng tab
      await tester.tap(find.text('Kho · Nhận hàng'));
      await tester.pumpAndSettle();
      expect(find.text('Bỏ phiếu đang lập?'), findsOneWidget);
      await tester.tap(find.widgetWithText(VButton, 'Bỏ phiếu'));
      await tester.pumpAndSettle();

      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/warehouse/receipts',
      );
    });

    testWidgets('leave_from_lines_narrow_back_one_step', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts/new',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Công ty TNHH Thú y An Việt'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(VButton, 'Tiếp tục'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Quay lại'));
      await tester.pumpAndSettle();
      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/warehouse/receipts/new',
      );
    });

    testWidgets('no_product_id_param', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts/new?product_id=p1',
      );
      await tester.pumpAndSettle();

      expect(find.text('Lập phiếu nhận'), findsOneWidget);
    });

    testWidgets('compare_from_drawer_keeps_draft_wide', (tester) async {
      getIt.unregister<GoodsReceiptRepository>();
      getIt.registerSingleton<GoodsReceiptRepository>(
        T7f5FakeGoodsReceiptRepository(),
      );

      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Công ty TNHH Thú y An Việt'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tiếp tục: Hàng thực nhận'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('add_product_search')),
        'Nobivac',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nobivac DHPPi').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('So sánh NCC'));
      await tester.pumpAndSettle();

      expect(find.byType(StockDetailWide), findsOneWidget);

      appRouter.pop();
      await tester.pumpAndSettle();

      expect(find.text('So sánh NCC'), findsOneWidget);
      expect(find.text('Nobivac DHPPi'), findsAtLeastNWidgets(1));
    });

    testWidgets('compare_from_editor_keeps_draft_narrow', (tester) async {
      getIt.unregister<GoodsReceiptRepository>();
      getIt.registerSingleton<GoodsReceiptRepository>(
        T7f5FakeGoodsReceiptRepository(),
      );

      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Công ty TNHH Thú y An Việt'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Thêm sản phẩm: tên, mã, mã vạch'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nobivac DHPPi').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('hộp').last);
      await tester.pumpAndSettle();

      expect(find.text('So sánh giá nhà cung cấp'), findsOneWidget);
      await tester.tap(find.text('So sánh giá nhà cung cấp'));
      await tester.pumpAndSettle();

      appRouter.pop();
      await tester.pumpAndSettle();

      expect(find.text('So sánh giá nhà cung cấp'), findsOneWidget);
      expect(find.text('Nobivac DHPPi'), findsAtLeastNWidgets(1));
    });

    testWidgets('review_with_invalid_line_redirects_lines', (tester) async {
      getIt.unregister<GoodsReceiptRepository>();
      getIt.registerSingleton<GoodsReceiptRepository>(
        T7f5FakeGoodsReceiptRepository(),
      );

      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Công ty TNHH Thú y An Việt'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tiếp tục: Hàng thực nhận'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('add_product_search')),
        'Tylosin',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tylosin 20%').last);
      await tester.pumpAndSettle();

      appRouter.go('/warehouse/receipts/new/review');
      await tester.pumpAndSettle();

      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/warehouse/receipts/new/lines',
      );
    });
  });
}
