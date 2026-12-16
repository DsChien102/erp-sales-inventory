// T7-F2 Task 8 — Golden tests cho Chi tiết tồn, sheet lô/nguồn, Lịch sử giá vốn, So sánh NCC.
// Run: cd apps/erp && flutter test test/features/inventory/presentation/golden/t7f2_golden_test.dart --update-goldens
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/core/session/session_store.dart';
import 'package:erp/features/dashboard/data/default_pair_repository.dart';
import 'package:erp/features/dashboard/presentation/store_shell.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/costing/costing_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/stock/stock_repository.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_models.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_repository.dart';
import 'package:erp/features/inventory/logic/stock/stale_watcher.dart';
import 'package:erp/features/inventory/logic/stock/stock_detail_view.dart';
import 'package:erp/features/inventory/presentation/costing/cost_versions_dialog.dart';
import 'package:erp/features/inventory/presentation/costing/cost_versions_sheet.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_tab_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_detail_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_list_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_lot_sheet.dart';
import 'package:erp/features/inventory/presentation/stock/stock_provenance_sheet.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/supplier_compare_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/support/scripted_auth.dart';
import '../../../dashboard/presentation/fake_default_pair_repository.dart';
import '../../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont, repoRoot;
import '../../support/t7f1_samples.dart';

Future<void> _loadFonts() async {
  await loadInterFont();
  final rootDir = repoRoot();

  final interDir = Directory(
    '$rootDir/packages/c45_design_system/assets/fonts/ttf_Inter',
  );
  if (interDir.existsSync()) {
    final pkgLoader = FontLoader('packages/c45_design_system/Inter');
    for (final f in interDir.listSync().whereType<File>()) {
      if (!f.path.endsWith('.ttf')) continue;
      final bytes = await f.readAsBytes();
      pkgLoader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await pkgLoader.load();
  }

  final monoDir = Directory(
    '$rootDir/packages/c45_design_system/assets/fonts/ttf_JetBrainsMono',
  );
  if (monoDir.existsSync()) {
    final loader = FontLoader('packages/c45_design_system/JetBrains Mono');
    final monoFile = RegExp(r'/JetBrainsMono-(Regular|Medium|SemiBold|Bold)\.ttf$');
    for (final f in monoDir.listSync().whereType<File>()) {
      if (!monoFile.hasMatch(f.path)) continue;
      final bytes = await f.readAsBytes();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  final configFile = File('$rootDir/.dart_tool/package_config.json');
  final config = jsonDecode(await configFile.readAsString()) as Map<String, dynamic>;
  final entry = (config['packages'] as List).cast<Map<String, dynamic>>().firstWhere(
    (p) => p['name'] == 'lucide_icons_flutter',
  );
  final pkgRoot = configFile.uri.resolve(entry['rootUri'] as String);
  final ttf = File.fromUri(
    Uri.parse(pkgRoot.toString().endsWith('/') ? '$pkgRoot' : '$pkgRoot/')
        .resolve('assets/lucide.ttf'),
  );
  final lucideBytes = await ttf.readAsBytes();
  await (FontLoader(
    'packages/lucide_icons_flutter/Lucide',
  )..addFont(Future.value(ByteData.view(lucideBytes.buffer)))).load();

  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot == null) return;
  final material = await File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ).readAsBytes();
  await (FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(material.buffer))))
      .load();
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

base class _FakeSessionStore extends SessionStore {
  @override
  bool get isOwner => true;

  @override
  bool hasPermission(String code) => true;

  @override
  String? get tenantId => 'tenant-t7f2';
}

class _FakeHubRepo extends Fake implements WarehouseHubRepository {
  @override
  WarehouseHubSummary? get lastSummary => t7f1HubSummary();

  @override
  Future<WarehouseHubSummary> getSummary() async => t7f1HubSummary();
}

class _FakeStockRepo extends Fake implements StockRepository {
  _FakeStockRepo({this.hangDetail = false, this.detailError});

  final bool hangDetail;
  final Object? detailError;

