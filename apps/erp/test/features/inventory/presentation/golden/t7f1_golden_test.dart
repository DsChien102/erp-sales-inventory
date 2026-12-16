// T7-F1 Task 8 — Golden tests cho Home Kho (4 ca × 390) + Tồn kho (8 ca × 390 / 1280 + 1024 + 900).
// Run: cd apps/erp && flutter test test/features/inventory/presentation/golden/t7f1_golden_test.dart --update-goldens
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/core/session/session_store.dart';
import 'package:erp/features/dashboard/data/default_pair_repository.dart';
import 'package:erp/features/dashboard/presentation/erp_tab_scaffold.dart';
import 'package:erp/features/dashboard/presentation/store_shell.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/stock/stock_repository.dart';
import 'package:erp/features/inventory/logic/stock/stale_watcher.dart';
import 'package:erp/features/inventory/logic/stock/stock_list_rules.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_hub_page.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_tab_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_list_page.dart';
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
    Uri.parse(
      pkgRoot.toString().endsWith('/') ? '$pkgRoot' : '$pkgRoot/',
    ).resolve('assets/lucide.ttf'),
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
  String? get tenantId => 'tenant-t7f1';
}

class _FakeHubRepo extends Fake implements WarehouseHubRepository {
  _FakeHubRepo({
    this.summary,
    this.hang = false,
    this.error,
  });

  final WarehouseHubSummary? summary;
  final bool hang;
  final Object? error;

  @override
  WarehouseHubSummary? get lastSummary => hang || error != null ? null : summary;

  @override
  Future<WarehouseHubSummary> getSummary() async {
    if (hang) return Completer<WarehouseHubSummary>().future;
    if (error != null) throw error!;
    return summary!;
  }
}

class _FakeStockRepo extends Fake implements StockRepository {
  _FakeStockRepo({
    this.overview,
    this.hang = false,
    this.error,
  });

  final StockOverview? overview;
  final bool hang;
  final Object? error;

  @override
  Future<StockOverview> loadOverview() async {
    if (hang) return Completer<StockOverview>().future;
    if (error != null) throw error!;
    return overview!;
  }
}

class _AlwaysStaleWatcher extends StaleWatcher {
  const _AlwaysStaleWatcher();

  @override
  bool isStale(DateTime asOf) => true;
}

String _outPath(String name) =>
    '${repoRoot()}/apps/erp/test/goldens/T7/T7-F1/flutter-$name.png';

