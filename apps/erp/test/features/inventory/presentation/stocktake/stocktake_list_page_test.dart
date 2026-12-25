import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_router_harness.dart';
import '../../support/t7f6_samples.dart';

class _DelayedStocktakeRepo extends FakeStocktakeRepository {
  final Completer<List<StocktakeListRow>> completer = Completer();

  @override
  Future<List<StocktakeListRow>> list() => completer.future;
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

  group('StocktakeListWide (1280x800)', () {
    testWidgets('list_wide_in_frame', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      expect(find.text('Kho'), findsOneWidget);
      expect(find.byKey(const Key('warehouse_tab_stocktakes')), findsOneWidget);
      expect(find.text('Kiểm kê kho'), findsNothing);
    });

    testWidgets('list_wide_groups_and_actions', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      expect(find.text('CẦN LÀM'), findsOneWidget);
      expect(find.text('ĐÃ KẾT THÚC'), findsOneWidget);

      final s1Row = find.byKey(const Key('stocktake_row_$kT7F6Session1Id'));
      expect(s1Row, findsOneWidget);
      expect(
        find.descendant(of: s1Row, matching: find.text('3/10')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: s1Row, matching: find.text('Tiếp tục đếm')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: s1Row, matching: find.text('Đang đếm')),
        findsOneWidget,
      );

      final s2Row = find.byKey(const Key('stocktake_row_$kT7F6Session2Id'));
      expect(
        find.descendant(of: s2Row, matching: find.text('1 mặt hàng lệch')),
        findsOneWidget,
      );
      final s2Var = tester.widget<Text>(
        find.descendant(of: s2Row, matching: find.text('1 mặt hàng lệch')),
      );
      expect(s2Var.style?.fontWeight, FontWeight.w600);
      expect(s2Var.style?.color, VColorScheme.light.warning);
      expect(
        find.descendant(of: s2Row, matching: find.text('Đếm lại')),
        findsNWidgets(2),
      );

      final s4Row = find.byKey(const Key('stocktake_row_$kT7F6Session4Id'));
      expect(
        find.descendant(of: s4Row, matching: find.text('Khớp sổ')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: s4Row, matching: find.text('Xem kết quả')),
        findsOneWidget,
      );

      final s5Row = find.byKey(const Key('stocktake_row_$kT7F6Session5Id'));
      expect(
        find.descendant(of: s5Row, matching: find.text('Dừng ở 4/10')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: s5Row, matching: find.text('Xem')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: s5Row, matching: find.text('Đã hủy')),
        findsOneWidget,
      );
    });