  @override
  Future<StockOverview> loadOverview() async => t7f1Overview();

  @override
  Future<StockDetail> loadDetail(String productId) async {
    if (hangDetail) return Completer<StockDetail>().future;
    if (detailError != null) throw detailError!;
    return t7f2Details[productId]!;
  }
}

class _FakeCostingRepo extends Fake implements CostingRepository {
  _FakeCostingRepo({this.result, this.hang = false, this.error});

  final CostVersionList? result;
  final bool hang;
  final Object? error;

  @override
  Future<CostVersionList> versions(String productId) async {
    if (hang) return Completer<CostVersionList>().future;
    if (error != null) throw error!;
    return result ??
        (productId == 'rc' ? t7f2CostVersionsRc() : t7f2CostVersionsEmptyNob());
  }
}

class _FakeRebateRepo extends Fake implements SupplierRebateRepository {
  _FakeRebateRepo({this.result, this.hang = false, this.error});

  final SupplierCompare? result;
  final bool hang;
  final Object? error;

  @override
  Future<SupplierCompare> compareSuppliers(String productId) async {
    if (hang) return Completer<SupplierCompare>().future;
    if (error != null) throw error!;
    return result ?? t7f2CompareNob();
  }
}

class _AlwaysStaleWatcher extends StaleWatcher {
  const _AlwaysStaleWatcher();

  @override
  bool isStale(DateTime asOf) => true;
}

String _outPath(String name) =>
    '${repoRoot()}/apps/erp/test/goldens/T7/T7-F2/flutter-$name.png';

