import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_cubit.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_header_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_flow_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/inventory_test_surface.dart';
import '../../support/t7f5_samples.dart';

void main() {
  Widget buildApp({
    required T7f5FakeGoodsReceiptRepository receiptRepo,
    required T7f5FakeSupplierProgramRepository programRepo,
    String initialLocation = '/warehouse/receipts/new',
    GoRouter? externalRouter,
  }) {
    final router = externalRouter ??
        GoRouter(
          initialLocation: initialLocation,
          routes: [
            GoRoute(
              path: '/warehouse',
              builder: (context, state) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => context.push('/warehouse/receipts/new'),
                    child: const Text('Nhận hàng'),
                  ),
                ),
              ),
            ),
            GoRoute(
              path: '/warehouse/receipts',
              builder: (context, state) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => context.push('/warehouse/receipts/new'),
                    child: const Text('+ Lập phiếu nhận'),
                  ),
                ),
              ),
            ),
            ShellRoute(
              builder: (context, state, child) => BlocProvider(
                create: (_) => ReceiptDraftCubit(
                  repository: receiptRepo,
                  programs: programRepo,
                )..load(),
                child: child,
              ),
              routes: [
                GoRoute(
                  path: '/warehouse/receipts/new',
                  builder: (context, state) => ReceiptHeaderPage(
                    onContinue: () => context.push('/warehouse/receipts/new/lines'),
                  ),
                ),
                GoRoute(
                  path: '/warehouse/receipts/new/lines',
                  builder: (context, state) => const Scaffold(
                    body: Text('LINES_STEP'),
                  ),
                ),
              ],
            ),
          ],
        );

    return MaterialApp.router(
      theme: VTheme.lightTheme,
      routerConfig: router,
    );
  }

  group('ReceiptHeaderPage (1280 & 390)', () {
    testWidgets('header_wide_layout', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7f5FakeGoodsReceiptRepository();
      final prog = T7f5FakeSupplierProgramRepository();
      await tester.pumpWidget(buildApp(receiptRepo: repo, programRepo: prog));
      await tester.pumpAndSettle();

      expect(find.text('Kho · Nhận hàng'), findsOneWidget);
      expect(find.text('Lập phiếu nhận'), findsOneWidget);
      expect(find.text('Thông tin phiếu'), findsOneWidget);
      expect(find.byType(InventoryFlowPage), findsOneWidget);
      expect(find.text('Nhà cung cấp *'), findsOneWidget);
      expect(find.text('Tìm tên nhà cung cấp'), findsOneWidget);
      expect(find.text('Nhập gần đây'), findsOneWidget);
      expect(find.text('Công ty TNHH Thú y An Việt'), findsOneWidget);
      expect(find.text('Nhập 01/12/2026'), findsOneWidget);
      expect(find.text('Chương trình đạt mốc'), findsOneWidget);
      expect(find.text('Chương trình đang chạy'), findsWidgets);
      expect(find.text('Mua lẻ / khác'), findsOneWidget);

      // Equal height in same row
      final r1 = tester.getRect(
        find.ancestor(
          of: find.text('Công ty TNHH Thú y An Việt'),
          matching: find.byType(InkWell),
        ).first,
      );
      final r2 = tester.getRect(
        find.ancestor(
          of: find.text('Đại lý Thuốc thú y Minh Dũng'),
          matching: find.byType(InkWell),
        ).first,
      );
      expect(r1.height, r2.height);
    });

    testWidgets('header_wide_select', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7f5FakeGoodsReceiptRepository();
      final prog = T7f5FakeSupplierProgramRepository();
      await tester.pumpWidget(buildApp(receiptRepo: repo, programRepo: prog));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Công ty CP Dược thú y Phương Nam'));
      await tester.pumpAndSettle();

      expect(find.text('Chọn nhà cung cấp để tiếp tục'), findsNothing);
      final btn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Tiếp tục: Hàng thực nhận'),
      );
      expect(btn.onPressed, isNotNull);
    });

    testWidgets('header_wide_disabled_reason', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        buildApp(
          receiptRepo: T7f5FakeGoodsReceiptRepository(),
          programRepo: T7f5FakeSupplierProgramRepository(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chọn nhà cung cấp để tiếp tục'), findsOneWidget);
      final btn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Tiếp tục: Hàng thực nhận'),
      );
      expect(btn.onPressed, isNull);
    });

    testWidgets('header_wide_search', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        buildApp(
          receiptRepo: T7f5FakeGoodsReceiptRepository(),
          programRepo: T7f5FakeSupplierProgramRepository(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('supplier_search_field')), 'Phương');
      await tester.pumpAndSettle();

      expect(find.text('Kết quả cho "Phương"'), findsOneWidget);
      expect(find.text('Công ty CP Dược thú y Phương Nam'), findsOneWidget);
      expect(find.text('Công ty TNHH Thú y An Việt'), findsNothing);

      await tester.tap(find.byTooltip('Xóa tìm kiếm'));
      await tester.pumpAndSettle();
      expect(find.text('Nhập gần đây'), findsOneWidget);
      expect(find.text('Công ty TNHH Thú y An Việt'), findsOneWidget);
    });

    testWidgets('header_wide_loading_skeleton', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final completer = Completer<ReceiptFormOptions>();
      await tester.pumpWidget(
        buildApp(
          receiptRepo: T7f5FakeGoodsReceiptRepository(formOptionsPending: completer),
          programRepo: T7f5FakeSupplierProgramRepository(),
        ),
      );
      await tester.pump();

      expect(find.byType(VSkeleton), findsWidgets);
      final btn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Tiếp tục: Hàng thực nhận'),
      );
      expect(btn.onPressed, isNull);
    });

    testWidgets('header_wide_load_failed_retry', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      final repo = T7f5FakeGoodsReceiptRepository(formOptionsError: Exception('fail'));
      await tester.pumpWidget(
        buildApp(
          receiptRepo: repo,
          programRepo: T7f5FakeSupplierProgramRepository(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Không thể tải dữ liệu'), findsOneWidget);
      repo.formOptionsError = null;
      await tester.tap(find.widgetWithText(VButton, 'Thử lại'));
      await tester.pumpAndSettle();

      expect(repo.formOptionsCallCount, 2);
      expect(find.text('Công ty TNHH Thú y An Việt'), findsOneWidget);
    });

    testWidgets('header_wide_cancel_clean_pops', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        buildApp(
          receiptRepo: T7f5FakeGoodsReceiptRepository(),
          programRepo: T7f5FakeSupplierProgramRepository(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VButton, 'Huỷ'));
      await tester.pumpAndSettle();

      expect(find.text('+ Lập phiếu nhận'), findsOneWidget);
    });

    testWidgets('header_wide_cancel_dirty_asks', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        buildApp(
          receiptRepo: T7f5FakeGoodsReceiptRepository(),
          programRepo: T7f5FakeSupplierProgramRepository(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Công ty TNHH Thú y An Việt'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VButton, 'Huỷ'));
      await tester.pumpAndSettle();
      expect(find.text('Bỏ phiếu đang lập?'), findsOneWidget);

      await tester.tap(find.widgetWithText(VButton, 'Ở lại'));
      await tester.pumpAndSettle();
      expect(find.text('Lập phiếu nhận'), findsOneWidget);

      await tester.tap(find.widgetWithText(VButton, 'Huỷ'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(VButton, 'Bỏ phiếu'));
      await tester.pumpAndSettle();
      expect(find.text('+ Lập phiếu nhận'), findsOneWidget);
    });

    testWidgets('header_wide_crumb_same_as_cancel', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        buildApp(
          receiptRepo: T7f5FakeGoodsReceiptRepository(),
          programRepo: T7f5FakeSupplierProgramRepository(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Công ty TNHH Thú y An Việt'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kho · Nhận hàng'));
      await tester.pumpAndSettle();
      expect(find.text('Bỏ phiếu đang lập?'), findsOneWidget);
      await tester.tap(find.widgetWithText(VButton, 'Bỏ phiếu'));
      await tester.pumpAndSettle();
      expect(find.text('+ Lập phiếu nhận'), findsOneWidget);
    });

    testWidgets('header_narrow_layout', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(
        buildApp(
          receiptRepo: T7f5FakeGoodsReceiptRepository(),
          programRepo: T7f5FakeSupplierProgramRepository(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nhận hàng'), findsOneWidget);
      expect(find.byTooltip('Đóng'), findsOneWidget);
      expect(find.text('Tìm nhà cung cấp'), findsOneWidget);
      expect(find.text('Gần đây'), findsOneWidget);
      expect(find.text('Nhập 01/12/2026'), findsOneWidget);
      expect(find.text('Không gắn nhà cung cấp'), findsOneWidget);
      expect(find.text('Chứng từ'), findsOneWidget);
      expect(find.text('Số hoá đơn / phiếu giao'), findsOneWidget);
      expect(find.widgetWithText(VButton, 'Tiếp tục'), findsOneWidget);
    });

    testWidgets('header_narrow_error_then_select', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(
        buildApp(
          receiptRepo: T7f5FakeGoodsReceiptRepository(),
          programRepo: T7f5FakeSupplierProgramRepository(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VButton, 'Tiếp tục'));
      await tester.pumpAndSettle();
      expect(find.text('Chọn nhà cung cấp trong danh sách.'), findsOneWidget);

      await tester.tap(find.text('Công ty TNHH Thú y An Việt'));
      await tester.pumpAndSettle();
      expect(find.text('Chọn nhà cung cấp trong danh sách.'), findsNothing);
      expect(
        find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.check),
        findsOneWidget,
      );
    });

    testWidgets('header_narrow_search_results', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(
        buildApp(
          receiptRepo: T7f5FakeGoodsReceiptRepository(),
          programRepo: T7f5FakeSupplierProgramRepository(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('supplier_search_field')), 'An');
      await tester.pumpAndSettle();
      expect(find.text('Kết quả'), findsOneWidget);
      expect(find.text('Công ty TNHH Thú y An Việt'), findsOneWidget);
    });

    testWidgets('header_narrow_loading', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      final completer = Completer<ReceiptFormOptions>();
      await tester.pumpWidget(
        buildApp(
          receiptRepo: T7f5FakeGoodsReceiptRepository(formOptionsPending: completer),
          programRepo: T7f5FakeSupplierProgramRepository(),
        ),
      );
      await tester.pump();
      expect(find.byType(InventoryLoading), findsOneWidget);
    });

    testWidgets('header_narrow_load_failed', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(
        buildApp(
          receiptRepo: T7f5FakeGoodsReceiptRepository(formOptionsError: Exception('fail')),
          programRepo: T7f5FakeSupplierProgramRepository(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Không thể tải dữ liệu'), findsOneWidget);
      expect(find.widgetWithText(VButton, 'Thử lại'), findsOneWidget);
    });

    testWidgets('header_close_dirty_asks', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(
        buildApp(
          receiptRepo: T7f5FakeGoodsReceiptRepository(),
          programRepo: T7f5FakeSupplierProgramRepository(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Công ty TNHH Thú y An Việt'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Đóng'));
      await tester.pumpAndSettle();
      expect(find.text('Bỏ phiếu đang lập?'), findsOneWidget);
    });

    testWidgets('close_from_hub_returns_hub', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(
        buildApp(
          receiptRepo: T7f5FakeGoodsReceiptRepository(),
          programRepo: T7f5FakeSupplierProgramRepository(),
          initialLocation: '/warehouse',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nhận hàng'));
      await tester.pumpAndSettle();
      expect(find.text('Gần đây'), findsOneWidget);

      await tester.tap(find.byTooltip('Đóng'));
      await tester.pumpAndSettle();
      expect(find.text('Nhận hàng'), findsOneWidget);
    });

    testWidgets('cancel_wide_returns_caller', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        buildApp(
          receiptRepo: T7f5FakeGoodsReceiptRepository(),
          programRepo: T7f5FakeSupplierProgramRepository(),
          initialLocation: '/warehouse/receipts',
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('+ Lập phiếu nhận'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(VButton, 'Huỷ'));
      await tester.pumpAndSettle();
      expect(find.text('+ Lập phiếu nhận'), findsOneWidget);
    });

    testWidgets('header_doc_no_kept_on_resize', (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(
        buildApp(
          receiptRepo: T7f5FakeGoodsReceiptRepository(),
          programRepo: T7f5FakeSupplierProgramRepository(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('receipt_doc_no')), 'HĐ 0001523');
      await tester.pumpAndSettle();

      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpAndSettle();

      final field = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const Key('receipt_doc_no')),
          matching: find.byType(TextField),
        ),
      );
      expect(field.controller?.text, 'HĐ 0001523');
    });
  });
}