    testWidgets('list_wide_action_routes', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('stocktake_action_$kT7F6Session1Id')),
      );
      await tester.pumpAndSettle();
      expect(
        appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
        '/warehouse/stocktakes/$kT7F6Session1Id/count',
      );

      appRouter.go('/warehouse/stocktakes');
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('stocktake_row_$kT7F6Session3Id')),
      );
      await tester.pumpAndSettle();
      expect(
        appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
        '/warehouse/stocktakes/$kT7F6Session3Id/result',
      );
    });

    testWidgets('list_wide_footer_retention', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Phiên đã kết thúc giữ 30 ngày gần nhất'),
        findsOneWidget,
      );
    });

    testWidgets('list_wide_search', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.slash);
      await tester.pump();
      await tester.enterText(
        find.byKey(const Key('stocktake_search_field')),
        'Bảo',
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('stocktake_row_$kT7F6Session1Id')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('stocktake_row_$kT7F6Session2Id')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('stocktake_row_$kT7F6Session3Id')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('stocktake_row_$kT7F6Session5Id')),
        findsOneWidget,
      );
      expect(find.text('Hiển thị 3 / 5 phiên'), findsOneWidget);

      await tester.tap(find.byTooltip('Xóa tìm kiếm'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('stocktake_row_$kT7F6Session2Id')),
        findsOneWidget,
      );
    });

    testWidgets('list_wide_no_result', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('stocktake_search_field')),
        'KK-2610',
      );
      await tester.pumpAndSettle();

      expect(find.text('Không tìm thấy phiên kiểm kê'), findsOneWidget);
      expect(find.text('Thử từ khóa khác.'), findsOneWidget);
      await tester.tap(find.text('Xóa tìm kiếm'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('stocktake_row_$kT7F6Session1Id')),
        findsOneWidget,
      );
    });

    testWidgets('list_wide_empty', (tester) async {
      repo.sessions = const [];
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      expect(find.text('Chưa có phiên kiểm kê'), findsOneWidget);
      expect(
        find.text('Tạo phiên để đếm toàn kho hoặc một nhóm hàng.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('stocktake_search_field')), findsNothing);
    });

    testWidgets('list_wide_error_network', (tester) async {
      repo.listError = const AppException(
        AppErrorCode.network,
        serverMessage: 'offline',
      );
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      expect(find.text('Không tải được danh sách kiểm kê'), findsOneWidget);
      expect(
        find.text(
          'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.',
        ),
        findsOneWidget,
      );

      repo.listError = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(repo.listCallCount, 2);
      expect(
        find.byKey(const Key('stocktake_row_$kT7F6Session1Id')),
        findsOneWidget,
      );
    });

    testWidgets('list_wide_loading', (tester) async {
      final delayedRepo = _DelayedStocktakeRepo();
      getIt.unregister<StocktakeRepository>();
      getIt.registerSingleton<StocktakeRepository>(delayedRepo);

      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes',
      );
      await tester.pump();

      expect(find.byKey(const Key('stocktake_search_field')), findsOneWidget);
      expect(find.byKey(const Key('stocktake_loading_skeleton')), findsOneWidget);

      delayedRepo.completer.complete(t7f6SampleSessions());
      await tester.pumpAndSettle();
    });

    testWidgets('list_wide_create', (tester) async {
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
    });

    testWidgets('list_wide_only_rows_scroll', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 500),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      final fixed = [
        find.byKey(const Key('warehouse_tab_stocktakes')),
        find.byKey(const Key('stocktake_search_field')),
        find.text('Tạo phiên kiểm kê'),
        find.text('Tiến độ / Kết quả'),
        find.text('Phiên đã kết thúc giữ 30 ngày gần nhất'),
      ];
      final before = [for (final f in fixed) tester.getTopLeft(f)];
      final row = find.byKey(const Key('stocktake_row_$kT7F6Session1Id'));
      final top = tester.getTopLeft(row).dy;

      await tester.drag(row, const Offset(0, -40));
      await tester.pumpAndSettle();

      expect([for (final f in fixed) tester.getTopLeft(f)], before);
      expect(tester.getTopLeft(row).dy, lessThan(top));
    });

    testWidgets('list_wide_1024', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1024, 800),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('stocktake_row_$kT7F6Session1Id')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('list_resize_keeps_query', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('stocktake_search_field')),
        'Bảo',
      );
      await tester.pumpAndSettle();

      await tester.binding.setSurfaceSize(const Size(390, 844));
      await tester.pumpAndSettle();

      final tf = tester.widget<TextField>(
        find.byKey(const Key('stocktake_search_field')),
      );
      expect(tf.controller?.text, 'Bảo');
    });
  });

  group('StocktakeListNarrow (390x844)', () {
    testWidgets('list_narrow_loaded', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      expect(find.text('Kiểm kê kho'), findsOneWidget);
      expect(find.text('2 phiên đang làm · 3 đã đóng'), findsOneWidget);
      expect(find.byTooltip('Tạo phiên kiểm kê'), findsOneWidget);
      expect(find.text('5 phiên · mới nhất trước'), findsOneWidget);

      final s1Row = find.byKey(const Key('stocktake_row_$kT7F6Session1Id'));
      expect(find.descendant(of: s1Row, matching: find.text('01')), findsOneWidget);
      expect(find.descendant(of: s1Row, matching: find.text('Th12')), findsOneWidget);
      expect(find.descendant(of: s1Row, matching: find.text('Toàn kho')), findsOneWidget);
      expect(find.descendant(of: s1Row, matching: find.text('Đang đếm')), findsOneWidget);
      expect(find.descendant(of: s1Row, matching: find.text('3/10')), findsOneWidget);
      expect(
        find.descendant(
          of: s1Row,
          matching: find.textContaining('KK-261201-01 · Lê Quốc Bảo'),
        ),
        findsOneWidget,
      );

      final s2Row = find.byKey(const Key('stocktake_row_$kT7F6Session2Id'));
      expect(
        find.descendant(
          of: s2Row,
          matching: find.text('1 mặt hàng lệch · cần đếm lại'),
        ),
        findsOneWidget,
      );

      final s3Row = find.byKey(const Key('stocktake_row_$kT7F6Session3Id'));
      expect(
        find.descendant(
          of: s3Row,
          matching: find.text('2 mặt hàng lệch · đã điều chỉnh'),
        ),
        findsOneWidget,
      );

      final s4Row = find.byKey(const Key('stocktake_row_$kT7F6Session4Id'));
      expect(find.descendant(of: s4Row, matching: find.text('Khớp sổ')), findsOneWidget);

      final s5Row = find.byKey(const Key('stocktake_row_$kT7F6Session5Id'));
      expect(
        find.descendant(
          of: s5Row,
          matching: find.text('Dừng ở 4/10, không điều chỉnh tồn'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('list_narrow_search', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('stocktake_search_field')),
        'Lê Quốc Bảo',
      );
      await tester.pumpAndSettle();

      expect(find.text('3 phiên · mới nhất trước'), findsOneWidget);
      expect(find.byKey(const Key('stocktake_row_$kT7F6Session1Id')), findsOneWidget);
      expect(find.byKey(const Key('stocktake_row_$kT7F6Session3Id')), findsOneWidget);
      expect(find.byKey(const Key('stocktake_row_$kT7F6Session5Id')), findsOneWidget);
      expect(find.byKey(const Key('stocktake_row_$kT7F6Session2Id')), findsNothing);
    });

    testWidgets('list_narrow_no_result', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('stocktake_search_field')),
        'KK-2610',
      );
      await tester.pumpAndSettle();

      expect(find.text('Không tìm thấy phiên kiểm kê'), findsOneWidget);
      expect(
        find.text('Thử mã phiên, phạm vi hoặc người đếm khác.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Xoá tìm kiếm'));
      await tester.pumpAndSettle();
      expect(find.text('5 phiên · mới nhất trước'), findsOneWidget);
    });

    testWidgets('list_narrow_empty', (tester) async {
      repo.sessions = const [];
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('stocktake_search_field')), findsNothing);
      expect(find.text('2 phiên đang làm · 3 đã đóng'), findsNothing);
      expect(find.byTooltip('Tạo phiên kiểm kê'), findsOneWidget);
      expect(
        find.text('Bấm + để đếm toàn kho, một sản phẩm hoặc một lô.'),
        findsOneWidget,
      );
      expect(find.text('Tạo phiên kiểm kê'), findsOneWidget);
    });

    testWidgets('list_narrow_loading_error', (tester) async {
      final delayedRepo = _DelayedStocktakeRepo();
      getIt.unregister<StocktakeRepository>();
      getIt.registerSingleton<StocktakeRepository>(delayedRepo);

      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse',
      );
      appRouter.go('/warehouse/stocktakes');
      await tester.pump();
      await tester.pump();

      expect(find.byTooltip('Tạo phiên kiểm kê'), findsNothing);
      expect(find.text('2 phiên đang làm · 3 đã đóng'), findsNothing);

      delayedRepo.completer.completeError(
        const AppException(AppErrorCode.network, serverMessage: 'offline'),
      );
      await tester.pumpAndSettle();

      expect(find.byTooltip('Tạo phiên kiểm kê'), findsNothing);
      expect(find.text('Không tải được danh sách kiểm kê'), findsOneWidget);
      expect(
        find.text(
          'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('list_narrow_tap_row', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('stocktake_row_$kT7F6Session2Id')));
      await tester.pumpAndSettle();
      expect(
        appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
        '/warehouse/stocktakes/$kT7F6Session2Id/recount',
      );
    });

    testWidgets('list_narrow_plus', (tester) async {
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
    });

    testWidgets('list_narrow_back', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Quay về Kho'));
      await tester.pumpAndSettle();
      expect(
        appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
        '/warehouse',
      );
    });
  });
}
