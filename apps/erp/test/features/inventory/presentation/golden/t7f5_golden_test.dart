// T7-F5 Task 10 — Golden tests cho Lập phiếu nhận (Bước 1, 2, 2a, 3, sheet, compare).
// Run: cd apps/erp && flutter test test/features/inventory/presentation/golden/t7f5_golden_test.dart --update-goldens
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
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/stock/stock_repository.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_repository.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_models.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_repository.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_cubit.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_header_page.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_line_editor_page.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_lines_page.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_review_page.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_hub_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_routes.dart';
import 'package:erp/features/inventory/presentation/supplier_program/supplier_program_routes.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/support/scripted_auth.dart';
import '../../../dashboard/presentation/fake_default_pair_repository.dart';
import '../../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont, repoRoot;
import '../../support/inventory_router_harness.dart' show InventorySessionStore;
import '../../support/t7f1_samples.dart';
import '../../support/t7f4_samples.dart';
import '../../support/t7f5_samples.dart';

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
    '${repoRoot()}/apps/erp/test/goldens/T7/T7-F5/flutter-$name.png';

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

class _FakeSupplierRebateRepo extends Fake implements SupplierRebateRepository {
  @override
  Future<SupplierCompare> compareSuppliers(String productId) async =>
      SupplierCompare(
        productId: productId,
        name: 'Nobivac DHPPi',
        code: 'SP-000184',
        uom: 'hộp',
        financialMasked: false,
        suppliers: const [],
      );
}

void _registerSingletons({
  required GoodsReceiptRepository receiptRepo,
  required SupplierProgramRepository programsRepo,
}) {
  if (getIt.isRegistered<GoodsReceiptRepository>()) {
    getIt.unregister<GoodsReceiptRepository>();
  }
  getIt.registerSingleton<GoodsReceiptRepository>(receiptRepo);

  if (getIt.isRegistered<SupplierProgramRepository>()) {
    getIt.unregister<SupplierProgramRepository>();
  }
  getIt.registerSingleton<SupplierProgramRepository>(programsRepo);

  if (getIt.isRegistered<StockRepository>()) {
    getIt.unregister<StockRepository>();
  }
  getIt.registerSingleton<StockRepository>(_FakeStockRepo());

  if (getIt.isRegistered<StockPolicyRepository>()) {
    getIt.unregister<StockPolicyRepository>();
  }
  getIt.registerSingleton<StockPolicyRepository>(_FakeStockPolicyRepo());

  if (getIt.isRegistered<SupplierRebateRepository>()) {
    getIt.unregister<SupplierRebateRepository>();
  }
  getIt.registerSingleton<SupplierRebateRepository>(_FakeSupplierRebateRepo());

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
}

