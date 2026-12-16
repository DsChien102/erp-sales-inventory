import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_result_dialog.dart';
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

  Future<void> goThroughRecordFlow(
    WidgetTester tester, {
    required Size size,
  }) async {
    await pumpInventoryApp(
      tester,
      size: size,
      location: '/warehouse/receipts',
    );
    await tester.pumpAndSettle();

    appRouter.push('/warehouse/receipts/new');
    await tester.pumpAndSettle();

    repo.rows = [t7f4NewRowPn02, ...t7f4Receipts];
    repo.recordResult = t7f4ResultPn02Success;
    final res = await repo.record(idempotencyKey: 'flow-k1', payload: {});

    appRouter.go('/warehouse/receipts/${res.receiptId}/result', extra: res);
    await tester.pumpAndSettle();
  }

  group('ReceiptResultFlow', () {
    testWidgets('result_new_row_on_top_highlighted', (tester) async {
      await goThroughRecordFlow(tester, size: const Size(1280, 800));

      expect(repo.listCallCount, 2);
      expect(find.byKey(const Key('receipt_loading_row_0')), findsNothing);
      expect(find.text('Hiển thị 6 / 6 phiếu nhận'), findsOneWidget);

      final newRow = find.byKey(const Key('receipt_row_$kReceiptPn02'));
      expect(
        find.descendant(of: newRow, matching: find.text('3 / 3')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: newRow, matching: find.text('13.998.000 đ')),
        findsOneWidget,
      );

      final newBg = tester.widget<ColoredBox>(
        find.byKey(const Key('receipt_row_bg_$kReceiptPn02')),
      );
      expect(newBg.color, VColorScheme.light.surfaceBrand);

      // Pump 4s to dismiss toast cleanly
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('result_toast_above_dialog_once', (tester) async {
      await goThroughRecordFlow(tester, size: const Size(1280, 800));

      final toastBox = find.byKey(const Key('inventory_top_toast_box'));
      expect(toastBox, findsOneWidget);
      expect(toastBox.hitTestable(), findsOneWidget);
      expect(
        find.text('Đã ghi nhận phiếu PN-261201-02 · tồn kho đã tăng'),
        findsOneWidget,
      );

      final toastRect = tester.getRect(toastBox);
      final dialogRect = tester.getRect(find.byType(ReceiptResultDialog));
      expect(toastRect.top, lessThan(dialogRect.top));

      // Resize 1280 -> 1100 does not spawn a second toast
      tester.view.physicalSize = const Size(1100, 800);
      await tester.pumpAndSettle();
      expect(toastBox, findsOneWidget);

      // Auto dismiss after 4s
      await tester.pump(const Duration(seconds: 4));
      await tester.pump();
      expect(toastBox, findsNothing);
    });

    testWidgets('result_close_returns_tab_row_unhighlighted', (tester) async {
      await goThroughRecordFlow(tester, size: const Size(1280, 800));

      await tester.tap(find.byTooltip('Đóng'));
      await tester.pumpAndSettle();

      expect(
        appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
        '/warehouse/receipts',
      );
      final newBg = tester.widget<ColoredBox>(
        find.byKey(const Key('receipt_row_bg_$kReceiptPn02')),
      );
      expect(newBg.color, VColorScheme.light.surface);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('result_narrow_has_no_toast', (tester) async {
      await goThroughRecordFlow(tester, size: const Size(390, 844));

      expect(find.text('Đã nhận hàng'), findsOneWidget);
      expect(find.byKey(const Key('inventory_top_toast_box')), findsNothing);
    });
  });
}