void main() {
  setUpAll(() async {
    await _loadFonts();
  });

  tearDown(() async {
    await getIt.reset();
  });

  // R2: test mặc định vẽ BoxShadow không mờ (dải xám cạnh cứng dưới hộp 900 / 640) —
  // bật bóng thật khi pump và chụp golden, giống t4f5_detail_golden_test.dart.
  void testGolden(String name, Future<void> Function(WidgetTester) body) {
    testWidgets(name, (tester) async {
      debugDisableShadows = false;
      try {
        await body(tester);
      } finally {
        debugDisableShadows = true;
      }
    });
  }

  Future<GlobalKey> pumpShell(
    WidgetTester tester, {
    required Size size,
    required String location,
    _FakeStockRepo? stockRepo,
    _FakeCostingRepo? costingRepo,
    _FakeRebateRepo? rebateRepo,
    StaleWatcher? stale,
    bool triggerResume = false,
    String? initialName,
    StockDetailView initialView = StockDetailView.detail,
  }) async {
    await getIt.reset();
    final store = _FakeSessionStore();
    final session = loginSession(store: store);
    session.applySignedInUser('user-t7f2');
    getIt
      ..registerSingleton<SessionStore>(store)
      ..registerSingleton<SessionController>(session)
      ..registerSingleton<DefaultPairRepository>(FakeDefaultPairRepository())
      ..registerSingleton<WarehouseHubRepository>(_FakeHubRepo())
      ..registerSingleton<StockRepository>(stockRepo ?? _FakeStockRepo())
      ..registerSingleton<CostingRepository>(costingRepo ?? _FakeCostingRepo())
      ..registerSingleton<SupplierRebateRepository>(rebateRepo ?? _FakeRebateRepo());

    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final boundaryKey = GlobalKey();
    final router = GoRouter(
      initialLocation: location,
      routes: [
        ShellRoute(
          builder: (_, _, child) => StoreShell(child: child),
          routes: [
            GoRoute(
              path: '/warehouse/stock',
              pageBuilder: (_, state) => WarehouseTabPage(
                key: state.pageKey,
                child: const StockListPage(),
              ),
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
                      initialView: state.uri.queryParameters['view'] == 'suppliers'
                          ? StockDetailView.suppliers
                          : initialView,
                      stale: stale,
                    ),
                  ),
                  routes: [
                    GoRoute(
                      path: 'suppliers',
                      builder: (_, state) => SupplierComparePage(
                        productId: state.pathParameters['productId']!,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: VTheme.lightTheme,
          routerConfig: router,
        ),
      ),
    );
    await _settle(tester);

    if (triggerResume) {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _settle(tester);
    }

    return boundaryKey;
  }

  Future<void> capture(WidgetTester tester, GlobalKey key, String name) async {
    await expectLater(
      find.byKey(key),
      matchesGoldenFile(_outPath(name)),
    );
  }

  // -------------------------------------------------------------------------
  // 1. stock-detail__* (8 ca × 390 / 1280 + 1024 + 1280x640)
  // -------------------------------------------------------------------------
  final detailCases = <({String ca, String id, bool stale, bool loading, bool error})>[
    (ca: 'lots', id: 'nob', stale: false, loading: false, error: false),
    (ca: 'expired', id: 'tylo', stale: false, loading: false, error: false),
    (ca: 'no-threshold', id: 'oxy', stale: false, loading: false, error: false),
    (ca: 'out', id: 'enro', stale: false, loading: false, error: false),
    (ca: 'normal', id: 'rc', stale: false, loading: false, error: false),
    (ca: 'stale', id: 'nob', stale: true, loading: false, error: false),
    (ca: 'loading', id: 'nob', stale: false, loading: true, error: false),
    (ca: 'error', id: 'nob', stale: false, loading: false, error: true),
  ];

  for (final c in detailCases) {
    for (final width in [390, 1280]) {
      testGolden('stock-detail__${c.ca}-$width', (tester) async {
        final key = await pumpShell(
          tester,
          size: Size(width.toDouble(), width == 390 ? 844 : 800),
          location: '/warehouse/stock/${c.id}',
          initialName: c.loading || c.error ? t7f2Details[c.id]!.name : null,
          stockRepo: _FakeStockRepo(
            hangDetail: c.loading,
            detailError: c.error ? const AppException('NETWORK_ERROR') : null,
          ),
          stale: c.stale ? const _AlwaysStaleWatcher() : null,
          triggerResume: c.stale,
        );
        await capture(tester, key, 'stock-detail__${c.ca}-$width');
      });
    }
  }

  testGolden('stock-detail__expired-1024', (tester) async {
    final key = await pumpShell(
      tester,
      size: const Size(1024, 800),
      location: '/warehouse/stock/tylo',
    );
    await capture(tester, key, 'stock-detail__expired-1024');
  });

  testGolden('stock-detail__lots-1280x640', (tester) async {
    final key = await pumpShell(
      tester,
      size: const Size(1280, 640),
      location: '/warehouse/stock/nob',
    );
    await capture(tester, key, 'stock-detail__lots-1280x640');
  });

  // -------------------------------------------------------------------------
  // 2. stock-sheet__* (3 ca × 390)
  // -------------------------------------------------------------------------
  testGolden('stock-sheet__lot-near-390', (tester) async {
    final key = await pumpShell(
      tester,
      size: const Size(390, 844),
      location: '/warehouse/stock/nob',
    );
    final nob = t7f2Details['nob']!;
    unawaited(
      StockLotSheet.show(
        context: tester.element(find.byType(StockDetailPage)),
        lot: nob.lots.first,
        productName: nob.name,
        uom: nob.uom,
        nearDays: nob.nearExpiryDays,
        today: DateUtils.dateOnly(nob.asOf),
      ),
    );
    await _settle(tester);
    await capture(tester, key, 'stock-sheet__lot-near-390');
  });

  testGolden('stock-sheet__lot-expired-390', (tester) async {
    final key = await pumpShell(
      tester,
      size: const Size(390, 844),
      location: '/warehouse/stock/tylo',
    );
    final tylo = t7f2Details['tylo']!;
    unawaited(
      StockLotSheet.show(
        context: tester.element(find.byType(StockDetailPage)),
        lot: tylo.lots.first,
        productName: tylo.name,
        uom: tylo.uom,
        nearDays: tylo.nearExpiryDays,
        today: DateUtils.dateOnly(tylo.asOf),
        onAdjustExpired: () {},
      ),
    );
    await _settle(tester);
    await capture(tester, key, 'stock-sheet__lot-expired-390');
  });

  testGolden('stock-sheet__provenance-390', (tester) async {
    final key = await pumpShell(
      tester,
      size: const Size(390, 844),
      location: '/warehouse/stock/nob',
    );
    final nob = t7f2Details['nob']!;
    unawaited(
      StockProvenanceSheet.show(
        context: tester.element(find.byType(StockDetailPage)),
        detail: nob,
        onOpenReceipt: () {},
        onOpenStockCard: () {},
      ),
    );
    await _settle(tester);
    await capture(tester, key, 'stock-sheet__provenance-390');
  });

  // -------------------------------------------------------------------------
  // 3. cost-versions__* (4 ca × 390 / 1280)
  // -------------------------------------------------------------------------
  final cvCases = <({String ca, String id, CostVersionList? list, bool hang, bool error})>[
    (ca: 'list', id: 'rc', list: t7f2CostVersionsRc(), hang: false, error: false),
    (ca: 'empty', id: 'nob', list: t7f2CostVersionsEmptyNob(), hang: false, error: false),
    (ca: 'loading', id: 'rc', list: null, hang: true, error: false),
    (ca: 'error', id: 'rc', list: null, hang: false, error: true),
  ];

  for (final c in cvCases) {
    final d = t7f2Details[c.id]!;
    testGolden('cost-versions__${c.ca}-390', (tester) async {
      final key = await pumpShell(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock/${c.id}',
        costingRepo: _FakeCostingRepo(
          result: c.list,
          hang: c.hang,
          error: c.error ? const AppException('NETWORK_ERROR') : null,
        ),
      );
      unawaited(
        showCostVersionsSheet(
          tester.element(find.byType(StockDetailPage)),
          productId: d.productId,
          name: d.name,
          uom: d.uom,
          method: d.cost!.method,
        ),
      );
      await _settle(tester);
      await capture(tester, key, 'cost-versions__${c.ca}-390');
    });

    testGolden('cost-versions__${c.ca}-1280', (tester) async {
      final key = await pumpShell(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock/${c.id}',
        costingRepo: _FakeCostingRepo(
          result: c.list,
          hang: c.hang,
          error: c.error ? const AppException('NETWORK_ERROR') : null,
        ),
      );
      unawaited(
        showCostVersionsDialog(
          tester.element(find.byType(StockDetailPage)),
          productId: d.productId,
          name: d.name,
          code: d.code,
          uom: d.uom,
          method: d.cost!.method,
        ),
      );
      await _settle(tester);
      await capture(tester, key, 'cost-versions__${c.ca}-1280');
    });
  }

  // -------------------------------------------------------------------------
  // 4. supplier-compare__* (4 ca × 390 / 1280)
  // -------------------------------------------------------------------------
  final scCases = <({String ca, SupplierCompare? res, bool hang, bool error})>[
    (ca: 'default', res: t7f2CompareNob(), hang: false, error: false),
    (ca: 'empty', res: t7f2CompareNob(empty: true), hang: false, error: false),
    (ca: 'loading', res: null, hang: true, error: false),
    (ca: 'error', res: null, hang: false, error: true),
  ];

  for (final c in scCases) {
    testGolden('supplier-compare__${c.ca}-390', (tester) async {
      final key = await pumpShell(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock/nob/suppliers',
        rebateRepo: _FakeRebateRepo(
          result: c.res,
          hang: c.hang,
          error: c.error ? const AppException('NETWORK_ERROR') : null,
        ),
      );
      await capture(tester, key, 'supplier-compare__${c.ca}-390');
    });

    testGolden('supplier-compare__${c.ca}-1280', (tester) async {
      final key = await pumpShell(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock/nob?view=suppliers',
        initialView: StockDetailView.suppliers,
        rebateRepo: _FakeRebateRepo(
          result: c.res,
          hang: c.hang,
          error: c.error ? const AppException('NETWORK_ERROR') : null,
        ),
      );
      await capture(tester, key, 'supplier-compare__${c.ca}-1280');
    });
  }
}
