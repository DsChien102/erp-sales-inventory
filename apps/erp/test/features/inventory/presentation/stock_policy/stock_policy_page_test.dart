import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_models.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_repository.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/patterns/k7_edit_cell.dart';
import 'package:erp/features/inventory/presentation/stock_policy/stock_policy_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_router_harness.dart';
import '../../support/t7f1_samples.dart';
import '../../support/t7f3_fake_repo.dart';

void main() {
  late FakeT7F3PolicyRepository repo;

  setUp(() async {
    await setUpInventoryRouterTest();
    repo = FakeT7F3PolicyRepository();
    getIt.unregister<StockPolicyRepository>();
    getIt.registerSingleton<StockPolicyRepository>(repo);
  });

  tearDown(() async {
    await tearDownInventoryRouterTest();
  });

  group('StockPolicyWide (1280x800)', () {
    testWidgets('web_tool_row', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      expect(find.text('Ngưỡng tồn'), findsOneWidget);
      expect(find.text('Cận hạn'), findsOneWidget);
      expect(find.text('Tất cả'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.text('Chưa có ngưỡng'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('Thay đổi chính sách không làm đổi số tồn.'), findsOneWidget);
      expect(find.text('Bấm một dòng để sửa ngưỡng'), findsOneWidget);
      expect(find.byKey(const Key('expiry_search_field')), findsNothing);
    });

    testWidgets('web_threshold_table', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      expect(find.descendant(of: find.byType(StockPolicyWide), matching: find.text('Sản phẩm')), findsOneWidget);
      expect(find.text('Khả dụng'), findsOneWidget);
      expect(find.text('Ngưỡng cảnh báo'), findsOneWidget);
      expect(find.text('Mức tồn mục tiêu'), findsOneWidget);
      expect(find.text('Chỉ báo'), findsOneWidget);

      expect(find.text('120 hộp'), findsOneWidget);
      expect(find.text('30 hộp'), findsOneWidget);
      expect(find.text('80 hộp'), findsWidgets);
      expect(find.text('Có lô cận hạn'), findsOneWidget);
      expect(find.text('Chưa đặt'), findsNWidgets(2));
      expect(find.text('Chưa có ngưỡng tồn'), findsOneWidget);
      expect(find.text('Hết hàng'), findsOneWidget);
    });

    testWidgets('web_unset_filter', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Chưa có ngưỡng'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('policy_row_oxy')), findsOneWidget);
      expect(find.byKey(const Key('policy_row_amx')), findsNothing);
    });

    testWidgets('web_unset_empty', (tester) async {
      repo.snapshot = t7PolicySnapshot(allConfigured: true);
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Chưa có ngưỡng'));
      await tester.pumpAndSettle();

      expect(find.text('Không còn sản phẩm nào chưa có ngưỡng'), findsOneWidget);
      expect(find.text('Xem tất cả'), findsOneWidget);

      await tester.tap(find.text('Xem tất cả'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('policy_row_oxy')), findsOneWidget);
      expect(find.byKey(const Key('policy_row_amx')), findsOneWidget);
    });

    testWidgets('web_row_opens_dialog_and_saves', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('policy_row_amx')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('threshold_dialog_threshold_field')),
        findsOneWidget,
      );

      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('threshold_dialog_threshold_field')),
          matching: find.byType(TextField),
        ),
        '20',
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('threshold_dialog_target_field')),
          matching: find.byType(TextField),
        ),
        '60',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('threshold_dialog_save_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Đã lưu chính sách · Lần 8'), findsOneWidget);
      expect(find.text('20 hộp'), findsOneWidget);
      expect(find.text('60 hộp'), findsOneWidget);
    });

    testWidgets('web_no_inline_edit_no_save_bar', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      expect(find.descendant(of: find.byType(StockPolicyWide), matching: find.byType(K7EditCell)), findsNothing);
      expect(find.textContaining('Lưu thay đổi'), findsNothing);
    });

    testWidgets('web_expiry_tab', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cận hạn'));
      await tester.pumpAndSettle();

      expect(find.text('Số ngày cận hạn mặc định'), findsOneWidget);
      expect(find.text('30 ngày'), findsOneWidget);
      expect(find.text('Sửa'), findsOneWidget);
      expect(find.text('60 ngày'), findsOneWidget);
      expect(find.text('Riêng'), findsOneWidget);
      expect(find.text('DH2509'), findsOneWidget);
      expect(find.text('HSD 30/12/2026'), findsOneWidget);
      expect(find.text('29 ngày'), findsOneWidget);
      expect(find.text('Cận hạn'), findsWidgets);
      expect(find.text('+1 lô'), findsNWidgets(2));
      expect(find.text('TY2408'), findsOneWidget);
      expect(find.text('quá 31 ngày'), findsOneWidget);
      expect(find.text('Đã hết hạn'), findsOneWidget);
      expect(find.text('577 ngày'), findsOneWidget);
      expect(find.text('Còn xa'), findsNWidgets(2));
      expect(find.text('Bấm một dòng để đặt số ngày riêng cho sản phẩm'), findsOneWidget);
    });

    testWidgets('web_expiry_filters_and_search', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy?tab=expiry',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Số ngày riêng'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('expiry_row_nob')), findsOneWidget);
      expect(find.byKey(const Key('expiry_row_tylo')), findsNothing);

      await tester.tap(find.text('Có lô cận hạn / hết hạn'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('expiry_row_nob')), findsOneWidget);
      expect(find.byKey(const Key('expiry_row_tylo')), findsOneWidget);
      expect(find.byKey(const Key('expiry_row_fro')), findsNothing);

      await tester.tap(find.text('Tất cả'));
      await tester.pumpAndSettle();

      // '/' focuses search field
      await tester.sendKeyEvent(LogicalKeyboardKey.slash);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('expiry_search_field')), 'WK26');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('expiry_row_wk')), findsOneWidget);
      expect(find.byKey(const Key('expiry_row_nob')), findsNothing);

      await tester.enterText(find.byKey(const Key('expiry_search_field')), 'khongco');
      await tester.pumpAndSettle();
      expect(find.text('Không có kết quả phù hợp'), findsOneWidget);
      await tester.tap(find.text('Xóa tìm kiếm và bộ lọc'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('expiry_row_nob')), findsOneWidget);
    });

    testWidgets('web_expiry_empty_overrides', (tester) async {
      repo.snapshot = t7PolicySnapshot(overrides: const {});
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy?tab=expiry',
      );
      await tester.pumpAndSettle();

      expect(find.text('Riêng'), findsNothing);
      expect(find.text('30 ngày · mặc định'), findsNWidgets(4));
    });

    testWidgets('web_loading_card', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final completer = Completer<StockPolicySnapshot>();
      repo.loadCompleter = completer;

      appRouter.go('/warehouse/stock-policy');
      await tester.pumpWidget(
        MaterialApp.router(
          theme: VTheme.lightTheme,
          routerConfig: appRouter,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Ngưỡng tồn'), findsOneWidget);
      expect(find.byType(VSkeleton), findsNWidgets(4));
      completer.complete(t7PolicySnapshot());
      await tester.pumpAndSettle();
    });

    testWidgets('web_error_retry', (tester) async {
      repo.loadError = const AppException(
        AppErrorCode.network,
        serverMessage: 'offline',
      );

      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      expect(find.text('Không thể tải chính sách'), findsOneWidget);
      repo.loadError = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();

      expect(repo.loadCalls, 2);
      expect(find.byKey(const Key('policy_row_nob')), findsOneWidget);
    });

    testWidgets('web_threshold_only_rows_scroll', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 500),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      final fixed = [
        find.byKey(const Key('warehouse_tab_policy')),
        find.text('Chưa có ngưỡng'),
        find.text('Mức tồn mục tiêu'),
        find.text('Bấm một dòng để sửa ngưỡng'),
      ];
      final before = [for (final f in fixed) tester.getTopLeft(f)];
      final row = find.byKey(const Key('policy_row_nob'));
      final top = tester.getTopLeft(row).dy;

      await tester.drag(row, const Offset(0, -40));
      await tester.pumpAndSettle();

      expect([for (final f in fixed) tester.getTopLeft(f)], before);
      expect(tester.getTopLeft(row).dy, lessThan(top));
    });

    testWidgets('web_expiry_only_rows_scroll', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 540),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cận hạn'));
      await tester.pumpAndSettle();

      final fixed = [
        find.byKey(const Key('warehouse_tab_policy')),
        find.byKey(const Key('expiry_search_field')),
        find.text('Số ngày cận hạn mặc định'),
        find.text('Lô gần hạn nhất'),
        find.text('Bấm một dòng để đặt số ngày riêng cho sản phẩm'),
      ];
      final before = [for (final f in fixed) tester.getTopLeft(f)];
      final row = find.byKey(const Key('expiry_row_nob'));
      final top = tester.getTopLeft(row).dy;

      await tester.drag(row, const Offset(0, -40));
      await tester.pumpAndSettle();

      expect([for (final f in fixed) tester.getTopLeft(f)], before);
      expect(tester.getTopLeft(row).dy, lessThan(top));
    });

    testWidgets('web_threshold_wide_1024', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1024, 800),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('StockPolicyNarrow (390x844)', () {
    testWidgets('narrow_app_bar_segment_and_chips', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      expect(find.text('Chính sách tồn & cận hạn'), findsOneWidget);
      expect(find.byTooltip('Quay về Kho'), findsOneWidget);
      expect(find.text('Tất cả'), findsOneWidget);
      expect(find.text('Chưa có ngưỡng'), findsOneWidget);
      expect(find.text('Lưu thay đổi'), findsNothing);
    });

    testWidgets('narrow_threshold_rows_and_note', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      expect(find.text('Nobivac DHPPi'), findsOneWidget);
      expect(find.text('Có lô cận hạn'), findsOneWidget);
      expect(find.textContaining('Ngưỡng 30 · Mục tiêu 80 hộp'), findsOneWidget);
      expect(find.textContaining('Đặt ngưỡng'), findsOneWidget);
      expect(find.text('Thay đổi chính sách không làm đổi số tồn.'), findsOneWidget);
    });

    testWidgets('narrow_unset_empty', (tester) async {
      repo.snapshot = t7PolicySnapshot(allConfigured: true);
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Chưa có ngưỡng'));
      await tester.pumpAndSettle();

      expect(find.byType(InventoryEmpty), findsOneWidget);
      expect(find.text('Không còn sản phẩm nào chưa có ngưỡng'), findsOneWidget);
      await tester.tap(find.text('Xem tất cả'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('policy_row_oxy')), findsOneWidget);
    });

    testWidgets('narrow_loading_and_error', (tester) async {
      repo.loadError = const AppException(
        AppErrorCode.network,
        serverMessage: 'offline',
      );
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy',
      );
      await tester.pumpAndSettle();

      expect(find.text('Không thể tải chính sách'), findsOneWidget);
      repo.loadError = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('policy_row_nob')), findsOneWidget);
    });

    testWidgets('narrow_conflict_banner_and_save_error_retry', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy?tab=expiry',
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('expiry_default_inline_field')),
        '45',
      );
      await tester.pumpAndSettle();

      repo.saveError = const AppException(
        InventoryErrorCode.versionConflict,
        serverMessage: 'conflict',
      );
      await tester.tap(find.widgetWithText(VButton, 'Lưu thay đổi'));
      await tester.pumpAndSettle();

      expect(find.byType(InventoryStale), findsOneWidget);
      expect(find.text('Chính sách vừa được cập nhật'), findsOneWidget);

      repo.saveError = null;
      await tester.tap(find.text('Tải lại'));
      await tester.pumpAndSettle();
      expect(find.byType(InventoryStale), findsNothing);

      // Network error -> retry
      await tester.enterText(
        find.byKey(const Key('expiry_default_inline_field')),
        '50',
      );
      await tester.pumpAndSettle();
      repo.saveError = const AppException(
        AppErrorCode.network,
        serverMessage: 'offline',
      );
      await tester.tap(find.widgetWithText(VButton, 'Lưu thay đổi'));
      await tester.pumpAndSettle();
      expect(find.text('Chưa lưu được chính sách'), findsOneWidget);

      repo.saveError = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Đã lưu chính sách · Lần 8'), findsOneWidget);
    });

    testWidgets('narrow_expiry_groups_dirty_error_unset_empty', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock-policy?tab=expiry',
      );
      await tester.pumpAndSettle();

      expect(find.text('Mặc định cho mọi sản phẩm'), findsOneWidget);
      expect(find.text('Lô còn ≤ 30 ngày tới hạn dùng sẽ được đánh dấu cận hạn.'), findsOneWidget);
      expect(find.text('Sản phẩm có số ngày riêng'), findsOneWidget);
      expect(find.text('SP-000184 · mặc định 30 ngày'), findsOneWidget);
      expect(find.text('60 ngày'), findsOneWidget);
      expect(find.text('Thêm sản phẩm'), findsOneWidget);

      // Dirty 45
      await tester.enterText(
        find.byKey(const Key('expiry_default_inline_field')),
        '45',
      );
      await tester.pumpAndSettle();
      expect(find.text('Lô còn ≤ 45 ngày tới hạn dùng sẽ được đánh dấu cận hạn.'), findsOneWidget);
      expect(find.text('SP-000184 · mặc định 45 ngày'), findsOneWidget);

      // Error 0
      await tester.enterText(
        find.byKey(const Key('expiry_default_inline_field')),
        '0',
      );
      await tester.pumpAndSettle();
      expect(find.text('Số ngày cận hạn phải lớn hơn 0.'), findsOneWidget);
      expect(find.text('SP-000184'), findsOneWidget);

      // Unset empty string
      await tester.enterText(
        find.byKey(const Key('expiry_default_inline_field')),
        '',
      );
      await tester.pumpAndSettle();
      expect(find.text('Chưa đặt: không đánh dấu lô cận hạn.'), findsOneWidget);
    });

    testWidgets('leave_with_draft_confirms_and_clean_no_confirm', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('hub_tile_policy')));
      await tester.pumpAndSettle();

      // Clean back -> no confirm
      await tester.tap(find.byTooltip('Quay về Kho'));
      await tester.pumpAndSettle();
      expect(find.text('Bỏ thay đổi chưa lưu?'), findsNothing);

      // Dirty back -> confirm
      await tester.tap(find.byKey(const Key('hub_tile_policy')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cận hạn'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('expiry_default_inline_field')),
        '45',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Quay về Kho'));
      await tester.pumpAndSettle();
      expect(find.text('Bỏ thay đổi chưa lưu?'), findsOneWidget);

      await tester.tap(find.text('Ở lại'));
      await tester.pumpAndSettle();
      expect(find.text('Cận hạn'), findsOneWidget);

      await tester.tap(find.byTooltip('Quay về Kho'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bỏ thay đổi'));
      await tester.pumpAndSettle();
      expect(find.text('Bỏ thay đổi chưa lưu?'), findsNothing);
    });
  });
}
