import 'package:erp/core/di/injection.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_detail_narrow.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_result_dialog.dart';
import 'package:erp/features/inventory/presentation/supplier_program/program_detail_page.dart';
import 'package:flutter/material.dart';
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

  Future<void> openResult(
    WidgetTester tester, {
    required Size size,
    required RecordReceiptResult result,
  }) async {
    await pumpInventoryApp(
      tester,
      size: size,
      location: '/warehouse/receipts',
    );
    await tester.pumpAndSettle();
    appRouter.go('/warehouse/receipts/${result.receiptId}/result', extra: result);
    await tester.pumpAndSettle();
  }

  group('ReceiptResultPage', () {
    testWidgets('result_dialog_success', (tester) async {
      await openResult(
        tester,
        size: const Size(1280, 800),
        result: t7f4ResultPn02Success,
      );

      final dialog = find.byType(ReceiptResultDialog);
      expect(dialog, findsOneWidget);
      expect(tester.getRect(dialog).top, 88);
      expect(tester.getRect(dialog).bottom, 768);
      expect(
        find.text('Phiếu nhận PN-261201-02', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('In phiếu'), findsOneWidget);
      expect(find.text('Xem tồn kho'), findsOneWidget);
      expect(find.text('Nhận tiếp'), findsOneWidget);
      expect(find.text('Chương trình đạt mốc'), findsNothing);

      // Pump 4s to clear auto-dismiss toast timer
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('result_dialog_reached', (tester) async {
      await openResult(
        tester,
        size: const Size(1280, 800),
        result: t7f4ResultPn02Reached,
      );

      expect(find.text('Chương trình đạt mốc'), findsOneWidget);
      expect(
        find.text('Chiết khấu đạt mốc · An Việt 2026 — có thể ghi nhận chiết khấu.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Xem chương trình'));
      await tester.pumpAndSettle();
      expect(find.byType(ProgramDetailPage), findsOneWidget);
      expect(
        appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
        '/warehouse/supplier-programs/$kProgramAvId',
      );
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('result_actions', (tester) async {
      await openResult(
        tester,
        size: const Size(1280, 800),
        result: t7f4ResultPn02Success,
      );

      await tester.tap(find.text('Xem tồn kho'));
      await tester.pumpAndSettle();
      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/warehouse/stock',
      );

      await openResult(
        tester,
        size: const Size(1280, 800),
        result: t7f4ResultPn02Success,
      );
      await tester.tap(find.text('Nhận tiếp'));
      await tester.pumpAndSettle();
      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/warehouse/receipts/new',
      );

      await openResult(
        tester,
        size: const Size(1280, 800),
        result: t7f4ResultPn02Success,
      );
      await tester.tap(find.byTooltip('Đóng'));
      await tester.pumpAndSettle();
      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/warehouse/receipts',
      );
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('result_narrow_success', (tester) async {
      await openResult(
        tester,
        size: const Size(390, 844),
        result: t7f4ResultPn02Success,
      );

      expect(find.text('Đã nhận hàng'), findsOneWidget);
      expect(
        find.text('Đã ghi nhận PN-261201-02', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.text('Công ty TNHH Thú y An Việt · giá gốc 13.998.000 đ'),
        findsOneWidget,
      );
      expect(find.text('Tồn kho đã tăng'), findsOneWidget);
      expect(find.text('120 → 180 hộp'), findsOneWidget);
      expect(find.text('41 → 65 hộp'), findsOneWidget);
      expect(find.text('14 → 26 lọ'), findsOneWidget);
      expect(find.text('Phiếu'), findsOneWidget);
      expect(find.text('HĐ 0001523'), findsOneWidget);
      expect(find.text('Phạm Thu Hà'), findsOneWidget);
      expect(find.text('01/12/2026'), findsOneWidget);
      expect(find.text('3 dòng (3 lô)'), findsOneWidget);
      expect(find.text('Xem phiếu PN-261201-02'), findsOneWidget);
      expect(find.text('Xem tồn kho'), findsOneWidget);
      expect(find.text('Nhận tiếp'), findsOneWidget);
      expect(find.byKey(const Key('inventory_top_toast_box')), findsNothing);
    });

    testWidgets('result_narrow_reached', (tester) async {
      await openResult(
        tester,
        size: const Size(390, 844),
        result: t7f4ResultPn02Reached,
      );

      expect(find.text('Đạt mốc'), findsOneWidget);
      expect(find.text('Chiết khấu đạt mốc · An Việt 2026'), findsOneWidget);
      expect(find.text('Xem chương trình'), findsOneWidget);
    });

    testWidgets('result_narrow_view_receipt_push_back', (tester) async {
      await openResult(
        tester,
        size: const Size(390, 844),
        result: t7f4ResultPn02Success,
      );

      await tester.tap(find.text('Xem phiếu PN-261201-02'));
      await tester.pumpAndSettle();

      expect(find.byType(ReceiptDetailNarrow), findsOneWidget);
      expect(find.text('PN-261201-02'), findsOneWidget);

      await tester.tap(find.byTooltip('Quay lại'));
      await tester.pumpAndSettle();

      expect(find.text('Đã nhận hàng'), findsOneWidget);
    });

    testWidgets('result_narrow_no_stock_changes_hides_section', (tester) async {
      const noChanges = RecordReceiptResult(
        receiptId: kReceiptPn02,
        receiptNo: 'PN-261201-02',
        supplierName: 'Công ty TNHH Thú y An Việt',
        businessDate: '2026-12-01',
        lineCount: 1,
        lotCount: 0,
        landedTotalVnd: 100000,
        createdByName: 'Phạm Thu Hà',
        stockChanges: [],
        reachedPrograms: [],
      );
      await openResult(
        tester,
        size: const Size(390, 844),
        result: noChanges,
      );

      expect(find.text('Tồn kho đã tăng'), findsNothing);
      expect(find.text('1 dòng (không theo lô)'), findsOneWidget);
    });

    testWidgets('result_close_narrow_goes_list', (tester) async {
      await openResult(
        tester,
        size: const Size(390, 844),
        result: t7f4ResultPn02Success,
      );

      await tester.tap(find.byTooltip('Đóng'));
      await tester.pumpAndSettle();
      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/warehouse/receipts',
      );
    });
  });
}
