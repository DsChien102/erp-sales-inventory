import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/costing/costing_repository.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/stock/stock_repository.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_models.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_repository.dart';
import 'package:erp/features/inventory/logic/stock/stale_watcher.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_detail_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_list_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_provenance_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/t7f1_samples.dart';

class _FakeStockRepo extends Fake implements StockRepository {
  _FakeStockRepo({
    Map<String, StockDetail>? details,
    this.error,
    this.completer,
  }) : details = details ?? Map<String, StockDetail>.from(t7f2Details);

  final Map<String, StockDetail> details;
  Object? error;
  Completer<StockDetail>? completer;
  int detailCalls = 0;

  @override
  Future<StockOverview> loadOverview() async => t7f1Overview();

  @override
  Future<StockDetail> loadDetail(String productId) async {
    detailCalls++;
    if (completer != null) return completer!.future;
    if (error != null) throw error!;
    final d = details[productId];
    if (d == null) throw StateError('No sample for $productId');
    return d;
  }
}

class _FakeCostingRepo extends Fake implements CostingRepository {
  @override
  Future<CostVersionList> versions(String productId) async =>
      productId == 'rc' ? t7f2CostVersionsRc() : t7f2CostVersionsEmptyNob();
}

class _FakeHubRepo extends Fake implements WarehouseHubRepository {
  @override
  WarehouseHubSummary? get lastSummary => t7f1HubSummary();

  @override
  Future<WarehouseHubSummary> getSummary() async => t7f1HubSummary();
}

class _FakeRebateRepo extends Fake implements SupplierRebateRepository {
  @override
  Future<SupplierCompare> compareSuppliers(String productId) async =>
      t7f2CompareNob();
}

