import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/stock/stock_repository.dart';
import 'package:erp/features/inventory/logic/stock/stale_watcher.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_segmented.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_frame.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_layout.dart';
import 'package:erp/features/inventory/presentation/stock/stock_list_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_mobile_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/t7f1_samples.dart';

class _MockStockRepo extends Mock implements StockRepository {}

class _MockHubRepo extends Mock implements WarehouseHubRepository {}

class _AlwaysStaleWatcher extends StaleWatcher {
  const _AlwaysStaleWatcher();

  @override
  bool isStale(DateTime asOf) => true;
}

void main() {
  late _MockStockRepo stockRepo;
  late _MockHubRepo hubRepo;

  setUp(() async {
    await getIt.reset();
    stockRepo = _MockStockRepo();
    hubRepo = _MockHubRepo();
    when(() => stockRepo.loadOverview()).thenAnswer((_) async => t7f1Overview());
    when(() => hubRepo.lastSummary).thenReturn(t7f1HubSummary());
    when(() => hubRepo.getSummary()).thenAnswer((_) async => t7f1HubSummary());
    getIt
      ..registerSingleton<StockRepository>(stockRepo)
      ..registerSingleton<WarehouseHubRepository>(hubRepo);
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<GoRouter> pumpStock(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    StaleWatcher? stale,
    bool autofocusSearch = false,
    String? initialQuery,
    void Function(String path)? onNavigate,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/warehouse/stock',
      routes: [
        GoRoute(
          path: '/warehouse',
          builder: (_, _) {
            onNavigate?.call('/warehouse');
            return const Scaffold(body: Text('hub-page'));
          },
        ),
        GoRoute(
          path: '/warehouse/stock',
          builder: (_, _) => StockListPage(
            stale: stale,
            initialQuery: initialQuery,
            autofocusSearch: autofocusSearch,
          ),
          routes: [
            GoRoute(
              path: ':id',
              builder: (_, state) {
                final path = state.uri.path;
                onNavigate?.call(path);
                return Scaffold(body: Text('detail:$path'));
              },
            ),
          ],
        ),
        GoRoute(
          path: '/warehouse/receipts/new',
          builder: (_, _) {
            onNavigate?.call('/warehouse/receipts/new');
            return const Scaffold(body: Text('new-receipt'));
          },
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        theme: VTheme.lightTheme,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  group('StockListNarrow (390x844)', () {
    testWidgets('list_ready_390', (tester) async {
      await pumpStock(tester);

      final cards = tester.widgetList<StockMobileCard>(find.byType(StockMobileCard)).toList();
      expect(cards.length, 8);
      expect(cards[0].item.productId, 'enro');
      expect(cards[1].item.productId, 'tylo');
      expect(cards[2].item.productId, 'amx');
      expect(cards[3].item.productId, 'nob');

      final zeroText = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const Key('stock_row_enro')),
          matching: find.text('0'),
        ),
      );
      expect(
        zeroText.style?.color,
        VColorScheme.light.danger,
      );
    });

    testWidgets('card_meter_and_scale', (tester) async {
      await pumpStock(tester);

      expect(
        find.descendant(
          of: find.byKey(const Key('stock_row_amx')),
          matching: find.text('Ngưỡng 50'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('stock_row_amx')),
          matching: find.text('Mục tiêu 80 hộp'),
        ),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('stock_row_oxy')),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('stock_row_oxy')),
          matching: find.text('Chưa có ngưỡng tồn'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('card_foot_badge_and_lot', (tester) async {
      await pumpStock(tester);

      expect(
        find.descendant(
          of: find.byKey(const Key('stock_row_tylo')),
          matching: find.text('Có lô hết hạn'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('stock_row_tylo')),
          matching: find.text('Lô TY2408 hết hạn 31/10/2026 · 11 lọ'),
        ),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('stock_row_fro')),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('stock_row_fro')),
          matching: find.textContaining('Lô FP2606'),
        ),
        findsNothing,
      );
    });

    testWidgets('chip_tap_filters_390', (tester) async {
      await pumpStock(tester);

      await tester.tap(
        find.descendant(
          of: find.byType(K7FilterChips),
          matching: find.textContaining('Tồn thấp'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(StockMobileCard), findsNWidgets(2));
    });

    testWidgets('search_clear_button', (tester) async {
      await pumpStock(tester);

      await tester.enterText(find.byKey(const Key('stock_search_field')), 'amox');
      await tester.pumpAndSettle();
      expect(find.byType(StockMobileCard), findsOneWidget);

      await tester.tap(find.byTooltip('Xóa tìm kiếm'));
      await tester.pumpAndSettle();
      expect(find.byType(StockMobileCard), findsNWidgets(8));
    });

    testWidgets('empty_has_create_receipt', (tester) async {
      when(() => stockRepo.loadOverview()).thenAnswer((_) async => t7f1Overview(products: const []));
      String? visited;
      await pumpStock(tester, onNavigate: (p) => visited = p);

      expect(find.text('Chưa có dữ liệu tồn kho'), findsOneWidget);
      await tester.tap(find.text('Lập phiếu nhận'));
      await tester.pumpAndSettle();
      expect(visited, '/warehouse/receipts/new');
    });

    testWidgets('filter_empty_clear_resets', (tester) async {
      await pumpStock(tester);

      await tester.enterText(find.byKey(const Key('stock_search_field')), 'zzzz');
      await tester.pumpAndSettle();
      expect(find.text('Không có kết quả phù hợp'), findsOneWidget);

      await tester.tap(find.text('Xóa tìm kiếm và bộ lọc'));
      await tester.pumpAndSettle();
      expect(find.byType(StockMobileCard), findsNWidgets(8));
    });

    testWidgets('stale_banner_refresh', (tester) async {
      var calls = 0;
      when(() => stockRepo.loadOverview()).thenAnswer((_) async {
        calls++;
        return t7f1Overview();
      });

      await pumpStock(tester, stale: const _AlwaysStaleWatcher());
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.text('Dữ liệu có thể đã cũ'), findsOneWidget);
      await tester.tap(find.text('Làm mới'));
      await tester.pumpAndSettle();
      expect(calls, greaterThanOrEqualTo(2));
    });

    testWidgets('error_retry_390', (tester) async {
      var calls = 0;
      when(() => stockRepo.loadOverview()).thenAnswer((_) async {
        calls++;
        if (calls == 1) throw const AppException(AppErrorCode.network);
        return t7f1Overview();
      });

      await pumpStock(tester);
      expect(find.text('Không thể tải dữ liệu tồn kho'), findsOneWidget);
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.byType(StockMobileCard), findsNWidgets(8));
    });

    testWidgets('row_tap_opens_detail_route', (tester) async {
      String? visited;
      await pumpStock(tester, onNavigate: (p) => visited = p);

      await tester.tap(find.byKey(const Key('stock_row_tylo')));
      await tester.pumpAndSettle();
      expect(visited, '/warehouse/stock/tylo');
    });

    testWidgets('focus_query_autofocus', (tester) async {
      await pumpStock(tester, autofocusSearch: true);

      final tf = tester.widget<TextField>(find.byKey(const Key('stock_search_field')));
      expect(tf.focusNode?.hasFocus, isTrue);
    });

    testWidgets('back_goes_warehouse', (tester) async {
      String? visited;
      await pumpStock(tester, onNavigate: (p) => visited = p);

      await tester.tap(find.byTooltip('Quay về Kho'));
      await tester.pumpAndSettle();
      expect(visited, '/warehouse');
    });
  });

  group('StockListWide (1280x800)', () {
    testWidgets('web_table_columns', (tester) async {
      await pumpStock(tester, size: const Size(1280, 800));

      expect(find.byType(WarehouseWebFrame), findsOneWidget);
      for (final h in [
        'Sản phẩm',
        'Khả dụng',
        'Tồn vật lý',
        'Ngưỡng / mục tiêu',
        'Lô gần hạn nhất',
        'Chỉ báo',
      ]) {
        expect(find.text(h), findsOneWidget);
      }

      final tyloRow = find.byKey(const Key('stock_row_tylo'));
      expect(find.descendant(of: tyloRow, matching: find.text('SP-000122 · theo lô')), findsOneWidget);
      expect(find.descendant(of: tyloRow, matching: find.text('3')), findsOneWidget);
      expect(find.descendant(of: tyloRow, matching: find.text('lọ')), findsOneWidget);
      expect(find.descendant(of: tyloRow, matching: find.text('14')), findsOneWidget);
      expect(find.descendant(of: tyloRow, matching: find.text('8 / 24')), findsOneWidget);
      expect(find.descendant(of: tyloRow, matching: find.text('Lô TY2408')), findsOneWidget);
      expect(find.descendant(of: tyloRow, matching: find.text('Có lô hết hạn')), findsOneWidget);

      final expiryText = tester.widget<Text>(
        find.descendant(of: tyloRow, matching: find.text('31/10/2026')),
      );
      expect(
        expiryText.style?.color,
        VColorScheme.light.danger,
      );
    });

    testWidgets('web_threshold_unset', (tester) async {
      await pumpStock(tester, size: const Size(1280, 800));

      expect(
        find.descendant(
          of: find.byKey(const Key('stock_row_oxy')),
          matching: find.text('Chưa đặt'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('web_seg_counts', (tester) async {
      await pumpStock(tester, size: const Size(1280, 800));

      final seg = find.byType(WarehouseSegmented);
      expect(find.descendant(of: seg, matching: find.text('Tất cả')), findsOneWidget);
      expect(find.descendant(of: seg, matching: find.text('8')), findsOneWidget);
      expect(find.descendant(of: seg, matching: find.text('Hết hàng')), findsOneWidget);
      expect(find.descendant(of: seg, matching: find.text('Tồn thấp')), findsOneWidget);
      expect(find.descendant(of: seg, matching: find.text('2')), findsOneWidget);
    });

    testWidgets('web_seg_filters', (tester) async {
      await pumpStock(tester, size: const Size(1280, 800));

      await tester.tap(
        find.descendant(
          of: find.byType(WarehouseSegmented),
          matching: find.text('Tồn thấp'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hiển thị 2 / 8 sản phẩm'), findsOneWidget);
    });

    testWidgets('web_search_and_clear', (tester) async {
      await pumpStock(tester, size: const Size(1280, 800));

      await tester.enterText(find.byKey(const Key('stock_search_field')), 'amox');
      await tester.pumpAndSettle();
      expect(find.text('Hiển thị 1 / 8 sản phẩm'), findsOneWidget);

      await tester.tap(find.byTooltip('Xóa tìm kiếm'));
      await tester.pumpAndSettle();
      expect(find.text('Hiển thị 8 / 8 sản phẩm'), findsOneWidget);
    });

    testWidgets('slash_focuses_search', (tester) async {
      await pumpStock(tester, size: const Size(1280, 800));

      await tester.sendKeyEvent(LogicalKeyboardKey.slash);
      await tester.pumpAndSettle();

      final tf = tester.widget<TextField>(find.byKey(const Key('stock_search_field')));
      expect(tf.focusNode?.hasFocus, isTrue);
    });

    testWidgets('slash_ignored_when_covered', (tester) async {
      final router = await pumpStock(tester, size: const Size(1280, 800));

      router.push('/warehouse/stock/tylo');
      await tester.pumpAndSettle();
      expect(find.text('detail:/warehouse/stock/tylo'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.slash);
      await tester.pumpAndSettle();

      final tf = tester.widget<TextField>(
        find.byKey(const Key('stock_search_field'), skipOffstage: false),
      );
      expect(tf.focusNode?.hasFocus, isFalse);
    });

    testWidgets('slash_in_field_types_slash', (tester) async {
      await pumpStock(tester, size: const Size(1280, 800));

      await tester.tap(find.byKey(const Key('stock_search_field')));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('stock_search_field')), 'a/b');
      await tester.pumpAndSettle();

      final tf = tester.widget<TextField>(find.byKey(const Key('stock_search_field')));
      expect(tf.controller?.text, 'a/b');
    });

    testWidgets('web_no_result_clear', (tester) async {
      await pumpStock(tester, size: const Size(1280, 800));

      await tester.enterText(find.byKey(const Key('stock_search_field')), 'royal');
      await tester.tap(
        find.descendant(
          of: find.byType(WarehouseSegmented),
          matching: find.text('Hết hạn'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Không có kết quả phù hợp'), findsOneWidget);
      await tester.tap(find.text('Xóa tìm kiếm và bộ lọc'));
      await tester.pumpAndSettle();
      expect(find.text('Hiển thị 8 / 8 sản phẩm'), findsOneWidget);
    });

    testWidgets('web_stale_strip_refresh', (tester) async {
      await pumpStock(
        tester,
        size: const Size(1280, 800),
        stale: const _AlwaysStaleWatcher(),
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Dữ liệu có thể đã cũ.', findRichText: true),
        findsOneWidget,
      );
      await tester.tap(find.text('Làm mới'));
      await tester.pumpAndSettle();
      verify(() => stockRepo.loadOverview()).called(greaterThanOrEqualTo(2));
    });

    testWidgets('web_empty_card_create_receipt', (tester) async {
      when(() => stockRepo.loadOverview()).thenAnswer((_) async => t7f1Overview(products: const []));
      String? visited;
      await pumpStock(
        tester,
        size: const Size(1280, 800),
        onNavigate: (p) => visited = p,
      );

      expect(find.text('Chưa có dữ liệu tồn kho'), findsOneWidget);
      await tester.tap(find.text('Lập phiếu nhận'));
      await tester.pumpAndSettle();
      expect(visited, '/warehouse/receipts/new');
    });

    testWidgets('web_error_card_retry', (tester) async {
      var calls = 0;
      when(() => stockRepo.loadOverview()).thenAnswer((_) async {
        calls++;
        if (calls == 1) throw const AppException(AppErrorCode.network);
        return t7f1Overview();
      });

      await pumpStock(tester, size: const Size(1280, 800));
      expect(find.text('Không thể tải dữ liệu tồn kho'), findsOneWidget);
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Hiển thị 8 / 8 sản phẩm'), findsOneWidget);
    });

    testWidgets('web_loading_skeleton_no_counts', (tester) async {
      final completer = Completer<StockOverview>();
      when(() => stockRepo.loadOverview()).thenAnswer((_) => completer.future);

      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: const Scaffold(body: StockListPage()),
        ),
      );
      await tester.pump();

      final seg = tester.widget<WarehouseSegmented>(find.byType(WarehouseSegmented));
      expect(seg.showCounts, isFalse);
      completer.complete(t7f1Overview());
      await tester.pumpAndSettle();
    });

    testWidgets('web_row_tap_opens_detail', (tester) async {
      String? visited;
      await pumpStock(
        tester,
        size: const Size(1280, 800),
        onNavigate: (p) => visited = p,
      );

      await tester.tap(find.byKey(const Key('stock_row_tylo')));
      await tester.pumpAndSettle();
      expect(visited, '/warehouse/stock/tylo');
    });

    testWidgets('resize_keeps_query', (tester) async {
      await pumpStock(tester, size: const Size(1280, 800));

      await tester.enterText(find.byKey(const Key('stock_search_field')), 'amox');
      await tester.pumpAndSettle();

      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();

      final tf = tester.widget<TextField>(find.byKey(const Key('stock_search_field')));
      expect(tf.controller?.text, 'amox');
    });

    testWidgets('web_product_without_code', (tester) async {
      StockOverviewItem item(String id, String name, {required bool isLotTracked}) =>
          StockOverviewItem(
            productId: id,
            name: name,
            code: '',
            barcode: '',
            uom: 'lọ',
            isLotTracked: isLotTracked,
            physical: 1,
            available: 1,
            hasExpired: false,
            hasNearExpiry: false,
            threshold: null,
          );
      when(() => stockRepo.loadOverview()).thenAnswer(
        (_) async => t7f1Overview(
          products: [
            item('lot', 'Nobivac', isLotTracked: true),
            item('plain', 'Bát ăn', isLotTracked: false),
          ],
        ),
      );
      await pumpStock(tester, size: const Size(1280, 800));

      expect(find.text('theo lô'), findsOneWidget);
      expect(find.textContaining('· theo lô'), findsNothing);
      // Không có dòng phụ thì tên nằm giữa dòng.
      expect(
        tester.getCenter(find.text('Bát ăn')).dy,
        moreOrLessEquals(
          tester.getCenter(find.byKey(const Key('stock_row_plain'))).dy,
          epsilon: 1,
        ),
      );
    });

    testWidgets('web_only_rows_scroll', (tester) async {
      await pumpStock(tester, size: const Size(1280, 560));

      final fixed = [
        find.text('Kho'),
        find.byKey(const Key('warehouse_tab_stock')),
        find.byType(WarehouseSegmented),
        find.byKey(const Key('stock_search_field')),
        find.text('Ngưỡng / mục tiêu'),
        find.text('Hiển thị 8 / 8 sản phẩm'),
      ];
      final before = [for (final f in fixed) tester.getTopLeft(f)];
      final firstRow = find.byKey(const Key('stock_row_enro'));
      final firstRowTop = tester.getTopLeft(firstRow).dy;

      await tester.drag(firstRow, const Offset(0, -50));
      await tester.pumpAndSettle();

      expect([for (final f in fixed) tester.getTopLeft(f)], before);
      expect(tester.getTopLeft(firstRow).dy, lessThan(firstRowTop));

      // Đổi từ khoá thì danh sách về lại đầu.
      await tester.enterText(find.byKey(const Key('stock_search_field')), 'SP-');
      await tester.pumpAndSettle();
      expect(find.text('Hiển thị 8 / 8 sản phẩm'), findsOneWidget);
      expect(tester.getTopLeft(firstRow).dy, firstRowTop);
    });

    testWidgets('web_table_scrolls_sideways_when_narrow', (tester) async {
      tester.view.physicalSize = const Size(1024, 560);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: const Scaffold(
            body: Row(
              children: [
                SizedBox(width: 84), // chỗ của thanh bên
                Expanded(child: StockListPage()),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final header = find.text('Sản phẩm');
      final left = tester.getTopLeft(header).dx;
      await tester.drag(header, const Offset(-60, 0));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(header).dx, lessThan(left));
      expect(tester.takeException(), isNull);
    });

    testWidgets('web_no_aside', (tester) async {
      await pumpStock(tester, size: const Size(1280, 800));

      expect(find.byKey(const Key('stock_detail_panel')), findsNothing);
    });
  });
}
