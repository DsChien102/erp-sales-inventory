import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_router_harness.dart';
import '../../support/t7f6_samples.dart';

class _DelayedCreateRepo extends FakeStocktakeRepository {
  final Completer<StocktakeFormOptions> completer = Completer();

  @override
  Future<StocktakeFormOptions> formOptions() => completer.future;
}

void main() {
  late FakeStocktakeRepository repo;

  setUp(() async {
    await setUpInventoryRouterTest();
    repo = FakeStocktakeRepository();
    getIt.unregister<StocktakeRepository>();
    getIt.registerSingleton<StocktakeRepository>(repo);
  });

  tearDown(() async {
    await tearDownInventoryRouterTest();
  });

  group('StocktakeCreateWide (1280x800)', () {
    testWidgets('create_wide_all', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      expect(find.text('Kho · Kiểm kê'), findsOneWidget);
      expect(find.text('Tạo phiên kiểm kê'), findsOneWidget);
      expect(find.text('Tạo phiên'), findsOneWidget);
      expect(find.text('Đếm mù'), findsOneWidget);
      expect(find.text('Đếm lại'), findsOneWidget);
      expect(find.text('Ghi nhận'), findsOneWidget);

      final card = tester.getSize(find.byKey(const Key('stocktake_create_card')));
      expect(card.width, 720);

      expect(find.textContaining('Phạm vi'), findsOneWidget);
      expect(find.text('Toàn kho'), findsOneWidget);
      expect(find.text('10 mặt hàng · 8 sản phẩm'), findsOneWidget);

      final h1 = tester.getSize(find.byKey(const Key('scope_tile_ALL'))).height;
      final h2 = tester.getSize(find.byKey(const Key('scope_tile_PRODUCT'))).height;
      final h3 = tester.getSize(find.byKey(const Key('scope_tile_LOT'))).height;
      expect(h1, equals(h2));
      expect(h2, equals(h3));

      expect(find.text('Lê Quốc Bảo'), findsOneWidget);
      expect(find.text('Nhân viên kho'), findsOneWidget);
      expect(find.text('Phạm Thu Hà'), findsOneWidget);
      expect(find.text('Chủ cửa hàng'), findsOneWidget);

      expect(find.text('Kiểm kê định kỳ'), findsWidgets);
      expect(
        find.text(
          'Đếm mù: người đếm không thấy số sổ cho tới khi nộp lần đếm đầu. Hàng vẫn bán, nhận bình thường trong lúc kiểm.',
        ),
        findsOneWidget,
      );
      expect(find.text('Sẽ đếm 10 mặt hàng'), findsOneWidget);
      expect(find.text('Huỷ'), findsOneWidget);
      final openBtn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Mở phiên kiểm kê'),
      );
      expect(openBtn.onPressed, isNotNull);
    });

    testWidgets('create_wide_product_pick', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('scope_tile_PRODUCT')));
      await tester.pumpAndSettle();

      expect(find.text('Tìm sản phẩm theo tên, mã'), findsOneWidget);
      expect(find.text('Chọn phạm vi cụ thể'), findsOneWidget);
      expect(
        tester.widget<VButton>(find.widgetWithText(VButton, 'Mở phiên kiểm kê')).onPressed,
        isNull,
      );

      final searchFinder = find.byKey(const Key('stocktake_scope_search'));
      await tester.tap(searchFinder);
      await tester.enterText(searchFinder, 'Tylo');
      await tester.pumpAndSettle();

      expect(find.text('Tylosin 20%'), findsOneWidget);
      expect(find.text('SP-000122 · 2 mặt hàng'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(
        find.text('SP-000122 · Lô TY2408, TY2511 · 2 mặt hàng'),
        findsOneWidget,
      );
      expect(find.text('Đổi'), findsOneWidget);
      expect(find.text('Sẽ đếm 2 mặt hàng'), findsOneWidget);
    });

    testWidgets('create_wide_change_target', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new?productId=$kT7F6ProdNobivac',
      );
      await tester.pumpAndSettle();

      expect(find.text('Đổi'), findsOneWidget);
      await tester.tap(find.text('Đổi'));
      await tester.pumpAndSettle();

      final searchFinder = find.byKey(const Key('stocktake_scope_search'));
      expect(searchFinder, findsOneWidget);
      final tf = tester.widget<TextField>(searchFinder);
      expect(tf.controller?.text, '');
      expect(tf.focusNode?.hasFocus, isTrue);
    });

    testWidgets('create_wide_lot_dropdown', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('scope_tile_LOT')));
      await tester.pumpAndSettle();

      final searchFinder = find.byKey(const Key('stocktake_scope_search'));
      await tester.tap(searchFinder);
      await tester.enterText(searchFinder, 'TY');
      await tester.pumpAndSettle();

      expect(find.text('Tylosin 20% · Lô TY2408'), findsOneWidget);
      await tester.tap(find.text('Tylosin 20% · Lô TY2408'));
      await tester.pumpAndSettle();

      expect(find.text('Hết hạn 31/10/2026 · 1 mặt hàng'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is VIcon && w.icon == VIcons.warning && w.size == 20,
        ),
        findsOneWidget,
      );
    });

    testWidgets('create_wide_from_expired', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new?lotId=$kT7F6LotTY2408',
      );
      await tester.pumpAndSettle();

      expect(find.text('Tylosin 20% · Lô TY2408'), findsOneWidget);
      expect(
        find.text('Hết hạn 31/10/2026 · mở từ Chi tiết tồn · 1 mặt hàng'),
        findsOneWidget,
      );
    });

    testWidgets('create_wide_reason_chip', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nghi lệch tồn'));
      await tester.pumpAndSettle();

      final tf = tester.widget<VTextField>(
        find.byKey(const Key('stocktake_reason_field')),
      );
      expect(tf.controller?.text, 'Nghi lệch tồn');
    });

    testWidgets('create_wide_reason_empty', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('stocktake_reason_field')),
        '',
      );
      await tester.pumpAndSettle();

      expect(find.text('Nhập lý do kiểm kê'), findsNWidgets(3));
      expect(
        tester.widget<VButton>(find.widgetWithText(VButton, 'Mở phiên kiểm kê')).onPressed,
        isNull,
      );
    });

    testWidgets('create_wide_counter', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('counter_tile_$kT7F6UserHa')));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VButton, 'Mở phiên kiểm kê'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(VButton, 'Mở phiên'));
      await tester.pumpAndSettle();

      expect(repo.openCalls.single.counterUserId, kT7F6UserHa);
    });

    testWidgets('create_wide_conflict_local', (tester) async {
      repo.formOptionsData = t7f6SampleFormOptions(
        openSessions: const [kT7F6OpenAllSession],
      );
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      expect(find.text('Phạm vi đang có phiên khác'), findsOneWidget);
      expect(
        find.text(
          'KK-261201-01 đang kiểm Toàn kho. Mở phiên đó hoặc chọn phạm vi khác.',
        ),
        findsOneWidget,
      );
      expect(find.text('Chọn phạm vi khác'), findsOneWidget);
      expect(
        tester.widget<VButton>(find.widgetWithText(VButton, 'Mở phiên kiểm kê')).onPressed,
        isNull,
      );
      expect(repo.openCalls, isEmpty);
    });

    testWidgets('create_wide_conflict_open_recount', (tester) async {
      repo.formOptionsData = t7f6SampleFormOptions(
        openSessions: const [
          StocktakeOpenSession(
            sessionId: kT7F6Session2Id,
            code: 'KK-261128-02',
            scopeLabel: 'Tylosin 20%',
            status: StocktakeStatus.recount,
            scopeKind: StocktakeScopeKind.product,
            productIds: [kT7F6ProdTylosin],
          ),
        ],
      );
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mở phiên đang kiểm'));
      await tester.pumpAndSettle();
      expect(
        appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
        '/warehouse/stocktakes/$kT7F6Session2Id/recount',
      );
    });

    testWidgets('create_wide_confirm_and_open', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VButton, 'Mở phiên kiểm kê'));
      await tester.pumpAndSettle();

      expect(find.text('Mở phiên kiểm kê?'), findsOneWidget);
      expect(
        find.text(
          'Phiên sẽ đếm 10 mặt hàng. Hàng vẫn bán, nhận bình thường trong lúc kiểm.',
        ),
        findsOneWidget,
      );
      expect(find.text('Quay lại'), findsOneWidget);
      expect(find.text('Mở phiên'), findsOneWidget);

      await tester.tap(find.widgetWithText(VButton, 'Mở phiên'));
      await tester.pumpAndSettle();

      expect(repo.openCalls, hasLength(1));
      expect(
        appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
        '/warehouse/stocktakes/$kT7F6Session1Id/count',
      );
    });

    testWidgets('create_wide_submit_error', (tester) async {
      repo.openError = const AppException(
        AppErrorCode.network,
        serverMessage: 'offline',
      );
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VButton, 'Mở phiên kiểm kê'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(VButton, 'Mở phiên'));
      await tester.pumpAndSettle();

      expect(
        find.text('Không mở được phiên. Kiểm tra kết nối rồi thử lại.'),
        findsOneWidget,
      );
      expect(
        tester.widget<VButton>(find.widgetWithText(VButton, 'Mở phiên kiểm kê')).onPressed,
        isNotNull,
      );

      repo.openError = null;
      await tester.tap(find.widgetWithText(VButton, 'Mở phiên kiểm kê'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(VButton, 'Mở phiên'));
      await tester.pumpAndSettle();

      expect(repo.openCalls, hasLength(2));
      expect(
        repo.openCalls[0].idempotencyKey,
        repo.openCalls[1].idempotencyKey,
      );
    });

    testWidgets('create_wide_scope_empty_error', (tester) async {
      repo.openError = const AppException(
        InventoryErrorCode.stocktakeScopeEmpty,
        serverMessage: 'Kho chưa có hàng trong phạm vi này để kiểm kê.',
      );
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VButton, 'Mở phiên kiểm kê'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(VButton, 'Mở phiên'));
      await tester.pumpAndSettle();

      expect(
        find.text('Kho chưa có hàng trong phạm vi này để kiểm kê.'),
        findsOneWidget,
      );
    });

    testWidgets('create_wide_loading', (tester) async {
      final delayed = _DelayedCreateRepo();
      getIt.unregister<StocktakeRepository>();
      getIt.registerSingleton<StocktakeRepository>(delayed);

      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes',
      );
      appRouter.push('/warehouse/stocktakes/new');
      await tester.pump();
      await tester.pump();

      expect(
        find.byKey(const Key('stocktake_create_loading')),
        findsOneWidget,
      );
      expect(
        tester.widget<VButton>(find.widgetWithText(VButton, 'Mở phiên kiểm kê')).onPressed,
        isNull,
      );

      delayed.completer.complete(t7f6SampleFormOptions());
      await tester.pumpAndSettle();
    });

    testWidgets('create_wide_error_retry', (tester) async {
      repo.formOptionsError = const AppException(
        AppErrorCode.network,
        serverMessage: 'offline',
      );
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      expect(find.text('Không tải được dữ liệu kiểm kê'), findsOneWidget);
      expect(find.text('Kiểm tra kết nối rồi thử lại.'), findsOneWidget);

      repo.formOptionsError = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Toàn kho'), findsOneWidget);
    });

    testWidgets('create_wide_cancel_pops', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tạo phiên kiểm kê'));
      await tester.pumpAndSettle();
      expect(
        appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
        '/warehouse/stocktakes/new',
      );

      await tester.tap(find.text('Huỷ'));
      await tester.pumpAndSettle();
      expect(
        appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
        '/warehouse/stocktakes',
      );
    });

    testWidgets('create_wide_crumb_goes_tab', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kho · Kiểm kê'));
      await tester.pumpAndSettle();
      expect(
        appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
        '/warehouse/stocktakes',
      );
    });

    testWidgets('create_reason_kept_on_resize', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('stocktake_reason_field')),
        'Kiểm đột xuất',
      );
      await tester.pumpAndSettle();

      await tester.binding.setSurfaceSize(const Size(390, 844));
      await tester.pumpAndSettle();

      expect(find.text('Kiểm đột xuất'), findsOneWidget);
    });
  });

  group('StocktakeCreateNarrow (390x844)', () {
    testWidgets('create_narrow_all', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      expect(find.text('Tạo phiên kiểm kê'), findsOneWidget);
      expect(find.byTooltip('Đóng'), findsOneWidget);
      expect(find.text('Đếm mù'), findsNothing);

      expect(find.text('Kiểm kê gì'), findsOneWidget);
      expect(find.text('Toàn kho'), findsOneWidget);
      expect(find.text('Sản phẩm'), findsOneWidget);
      expect(find.text('Lô'), findsOneWidget);

      final bigCount = tester.widget<Text>(find.text('10'));
      expect(bigCount.style?.fontSize, 34);
      expect(bigCount.style?.color, VColorScheme.light.textBrand);
      expect(find.text('mặt hàng sẽ được đếm'), findsOneWidget);
      expect(
        find.text('Toàn bộ sản phẩm × lô đang có trong kho'),
        findsOneWidget,
      );
      expect(find.text('Amox 500'), findsOneWidget);
      expect(find.text('Xem cả 10 mặt hàng'), findsOneWidget);

      expect(find.text('Thông tin phiên'), findsOneWidget);
      expect(find.text('Người đếm'), findsOneWidget);
      expect(find.text('Lê Quốc Bảo'), findsOneWidget);
      expect(find.text('Lý do kiểm kê'), findsOneWidget);
      expect(
        find.text(
          'Hàng vẫn bán, nhận bình thường trong lúc kiểm; chênh lệch tính theo tồn lúc ghi nhận.',
        ),
        findsOneWidget,
      );
      expect(find.text('Mở phiên · 10 mặt hàng'), findsOneWidget);
    });

    testWidgets('create_narrow_product_unpicked', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sản phẩm'));
      await tester.pumpAndSettle();

      expect(find.text('Chọn sản phẩm'), findsOneWidget);
      expect(find.text('Bắt buộc với phạm vi này'), findsOneWidget);
      expect(find.text('mặt hàng sẽ được đếm'), findsNothing);
      expect(find.text('Chọn sản phẩm cần kiểm'), findsOneWidget);
      expect(
        tester.widget<VButton>(find.widgetWithText(VButton, 'Mở phiên kiểm kê')).onPressed,
        isNull,
      );
    });

    testWidgets('create_narrow_lot_unpicked', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lô'));
      await tester.pumpAndSettle();

      expect(find.text('Chọn lô'), findsOneWidget);
      expect(find.text('Chọn lô cần kiểm'), findsOneWidget);
    });

    testWidgets('create_narrow_scope_sheet', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sản phẩm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chọn sản phẩm'));
      await tester.pumpAndSettle();

      expect(find.text('Chọn phạm vi'), findsOneWidget);
      expect(find.text('Tìm kiếm'), findsOneWidget);
      expect(find.text('SP-000184 · 2 mặt hàng'), findsOneWidget);

      await tester.tap(find.text('Nobivac DHPPi'));
      await tester.pumpAndSettle();

      expect(find.text('Nobivac DHPPi'), findsWidgets);
      expect(find.text('Đổi'), findsOneWidget);
      expect(find.text('mặt hàng sẽ được đếm'), findsOneWidget);
      expect(find.text('Mọi lô của sản phẩm đã chọn'), findsOneWidget);
      expect(find.textContaining('Xem cả'), findsNothing);
    });

    testWidgets('create_narrow_from_expired', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/new?lotId=$kT7F6LotTY2408',
      );
      await tester.pumpAndSettle();

      expect(find.text('Tylosin 20% · Lô TY2408'), findsWidgets);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('Riêng lô đã chọn'), findsOneWidget);
      expect(find.text('Mở phiên · 1 mặt hàng'), findsOneWidget);
    });

    testWidgets('create_narrow_reason_empty', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('stocktake_reason_field')),
        '',
      );
      await tester.pumpAndSettle();

      expect(find.text('Nhập lý do kiểm kê'), findsNWidgets(3));
    });

    testWidgets('create_narrow_conflict', (tester) async {
      repo.formOptionsData = t7f6SampleFormOptions(
        openSessions: const [kT7F6OpenAllSession],
      );
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      expect(find.text('Phạm vi đang có phiên khác'), findsOneWidget);
      expect(find.text('Mở phiên đang kiểm'), findsOneWidget);
      expect(find.text('Chọn phạm vi khác'), findsNothing);
      expect(
        tester.widget<VButton>(find.widgetWithText(VButton, 'Mở phiên · 10 mặt hàng')).onPressed,
        isNull,
      );
    });

    testWidgets('create_narrow_submit_error', (tester) async {
      repo.openError = const AppException(
        AppErrorCode.network,
        serverMessage: 'offline',
      );
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VButton, 'Mở phiên · 10 mặt hàng'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(VButton, 'Mở phiên'));
      await tester.pumpAndSettle();

      expect(find.text('Không mở được phiên'), findsOneWidget);
      expect(find.text('Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);
      expect(
        tester.widget<VButton>(find.widgetWithText(VButton, 'Mở phiên · 10 mặt hàng')).onPressed,
        isNotNull,
      );
    });

    testWidgets('create_narrow_counter_sheet', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Người đếm'));
      await tester.pumpAndSettle();

      expect(find.text('Phạm Thu Hà'), findsOneWidget);
      expect(find.text('Chủ cửa hàng'), findsOneWidget);

      await tester.tap(find.text('Phạm Thu Hà'));
      await tester.pumpAndSettle();
      expect(find.text('Phạm Thu Hà'), findsOneWidget);
    });

    testWidgets('create_narrow_items_sheet', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Xem cả 10 mặt hàng'));
      await tester.pumpAndSettle();

      expect(find.text('10 mặt hàng sẽ được đếm'), findsOneWidget);
      expect(find.text('Oxytetracycline LA'), findsOneWidget);
      await tester.tap(find.text('Đóng'));
      await tester.pumpAndSettle();
      expect(find.text('10 mặt hàng sẽ được đếm'), findsNothing);
    });

    testWidgets('create_narrow_confirm', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/new',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(VButton, 'Mở phiên · 10 mặt hàng'));
      await tester.pumpAndSettle();
      expect(find.text('Mở phiên kiểm kê?'), findsOneWidget);
      await tester.tap(find.widgetWithText(VButton, 'Mở phiên'));
      await tester.pumpAndSettle();

      expect(
        appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
        '/warehouse/stocktakes/$kT7F6Session1Id/count',
      );
    });

    testWidgets('create_narrow_close', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Tạo phiên kiểm kê'));
      await tester.pumpAndSettle();
      expect(
        appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
        '/warehouse/stocktakes/new',
      );

      await tester.tap(find.byTooltip('Đóng'));
      await tester.pumpAndSettle();
      expect(
        appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
        '/warehouse/stocktakes',
      );
    });

    testWidgets('create_narrow_loading_error', (tester) async {
      final delayed = _DelayedCreateRepo();
      getIt.unregister<StocktakeRepository>();
      getIt.registerSingleton<StocktakeRepository>(delayed);

      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes',
      );
      appRouter.push('/warehouse/stocktakes/new');
      await tester.pump();
      await tester.pump();

      expect(
        find.byKey(const Key('stocktake_create_loading')),
        findsOneWidget,
      );
      expect(find.text('Mở phiên kiểm kê'), findsNothing);

      delayed.completer.completeError(
        const AppException(AppErrorCode.network, serverMessage: 'offline'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Không tải được dữ liệu kiểm kê'), findsOneWidget);
      expect(find.text('Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(find.text('Mở phiên kiểm kê'), findsNothing);
    });
  });
}