Future<GoRouter> _pumpNarrow(
  WidgetTester tester, {
  required String productId,
  String? initialName,
  _FakeStockRepo? repo,
  StaleWatcher? stale,
  bool? thresholdResult,
  List<String>? pushed,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await getIt.reset();
  getIt
    ..registerSingleton<StockRepository>(repo ?? _FakeStockRepo())
    ..registerSingleton<CostingRepository>(_FakeCostingRepo())
    ..registerSingleton<SupplierRebateRepository>(_FakeRebateRepo());
  addTearDown(() async => getIt.reset());

  final router = GoRouter(
    initialLocation: '/warehouse/stock/$productId',
    routes: [
      GoRoute(
        path: '/warehouse/stock',
        builder: (_, _) => const Scaffold(body: Text('Danh sách tồn')),
      ),
      GoRoute(
        path: '/warehouse/stock/:productId',
        builder: (_, state) => StockDetailPage(
          productId: state.pathParameters['productId']!,
          initialName: initialName,
          stale: stale,
        ),
        routes: [
          GoRoute(
            path: 'suppliers',
            builder: (_, state) {
              pushed?.add(state.uri.toString());
              return const Scaffold(body: Text('Trang so sánh NCC'));
            },
          ),
        ],
      ),
      GoRoute(
        path: '/warehouse/stock-policy/product/:productId',
        builder: (context, state) {
          pushed?.add(state.uri.toString());
          return Scaffold(
            body: ElevatedButton(
              onPressed: () => context.pop(thresholdResult ?? false),
              child: const Text('Xong ngưỡng'),
            ),
          );
        },
      ),
      GoRoute(
        path: '/warehouse/stocktakes/new',
        builder: (_, state) {
          pushed?.add(state.uri.toString());
          return const Scaffold(body: Text('Tạo phiên kiểm kê'));
        },
      ),
      GoRoute(
        path: '/warehouse/reports/stock/:productId',
        builder: (_, state) {
          pushed?.add(state.uri.toString());
          return const Scaffold(body: Text('Trang thẻ kho'));
        },
      ),
      GoRoute(
        path: '/warehouse/receipts/:id',
        builder: (_, state) {
          pushed?.add(state.uri.toString());
          return const Scaffold(body: Text('Chi tiết phiếu nhận'));
        },
      ),
      GoRoute(
        path: '/warehouse/costing/runs/:id',
        builder: (_, state) {
          pushed?.add(state.uri.toString());
          return const Scaffold(body: Text('Chi tiết lần tính'));
        },
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
  );
  if (repo?.completer != null) {
    await tester.pump();
  } else {
    await tester.pumpAndSettle();
  }
  return router;
}

void main() {
  group('StockDetailNarrow (390x844)', () {
    testWidgets('narrow_nobivac_hero', (tester) async {
      await _pumpNarrow(tester, productId: 'nob');

      expect(find.text('Nobivac DHPPi'), findsOneWidget);
      expect(find.text('SP-000184 · hộp · theo lô'), findsOneWidget);
      expect(find.text('Khả dụng'), findsOneWidget);
      expect(find.text('Có lô cận hạn'), findsOneWidget);
      expect(find.text('120'), findsNWidgets(2)); // khả dụng + vật lý
      expect(find.text('Tồn vật lý'), findsOneWidget);
      expect(find.text('Ngưỡng 30'), findsOneWidget);
      expect(find.text('Mục tiêu 80 hộp'), findsOneWidget);
      expect(
        find.text('Kho chính · Dữ liệu đến 09:41, 01/12/2026'),
        findsOneWidget,
      );
      expect(find.text('Sửa ngưỡng'), findsOneWidget);
    });

    testWidgets('narrow_tylosin_primary_badge', (tester) async {
      final pushed = <String>[];
      await _pumpNarrow(tester, productId: 'tylo', pushed: pushed);

      expect(find.text('Có lô hết hạn'), findsNWidgets(2)); // badge hero + banner
      expect(find.text('Tồn thấp'), findsNothing);
      expect(
        find.text('Không đủ điều kiện bán: Hết hạn 11 lọ'),
        findsOneWidget,
      );
      expect(
        find.text('Lô TY2408 · 11 lọ không đủ điều kiện bán.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Điều chỉnh lô hết hạn'));
      await tester.pumpAndSettle();
      expect(pushed, contains('/warehouse/stocktakes/new?lotId=lot-ty2408'));
    });

    testWidgets('narrow_lot_rows', (tester) async {
      await _pumpNarrow(tester, productId: 'nob');

      expect(find.text('2 lô'), findsOneWidget);
      final dh2509Y = tester.getTopLeft(find.text('Lô DH2509')).dy;
      final dh2507Y = tester.getTopLeft(find.text('Lô DH2507')).dy;
      expect(dh2509Y, lessThan(dh2507Y));

      final nearText = tester.widget<Text>(find.text('Cận hạn · còn 29 ngày'));
      final colors = tester.element(find.text('Cận hạn · còn 29 ngày')).vColors;
      expect(nearText.style?.color, colors.warning);
      expect(find.text('50 hộp'), findsOneWidget);
    });

    testWidgets('narrow_oxy_no_threshold', (tester) async {
      await _pumpNarrow(tester, productId: 'oxy');

      expect(find.text('Chưa có ngưỡng tồn'), findsOneWidget);
      expect(find.text('Đặt ngưỡng'), findsOneWidget);
      expect(find.text('Lô và hạn dùng'), findsNothing);
    });

    testWidgets('narrow_enro_zero_danger', (tester) async {
      await _pumpNarrow(tester, productId: 'enro');

      expect(find.text('Hết hàng'), findsOneWidget);
      final zeroTexts = tester.widgetList<Text>(find.text('0')).toList();
      final dangerColor = tester.element(find.text('Hết hàng')).vColors.danger;
      expect(zeroTexts.any((t) => t.style?.color == dangerColor), isTrue);
    });

    testWidgets('narrow_cost_group', (tester) async {
      await _pumpNarrow(tester, productId: 'nob');

      await tester.scrollUntilVisible(
        find.text('Lịch sử giá vốn'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Chưa công bố'), findsOneWidget);
      expect(find.text('185.000đ/hộp'), findsOneWidget);
      expect(find.text('22.200.000đ'), findsOneWidget);
      expect(find.text('Lịch sử giá vốn'), findsOneWidget);
      expect(
        find.text(
          'Phương pháp: Bình quân liên hoàn. Xuất kho đang dùng giá tạm (bình quân liên hoàn).',
        ),
        findsOneWidget,
      );
    });

    testWidgets('cost_null_hides_cost', (tester) async {
      final nob = t7f2Details['nob']!;
      final masked = StockDetail(
        asOf: nob.asOf,
        warehouseName: nob.warehouseName,
        isOwner: false,
        productId: nob.productId,
        name: nob.name,
        code: nob.code,
        uom: nob.uom,
        isLotTracked: nob.isLotTracked,
        physical: nob.physical,
        available: nob.available,
        expiredQuantity: nob.expiredQuantity,
        threshold: nob.threshold,
        target: nob.target,
        lots: nob.lots,
        latestMovement: nob.latestMovement,
        cost: null,
      );
      await _pumpNarrow(
        tester,
        productId: 'nob',
        repo: _FakeStockRepo(details: {'nob': masked}),
      );

      expect(find.text('Giá vốn'), findsNothing);
      expect(find.text('Lịch sử giá vốn'), findsNothing);
    });

    testWidgets('narrow_links', (tester) async {
      final pushed = <String>[];
      await _pumpNarrow(tester, productId: 'nob', pushed: pushed);

      await tester.scrollUntilVisible(
        find.text('Nguồn và thời điểm cập nhật'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Nguồn và thời điểm cập nhật'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nguồn và thời điểm cập nhật'));
      await tester.pumpAndSettle();
      expect(find.byType(StockProvenanceSheet), findsOneWidget);
      Navigator.of(tester.element(find.byType(StockProvenanceSheet))).pop();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('So sánh nhà cung cấp'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('So sánh nhà cung cấp'));
      await tester.pumpAndSettle();
      expect(pushed, contains('/warehouse/stock/nob/suppliers'));
    });

    testWidgets('threshold_saved_refreshes', (tester) async {
      final repo = _FakeStockRepo();
      await _pumpNarrow(
        tester,
        productId: 'nob',
        repo: repo,
        thresholdResult: true,
      );
      expect(repo.detailCalls, 1);

      await tester.tap(find.byKey(const Key('stock_detail_threshold')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xong ngưỡng'));
      await tester.pumpAndSettle();

      expect(repo.detailCalls, 2);
    });

    testWidgets('narrow_stale_refresh', (tester) async {
      final repo = _FakeStockRepo();
      var now = DateTime(2026, 12, 1, 9, 50);
      final watcher = StaleWatcher(now: () => now);
      await _pumpNarrow(tester, productId: 'nob', repo: repo, stale: watcher);
      expect(repo.detailCalls, 1);

      // Simulate app resume -> stale (asOf = 09:41, now = 09:50 -> > 5 min)
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.text('Dữ liệu có thể đã cũ'), findsOneWidget);
      now = DateTime(2026, 12, 1, 9, 42);
      await tester.tap(
        find.descendant(
          of: find.byType(StockDetailPage),
          matching: find.text('Làm mới'),
        ),
      );
      await tester.pumpAndSettle();

      expect(repo.detailCalls, 2);
    });

    testWidgets('narrow_loading_skeleton', (tester) async {
      final completer = Completer<StockDetail>();
      await _pumpNarrow(
        tester,
        productId: 'nob',
        initialName: 'Nobivac DHPPi',
        repo: _FakeStockRepo(completer: completer),
      );
      // Do not pumpAndSettle on pending completer
      expect(find.text('Nobivac DHPPi'), findsOneWidget);
      expect(find.byType(InventoryLoading), findsOneWidget);
    });

    testWidgets('narrow_error_retry', (tester) async {
      final repo = _FakeStockRepo(error: const AppException('NETWORK_ERROR'));
      await _pumpNarrow(tester, productId: 'nob', repo: repo);

      expect(find.text('Không thể tải chi tiết tồn kho'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);

      repo.error = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();

      expect(find.text('Nobivac DHPPi'), findsOneWidget);
      expect(find.text('SP-000184 · hộp · theo lô'), findsOneWidget);
    });

    testWidgets('permission_error_like_load_error', (tester) async {
      final repo = _FakeStockRepo(
        error: const AppException('PERMISSION_DENIED'),
      );
      await _pumpNarrow(tester, productId: 'nob', repo: repo);

      expect(find.text('Không thể tải chi tiết tồn kho'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
    });

    testWidgets('back_pops_or_goes_list', (tester) async {
      final router = await _pumpNarrow(tester, productId: 'nob');
      await tester.tap(find.byTooltip('Quay lại'));
      await tester.pumpAndSettle();
      expect(find.text('Danh sách tồn'), findsOneWidget);
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/warehouse/stock',
      );
    });

    testWidgets('no_receive_entry', (tester) async {
      await _pumpNarrow(tester, productId: 'nob');
      expect(find.text('Nhận hàng'), findsNothing);
    });
  });

  group('StockDetailWide (1280x800)', () {
    Future<GoRouter> pumpWide(
      WidgetTester tester, {
      String initialLocation = '/warehouse/stock/tylo',
      String? initialName,
      _FakeStockRepo? repo,
      StaleWatcher? stale,
      bool? thresholdResult,
      List<String>? pushed,
    }) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await getIt.reset();
      getIt
        ..registerSingleton<WarehouseHubRepository>(_FakeHubRepo())
        ..registerSingleton<StockRepository>(repo ?? _FakeStockRepo())
        ..registerSingleton<CostingRepository>(_FakeCostingRepo())
        ..registerSingleton<SupplierRebateRepository>(_FakeRebateRepo());
      addTearDown(() async => getIt.reset());

      final router = GoRouter(
        initialLocation: initialLocation,
        routes: [
          ShellRoute(
            builder: (_, _, child) => Scaffold(
              body: Row(
                children: [
                  const SizedBox(width: 84, child: ColoredBox(color: Colors.white)),
                  Expanded(child: child),
                ],
              ),
            ),
            routes: [
              GoRoute(
                path: '/warehouse/stock',
                builder: (_, _) => const StockListPage(),
                routes: [
                  GoRoute(
                    path: ':productId',
                    pageBuilder: (_, state) => InventorySubroutePage(
                      key: state.pageKey,
                      name: 'warehouse.stock.detail',
                      maxWidth: 900,
                      child: StockDetailPage(
                        productId: state.pathParameters['productId']!,
                        initialName: initialName,
                        stale: stale,
                      ),
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: '/warehouse/stock-policy/product/:productId',
                builder: (context, state) {
                  pushed?.add(state.uri.toString());
                  return Scaffold(
                    body: ElevatedButton(
                      onPressed: () => context.pop(thresholdResult ?? false),
                      child: const Text('Lưu ngưỡng'),
                    ),
                  );
                },
              ),
              GoRoute(
                path: '/warehouse/stocktakes/new',
                builder: (context, state) {
                  pushed?.add(state.uri.toString());
                  return Scaffold(
                    body: ElevatedButton(
                      onPressed: () => context.pop(),
                      child: const Text('Đóng kiểm kê'),
                    ),
                  );
                },
              ),
              GoRoute(
                path: '/warehouse/reports/stock/:productId',
                builder: (context, state) {
                  pushed?.add(state.uri.toString());
                  return Scaffold(
                    body: ElevatedButton(
                      onPressed: () => context.pop(),
                      child: const Text('Đóng thẻ kho'),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
      );
      if (repo?.completer != null) {
        await tester.pump();
      } else {
        await tester.pumpAndSettle();
      }
      return router;
    }

    testWidgets('web_header', (tester) async {
      await pumpWide(tester, initialLocation: '/warehouse/stock/tylo');
      final inDetail = find.byType(StockDetailPage);
      expect(find.descendant(of: inDetail, matching: find.text('Tylosin 20%')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('SP-000122 · lọ · theo lô')), findsOneWidget);
      expect(find.byKey(const Key('stock_detail_close')), findsOneWidget);
    });

    testWidgets('web_stats', (tester) async {
      await pumpWide(tester, initialLocation: '/warehouse/stock/tylo');
      final inDetail = find.byType(StockDetailPage);
      expect(find.descendant(of: inDetail, matching: find.text('Khả dụng')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('3 lọ')), findsNWidgets(2)); // stat + lot row
      expect(find.descendant(of: inDetail, matching: find.text('Có lô hết hạn')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('Tồn vật lý')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('14 lọ')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('11 lọ hết hạn, không bán được')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('Ngưỡng / mục tiêu')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('8 / 24')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('Sửa ngưỡng')), findsOneWidget);
    });

    testWidgets('web_oxy_threshold_unset', (tester) async {
      await pumpWide(tester, initialLocation: '/warehouse/stock/oxy');
      final inDetail = find.byType(StockDetailPage);
      expect(find.descendant(of: inDetail, matching: find.text('—')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('Đặt ngưỡng')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('Sản phẩm không quản lý theo lô.')), findsOneWidget);
    });

    testWidgets('web_alert_and_lots', (tester) async {
      await pumpWide(tester, initialLocation: '/warehouse/stock/tylo');
      final inDetail = find.byType(StockDetailPage);
      expect(find.descendant(of: inDetail, matching: find.text('Điều chỉnh lô hết hạn')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('Lô TY2408')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('31/10/2026')), findsOneWidget);
      final dangerColor = tester.element(find.byType(StockDetailPage)).vColors.danger;
      final hsdText = tester.widget<Text>(find.descendant(of: inDetail, matching: find.text('31/10/2026')));
      expect(hsdText.style?.color, dangerColor);
      expect(find.descendant(of: inDetail, matching: find.text('Hết hạn')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('Điều chỉnh')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('Lô TY2511')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('11/2027')), findsOneWidget);
    });

    testWidgets('web_nobivac_near_pill', (tester) async {
      await pumpWide(tester, initialLocation: '/warehouse/stock/nob');
      final inDetail = find.byType(StockDetailPage);
      expect(find.descendant(of: inDetail, matching: find.text('Cận hạn · còn 29 ngày')), findsOneWidget);
      final y1 = tester.getTopLeft(find.descendant(of: inDetail, matching: find.text('Lô DH2509'))).dy;
      final y2 = tester.getTopLeft(find.descendant(of: inDetail, matching: find.text('Lô DH2507'))).dy;
      expect(y1, lessThan(y2));
    });

    testWidgets('web_cost_and_source_cards', (tester) async {
      await pumpWide(tester, initialLocation: '/warehouse/stock/tylo');
      final inDetail = find.byType(StockDetailPage);
      expect(find.descendant(of: inDetail, matching: find.text('GIÁ VỐN')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('NGUỒN CẬP NHẬT')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('74.000đ/lọ')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('73.500đ/lọ')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('1.029.000đ')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('09:41 · 01/12/2026')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('Nhận hàng gần nhất')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('01/12/2026 · +3 lọ')), findsOneWidget);
    });

    testWidgets('web_source_only_when_cost_null', (tester) async {
      final nob = t7f2Details['nob']!;
      final masked = StockDetail(
        asOf: nob.asOf,
        warehouseName: nob.warehouseName,
        isOwner: false,
        productId: nob.productId,
        name: nob.name,
        code: nob.code,
        uom: nob.uom,
        isLotTracked: nob.isLotTracked,
        physical: nob.physical,
        available: nob.available,
        expiredQuantity: nob.expiredQuantity,
        threshold: nob.threshold,
        target: nob.target,
        lots: nob.lots,
        latestMovement: nob.latestMovement,
        cost: null,
      );
      await pumpWide(
        tester,
        initialLocation: '/warehouse/stock/nob',
        repo: _FakeStockRepo(details: {'nob': masked}),
      );
      final inDetail = find.byType(StockDetailPage);
      expect(find.descendant(of: inDetail, matching: find.text('GIÁ VỐN')), findsNothing);
      expect(find.descendant(of: inDetail, matching: find.text('Lịch sử giá vốn')), findsNothing);
      expect(find.descendant(of: inDetail, matching: find.text('NGUỒN CẬP NHẬT')), findsOneWidget);
    });

    testWidgets('web_footer_actions', (tester) async {
      final pushed = <String>[];
      final router = await pumpWide(
        tester,
        initialLocation: '/warehouse/stock/tylo',
        pushed: pushed,
      );
      final inDetail = find.byType(StockDetailPage);
      expect(find.descendant(of: inDetail, matching: find.text('Lịch sử giá vốn')), findsOneWidget);

      await tester.tap(find.descendant(of: inDetail, matching: find.text('Xem thẻ kho')));
      await tester.pumpAndSettle();
      expect(pushed, contains('/warehouse/reports/stock/tylo?back=stock'));
      expect(find.text('Đóng thẻ kho').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Đóng thẻ kho'));
      await tester.pumpAndSettle();

      await tester.tap(find.descendant(of: inDetail, matching: find.text('So sánh nhà cung cấp')));
      await tester.pumpAndSettle();
      expect(find.descendant(of: inDetail, matching: find.text('So sánh nhà cung cấp')), findsOneWidget);
      expect(router.routeInformationProvider.value.uri.path, '/warehouse/stock/tylo');
    });

    testWidgets('web_links_open_targets', (tester) async {
      final pushed = <String>[];
      await pumpWide(
        tester,
        initialLocation: '/warehouse/stock/tylo',
        pushed: pushed,
      );

      await tester.tap(find.byKey(const Key('stock_detail_threshold')));
      await tester.pumpAndSettle();
      expect(pushed, contains('/warehouse/stock-policy/product/tylo'));
      expect(find.text('Lưu ngưỡng').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Lưu ngưỡng'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Điều chỉnh'));
      await tester.pumpAndSettle();
      expect(pushed, contains('/warehouse/stocktakes/new?lotId=lot-ty2408'));
    });

    testWidgets('web_stale_strip', (tester) async {
      final repo = _FakeStockRepo();
      var now = DateTime(2026, 12, 1, 9, 50);
      await pumpWide(
        tester,
        initialLocation: '/warehouse/stock/nob',
        repo: repo,
        stale: StaleWatcher(now: () => now),
      );
      expect(repo.detailCalls, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.textContaining('Dữ liệu đến 09:41 · 01/12/2026.'), findsOneWidget);
      now = DateTime(2026, 12, 1, 9, 42);
      await tester.tap(
        find.descendant(
          of: find.byType(StockDetailPage),
          matching: find.text('Làm mới'),
        ),
      );
      await tester.pumpAndSettle();
      expect(repo.detailCalls, 2);
    });

    testWidgets('web_loading_skeleton', (tester) async {
      await pumpWide(
        tester,
        initialLocation: '/warehouse/stock/nob',
        initialName: 'Nobivac DHPPi',
        repo: _FakeStockRepo(completer: Completer<StockDetail>()),
      );
      final inDetail = find.byType(StockDetailPage);
      expect(find.descendant(of: inDetail, matching: find.text('Nobivac DHPPi')), findsOneWidget);
      expect(find.descendant(of: inDetail, matching: find.text('Xem thẻ kho')), findsNothing);
    });

    testWidgets('web_error_center_retry', (tester) async {
      final repo = _FakeStockRepo(error: const AppException('NETWORK_ERROR'));
      await pumpWide(
        tester,
        initialLocation: '/warehouse/stock/nob',
        repo: repo,
      );
      expect(find.text('Không thể tải chi tiết tồn kho'), findsOneWidget);
      repo.error = null;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.descendant(of: find.byType(StockDetailPage), matching: find.text('SP-000184 · hộp · theo lô')), findsOneWidget);
    });

    testWidgets('web_row_tap_opens_box', (tester) async {
      await pumpWide(tester, initialLocation: '/warehouse/stock');
      await tester.tap(find.byKey(const Key('stock_row_tylo')));
      await tester.pumpAndSettle();
      expect(find.byType(StockDetailPage), findsOneWidget);
      expect(find.byType(StockListPage), findsOneWidget);
      expect(find.byKey(const Key('inventory_subroute_scrim')), findsOneWidget);
    });

    testWidgets('web_threshold_saved_refreshes', (tester) async {
      final repo = _FakeStockRepo();
      await pumpWide(
        tester,
        initialLocation: '/warehouse/stock/tylo',
        repo: repo,
        thresholdResult: true,
      );
      expect(repo.detailCalls, 1);
      await tester.tap(find.byKey(const Key('stock_detail_threshold')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lưu ngưỡng'));
      await tester.pumpAndSettle();
      expect(repo.detailCalls, 2);
    });

    testWidgets('web_no_receive_entry', (tester) async {
      await pumpWide(tester, initialLocation: '/warehouse/stock/nob');
      expect(find.descendant(of: find.byType(StockDetailPage), matching: find.text('Nhận hàng')), findsNothing);
    });

    testWidgets('detail_opens_run_after_close_1280', (tester) async {
      final pushed = <String>[];
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await getIt.reset();
      getIt
        ..registerSingleton<WarehouseHubRepository>(_FakeHubRepo())
        ..registerSingleton<StockRepository>(_FakeStockRepo())
        ..registerSingleton<CostingRepository>(_FakeCostingRepo())
        ..registerSingleton<SupplierRebateRepository>(_FakeRebateRepo());
      addTearDown(() async => getIt.reset());

      final router = GoRouter(
        initialLocation: '/warehouse/stock/rc',
        routes: [
          GoRoute(
            path: '/warehouse/stock',
            builder: (_, _) => const StockListPage(),
            routes: [
              GoRoute(
                path: ':productId',
                pageBuilder: (_, state) => InventorySubroutePage(
                  key: state.pageKey,
                  maxWidth: 900,
                  child: StockDetailPage(productId: state.pathParameters['productId']!),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/warehouse/costing/runs/:id',
            builder: (_, state) {
              pushed.add(state.uri.toString());
              return const Scaffold(body: Text('Trang lần tính'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lịch sử giá vốn'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chốt kỳ 10/2026'));
      await tester.pumpAndSettle();

      expect(pushed, contains('/warehouse/costing/runs/run-2610-c'));
      expect(find.text('Trang lần tính').hitTestable(), findsOneWidget);
    });
  });
}
