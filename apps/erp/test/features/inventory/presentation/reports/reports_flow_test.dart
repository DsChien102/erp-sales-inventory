import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/data/reports/reports_repository.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/goods_receipt_routes.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_hub_routes.dart';
import 'package:erp/features/inventory/presentation/reports/movement_detail_dialog.dart';
import 'package:erp/features/inventory/presentation/reports/reports_routes.dart';
import 'package:erp/features/inventory/presentation/reports/stock_card_wide.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_list_wide.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../support/inventory_test_surface.dart';
import 'reports_test_support.dart';

class _FakeHubRepo implements WarehouseHubRepository {
  static const _summary = WarehouseHubSummary(
    activated: true,
    productCount: 8,
  );

  @override
  WarehouseHubSummary? get lastSummary => _summary;

  @override
  Future<WarehouseHubSummary> getSummary() async => _summary;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStocktakeRepo implements StocktakeRepository {
  @override
  Future<StocktakeSession> get(String sessionId) async =>
      StocktakeSession.fromJson({
        'id': sessionId,
        'code': 'KK-261201-02',
        'scope_kind': 'PRODUCT',
        'scope_label': 'Tylosin 20%',
        'counter_name': 'Lê Quốc Bảo',
        'reason': 'Kiểm kê cuối kỳ',
        'status': 'COMPLETED',
        'result_kind': 'ADJUSTED',
        'opened_at': '2026-12-01T08:00:00Z',
        'completed_at': '2026-12-01T08:30:00Z',
        'completed_by_name': 'Lê Quốc Bảo',
        'adjustment_value_vnd': -814000,
        'stock_changes': const <dynamic>[],
        'lines': const <dynamic>[],
      });

  @override
  Future<List<StocktakeListRow>> list() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeReceiptRepo implements GoodsReceiptRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProgramsRepo implements SupplierProgramRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

GoRouter _buildRouter({
  required String initialLocation,
  required FakeReportsRepository reportsRepo,
}) {
  final rootKey = GlobalKey<NavigatorState>();
  final shellKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    routes: [
      ShellRoute(
        navigatorKey: shellKey,
        builder: (_, _, child) => child,
        routes: [
          ...warehouseHubRoutes(),
          ...reportsRoutes(repository: reportsRepo),
          ...stocktakeRoutes(repository: _FakeStocktakeRepo()),
          ...goodsReceiptRoutes(
            repository: _FakeReceiptRepo(),
            programs: _FakeProgramsRepo(),
          ),
        ],
      ),
    ],
  );
}

void main() {
  late FakeReportsRepository repo;

  setUp(() async {
    await GetIt.I.reset();
    repo = FakeReportsRepository()
      ..stockReportResult = stockReportOf([stockRow()])
      ..stockCardResult = stockCardOf(lotTracked: false)
      ..movementResult = movementDetailOf();
    GetIt.I.registerSingleton<ReportsRepository>(repo);
    GetIt.I.registerSingleton<WarehouseHubRepository>(_FakeHubRepo());
  });

  tearDown(() async {
    await GetIt.I.reset();
  });

  testWidgets('reports_tab_in_frame_wide', (tester) async {
    useInventoryTestSurface(const Size(1280, 800));
    final router = _buildRouter(
      initialLocation: '/warehouse/reports/stock',
      reportsRepo: repo,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('warehouse_tab_reports')), findsOneWidget);
    expect(find.text('Vắc xin Dại'), findsOneWidget);
  });