void main() {
  setUpAll(() async {
    await _loadFonts();
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> pumpCase(
    WidgetTester tester, {
    required String name,
    required Size size,
    required String location,
    required WarehouseHubRepository hubRepo,
    required StockRepository stockRepo,
    StockFilter? initialFilter,
    String? initialQuery,
    StaleWatcher? stale,
    bool triggerResume = false,
  }) async {
    await getIt.reset();
    final store = _FakeSessionStore();
    final session = loginSession(store: store);
    session.applySignedInUser('user-t7f1');
    getIt
      ..registerSingleton<SessionStore>(store)
      ..registerSingleton<SessionController>(session)
      ..registerSingleton<DefaultPairRepository>(FakeDefaultPairRepository())
      ..registerSingleton<WarehouseHubRepository>(hubRepo)
      ..registerSingleton<StockRepository>(stockRepo);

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
            // Như app_router: Home Kho nằm trong nhánh "Thêm" của ErpTabScaffold
            // nên iPhone có thanh dưới (Q23, review R6).
            StatefulShellRoute.indexedStack(
              builder: (_, _, shell) => ErpTabScaffold(navigationShell: shell),
              branches: [
                for (final path in ['/', '/orders', '/products/items', '/partner'])
                  StatefulShellBranch(
                    routes: [
                      GoRoute(
                        path: path,
                        builder: (_, _) => Scaffold(body: Text(path)),
                      ),
                    ],
                  ),
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: '/more',
                      builder: (_, _) => const Scaffold(body: Text('more')),
                    ),
                    GoRoute(
                      path: '/warehouse',
                      builder: (_, _) => const WarehouseHubPage(),
                    ),
                  ],
                ),
              ],
            ),
            GoRoute(
              path: '/warehouse/stock',
              pageBuilder: (_, state) => WarehouseTabPage(
                key: state.pageKey,
                child: StockListPage(
                  initialFilter: initialFilter,
                  initialQuery: initialQuery,
                  stale: stale,
                ),
              ),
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

    await expectLater(
      find.byKey(boundaryKey),
      matchesGoldenFile(_outPath(name)),
    );
  }

  group('T7-F1 Golden — Hub iPhone (390x844)', () {
    testWidgets('hub__loaded-390', (tester) async {
      await pumpCase(
        tester,
        name: 'hub__loaded-390',
        size: const Size(390, 844),
        location: '/warehouse',
        hubRepo: _FakeHubRepo(summary: t7f1HubSummary()),
        stockRepo: _FakeStockRepo(overview: t7f1Overview()),
      );
    });

    testWidgets('hub__not-activated-390', (tester) async {
      await pumpCase(
        tester,
        name: 'hub__not-activated-390',
        size: const Size(390, 844),
        location: '/warehouse',
        hubRepo: _FakeHubRepo(summary: t7f1HubSummary(activated: false)),
        stockRepo: _FakeStockRepo(overview: t7f1Overview(products: const [])),
      );
    });

    testWidgets('hub__loading-390', (tester) async {
      await pumpCase(
        tester,
        name: 'hub__loading-390',
        size: const Size(390, 844),
        location: '/warehouse',
        hubRepo: _FakeHubRepo(hang: true),
        stockRepo: _FakeStockRepo(overview: t7f1Overview()),
      );
    });

    testWidgets('hub__error-390', (tester) async {
      await pumpCase(
        tester,
        name: 'hub__error-390',
        size: const Size(390, 844),
        location: '/warehouse',
        hubRepo: _FakeHubRepo(error: const AppException(AppErrorCode.network)),
        stockRepo: _FakeStockRepo(overview: t7f1Overview()),
      );
    });
  });

  group('T7-F1 Golden — Stock (390x844 & 1280x800)', () {
    final stockCases = <(
      String key,
      WarehouseHubRepository Function() hub,
      StockRepository Function() stock,
      StockFilter? filter,
      String? query,
      StaleWatcher? stale,
      bool resume,
    )>[
      (
        'loaded',
        () => _FakeHubRepo(summary: t7f1HubSummary()),
        () => _FakeStockRepo(overview: t7f1Overview()),
        StockFilter.all,
        null,
        null,
        false,
      ),
      (
        'filter-low',
        () => _FakeHubRepo(summary: t7f1HubSummary()),
        () => _FakeStockRepo(overview: t7f1Overview()),
        StockFilter.low,
        null,
        null,
        false,
      ),
      (
        'search',
        () => _FakeHubRepo(summary: t7f1HubSummary()),
        () => _FakeStockRepo(overview: t7f1Overview()),
        StockFilter.all,
        'amox',
        null,
        false,
      ),
      (
        'no-result',
        () => _FakeHubRepo(summary: t7f1HubSummary()),
        () => _FakeStockRepo(overview: t7f1Overview()),
        StockFilter.expired,
        'royal',
        null,
        false,
      ),
      (
        'stale',
        () => _FakeHubRepo(summary: t7f1HubSummary()),
        () => _FakeStockRepo(overview: t7f1Overview()),
        StockFilter.all,
        null,
        const _AlwaysStaleWatcher(),
        true,
      ),
      (
        'empty',
        () => _FakeHubRepo(summary: t7f1HubSummary(activated: false)),
        () => _FakeStockRepo(overview: t7f1Overview(products: const [])),
        StockFilter.all,
        null,
        null,
        false,
      ),
      (
        'loading',
        () => _FakeHubRepo(summary: t7f1HubSummary()),
        () => _FakeStockRepo(hang: true),
        StockFilter.all,
        null,
        null,
        false,
      ),
      (
        'error',
        () => _FakeHubRepo(summary: t7f1HubSummary()),
        () => _FakeStockRepo(error: const AppException(AppErrorCode.network)),
        StockFilter.all,
        null,
        null,
        false,
      ),
    ];

    for (final c in stockCases) {
      for (final size in [const Size(390, 844), const Size(1280, 800)]) {
        final w = size.width.toInt();
        testWidgets('stock__${c.$1}-$w', (tester) async {
          await pumpCase(
            tester,
            name: 'stock__${c.$1}-$w',
            size: size,
            location: '/warehouse/stock',
            hubRepo: c.$2(),
            stockRepo: c.$3(),
            initialFilter: c.$4,
            initialQuery: c.$5,
            stale: c.$6,
            triggerResume: c.$7,
          );
        });
      }
    }

    testWidgets('stock__loaded-1024', (tester) async {
      await pumpCase(
        tester,
        name: 'stock__loaded-1024',
        size: const Size(1024, 800),
        location: '/warehouse/stock',
        hubRepo: _FakeHubRepo(summary: t7f1HubSummary()),
        stockRepo: _FakeStockRepo(overview: t7f1Overview()),
      );
    });

    testWidgets('stock__loaded-900', (tester) async {
      await pumpCase(
        tester,
        name: 'stock__loaded-900',
        size: const Size(900, 800),
        location: '/warehouse/stock',
        hubRepo: _FakeHubRepo(summary: t7f1HubSummary()),
        stockRepo: _FakeStockRepo(overview: t7f1Overview()),
      );
    });
  });
}
