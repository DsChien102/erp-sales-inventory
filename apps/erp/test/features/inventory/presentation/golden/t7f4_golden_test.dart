// T7-F4 Task 9 — Golden tests cho Nhận hàng: danh sách + phiếu + kết quả.
// Run: cd apps/erp && flutter test test/features/inventory/presentation/golden/t7f4_golden_test.dart --update-goldens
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
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/stock/stock_repository.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_repository.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/goods_receipt_routes.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_hub_page.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_tab_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_detail_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_list_page.dart';
import 'package:erp/features/inventory/presentation/supplier_program/supplier_program_routes.dart';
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
import '../../support/t7f4_samples.dart';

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
    final monoFile = RegExp(
      r'/JetBrainsMono-(Regular|Medium|SemiBold|Bold)\.ttf$',
    );
    for (final f in monoDir.listSync().whereType<File>()) {
      if (!monoFile.hasMatch(f.path)) continue;
      final bytes = await f.readAsBytes();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  final configFile = File('$rootDir/.dart_tool/package_config.json');
  final config =
      jsonDecode(await configFile.readAsString()) as Map<String, dynamic>;
  final entry = (config['packages'] as List)
      .cast<Map<String, dynamic>>()
      .firstWhere((p) => p['name'] == 'lucide_icons_flutter');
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
    '${repoRoot()}/apps/erp/test/goldens/T7/T7-F4/flutter-$name.png';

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
      t7f2Details[productId] ?? t7f2Details['nob']!;
}

class _FakeStockPolicyRepo extends Fake implements StockPolicyRepository {}

class _FakeSupplierProgramRepo extends Fake
    implements SupplierProgramRepository {
  @override
  Future<List<ProgramHint?>> receiptHints({
    required String supplierId,
    required List<({String productId, num paidQty, int unitPrice})> lines,
  }) async =>
      [];
}