Future<({GoRouter router, ReceiptDraftCubit cubit})> _pumpFlow(
  WidgetTester tester, {
  required Size size,
  required String location,
  T7f5FakeGoodsReceiptRepository? receiptRepo,
  T7f5FakeSupplierProgramRepository? programsRepo,
  String? seedSet,
  bool waitForIdle = true,
  bool autoLoad = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final repo = receiptRepo ?? T7f5FakeGoodsReceiptRepository();
  final programs = programsRepo ?? T7f5FakeSupplierProgramRepository();
  addTearDown(repo.dispose);

  _registerSingletons(receiptRepo: repo, programsRepo: programs);

  final cubit = ReceiptDraftCubit(
    repository: repo,
    programs: programs,
    hintDebounce: Duration.zero,
  );
  addTearDown(cubit.close);

  if (seedSet != null) {
    await seedT7f5Draft(cubit, seedSet);
  } else if (autoLoad) {
    unawaited(cubit.load());
  }

  final router = GoRouter(
    initialLocation: location,
    routes: [
      ShellRoute(
        builder: (context, state, child) => StoreShell(
          child: BlocProvider.value(value: cubit, child: child),
        ),
        routes: [
          GoRoute(
            path: '/warehouse',
            builder: (_, _) => const WarehouseHubPage(),
          ),
          GoRoute(
            path: '/warehouse/receipts',
            builder: (_, _) => const Scaffold(body: SizedBox.shrink()),
          ),
          GoRoute(
            path: '/warehouse/receipts/new',
            builder: (context, state) => ReceiptHeaderPage(
              onContinue: () => context.go('/warehouse/receipts/new/lines'),
            ),
            routes: [
              GoRoute(
                path: 'lines',
                builder: (context, state) => ReceiptLinesPage(
                  onEditLine: (k) => context.push(
                    '/warehouse/receipts/new/lines/editor?key=$k',
                  ),
                  onContinue: () => context.go('/warehouse/receipts/new/review'),
                ),
                routes: [
                  GoRoute(
                    path: 'editor',
                    builder: (context, state) => ReceiptLineEditorPage(
                      lineKey: state.uri.queryParameters['key'] ?? '',
                      onDone: () => context.pop(),
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: 'review',
                builder: (context, state) => ReceiptReviewPage(
                  onSuccess: (res) => context.go(
                    '/warehouse/receipts/${res.receiptId}/result',
                    extra: res,
                  ),
                ),
              ),
            ],
          ),
          ...stockRoutes(),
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
  return (router: router, cubit: cubit);
}

Future<void> _snap(
  WidgetTester tester,
  String name, {
  bool keepFocus = false,
}) async {
  if (!keepFocus) {
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  } else {
    await tester.pump();
  }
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
  // 1. receipt-header__*
  // ---------------------------------------------------------------------------
  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    final w = size.width.toInt();

    testWidgets('receipt-header__empty-$w', (tester) async {
      await _withShadows('receipt-header__empty-$w', () async {
        await _pumpFlow(
          tester,
          size: size,
          location: '/warehouse/receipts/new',
        );
        await _snap(tester, 'receipt-header__empty-$w');
      });
    });

    if (w == 390) {
      testWidgets('receipt-header__supplier-error-390', (tester) async {
        await _withShadows('receipt-header__supplier-error-390', () async {
          await _pumpFlow(
            tester,
            size: size,
            location: '/warehouse/receipts/new',
          );
          await tester.tap(find.text('Tiếp tục'));
          await tester.pumpAndSettle();
          await _snap(tester, 'receipt-header__supplier-error-390');
        });
      });
    }

    testWidgets('receipt-header__filled-$w', (tester) async {
      await _withShadows('receipt-header__filled-$w', () async {
        await _pumpFlow(
          tester,
          size: size,
          location: '/warehouse/receipts/new',
        );
        await tester.tap(find.text('Công ty TNHH Thú y An Việt'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('receipt_doc_no')),
          'HĐ 0001523',
        );
        await tester.pumpAndSettle();
        await _snap(tester, 'receipt-header__filled-$w');
      });
    });

    testWidgets('receipt-header__supplier-sheet-$w', (tester) async {
      await _withShadows('receipt-header__supplier-sheet-$w', () async {
        await _pumpFlow(
          tester,
          size: size,
          location: '/warehouse/receipts/new',
        );
        await tester.enterText(
          find.byKey(const Key('supplier_search_field')),
          'thú',
        );
        await tester.pumpAndSettle();
        await _snap(tester, 'receipt-header__supplier-sheet-$w', keepFocus: true);
      });
    });

    testWidgets('receipt-header__discard-$w', (tester) async {
      await _withShadows('receipt-header__discard-$w', () async {
        await _pumpFlow(
          tester,
          size: size,
          location: '/warehouse/receipts/new',
        );
        await tester.tap(find.text('Công ty TNHH Thú y An Việt'));
        await tester.pumpAndSettle();
        if (w == 1280) {
          await tester.tap(find.text('Huỷ'));
        } else {
          await tester.tap(find.byType(IconButton).first);
        }
        await tester.pumpAndSettle();
        await _snap(tester, 'receipt-header__discard-$w');
      });
    });

    testWidgets('receipt-header__loading-$w', (tester) async {
      final pending = Completer<ReceiptFormOptions>();
      final repo = T7f5FakeGoodsReceiptRepository(formOptionsPending: pending);
      await _withShadows('receipt-header__loading-$w', () async {
        await _pumpFlow(
          tester,
          size: size,
          location: '/warehouse/receipts/new',
          receiptRepo: repo,
          waitForIdle: false,
        );
        await _snap(tester, 'receipt-header__loading-$w');
        if (!pending.isCompleted) {
          pending.complete(t7f5FormOptions());
        }
      });
    });

    testWidgets('receipt-header__load-failed-$w', (tester) async {
      final repo = T7f5FakeGoodsReceiptRepository(
        formOptionsError: const AppException(
          'NETWORK',
          serverMessage: 'Không tải được dữ liệu',
        ),
      );
      await _withShadows('receipt-header__load-failed-$w', () async {
        await _pumpFlow(
          tester,
          size: size,
          location: '/warehouse/receipts/new',
          receiptRepo: repo,
        );
        await _snap(tester, 'receipt-header__load-failed-$w');
      });
    });
  }

  // ---------------------------------------------------------------------------
  // 2. receipt-lines__*
  // ---------------------------------------------------------------------------
  for (final size in const [
    Size(390, 844),
    Size(1280, 800),
    Size(1024, 768),
  ]) {
    final w = size.width.toInt();

    testWidgets('receipt-lines__several-$w', (tester) async {
      await _withShadows('receipt-lines__several-$w', () async {
        await _pumpFlow(
          tester,
          size: size,
          location: '/warehouse/receipts/new/lines',
          seedSet: 'several',
        );
        await _snap(tester, 'receipt-lines__several-$w');
      });
    });
  }

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    final w = size.width.toInt();

    for (final set in const ['first', 'done', 'empty']) {
      testWidgets('receipt-lines__$set-$w', (tester) async {
        await _withShadows('receipt-lines__$set-$w', () async {
          await _pumpFlow(
            tester,
            size: size,
            location: '/warehouse/receipts/new/lines',
            seedSet: set,
          );
          await _snap(tester, 'receipt-lines__$set-$w');
        });
      });
    }
  }

  // ---------------------------------------------------------------------------
  // 3. receipt-editor__*
  // ---------------------------------------------------------------------------
  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    final w = size.width.toInt();

    testWidgets('receipt-editor__lots-$w', (tester) async {
      await _withShadows('receipt-editor__lots-$w', () async {
        final ctx = await _pumpFlow(
          tester,
          size: size,
          location: '/warehouse/receipts/new/lines',
          seedSet: 'editor_lots',
        );
        if (w == 390) {
          final key = ctx.cubit.state.draft.lines.first.key;
          ctx.router.go('/warehouse/receipts/new/lines/editor?key=$key');
          await tester.pumpAndSettle();
        }
        await _snap(tester, 'receipt-editor__lots-$w');
      });
    });

    testWidgets('receipt-editor__untracked-$w', (tester) async {
      await _withShadows('receipt-editor__untracked-$w', () async {
        final ctx = await _pumpFlow(
          tester,
          size: size,
          location: '/warehouse/receipts/new/lines',
          seedSet: 'editor_untracked',
        );
        if (w == 390) {
          final key = ctx.cubit.state.draft.lines.first.key;
          ctx.router.go('/warehouse/receipts/new/lines/editor?key=$key');
          await tester.pumpAndSettle();
        }
        await _snap(tester, 'receipt-editor__untracked-$w');
      });
    });

    testWidgets('receipt-editor__offer-loading-$w', (tester) async {
      final hintsCompleter = Completer<List<ProgramHint?>>();
      final programs = T7f5FakeSupplierProgramRepository();
      await _withShadows('receipt-editor__offer-loading-$w', () async {
        final ctx = await _pumpFlow(
          tester,
          size: size,
          location: '/warehouse/receipts/new/lines',
          programsRepo: programs,
          seedSet: 'editor_lots',
        );
        if (w == 390) {
          final key = ctx.cubit.state.draft.lines.first.key;
          ctx.router.go('/warehouse/receipts/new/lines/editor?key=$key');
          await tester.pumpAndSettle();
        }
        programs.hintsCompleter = hintsCompleter;
        unawaited(ctx.cubit.refreshAllHints());
        await _settle(tester);
        await _snap(tester, 'receipt-editor__offer-loading-$w');
        if (!hintsCompleter.isCompleted) {
          hintsCompleter.complete([t7f5HintPnBxgy]);
        }
      });
    });

    testWidgets('receipt-editor__free-error-$w', (tester) async {
      await _withShadows('receipt-editor__free-error-$w', () async {
        final ctx = await _pumpFlow(
          tester,
          size: size,
          location: '/warehouse/receipts/new/lines',
          seedSet: 'editor_free_error',
        );
        if (w == 390) {
          final key = ctx.cubit.state.draft.lines.first.key;
          ctx.router.go('/warehouse/receipts/new/lines/editor?key=$key');
          await tester.pumpAndSettle();
        }
        await _snap(tester, 'receipt-editor__free-error-$w');
      });
    });
  }

  testWidgets('receipt-editor__incomplete-390', (tester) async {
    await _withShadows('receipt-editor__incomplete-390', () async {
      final ctx = await _pumpFlow(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts/new/lines',
        seedSet: 'editor_incomplete',
      );
      final key = ctx.cubit.state.draft.lines.first.key;
      ctx.router.go('/warehouse/receipts/new/lines/editor?key=$key');
      await tester.pumpAndSettle();
      await _snap(tester, 'receipt-editor__incomplete-390');
    });
  });

  // ---------------------------------------------------------------------------
  // 4. receipt-sheet__*
  // ---------------------------------------------------------------------------
  testWidgets('receipt-sheet__product-390', (tester) async {
    await _withShadows('receipt-sheet__product-390', () async {
      await _pumpFlow(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts/new/lines',
        seedSet: 'several',
      );
      await tester.tap(find.text('Thêm sản phẩm: tên, mã, mã vạch'));
      await tester.pumpAndSettle();
      await _snap(tester, 'receipt-sheet__product-390');
    });
  });

  testWidgets('receipt-sheet__product-1280', (tester) async {
    await _withShadows('receipt-sheet__product-1280', () async {
      await _pumpFlow(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts/new/lines',
        seedSet: 'several',
      );
      await tester.enterText(find.byKey(const Key('add_product_search')), 'SP-');
      await tester.pumpAndSettle();
      await _snap(tester, 'receipt-sheet__product-1280', keepFocus: true);
    });
  });

  testWidgets('receipt-sheet__unit-390', (tester) async {
    final repo = T7f5FakeGoodsReceiptRepository(
      options: t7f5FormOptions(products: [t7f5NobivacWithCrate, t7f5Amox]),
    );
    await _withShadows('receipt-sheet__unit-390', () async {
      await _pumpFlow(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts/new/lines',
        receiptRepo: repo,
        seedSet: 'empty',
      );
      await tester.tap(find.text('Thêm sản phẩm: tên, mã, mã vạch'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nobivac DHPPi'));
      await tester.pumpAndSettle();
      await _snap(tester, 'receipt-sheet__unit-390');
    });
  });

  testWidgets('receipt-sheet__unit-1280', (tester) async {
    final repo = T7f5FakeGoodsReceiptRepository(
      options: t7f5FormOptions(products: [t7f5NobivacWithCrate, t7f5Amox]),
    );
    await _withShadows('receipt-sheet__unit-1280', () async {
      final ctx = await _pumpFlow(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts/new/lines',
        receiptRepo: repo,
        seedSet: 'empty',
      );
      ctx.cubit.selectSupplier(t7f5Suppliers[0]);
      final k = ctx.cubit.addProduct(kProdNobivac, kUnitNobivacHop);
      ctx.cubit.selectLine(k);
      await tester.pumpAndSettle();
      await _snap(tester, 'receipt-sheet__unit-1280');
    });
  });

  // ---------------------------------------------------------------------------
  // 5. receipt-review__*
  // ---------------------------------------------------------------------------
  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    final w = size.width.toInt();

    testWidgets('receipt-review__default-$w', (tester) async {
      await _withShadows('receipt-review__default-$w', () async {
        final ctx = await _pumpFlow(
          tester,
          size: size,
          location: '/warehouse/receipts/new/review',
          seedSet: 'done',
        );
        await ctx.cubit.prepareReview();
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('receipt_freight_cost')),
          '300000',
        );
        await tester.enterText(
          find.byKey(const Key('receipt_trade_discount')),
          '150000',
        );
        await tester.pumpAndSettle();
        await _snap(tester, 'receipt-review__default-$w');
      });
    });

    testWidgets('receipt-review__attention-$w', (tester) async {
      final programs = T7f5FakeSupplierProgramRepository();
      await _withShadows('receipt-review__attention-$w', () async {
        final ctx = await _pumpFlow(
          tester,
          size: size,
          location: '/warehouse/receipts/new/review',
          programsRepo: programs,
          seedSet: 'done',
        );
        await ctx.cubit.prepareReview();
        ctx.cubit.setFreightVnd(300000);
        ctx.cubit.setDiscountVnd(150000);
        programs.setHint(kSupAv, kProdNobivac, t7f5HintMdTier);
        await ctx.cubit.refreshAllHints();
        await tester.pumpAndSettle();
        await _snap(tester, 'receipt-review__attention-$w');
      });
    });

    testWidgets('receipt-review__network-error-$w', (tester) async {
      final repo = T7f5FakeGoodsReceiptRepository(
        recordError: const AppException(
          'NETWORK',
          serverMessage: 'Mất kết nối',
        ),
      );
      await _withShadows('receipt-review__network-error-$w', () async {
        final ctx = await _pumpFlow(
          tester,
          size: size,
          location: '/warehouse/receipts/new/review',
          receiptRepo: repo,
          seedSet: 'done',
        );
        await ctx.cubit.prepareReview();
        ctx.cubit.setFreightVnd(300000);
        ctx.cubit.setDiscountVnd(150000);
        await tester.pumpAndSettle();
        await tester.tap(
          find.text(w == 390 ? 'Ghi nhận và tăng tồn' : 'Ghi nhận'),
        );
        await tester.pumpAndSettle();
        await _snap(tester, 'receipt-review__network-error-$w');
      });
    });

    testWidgets('receipt-review__discount-too-large-$w', (tester) async {
      await _withShadows('receipt-review__discount-too-large-$w', () async {
        final ctx = await _pumpFlow(
          tester,
          size: size,
          location: '/warehouse/receipts/new/review',
          seedSet: 'done',
        );
        await ctx.cubit.prepareReview();
        ctx.cubit.setFreightVnd(300000);
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('receipt_trade_discount')),
          '99000000',
        );
        await tester.pumpAndSettle();
        await _snap(tester, 'receipt-review__discount-too-large-$w');
      });
    });

    testWidgets('receipt-review__submitting-$w', (tester) async {
      final pending = Completer<RecordReceiptResult>();
      final repo = T7f5FakeGoodsReceiptRepository(recordPending: pending);
      await _withShadows('receipt-review__submitting-$w', () async {
        final ctx = await _pumpFlow(
          tester,
          size: size,
          location: '/warehouse/receipts/new/review',
          receiptRepo: repo,
          seedSet: 'done',
        );
        await ctx.cubit.prepareReview();
        ctx.cubit.setFreightVnd(300000);
        ctx.cubit.setDiscountVnd(150000);
        await tester.pumpAndSettle();
        await tester.tap(
          find.text(w == 390 ? 'Ghi nhận và tăng tồn' : 'Ghi nhận'),
        );
        await _settle(tester);
        await _snap(tester, 'receipt-review__submitting-$w');
        if (!pending.isCompleted) {
          pending.complete(t7f4ResultPn02Success);
        }
      });
    });
  }

  testWidgets('receipt-review__line-sheet-390', (tester) async {
    await _withShadows('receipt-review__line-sheet-390', () async {
      final ctx = await _pumpFlow(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/receipts/new/review',
        seedSet: 'several',
      );
      await ctx.cubit.prepareReview();
      ctx.cubit.setFreightVnd(300000);
      ctx.cubit.setDiscountVnd(150000);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nobivac DHPPi'));
      await tester.pumpAndSettle();
      await _snap(tester, 'receipt-review__line-sheet-390');
    });
  });

  // ---------------------------------------------------------------------------
  // 6. Extra: compare-from-drawer-1280
  // ---------------------------------------------------------------------------
  testWidgets('receipt-compare-from-drawer-1280', (tester) async {
    await _withShadows('receipt-compare-from-drawer-1280', () async {
      await _pumpFlow(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts/new/lines',
        seedSet: 'several',
      );
      await tester.tap(find.text('Nobivac DHPPi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('So sánh NCC'));
      await tester.pumpAndSettle();
      await _snap(tester, 'receipt-compare-from-drawer-1280');
    });
  });
}