  testWidgets('hub_card_opens_report_narrow', (tester) async {
    useInventoryTestSurface(const Size(390, 844));
    final router = _buildRouter(
      initialLocation: '/warehouse',
      reportsRepo: repo,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Báo cáo'));
    await tester.pumpAndSettle();

    expect(
      router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/reports/stock',
    );
    expect(find.text('Vắc xin Dại'), findsOneWidget);
  });

  testWidgets('card_keeps_period', (tester) async {
    useInventoryTestSurface(const Size(1280, 800));
    final router = _buildRouter(
      initialLocation:
          '/warehouse/reports/stock?from=2026-11-01&to=2026-11-30',
      reportsRepo: repo,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Vắc xin Dại'));
    await tester.pumpAndSettle();

    final match = router.routerDelegate.currentConfiguration.last;
    expect(match.matchedLocation, '/warehouse/reports/stock/p1');
    final uri = router.routerDelegate.currentConfiguration.last is ImperativeRouteMatch
        ? (router.routerDelegate.currentConfiguration.last as ImperativeRouteMatch)
            .matches
            .uri
        : router.routerDelegate.currentConfiguration.uri;
    expect(uri.path, '/warehouse/reports/stock/p1');
    expect(uri.queryParameters['from'], '2026-11-01');
    expect(uri.queryParameters['to'], '2026-11-30');
    expect(find.byType(StockCardWide), findsOneWidget);
  });

  testWidgets('movement_dialog_over_card_wide', (tester) async {
    useInventoryTestSurface(const Size(1280, 800));
    final router = _buildRouter(
      initialLocation: '/warehouse/reports/stock/p1',
      reportsRepo: repo,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    expect(find.byType(StockCardWide), findsOneWidget);
    await tester.tap(find.text('Nhận hàng'));
    await tester.pumpAndSettle();

    // Hộp 640 mở trên Thẻ kho (trang dưới vẫn vẽ)
    expect(find.byType(MovementDetailDialog), findsOneWidget);
    expect(find.byType(StockCardWide), findsOneWidget);

    await tester.tap(find.widgetWithText(VButton, 'Đóng'));
    await tester.pumpAndSettle();

    expect(find.byType(MovementDetailDialog), findsNothing);
    expect(find.byType(StockCardWide), findsOneWidget);
  });

  testWidgets('direct_movement_open_wide', (tester) async {
    useInventoryTestSurface(const Size(1280, 800));
    final router = _buildRouter(
      initialLocation: '/warehouse/movements/m1',
      reportsRepo: repo,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MovementDetailDialog), findsOneWidget);
    await tester.tap(find.widgetWithText(VButton, 'Đóng'));
    await tester.pumpAndSettle();

    expect(
      router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/reports/stock',
    );
  });

  testWidgets('open_stocktake_source', (tester) async {
    useInventoryTestSurface(const Size(1280, 800));
    repo.movementResult = MovementDetail(
      movementId: 'm1',
      product: const StockCardProduct(
        productId: 'p1',
        name: 'Tylosin 20%',
        code: 'SP-TYLO',
        uom: 'lọ',
        isLotTracked: true,
      ),
      lotCode: 'TY2408',
      movementKind: 'COUNT_LOSS',
      reason: 'EXPIRED',
      intentType: 'STOCKTAKE',
      quantityDelta: -11,
      beforeQty: 11,
      afterQty: 0,
      businessDate: DateTime(2026, 12, 1),
      recordedAt: DateTime(2026, 12, 1, 8, 30),
      actorName: 'Lê Quốc Bảo',
      valueAmount: -814000,
      source: const MovementSource(
        kind: 'STOCKTAKE',
        docCode: 'KK-261201-02',
        stocktakeSessionId: 's1',
      ),
    );
    final router = _buildRouter(
      initialLocation: '/warehouse/reports/stock/p1',
      reportsRepo: repo,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nhận hàng'));
    await tester.pumpAndSettle();
    expect(find.byType(MovementDetailDialog), findsOneWidget);

    await tester.tap(find.text('Mở phiếu gốc'));
    await tester.pumpAndSettle();

    expect(
      router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/stocktakes/s1/result',
    );
    expect(find.byType(StockCardWide), findsOneWidget);
    expect(find.byType(MovementDetailDialog), findsOneWidget);
    expect(find.byType(StocktakeListWide), findsNothing);
  });

  testWidgets('back_from_card_narrow', (tester) async {
    useInventoryTestSurface(const Size(390, 844));
    final router = _buildRouter(
      initialLocation: '/warehouse/reports/stock',
      reportsRepo: repo,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Vắc xin Dại'));
    await tester.pumpAndSettle();
    expect(
      router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/reports/stock/p1',
    );

    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pumpAndSettle();
    expect(
      router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/reports/stock',
    );
  });

  testWidgets('reports_routes: gross profit route reads mode and period from query', (
    tester,
  ) async {
    useInventoryTestSurface(const Size(390, 844));
    repo
      ..grossProductResult = grossProductOf()
      ..grossOrderResult = grossOrderOf();
    final router = GoRouter(
      initialLocation:
          '/warehouse/reports/gross-profit?from=2026-10-01&to=2026-10-31&mode=ORDER',
      routes: [...reportsRoutes(repository: repo)],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    expect(repo.grossPeriods, hasLength(1));
    expect(
      repo.grossPeriods.single,
      ReportPeriod(from: DateTime(2026, 10, 1), to: DateTime(2026, 10, 31)),
    );
    expect(find.text('DH-0001'), findsOneWidget);
  });

  testWidgets('switch_report_tabs_wide_keeps_period', (tester) async {
    useInventoryTestSurface(const Size(1280, 800));
    repo
      ..grossProductResult = grossProductOf()
      ..supplierResult = supplierReportOf();
    final router = _buildRouter(
      initialLocation:
          '/warehouse/reports/stock?from=2026-11-01&to=2026-11-30',
      reportsRepo: repo,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lãi gộp'));
    await tester.pumpAndSettle();
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '/warehouse/reports/gross-profit',
    );
    expect(
      router.routerDelegate.currentConfiguration.uri.queryParameters['from'],
      '2026-11-01',
    );
    expect(find.text('Amoxicillin 500mg'), findsOneWidget);

    await tester.tap(find.text('Nhập hàng theo NCC'));
    await tester.pumpAndSettle();
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '/warehouse/reports/supplier-purchases',
    );
    expect(
      router.routerDelegate.currentConfiguration.uri.queryParameters['to'],
      '2026-11-30',
    );
    expect(find.text('Cty Thú y A'), findsOneWidget);
  });

  testWidgets('narrow_gross_profit_back_goes_to_warehouse', (tester) async {
    useInventoryTestSurface(const Size(390, 844));
    repo.grossProductResult = grossProductOf();
    final router = _buildRouter(
      initialLocation:
          '/warehouse/reports/gross-profit?from=2026-11-01&to=2026-11-30',
      reportsRepo: repo,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Quay về Kho'));
    await tester.pumpAndSettle();
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '/warehouse',
    );
  });
}