Future<GoRouter> _pumpRouter(
  WidgetTester tester, {
  required Size size,
  required String location,
  required FakeGoodsReceiptRepository repo,
  bool waitForIdle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  if (getIt.isRegistered<GoodsReceiptRepository>()) {
    getIt.unregister<GoodsReceiptRepository>();
  }
  getIt.registerSingleton<GoodsReceiptRepository>(repo);

  if (getIt.isRegistered<StockRepository>()) {
    getIt.unregister<StockRepository>();
  }
  getIt.registerSingleton<StockRepository>(_FakeStockRepo());

  if (getIt.isRegistered<StockPolicyRepository>()) {
    getIt.unregister<StockPolicyRepository>();
  }
  getIt.registerSingleton<StockPolicyRepository>(_FakeStockPolicyRepo());

  if (getIt.isRegistered<SupplierProgramRepository>()) {
    getIt.unregister<SupplierProgramRepository>();
  }
  getIt.registerSingleton<SupplierProgramRepository>(
    _FakeSupplierProgramRepo(),
  );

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
        builder: (context, state, child) => StoreShell(child: child),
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
          ...goodsReceiptRoutes(repository: repo),
          ...supplierProgramRoutes(),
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

  // ---------------------------------------------------------------------------
  // 1. receipts__* (7 ca × 390 / 1280 + 1024)
  // ---------------------------------------------------------------------------
  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    final w = size.width.toInt();

    testWidgets('receipts__loaded-$w', (tester) async {
      final repo = FakeGoodsReceiptRepository();
      addTearDown(repo.dispose);
      await _withShadows('receipts__loaded-$w', () async {
        await _pumpRouter(
          tester,
          size: size,
          location: '/warehouse/receipts',
          repo: repo,
        );
        await _snap(tester, 'receipts__loaded-$w');
      });
    });

    testWidgets('receipts__supplier-$w', (tester) async {
      final repo = FakeGoodsReceiptRepository();
      addTearDown(repo.dispose);
      await _withShadows('receipts__supplier-$w', () async {
        await _pumpRouter(
          tester,
          size: size,
          location: '/warehouse/receipts?supplier_id=$kSupAv',
          repo: repo,
        );
        await _snap(tester, 'receipts__supplier-$w');
      });
    });

    testWidgets('receipts__search-$w', (tester) async {
      final repo = FakeGoodsReceiptRepository();
      addTearDown(repo.dispose);
      await _withShadows('receipts__search-$w', () async {
        await _pumpRouter(
          tester,
          size: size,
          location: '/warehouse/receipts',
          repo: repo,
        );
        await tester.enterText(find.byType(TextField), '1128');
        await tester.pumpAndSettle();
        await _snap(tester, 'receipts__search-$w');
      });
    });

    testWidgets('receipts__no-result-$w', (tester) async {
      final repo = FakeGoodsReceiptRepository();
      addTearDown(repo.dispose);
      await _withShadows('receipts__no-result-$w', () async {
        await _pumpRouter(
          tester,
          size: size,
          location: '/warehouse/receipts',
          repo: repo,
        );
        await tester.enterText(find.byType(TextField), 'xyz');
        await tester.pumpAndSettle();
        await _snap(tester, 'receipts__no-result-$w');
      });
    });

    testWidgets('receipts__empty-$w', (tester) async {
      final repo = FakeGoodsReceiptRepository(rows: const []);
      addTearDown(repo.dispose);
      await _withShadows('receipts__empty-$w', () async {
        await _pumpRouter(
          tester,
          size: size,
          location: '/warehouse/receipts',
          repo: repo,
        );
        await _snap(tester, 'receipts__empty-$w');
      });
    });

    testWidgets('receipts__loading-$w', (tester) async {
      final repo = FakeGoodsReceiptRepository(
        listPending: Completer<List<ReceiptListRow>>(),
      );
      addTearDown(repo.dispose);
      await _withShadows('receipts__loading-$w', () async {
        await _pumpRouter(
          tester,
          size: size,
          location: '/warehouse/receipts',
          repo: repo,
          waitForIdle: false,
        );
        await _snap(tester, 'receipts__loading-$w');
      });
    });

    testWidgets('receipts__error-$w', (tester) async {
      final repo = FakeGoodsReceiptRepository(
        listError: const AppException(AppErrorCode.network),
      );
      addTearDown(repo.dispose);
      await _withShadows('receipts__error-$w', () async {
        await _pumpRouter(
          tester,
          size: size,
          location: '/warehouse/receipts',
          repo: repo,
        );
        await _snap(tester, 'receipts__error-$w');
      });
    });
  }

  testWidgets('receipts__loaded-1024', (tester) async {
    final repo = FakeGoodsReceiptRepository();
    addTearDown(repo.dispose);
    await _withShadows('receipts__loaded-1024', () async {
      await _pumpRouter(
        tester,
        size: const Size(1024, 768),
        location: '/warehouse/receipts',
        repo: repo,
      );
      await _snap(tester, 'receipts__loaded-1024');
    });
  });

  // ---------------------------------------------------------------------------
  // 2. receipt-detail__* (4 ca × 390 / 1280 + saved 390)
  // ---------------------------------------------------------------------------
  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    final w = size.width.toInt();

    testWidgets('receipt-detail__loaded-$w', (tester) async {
      final repo = FakeGoodsReceiptRepository();
      addTearDown(repo.dispose);
      await _withShadows('receipt-detail__loaded-$w', () async {
        await _pumpRouter(
          tester,
          size: size,
          location: '/warehouse/receipts',
          repo: repo,
        );
        await tester.tap(find.byKey(const Key('receipt_row_$kReceiptPn01')));
        await tester.pumpAndSettle();
        await _snap(tester, 'receipt-detail__loaded-$w');
      });
    });

    testWidgets('receipt-detail__loading-$w', (tester) async {
      final repo = FakeGoodsReceiptRepository(
        detailPending: Completer<ReceiptDetail>(),
      );
      addTearDown(repo.dispose);
      await _withShadows('receipt-detail__loading-$w', () async {
        await _pumpRouter(
          tester,
          size: size,
          location: '/warehouse/receipts',
          repo: repo,
        );
        await tester.tap(find.byKey(const Key('receipt_row_$kReceiptPn01')));
        await _settle(tester);
        await _snap(tester, 'receipt-detail__loading-$w');
      });
    });

    testWidgets('receipt-detail__not-found-$w', (tester) async {
      final repo = FakeGoodsReceiptRepository(
        detailError: const AppException(InventoryErrorCode.contextInvalid),
      );
      addTearDown(repo.dispose);
      await _withShadows('receipt-detail__not-found-$w', () async {
        await _pumpRouter(
          tester,
          size: size,
          location: '/warehouse/receipts',
          repo: repo,
        );
        await tester.tap(find.byKey(const Key('receipt_row_$kReceiptPn01')));
        await tester.pumpAndSettle();
        await _snap(tester, 'receipt-detail__not-found-$w');
      });
    });

    testWidgets('receipt-detail__error-$w', (tester) async {
      final repo = FakeGoodsReceiptRepository(
        detailError: const AppException(AppErrorCode.network),
      );
      addTearDown(repo.dispose);
      await _withShadows('receipt-detail__error-$w', () async {
        await _pumpRouter(
          tester,
          size: size,
          location: '/warehouse/receipts',
          repo: repo,
        );
        await tester.tap(find.byKey(const Key('receipt_row_$kReceiptPn01')));
        await tester.pumpAndSettle();
        await _snap(tester, 'receipt-detail__error-$w');
      });
    });
  }

  testWidgets('receipt-detail__saved-390', (tester) async {
    final repo = FakeGoodsReceiptRepository();
    addTearDown(repo.dispose);
    await _withShadows('receipt-detail__saved-390', () async {
      final router = await _pumpRouter(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts',
        repo: repo,
      );
      router.go(
        '/warehouse/receipts/$kReceiptPn02/result',
        extra: t7f4ResultPn02Success,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xem phiếu PN-261201-02'));
      await tester.pumpAndSettle();
      await _snap(tester, 'receipt-detail__saved-390');
    });
  });

  // ---------------------------------------------------------------------------
  // 3. receipt-result__* (2 ca × 390 / 1280)
  // ---------------------------------------------------------------------------
  for (final entry in const [
    (name: 'success', result: t7f4ResultPn02Success),
    (name: 'reached', result: t7f4ResultPn02Reached),
  ]) {
    testWidgets('receipt-result__${entry.name}-390', (tester) async {
      final repo = FakeGoodsReceiptRepository();
      addTearDown(repo.dispose);
      await _withShadows('receipt-result__${entry.name}-390', () async {
        final router = await _pumpRouter(
          tester,
          size: const Size(390, 844),
          location: '/warehouse/receipts',
          repo: repo,
        );
        router.go(
          '/warehouse/receipts/$kReceiptPn02/result',
          extra: entry.result,
        );
        await tester.pumpAndSettle();
        await _snap(tester, 'receipt-result__${entry.name}-390');
      });
    });

    testWidgets('receipt-result__${entry.name}-1280', (tester) async {
      final repo = FakeGoodsReceiptRepository();
      addTearDown(repo.dispose);
      await _withShadows('receipt-result__${entry.name}-1280', () async {
        final router = await _pumpRouter(
          tester,
          size: const Size(1280, 800),
          location: '/warehouse/receipts',
          repo: repo,
        );
        router.push('/warehouse/receipts/new');
        await tester.pumpAndSettle();

        repo.rows = [t7f4NewRowPn02, ...t7f4Receipts];
        repo.recordResult = entry.result;
        final res = await repo.record(idempotencyKey: 'g-${entry.name}', payload: {});
        router.go('/warehouse/receipts/${res.receiptId}/result', extra: res);
        await tester.pumpAndSettle();
        await _snap(tester, 'receipt-result__${entry.name}-1280');
        await tester.pump(const Duration(seconds: 4));
      });
    });
  }

  // ---------------------------------------------------------------------------
  // 4. Ảnh thêm
  // ---------------------------------------------------------------------------
  testWidgets('receipt-from-stock-detail-1280', (tester) async {
    final repo = FakeGoodsReceiptRepository();
    addTearDown(repo.dispose);
    await _withShadows('receipt-from-stock-detail-1280', () async {
      final router = await _pumpRouter(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock/nob',
        repo: repo,
      );
      router.push('/warehouse/receipts/$kReceiptPn01');
      await tester.pumpAndSettle();
      await _snap(tester, 'receipt-from-stock-detail-1280');
    });
  });

  testWidgets('receipt-line-sheet-390', (tester) async {
    final repo = FakeGoodsReceiptRepository();
    addTearDown(repo.dispose);
    await _withShadows('receipt-line-sheet-390', () async {
      await _pumpRouter(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts/$kReceiptPn02',
        repo: repo,
      );
      await tester.tap(find.text('Nobivac DHPPi'));
      await tester.pumpAndSettle();
      await _snap(tester, 'receipt-line-sheet-390');
    });
  });
}
