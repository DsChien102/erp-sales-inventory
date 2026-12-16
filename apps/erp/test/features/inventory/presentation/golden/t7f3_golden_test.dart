// T7-F3 Task 9 — Golden tests cho Chính sách tồn & cận hạn + Ngưỡng một sản phẩm.
// Run: cd apps/erp && flutter test test/features/inventory/presentation/golden/t7f3_golden_test.dart --update-goldens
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
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/stock/stock_repository.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_models.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_repository.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_hub_page.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_tab_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_detail_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_list_page.dart';
import 'package:erp/features/inventory/presentation/stock_policy/stock_policy_routes.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/support/scripted_auth.dart';
import '../../../dashboard/presentation/fake_default_pair_repository.dart';
import '../../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont, repoRoot;
import '../../support/inventory_router_harness.dart' show InventorySessionStore;
import '../../support/t7f1_samples.dart';
import '../../support/t7f3_fake_repo.dart';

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
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

String _goldenPath(String name) =>
    '${repoRoot()}/apps/erp/test/goldens/T7/T7-F3/flutter-$name.png';

class _FakeHubRepo extends Fake implements WarehouseHubRepository {
  @override
  WarehouseHubSummary? get lastSummary => t7f1HubSummary();

  @override
  Future<WarehouseHubSummary> getSummary() async => t7f1HubSummary();
}

class _FakeStockRepo extends Fake implements StockRepository {
  @override
  Future<StockOverview> loadOverview() async => t7f1Overview();

  @override
  Future<StockDetail> loadDetail(String productId) async =>
      t7f2Details[productId] ?? t7f2Details['amx']!;
}

