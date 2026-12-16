import 'dart:async';

import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_detail_dialog.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_line_detail_sheet.dart';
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

  group('ReceiptDetailPage', () {
    testWidgets('detail_dialog_pn01', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts/$kReceiptPn01',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Phiếu nhận PN-261201-01', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.text('Công ty TNHH Thú y An Việt · HĐ 0001498 · 01/12/2026'),
        findsOneWidget,
      );
      expect(find.text('In phiếu'), findsOneWidget);
      expect(find.text('Đóng'), findsOneWidget);

      await tester.tap(find.text('Đóng'));
      await tester.pumpAndSettle();
      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/warehouse/receipts',
      );
    });

    testWidgets('detail_dialog_loading_title_from_extra', (tester) async {
      final pending = Completer<ReceiptDetail>();
      repo.detailPending = pending;

      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      appRouter.push('/warehouse/receipts/$kReceiptPn01', extra: 'PN-261201-01');
      await tester.pump();
      await tester.pump();

      expect(
        find.text('Phiếu nhận PN-261201-01', findRichText: true),
        findsOneWidget,
      );

      pending.complete(t7f4DetailPn01);
      await tester.pumpAndSettle();
    });

    testWidgets('detail_dialog_not_found', (tester) async {
      repo.detailError = const AppException(InventoryErrorCode.contextInvalid);

      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts/$kReceiptPn01',
      );
      await tester.pumpAndSettle();

      expect(find.text('Không tìm thấy phiếu nhận hàng.'), findsOneWidget);
      expect(
        find.text('Phiếu có thể đã bị xoá hoặc đường dẫn không đúng.'),
        findsOneWidget,
      );
      expect(find.text('Thử lại'), findsNothing);
    });

    testWidgets('detail_dialog_error_retry', (tester) async {
      repo.detailError = const AppException(AppErrorCode.network);

      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts/$kReceiptPn01',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Đã có lỗi xảy ra khi tải phiếu nhận.'),
        findsOneWidget,
      );
      expect(find.text('Thử lại'), findsOneWidget);

      repo.detailError = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();

      expect(repo.getCallCount, 2);
      expect(find.byType(ReceiptDetailDialog), findsOneWidget);
      expect(find.text('9.845.000 đ'), findsAtLeastNWidgets(1));
    });

    testWidgets('detail_narrow_pn01', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts/$kReceiptPn01',
      );
      await tester.pumpAndSettle();

      expect(find.text('PN-261201-01'), findsAtLeastNWidgets(1));
      expect(find.text('Công ty TNHH Thú y An Việt'), findsOneWidget);
      expect(find.text('Đã ghi nhận · tồn đã tăng'), findsOneWidget);
      expect(find.text('Tổng giá gốc'), findsOneWidget);
      expect(find.text('9.845.000 đ'), findsAtLeastNWidgets(1));
      expect(find.text('3 mặt hàng · 2 lô · Kho chính'), findsOneWidget);
      expect(find.text('Giá mua'), findsOneWidget);
      expect(find.text('9.588.000 đ'), findsOneWidget);
      expect(find.text('Chi phí (+)'), findsOneWidget);
      expect(find.text('257.000 đ'), findsOneWidget);
      expect(find.text('Chiết khấu (−)'), findsOneWidget);
      expect(find.text('0 đ'), findsOneWidget);
      expect(find.text('Hàng nhận'), findsOneWidget);
      expect(find.text('3 mặt hàng'), findsOneWidget);
      expect(
        find.text('35 hộp · 1 lô · 184.825 đ/hộp'),
        findsOneWidget,
      );
      expect(
        find.text('Tính vào Chiết khấu đạt mốc · An Việt 2026'),
        findsOneWidget,
      );
      expect(find.text('6.468.867 đ'), findsOneWidget);
      expect(
        find.text('9 gói · Không theo lô · 351.167 đ/gói'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Thông tin phiếu'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Thông tin phiếu'), findsOneWidget);
      expect(find.text('In phiếu'), findsOneWidget);
      expect(find.text('Chia sẻ'), findsOneWidget);
    });

    testWidgets('detail_narrow_line_sheet', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts/$kReceiptPn02',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nobivac DHPPi'));
      await tester.pumpAndSettle();

      expect(find.byType(ReceiptLineDetailSheet), findsOneWidget);
      expect(find.text('SP-000184 · 60 hộp'), findsOneWidget);
      expect(find.text('Các lô (2)'), findsOneWidget);
      expect(find.text('DH2602'), findsOneWidget);
      expect(find.text('40 hộp'), findsOneWidget);

      await tester.tap(find.byTooltip('Đóng'));
      await tester.pumpAndSettle();
      expect(find.byType(ReceiptLineDetailSheet), findsNothing);
    });

    testWidgets('detail_narrow_not_found_and_error_retry', (tester) async {
      repo.detailError = const AppException(InventoryErrorCode.contextInvalid);
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts/$kReceiptPn01',
      );
      await tester.pumpAndSettle();

      expect(find.text('Không tìm thấy phiếu nhận hàng.'), findsOneWidget);
      expect(find.text('In phiếu'), findsNothing);

      repo.detailError = const AppException(AppErrorCode.network);
      appRouter.go('/warehouse/receipts/$kReceiptPn02');
      await tester.pumpAndSettle();

      expect(
        find.text('Đã có lỗi xảy ra khi tải phiếu nhận.'),
        findsOneWidget,
      );
      expect(find.text('In phiếu'), findsNothing);

      repo.detailError = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('In phiếu'), findsOneWidget);
    });
  });
}
