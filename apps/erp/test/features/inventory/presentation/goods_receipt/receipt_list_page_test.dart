import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_router_harness.dart';
import '../../support/t7f4_samples.dart';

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

  group('ReceiptListWide (1280x800)', () {
    testWidgets('web_side_column', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      expect(find.text('Nhà cung cấp'), findsOneWidget);
      final allTile = find.byKey(const Key('receipt_supplier_all'));
      expect(allTile, findsOneWidget);
      expect(
        find.descendant(of: allTile, matching: find.text('Tất cả NCC')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: allTile, matching: find.text('5')),
        findsOneWidget,
      );
      final allContainer = tester.widget<Container>(
        find.descendant(
          of: allTile,
          matching: find.byKey(const Key('receipt_supplier_bg_all')),
        ),
      );
      expect(
        (allContainer.decoration! as BoxDecoration).color,
        VColorScheme.light.surfaceBrand,
      );

      final avTile = find.byKey(const Key('receipt_supplier_$kSupAv'));
      expect(
        find.descendant(
          of: avTile,
          matching: find.text('Công ty TNHH Thú y An Việt'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: avTile, matching: find.text('2')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('receipt_supplier_$kSupMd')),
          matching: find.text('Đại lý Thuốc thú y Minh Dũng'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('receipt_supplier_$kSupPn')),
          matching: find.text('Công ty CP Dược thú y Phương Nam'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('receipt_supplier_$kSupLe')),
          matching: find.text('Mua lẻ / khác'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('web_tool_row', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Tìm theo số phiếu, chứng từ, NCC...'),
        findsOneWidget,
      );
      expect(find.text('/'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byType(DropdownButton), findsNothing);

      await tester.tap(find.text('Lập phiếu nhận'));
      await tester.pumpAndSettle();
      expect(
        appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
        '/warehouse/receipts/new',
      );
    });

    testWidgets('web_table', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      expect(find.text('Số phiếu'), findsOneWidget);
      expect(find.text('Ngày nhận'), findsOneWidget);
      expect(find.text('Dòng / Lô'), findsOneWidget);
      expect(find.text('Người nhận'), findsOneWidget);
      expect(find.text('Tổng giá gốc'), findsOneWidget);

      final r1 = find.byKey(const Key('receipt_row_$kReceiptPn01'));
      expect(
        find.descendant(of: r1, matching: find.text('PN-261201-01')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: r1,
          matching: find.text('Công ty TNHH Thú y An Việt'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: r1, matching: find.text('01/12/2026')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: r1, matching: find.text('3 / 2')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: r1, matching: find.text('Phạm Thu Hà')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: r1, matching: find.text('9.845.000 đ')),
        findsOneWidget,
      );

      final r3 = find.byKey(const Key('receipt_row_$kReceiptR3'));
      expect(
        find.descendant(of: r3, matching: find.text('1 / 0')),
        findsOneWidget,
      );

      expect(find.text('Hiển thị 5 / 5 phiếu nhận'), findsOneWidget);
    });

    testWidgets('web_filter_supplier', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('receipt_supplier_$kSupAv')));
      await tester.pumpAndSettle();

      expect(find.text('Hiển thị 2 / 5 phiếu nhận'), findsOneWidget);
      expect(find.byKey(const Key('receipt_row_$kReceiptPn01')), findsOneWidget);
      expect(find.byKey(const Key('receipt_row_$kReceiptR4')), findsOneWidget);
      expect(find.byKey(const Key('receipt_row_$kReceiptR2')), findsNothing);

      final avContainer = tester.widget<Container>(
        find.byKey(const Key('receipt_supplier_bg_$kSupAv')),
      );
      expect(
        (avContainer.decoration! as BoxDecoration).color,
        VColorScheme.light.surfaceBrand,
      );
    });

    testWidgets('web_query_supplier_preselected', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts?supplier_id=$kSupAv',
      );
      await tester.pumpAndSettle();

      expect(find.text('Hiển thị 2 / 5 phiếu nhận'), findsOneWidget);
      final avContainer = tester.widget<Container>(
        find.byKey(const Key('receipt_supplier_bg_$kSupAv')),
      );
      expect(
        (avContainer.decoration! as BoxDecoration).color,
        VColorScheme.light.surfaceBrand,
      );
    });

    testWidgets('web_search', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      // Press "/" to focus search field
      await tester.sendKeyEvent(LogicalKeyboardKey.slash);
      await tester.pump();
      await tester.enterText(find.byType(TextField), '1128');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('receipt_row_$kReceiptR2')), findsOneWidget);
      expect(find.byKey(const Key('receipt_row_$kReceiptPn01')), findsNothing);
      expect(find.text('Hiển thị 1 / 5 phiếu nhận'), findsOneWidget);

      await tester.tap(find.byTooltip('Xóa tìm kiếm'));
      await tester.pumpAndSettle();
      expect(find.text('Hiển thị 5 / 5 phiếu nhận'), findsOneWidget);
    });

    testWidgets('web_no_result', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'xyz');
      await tester.pumpAndSettle();

      expect(find.text('Không tìm thấy phiếu nhận phù hợp.'), findsOneWidget);

      await tester.tap(find.text('Xóa tìm kiếm và bộ lọc'));
      await tester.pumpAndSettle();

      expect(find.text('Hiển thị 5 / 5 phiếu nhận'), findsOneWidget);
      final allContainer = tester.widget<Container>(
        find.byKey(const Key('receipt_supplier_bg_all')),
      );
      expect(
        (allContainer.decoration! as BoxDecoration).color,
        VColorScheme.light.surfaceBrand,
      );
    });

    testWidgets('web_row_opens_dialog_highlight', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('receipt_row_$kReceiptPn01')));
      await tester.pumpAndSettle();

      expect(
        appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
        '/warehouse/receipts/$kReceiptPn01',
      );
      final rowBg = tester.widget<ColoredBox>(
        find.byKey(const Key('receipt_row_bg_$kReceiptPn01')),
      );
      expect(rowBg.color, VColorScheme.light.surfaceBrand);

      await tester.tap(find.text('Đóng'));
      await tester.pumpAndSettle();

      final rowBgAfter = tester.widget<ColoredBox>(
        find.byKey(const Key('receipt_row_bg_$kReceiptPn01')),
      );
      expect(rowBgAfter.color, VColorScheme.light.surface);
    });

    testWidgets('web_empty_start_card', (tester) async {
      repo.rows = [];
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      expect(find.text('Chưa có phiếu nhận hàng nào.'), findsOneWidget);
      expect(find.text('Lập phiếu nhận'), findsOneWidget);
      expect(find.text('Nhà cung cấp'), findsNothing);
    });

    testWidgets('web_loading_skeleton', (tester) async {
      repo.listPending = Completer<List<ReceiptListRow>>();
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts',
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('Số phiếu'), findsOneWidget);
      expect(find.text('Nhà cung cấp'), findsNothing);
      expect(find.byKey(const Key('receipt_loading_row_0')), findsOneWidget);
      expect(find.byKey(const Key('receipt_loading_row_4')), findsOneWidget);
    });

    testWidgets('web_error_retry', (tester) async {
      repo.listError = const AppException(AppErrorCode.network);
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Không tải được danh sách phiếu nhận.'),
        findsOneWidget,
      );
      expect(find.text('Thử lại'), findsOneWidget);

      repo.listError = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();

      expect(repo.listCallCount, 2);
      expect(find.text('Hiển thị 5 / 5 phiếu nhận'), findsOneWidget);
    });

    testWidgets('web_only_rows_scroll', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 500),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      final fixed = [
        find.byKey(const Key('warehouse_tab_receipts')),
        find.byKey(const Key('receipt_supplier_all')),
        find.text('Lập phiếu nhận'),
        find.text('Tổng giá gốc'),
        find.text('Hiển thị 5 / 5 phiếu nhận'),
      ];
      final before = [for (final f in fixed) tester.getTopLeft(f)];
      final row = find.byKey(const Key('receipt_row_$kReceiptPn01'));
      final top = tester.getTopLeft(row).dy;

      await tester.drag(row, const Offset(0, -40));
      await tester.pumpAndSettle();

      expect([for (final f in fixed) tester.getTopLeft(f)], before);
      expect(tester.getTopLeft(row).dy, lessThan(top));
    });

    testWidgets('web_1024_no_overflow', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1024, 768),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      expect(find.text('Hiển thị 5 / 5 phiếu nhận'), findsOneWidget);
    });
  });

  group('ReceiptListNarrow (390x844)', () {
    testWidgets('narrow_app_bar', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      expect(find.text('Phiếu nhận hàng'), findsOneWidget);
      expect(find.byTooltip('Quay về Kho'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);

      await tester.tap(find.byTooltip('Nhận hàng'));
      await tester.pumpAndSettle();
      expect(
        appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
        '/warehouse/receipts/new',
      );
    });

    testWidgets('narrow_search_band', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      expect(find.text('Số phiếu, chứng từ, nhà cung cấp'), findsOneWidget);
      expect(find.text('Tất cả NCC'), findsNothing);
    });

    testWidgets('narrow_rows', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      expect(find.text('5 phiếu · mới nhất trước'), findsOneWidget);

      final r1 = find.byKey(const Key('receipt_row_$kReceiptPn01'));
      expect(find.descendant(of: r1, matching: find.text('01')), findsOneWidget);
      expect(
        find.descendant(of: r1, matching: find.text('Th12')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: r1, matching: find.text('Thú y An Việt')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: r1, matching: find.text('PN-261201-01')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: r1,
          matching: find.text('3 dòng · 2 lô · Phạm Thu Hà'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: r1, matching: find.text('9.845.000 đ')),
        findsOneWidget,
      );

      final r3 = find.byKey(const Key('receipt_row_$kReceiptR3'));
      expect(
        find.descendant(
          of: r3,
          matching: find.text('1 dòng · không theo lô · Lê Quốc Bảo'),
        ),
        findsOneWidget,
      );

      expect(find.text('Mua lẻ / khác'), findsOneWidget);
    });

    testWidgets('narrow_supplier_subtitle', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts?supplier_id=$kSupAv',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Nhà cung cấp: Công ty TNHH Thú y An Việt'),
        findsOneWidget,
      );
      expect(find.text('2 phiếu · mới nhất trước'), findsOneWidget);
    });

    testWidgets('narrow_supplier_without_receipts', (tester) async {
      repo.rows = t7f4Receipts.where((r) => r.supplierId != kSupPn).toList();
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts?supplier_id=$kSupPn',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Nhà cung cấp: Công ty CP Dược thú y Phương Nam'),
        findsOneWidget,
      );
      expect(find.text('Không tìm thấy phiếu nhận phù hợp.'), findsOneWidget);
    });

    testWidgets('narrow_search_clear', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '1128');
      await tester.pumpAndSettle();
      expect(find.text('1 phiếu · mới nhất trước'), findsOneWidget);

      await tester.tap(find.byTooltip('Xóa tìm kiếm'));
      await tester.pumpAndSettle();
      expect(find.text('5 phiếu · mới nhất trước'), findsOneWidget);
    });

    testWidgets('narrow_no_result', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'xyz');
      await tester.pumpAndSettle();
      expect(find.text('Không tìm thấy phiếu nhận phù hợp.'), findsOneWidget);
    });

    testWidgets('narrow_empty', (tester) async {
      repo.rows = [];
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      expect(find.text('Chưa có phiếu nhận hàng nào.'), findsOneWidget);
    });

    testWidgets('narrow_loading_spinner', (tester) async {
      repo.listPending = Completer<List<ReceiptListRow>>();
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: appRouter),
      );
      appRouter.go('/warehouse/receipts');
      await tester.pump();
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('narrow_error_retry', (tester) async {
      repo.listError = const AppException(AppErrorCode.network);
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Không tải được danh sách phiếu nhận.'),
        findsOneWidget,
      );

      repo.listError = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('5 phiếu · mới nhất trước'), findsOneWidget);
    });

    testWidgets('narrow_row_opens_detail', (tester) async {
      final pending = Completer<ReceiptDetail>();
      repo.detailPending = pending;

      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('receipt_row_$kReceiptPn01')));
      await tester.pump();
      await tester.pump();

      expect(
        find.descendant(
          of: find.byType(VAppBar),
          matching: find.text('PN-261201-01'),
        ),
        findsOneWidget,
      );
      pending.complete(t7f4DetailPn01);
      await tester.pumpAndSettle();
    });

    testWidgets('narrow_back_from_hub', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('hub_tile_receipts')));
      await tester.pumpAndSettle();
      expect(find.text('Phiếu nhận hàng'), findsOneWidget);

      await tester.tap(find.byTooltip('Quay về Kho'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('hub_tile_receipts')), findsOneWidget);
    });
  });
}