Future<GoRouter> _pumpRouter(
  WidgetTester tester, {
  required Size size,
  required String location,
  required FakeT7F3PolicyRepository policyRepo,
  bool waitForIdle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  if (getIt.isRegistered<StockPolicyRepository>()) {
    getIt.unregister<StockPolicyRepository>();
  }
  getIt.registerSingleton<StockPolicyRepository>(policyRepo);

  if (getIt.isRegistered<StockRepository>()) {
    getIt.unregister<StockRepository>();
  }
  getIt.registerSingleton<StockRepository>(_FakeStockRepo());

  if (getIt.isRegistered<WarehouseHubRepository>()) {
    getIt.unregister<WarehouseHubRepository>();
  }
  getIt.registerSingleton<WarehouseHubRepository>(_FakeHubRepo());

  if (getIt.isRegistered<DefaultPairRepository>()) {
    getIt.unregister<DefaultPairRepository>();
  }
  getIt.registerSingleton<DefaultPairRepository>(FakeDefaultPairRepository());

  if (!getIt.isRegistered<SessionController>()) {
    final store = InventorySessionStore(isOwner: true);
    if (getIt.isRegistered<SessionStore>()) getIt.unregister<SessionStore>();
    getIt.registerSingleton<SessionStore>(store);
    final session = loginSession(store: store);
    session.applySignedInUser('user-1');
    getIt.registerSingleton<SessionController>(session);
  }

  final router = GoRouter(
    initialLocation: location,
    routes: [
      ShellRoute(
        builder: (context, state, child) => StoreShell(
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/warehouse',
            builder: (_, _) => const WarehouseHubPage(),
          ),
          GoRoute(
            path: '/warehouse/stock',
            pageBuilder: (context, state) => WarehouseTabPage(
              key: state.pageKey,
              name: state.name,
              child: const StockListPage(),
            ),
            routes: [
              GoRoute(
                path: ':productId',
                pageBuilder: (context, state) => InventorySubroutePage(
                  key: state.pageKey,
                  name: 'warehouse.stock.detail',
                  maxWidth: 900,
                  child: StockDetailPage(
                    productId: state.pathParameters['productId']!,
                  ),
                ),
              ),
            ],
          ),
          ...stockPolicyRoutes(),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(
      theme: VTheme.lightTheme,
      routerConfig: router,
      builder: (context, child) => RepaintBoundary(
        key: const Key('golden_root'),
        child: child ?? const SizedBox.shrink(),
      ),
    ),
  );
  if (waitForIdle) {
    await tester.pumpAndSettle();
  } else {
    await _settle(tester);
  }
  return router;
}

Future<void> _snap(
  WidgetTester tester,
  String name, {
  bool keepFocus = false,
}) async {
  if (!keepFocus) {
    FocusManager.instance.primaryFocus?.unfocus();
  }
  await tester.pump();
  await expectLater(
    find.byKey(const Key('golden_root')),
    matchesGoldenFile(_goldenPath(name)),
  );
}

Future<void> _withShadows(
  String testName,
  Future<void> Function() body,
) async {
  debugDisableShadows = false;
  debugDefaultTargetPlatformOverride =
      testName.endsWith('-390') ? TargetPlatform.iOS : TargetPlatform.macOS;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
    debugDisableShadows = true;
  }
}

void main() {
  setUpAll(() async {
    await _loadFonts();
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<GoRouter> pump(
    WidgetTester tester, {
    required Size size,
    required String location,
    required FakeT7F3PolicyRepository policyRepo,
    bool waitForIdle = true,
  }) =>
      _pumpRouter(
        tester,
        size: size,
        location: location,
        policyRepo: policyRepo,
        waitForIdle: waitForIdle,
      );

  void goldenTest(String name, Future<void> Function(WidgetTester) body) {
    testWidgets(name, (tester) async {
      await _withShadows(name, () => body(tester));
    });
  }

  group('T7-F3 Golden 1280', () {
    const size = Size(1280, 800);

    goldenTest('policy__thresholds-1280', (tester) async {
      await pump(tester, size: size, location: '/warehouse/stock-policy', policyRepo: FakeT7F3PolicyRepository());
      await _snap(tester, 'policy__thresholds-1280');
    });

    goldenTest('policy__thresholds-1024', (tester) async {
      await _pumpRouter(tester, size: const Size(1024, 800), location: '/warehouse/stock-policy', policyRepo: FakeT7F3PolicyRepository());
      await _snap(tester, 'policy__thresholds-1024');
    });

    goldenTest('policy__thresholds-dirty-1280', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy', policyRepo: FakeT7F3PolicyRepository());
      await tester.tap(find.byKey(const Key('policy_row_amx')));
      await tester.pumpAndSettle();
      final thresholdField = find.descendant(
        of: find.byKey(const Key('threshold_dialog_threshold_field')),
        matching: find.byType(TextField),
      );
      await tester.enterText(thresholdField, '20');
      await tester.enterText(find.descendant(of: find.byKey(const Key('threshold_dialog_target_field')), matching: find.byType(TextField)), '60');
      // R1-3: focus đúng ô Ngưỡng cảnh báo như prototype policy__thresholds-dirty-1280
      await tester.tap(thresholdField);
      await tester.pumpAndSettle();
      await _snap(tester, 'policy__thresholds-dirty-1280', keepFocus: true);
    });

    goldenTest('policy__thresholds-error-1280', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy', policyRepo: FakeT7F3PolicyRepository());
      await tester.tap(find.byKey(const Key('policy_row_amx')));
      await tester.pumpAndSettle();
      await tester.enterText(find.descendant(of: find.byKey(const Key('threshold_dialog_threshold_field')), matching: find.byType(TextField)), '20');
      await tester.enterText(find.descendant(of: find.byKey(const Key('threshold_dialog_target_field')), matching: find.byType(TextField)), '10');
      await tester.pumpAndSettle();
      await _snap(tester, 'policy__thresholds-error-1280');
    });

    goldenTest('policy__unset-1280', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy', policyRepo: FakeT7F3PolicyRepository());
      await tester.tap(find.text('Chưa có ngưỡng'));
      await tester.pumpAndSettle();
      await _snap(tester, 'policy__unset-1280');
    });

    goldenTest('policy__unset-empty-1280', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy', policyRepo: FakeT7F3PolicyRepository(snapshot: t7PolicySnapshot(allConfigured: true)));
      await tester.tap(find.text('Chưa có ngưỡng'));
      await tester.pumpAndSettle();
      await _snap(tester, 'policy__unset-empty-1280');
    });

    goldenTest('policy__expiry-1280', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy?tab=expiry', policyRepo: FakeT7F3PolicyRepository());
      await _snap(tester, 'policy__expiry-1280');
    });

    goldenTest('policy__expiry-default-1280', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy?tab=expiry', policyRepo: FakeT7F3PolicyRepository());
      await tester.tap(find.byKey(const Key('expiry_default_edit')));
      await tester.pumpAndSettle();
      await _snap(tester, 'policy__expiry-default-1280');
    });

    goldenTest('policy__expiry-dirty-1280', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy?tab=expiry', policyRepo: FakeT7F3PolicyRepository());
      await tester.tap(find.byKey(const Key('expiry_default_edit')));
      await tester.pumpAndSettle();
      await tester.enterText(find.descendant(of: find.byKey(const Key('expiry_dialog_days_field')), matching: find.byType(TextField)), '45');
      await tester.pumpAndSettle();
      await _snap(tester, 'policy__expiry-dirty-1280');
    });

    goldenTest('policy__expiry-error-1280', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy?tab=expiry', policyRepo: FakeT7F3PolicyRepository());
      await tester.tap(find.byKey(const Key('expiry_default_edit')));
      await tester.pumpAndSettle();
      await tester.enterText(find.descendant(of: find.byKey(const Key('expiry_dialog_days_field')), matching: find.byType(TextField)), '0');
      await tester.pumpAndSettle();
      await _snap(tester, 'policy__expiry-error-1280');
    });

    goldenTest('policy__expiry-unset-1280', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy?tab=expiry', policyRepo: FakeT7F3PolicyRepository());
      await tester.tap(find.byKey(const Key('expiry_default_edit')));
      await tester.pumpAndSettle();
      await tester.enterText(find.descendant(of: find.byKey(const Key('expiry_dialog_days_field')), matching: find.byType(TextField)), '');
      await tester.pumpAndSettle();
      await _snap(tester, 'policy__expiry-unset-1280');
    });

    goldenTest('policy__expiry-product-1280', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy?tab=expiry', policyRepo: FakeT7F3PolicyRepository());
      await tester.tap(find.byKey(const Key('expiry_row_nob')));
      await tester.pumpAndSettle();
      await _snap(tester, 'policy__expiry-product-1280');
    });

    goldenTest('policy__expiry-empty-1280', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy?tab=expiry', policyRepo: FakeT7F3PolicyRepository(snapshot: t7PolicySnapshot(overrides: const {})));
      await _snap(tester, 'policy__expiry-empty-1280');
    });

    goldenTest('policy__conflict-1280', (tester) async {
      final repo = FakeT7F3PolicyRepository();
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy', policyRepo: repo);
      await tester.tap(find.byKey(const Key('policy_row_amx')));
      await tester.pumpAndSettle();
      await tester.enterText(find.descendant(of: find.byKey(const Key('threshold_dialog_threshold_field')), matching: find.byType(TextField)), '20');
      await tester.enterText(find.descendant(of: find.byKey(const Key('threshold_dialog_target_field')), matching: find.byType(TextField)), '60');
      await tester.pumpAndSettle();
      repo.saveError = const AppException(InventoryErrorCode.versionConflict, serverMessage: 'conflict');
      await tester.tap(find.byKey(const Key('threshold_dialog_save_btn')));
      await tester.pumpAndSettle();
      await _snap(tester, 'policy__conflict-1280');
    });

    goldenTest('policy__save-error-1280', (tester) async {
      final repo = FakeT7F3PolicyRepository();
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy', policyRepo: repo);
      await tester.tap(find.byKey(const Key('policy_row_amx')));
      await tester.pumpAndSettle();
      await tester.enterText(find.descendant(of: find.byKey(const Key('threshold_dialog_threshold_field')), matching: find.byType(TextField)), '20');
      await tester.enterText(find.descendant(of: find.byKey(const Key('threshold_dialog_target_field')), matching: find.byType(TextField)), '60');
      await tester.pumpAndSettle();
      repo.saveError = const AppException(AppErrorCode.network, serverMessage: 'offline');
      await tester.tap(find.byKey(const Key('threshold_dialog_save_btn')));
      await tester.pumpAndSettle();
      await _snap(tester, 'policy__save-error-1280');
    });

    goldenTest('policy__toast-saved-1280', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy', policyRepo: FakeT7F3PolicyRepository());
      await tester.tap(find.byKey(const Key('policy_row_amx')));
      await tester.pumpAndSettle();
      await tester.enterText(find.descendant(of: find.byKey(const Key('threshold_dialog_threshold_field')), matching: find.byType(TextField)), '20');
      await tester.enterText(find.descendant(of: find.byKey(const Key('threshold_dialog_target_field')), matching: find.byType(TextField)), '60');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('threshold_dialog_save_btn')));
      await tester.pump();
      await _settle(tester);
      await _snap(tester, 'policy__toast-saved-1280');
    });

    goldenTest('policy__loading-1280', (tester) async {
      final repo = FakeT7F3PolicyRepository()..loadCompleter = Completer<StockPolicySnapshot>();
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy', policyRepo: repo, waitForIdle: false);
      await _snap(tester, 'policy__loading-1280');
    });

    goldenTest('policy__error-1280', (tester) async {
      final repo = FakeT7F3PolicyRepository()..loadError = const AppException(AppErrorCode.network, serverMessage: 'offline');
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy', policyRepo: repo);
      await _snap(tester, 'policy__error-1280');
    });

    goldenTest('policy-sheet__leave-1280', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy', policyRepo: FakeT7F3PolicyRepository());
      await tester.tap(find.byKey(const Key('policy_row_amx')));
      await tester.pumpAndSettle();
      await tester.enterText(find.descendant(of: find.byKey(const Key('threshold_dialog_threshold_field')), matching: find.byType(TextField)), '20');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Đóng'));
      await tester.pumpAndSettle();
      await _snap(tester, 'policy-sheet__leave-1280');
    });

    goldenTest('threshold-single__default-1280', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy/product/oxy', policyRepo: FakeT7F3PolicyRepository());
      await _snap(tester, 'threshold-single__default-1280');
    });

    goldenTest('threshold-single__filled-1280', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy/product/oxy', policyRepo: FakeT7F3PolicyRepository());
      await tester.enterText(find.descendant(of: find.byKey(const Key('threshold_dialog_threshold_field')), matching: find.byType(TextField)), '5');
      await tester.enterText(find.descendant(of: find.byKey(const Key('threshold_dialog_target_field')), matching: find.byType(TextField)), '20');
      await tester.pumpAndSettle();
      await _snap(tester, 'threshold-single__filled-1280');
    });

    goldenTest('threshold-single__error-1280', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy/product/amx', policyRepo: FakeT7F3PolicyRepository());
      await tester.enterText(find.descendant(of: find.byKey(const Key('threshold_dialog_threshold_field')), matching: find.byType(TextField)), '50');
      await tester.enterText(find.descendant(of: find.byKey(const Key('threshold_dialog_target_field')), matching: find.byType(TextField)), '30');
      await tester.pumpAndSettle();
      await _snap(tester, 'threshold-single__error-1280');
    });

    goldenTest('threshold-single__loading-1280', (tester) async {
      final repo = FakeT7F3PolicyRepository()..loadCompleter = Completer<StockPolicySnapshot>();
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy/product/oxy', policyRepo: repo, waitForIdle: false);
      await _snap(tester, 'threshold-single__loading-1280');
    });

    goldenTest('threshold-single__not-found-1280', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy/product/xyz', policyRepo: FakeT7F3PolicyRepository());
      await _settle(tester);
      await _snap(tester, 'threshold-single__not-found-1280');
    });

    goldenTest('threshold-from-detail-1280', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock/amx', policyRepo: FakeT7F3PolicyRepository());
      await tester.tap(find.byKey(const Key('stock_detail_threshold')));
      await tester.pumpAndSettle();
      await _snap(tester, 'threshold-from-detail-1280');
    });
  });

  group('T7-F3 Golden 390', () {
    const size = Size(390, 844);

    goldenTest('policy__thresholds-390', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy', policyRepo: FakeT7F3PolicyRepository());
      await _snap(tester, 'policy__thresholds-390');
    });

    goldenTest('policy__unset-390', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy', policyRepo: FakeT7F3PolicyRepository());
      await tester.tap(find.text('Chưa có ngưỡng'));
      await tester.pumpAndSettle();
      await _snap(tester, 'policy__unset-390');
    });

    goldenTest('policy__unset-empty-390', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy', policyRepo: FakeT7F3PolicyRepository(snapshot: t7PolicySnapshot(allConfigured: true)));
      await tester.tap(find.text('Chưa có ngưỡng'));
      await tester.pumpAndSettle();
      await _snap(tester, 'policy__unset-empty-390');
    });

    goldenTest('policy__expiry-390', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy?tab=expiry', policyRepo: FakeT7F3PolicyRepository());
      await _snap(tester, 'policy__expiry-390');
    });

    goldenTest('policy__expiry-dirty-390', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy?tab=expiry', policyRepo: FakeT7F3PolicyRepository());
      await tester.enterText(find.byKey(const Key('expiry_default_inline_field')), '45');
      await tester.pumpAndSettle();
      await _snap(tester, 'policy__expiry-dirty-390');
    });

    goldenTest('policy__expiry-error-390', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy?tab=expiry', policyRepo: FakeT7F3PolicyRepository());
      await tester.enterText(find.byKey(const Key('expiry_default_inline_field')), '0');
      await tester.pumpAndSettle();
      await _snap(tester, 'policy__expiry-error-390');
    });

    goldenTest('policy__expiry-unset-390', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy?tab=expiry', policyRepo: FakeT7F3PolicyRepository());
      await tester.enterText(find.byKey(const Key('expiry_default_inline_field')), '');
      await tester.pumpAndSettle();
      await _snap(tester, 'policy__expiry-unset-390');
    });

    goldenTest('policy__expiry-empty-390', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy?tab=expiry', policyRepo: FakeT7F3PolicyRepository(snapshot: t7PolicySnapshot(overrides: const {})));
      await _snap(tester, 'policy__expiry-empty-390');
    });

    goldenTest('policy__conflict-390', (tester) async {
      final repo = FakeT7F3PolicyRepository();
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy?tab=expiry', policyRepo: repo);
      await tester.enterText(find.byKey(const Key('expiry_default_inline_field')), '45');
      await tester.pumpAndSettle();
      repo.saveError = const AppException(InventoryErrorCode.versionConflict, serverMessage: 'conflict');
      await tester.tap(find.widgetWithText(VButton, 'Lưu thay đổi'));
      await tester.pumpAndSettle();
      await _snap(tester, 'policy__conflict-390');
    });

    goldenTest('policy__save-error-390', (tester) async {
      final repo = FakeT7F3PolicyRepository();
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy?tab=expiry', policyRepo: repo);
      await tester.enterText(find.byKey(const Key('expiry_default_inline_field')), '45');
      await tester.pumpAndSettle();
      repo.saveError = const AppException(AppErrorCode.network, serverMessage: 'offline');
      await tester.tap(find.widgetWithText(VButton, 'Lưu thay đổi'));
      await tester.pumpAndSettle();
      await _snap(tester, 'policy__save-error-390');
    });

    goldenTest('policy__toast-saved-390', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy', policyRepo: FakeT7F3PolicyRepository());
      await tester.tap(find.byKey(const Key('policy_row_amx')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('sheet_threshold_field')), '20');
      await tester.enterText(find.byKey(const Key('sheet_target_field')), '60');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sheet_save_btn')));
      await tester.pump();
      await _settle(tester);
      await _snap(tester, 'policy__toast-saved-390');
    });

    goldenTest('policy__loading-390', (tester) async {
      final repo = FakeT7F3PolicyRepository()..loadCompleter = Completer<StockPolicySnapshot>();
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy', policyRepo: repo, waitForIdle: false);
      await _snap(tester, 'policy__loading-390');
    });

    goldenTest('policy__error-390', (tester) async {
      final repo = FakeT7F3PolicyRepository()..loadError = const AppException(AppErrorCode.network, serverMessage: 'offline');
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy', policyRepo: repo);
      await _snap(tester, 'policy__error-390');
    });

    goldenTest('policy-sheet__edit-390', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy', policyRepo: FakeT7F3PolicyRepository());
      await tester.tap(find.byKey(const Key('policy_row_amx')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('sheet_threshold_field')), '20');
      await tester.enterText(find.byKey(const Key('sheet_target_field')), '60');
      await tester.pumpAndSettle();
      await _snap(tester, 'policy-sheet__edit-390');
    });

    goldenTest('policy-sheet__add-product-390', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy?tab=expiry', policyRepo: FakeT7F3PolicyRepository());
      await tester.tap(find.byKey(const Key('expiry_add_product_row')));
      await tester.pumpAndSettle();
      await _snap(tester, 'policy-sheet__add-product-390');
    });

    goldenTest('policy-sheet__expiry-product-390', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy?tab=expiry', policyRepo: FakeT7F3PolicyRepository());
      await tester.tap(find.byKey(const Key('expiry_override_row_nob')));
      await tester.pumpAndSettle();
      await _snap(tester, 'policy-sheet__expiry-product-390');
    });

    goldenTest('policy-sheet__leave-390', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy?tab=expiry', policyRepo: FakeT7F3PolicyRepository());
      await tester.enterText(find.byKey(const Key('expiry_default_inline_field')), '45');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Quay về Kho'));
      await tester.pumpAndSettle();
      await _snap(tester, 'policy-sheet__leave-390');
    });

    goldenTest('threshold-single__default-390', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy/product/oxy', policyRepo: FakeT7F3PolicyRepository());
      await _snap(tester, 'threshold-single__default-390');
    });

    goldenTest('threshold-single__filled-390', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy/product/oxy', policyRepo: FakeT7F3PolicyRepository());
      await tester.enterText(find.byKey(const Key('single_threshold_field')), '5');
      await tester.enterText(find.byKey(const Key('single_target_field')), '20');
      await tester.pumpAndSettle();
      await _snap(tester, 'threshold-single__filled-390');
    });

    goldenTest('threshold-single__error-390', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy/product/amx', policyRepo: FakeT7F3PolicyRepository());
      await tester.enterText(find.byKey(const Key('single_threshold_field')), '50');
      await tester.enterText(find.byKey(const Key('single_target_field')), '30');
      await tester.pumpAndSettle();
      await _snap(tester, 'threshold-single__error-390');
    });

    goldenTest('threshold-single__loading-390', (tester) async {
      final repo = FakeT7F3PolicyRepository()..loadCompleter = Completer<StockPolicySnapshot>();
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy/product/oxy', policyRepo: repo, waitForIdle: false);
      await _snap(tester, 'threshold-single__loading-390');
    });

    goldenTest('threshold-single__not-found-390', (tester) async {
      await _pumpRouter(tester, size: size, location: '/warehouse/stock-policy/product/xyz', policyRepo: FakeT7F3PolicyRepository());
      await _snap(tester, 'threshold-single__not-found-390');
    });
  });
}
