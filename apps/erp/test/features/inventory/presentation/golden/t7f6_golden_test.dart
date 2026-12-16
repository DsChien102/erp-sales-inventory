// T7-F6 Task 9 — Golden tests cho Kiểm kê: danh sách phiên (SCR-042) + Tạo phiên (SCR-043).
// Run: cd apps/erp && flutter test test/features/inventory/presentation/golden/t7f6_golden_test.dart --update-goldens
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/data/models/lot_date.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/stock/stock_repository.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont, repoRoot;
import '../../support/inventory_router_harness.dart';
import '../../support/t7f6_samples.dart';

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
    '${repoRoot()}/apps/erp/test/goldens/T7/T7-F6/flutter-$name.png';

class _GoldenHubRepo extends Fake implements WarehouseHubRepository {
  _GoldenHubRepo({this.openStocktakes = 2});
  int openStocktakes;

  @override
  WarehouseHubSummary? get lastSummary => WarehouseHubSummary(
    activated: true,
    warehouseName: 'Kho chính',
    productCount: 8,
    openStocktakes: openStocktakes,
    asOf: DateTime(2026, 12, 1, 9, 41),
  );

  @override
  Future<WarehouseHubSummary> getSummary() async => lastSummary!;
}

class _DelayedListRepo extends FakeStocktakeRepository {
  final Completer<List<StocktakeListRow>> completer = Completer();

  @override
  Future<List<StocktakeListRow>> list() => completer.future;
}

class _DelayedCreateRepo extends FakeStocktakeRepository {
  final Completer<StocktakeFormOptions> completer = Completer();

  @override
  Future<StocktakeFormOptions> formOptions() => completer.future;
}

class _GoldenTylosinStockRepo extends Fake implements StockRepository {
  @override
  Future<StockOverview> loadOverview() async => StockOverview(
    asOf: DateTime(2026, 12, 1, 9, 41),
    warehouseName: 'Kho chính',
    products: const [
      StockOverviewItem(
        productId: kT7F6ProdTylosin,
        name: 'Tylosin 20%',
        code: 'SP-000122',
        uom: 'lọ',
        isLotTracked: true,
        physical: 14,
        available: 3,
        hasExpired: true,
        hasNearExpiry: false,
        threshold: 5,
      ),
    ],
  );

  @override
  Future<StockDetail> loadDetail(String productId) async => StockDetail(
    asOf: DateTime(2026, 12, 1, 9, 41),
    warehouseName: 'Kho chính',
    isOwner: true,
    productId: kT7F6ProdTylosin,
    name: 'Tylosin 20%',
    code: 'SP-000122',
    uom: 'lọ',
    isLotTracked: true,
    physical: 14,
    available: 3,
    expiredQuantity: 11,
    threshold: 5,
    target: 20,
    lots: [
      StockLot(
        lotId: kT7F6LotTY2408,
        code: 'TY2408',
        expiry: LotDate(year: 2026, month: 10, day: 31),
        physical: 11,
        isExpired: true,
        isNearExpiry: false,
        daysToExpiry: -31,
      ),
    ],
  );
}

void main() {
  late FakeStocktakeRepository repo;

  setUpAll(() async {
    await _loadFonts();
  });

  setUp(() async {
    await setUpInventoryRouterTest();
    repo = FakeStocktakeRepository();
    getIt.unregister<StocktakeRepository>();
    getIt.registerSingleton<StocktakeRepository>(repo);
    getIt.unregister<WarehouseHubRepository>();
    getIt.registerSingleton<WarehouseHubRepository>(_GoldenHubRepo());
  });

  tearDown(() async {
    await tearDownInventoryRouterTest();
  });

  Future<GlobalKey> pumpScreen(
    WidgetTester tester, {
    required Size size,
    required String location,
    bool settle = true,
  }) async {
    final key = GlobalKey();
    await pumpInventoryApp(
      tester,
      size: size,
      location: settle ? location : '/warehouse',
      repaintBoundaryKey: key,
    );
    if (!settle) {
      appRouter.go(location);
      await _settle(tester);
    } else {
      await tester.pumpAndSettle();
    }
    return key;
  }

  group('T7-F6 Golden — SCR-042 Danh sách phiên', () {
    testWidgets('stocktakes__loaded', (tester) async {
      final key390 = await pumpScreen(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes',
      );
      await expectLater(
        find.byKey(key390),
        matchesGoldenFile(_goldenPath('stocktakes__loaded-390')),
      );

      final key1280 = await pumpScreen(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes',
      );
      await expectLater(
        find.byKey(key1280),
        matchesGoldenFile(_goldenPath('stocktakes__loaded-1280')),
      );

      final key1024 = await pumpScreen(
        tester,
        size: const Size(1024, 800),
        location: '/warehouse/stocktakes',
      );
      await expectLater(
        find.byKey(key1024),
        matchesGoldenFile(_goldenPath('stocktakes__loaded-1024')),
      );
    });

    testWidgets('stocktakes__filter-counting', (tester) async {
      final key390 = await pumpScreen(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes',
      );
      await tester.enterText(
        find.byKey(const Key('stocktake_search_field')),
        'Lê Quốc Bảo',
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key390),
        matchesGoldenFile(_goldenPath('stocktakes__filter-counting-390')),
      );

      final key1280 = await pumpScreen(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes',
      );
      await tester.enterText(
        find.byKey(const Key('stocktake_search_field')),
        'Bảo',
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key1280),
        matchesGoldenFile(_goldenPath('stocktakes__filter-counting-1280')),
      );
    });

    testWidgets('stocktakes__filter-empty', (tester) async {
      for (final w in [390.0, 1280.0]) {
        final key = await pumpScreen(
          tester,
          size: Size(w, w == 390 ? 844 : 800),
          location: '/warehouse/stocktakes',
        );
        await tester.enterText(
          find.byKey(const Key('stocktake_search_field')),
          'KK-2610',
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktakes__filter-empty-${w.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktakes__empty', (tester) async {
      repo.sessions = const [];
      getIt.unregister<WarehouseHubRepository>();
      getIt.registerSingleton<WarehouseHubRepository>(
        _GoldenHubRepo(openStocktakes: 0),
      );
      for (final w in [390.0, 1280.0]) {
        final key = await pumpScreen(
          tester,
          size: Size(w, w == 390 ? 844 : 800),
          location: '/warehouse/stocktakes',
        );
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(_goldenPath('stocktakes__empty-${w.toInt()}')),
        );
      }
    });

    testWidgets('stocktakes__loading', (tester) async {
      final delayed = _DelayedListRepo();
      getIt.unregister<StocktakeRepository>();
      getIt.registerSingleton<StocktakeRepository>(delayed);

      final key390 = await pumpScreen(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes',
        settle: false,
      );
      await expectLater(
        find.byKey(key390),
        matchesGoldenFile(_goldenPath('stocktakes__loading-390')),
      );

      final key1280 = await pumpScreen(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes',
        settle: false,
      );
      await expectLater(
        find.byKey(key1280),
        matchesGoldenFile(_goldenPath('stocktakes__loading-1280')),
      );
    });

    testWidgets('stocktakes__error', (tester) async {
      repo.listError = const AppException(
        AppErrorCode.network,
        serverMessage: 'offline',
      );
      for (final w in [390.0, 1280.0]) {
        final key = await pumpScreen(
          tester,
          size: Size(w, w == 390 ? 844 : 800),
          location: '/warehouse/stocktakes',
        );
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(_goldenPath('stocktakes__error-${w.toInt()}')),
        );
      }
    });
  });

  group('T7-F6 Golden — SCR-043 Tạo phiên', () {
    testWidgets('stocktake-create__all', (tester) async {
      for (final w in [390.0, 1280.0]) {
        final key = await pumpScreen(
          tester,
          size: Size(w, w == 390 ? 844 : 800),
          location: '/warehouse/stocktakes/new',
        );
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(_goldenPath('stocktake-create__all-${w.toInt()}')),
        );
      }
    });

    testWidgets('stocktake-create__product', (tester) async {
      for (final w in [390.0, 1280.0]) {
        final key = await pumpScreen(
          tester,
          size: Size(w, w == 390 ? 844 : 800),
          location: '/warehouse/stocktakes/new?productId=$kT7F6ProdNobivac',
        );
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-create__product-${w.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-create__lot-unpicked', (tester) async {
      final key390 = await pumpScreen(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/new',
      );
      await tester.tap(find.text('Lô'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key390),
        matchesGoldenFile(_goldenPath('stocktake-create__lot-unpicked-390')),
      );

      final key1280 = await pumpScreen(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
      );
      await tester.tap(find.byKey(const Key('scope_tile_LOT')));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key1280),
        matchesGoldenFile(_goldenPath('stocktake-create__lot-unpicked-1280')),
      );
    });

    testWidgets('stocktake-create__from-expired', (tester) async {
      for (final w in [390.0, 1280.0]) {
        final key = await pumpScreen(
          tester,
          size: Size(w, w == 390 ? 844 : 800),
          location: '/warehouse/stocktakes/new?lotId=$kT7F6LotTY2408',
        );
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-create__from-expired-${w.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-create__reason-empty', (tester) async {
      for (final w in [390.0, 1280.0]) {
        final key = await pumpScreen(
          tester,
          size: Size(w, w == 390 ? 844 : 800),
          location: '/warehouse/stocktakes/new',
        );
        await tester.enterText(
          find.byKey(const Key('stocktake_reason_field')),
          '',
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-create__reason-empty-${w.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-create__conflict', (tester) async {
      repo.formOptionsData = t7f6SampleFormOptions(
        openSessions: const [kT7F6OpenAllSession],
      );
      for (final w in [390.0, 1280.0]) {
        final key = await pumpScreen(
          tester,
          size: Size(w, w == 390 ? 844 : 800),
          location: '/warehouse/stocktakes/new',
        );
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-create__conflict-${w.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-create__submit-error', (tester) async {
      repo.openError = const AppException(
        AppErrorCode.network,
        serverMessage: 'offline',
      );

      final key390 = await pumpScreen(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/new?productId=$kT7F6ProdTylosin',
      );
      await tester.tap(find.widgetWithText(VButton, 'Mở phiên · 2 mặt hàng'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(VButton, 'Mở phiên'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key390),
        matchesGoldenFile(_goldenPath('stocktake-create__submit-error-390')),
      );

      final key1280 = await pumpScreen(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new?productId=$kT7F6ProdTylosin',
      );
      await tester.tap(find.widgetWithText(VButton, 'Mở phiên kiểm kê'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(VButton, 'Mở phiên'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key1280),
        matchesGoldenFile(_goldenPath('stocktake-create__submit-error-1280')),
      );
    });

    testWidgets('stocktake-create__scope-sheet_and_dropdown', (tester) async {
      final key390 = await pumpScreen(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/new',
      );
      await tester.tap(find.text('Sản phẩm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chọn sản phẩm'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key390),
        matchesGoldenFile(_goldenPath('stocktake-create__scope-sheet-390')),
      );

      final key1280 = await pumpScreen(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
      );
      await tester.tap(find.byKey(const Key('scope_tile_PRODUCT')));
      await tester.pumpAndSettle();
      final search = find.byKey(const Key('stocktake_scope_search'));
      await tester.tap(search);
      await tester.enterText(search, 'Tylo');
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key1280),
        matchesGoldenFile(_goldenPath('stocktake-create__scope-sheet-1280')),
      );

      // Extra: lot dropdown "TY"
      final keyLot = await pumpScreen(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
      );
      await tester.tap(find.byKey(const Key('scope_tile_LOT')));
      await tester.pumpAndSettle();
      final lotSearch = find.byKey(const Key('stocktake_scope_search'));
      await tester.tap(lotSearch);
      await tester.enterText(lotSearch, 'TY');
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(keyLot),
        matchesGoldenFile(_goldenPath('stocktake-create__lot-dropdown-1280')),
      );
    });

    testWidgets('stocktake-create__confirm', (tester) async {
      final key390 = await pumpScreen(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/new',
      );
      await tester.tap(find.widgetWithText(VButton, 'Mở phiên · 10 mặt hàng'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key390),
        matchesGoldenFile(_goldenPath('stocktake-create__confirm-390')),
      );
      await tester.tap(find.text('Quay lại'));
      await tester.pumpAndSettle();

      final key1280 = await pumpScreen(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
      );
      await tester.tap(find.widgetWithText(VButton, 'Mở phiên kiểm kê'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key1280),
        matchesGoldenFile(_goldenPath('stocktake-create__confirm-1280')),
      );
    });

    testWidgets('stocktake-create__loading', (tester) async {
      final delayed = _DelayedCreateRepo();
      getIt.unregister<StocktakeRepository>();
      getIt.registerSingleton<StocktakeRepository>(delayed);

      final key390 = await pumpScreen(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/new',
        settle: false,
      );
      await expectLater(
        find.byKey(key390),
        matchesGoldenFile(_goldenPath('stocktake-create__loading-390')),
      );

      final key1280 = await pumpScreen(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/new',
        settle: false,
      );
      await expectLater(
        find.byKey(key1280),
        matchesGoldenFile(_goldenPath('stocktake-create__loading-1280')),
      );
    });

    testWidgets('stocktake-create__error', (tester) async {
      repo.formOptionsError = const AppException(
        AppErrorCode.network,
        serverMessage: 'offline',
      );
      for (final w in [390.0, 1280.0]) {
        final key = await pumpScreen(
          tester,
          size: Size(w, w == 390 ? 844 : 800),
          location: '/warehouse/stocktakes/new',
        );
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-create__error-${w.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-create__extra_sheets_and_from_detail', (tester) async {
      final keyCounter = await pumpScreen(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/new',
      );
      await tester.tap(find.text('Người đếm'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(keyCounter),
        matchesGoldenFile(_goldenPath('stocktake-create__counter-sheet-390')),
      );
      await tester.tap(find.text('Lê Quốc Bảo').last);
      await tester.pumpAndSettle();

      final keyItems = await pumpScreen(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/new',
      );
      await tester.tap(find.text('Xem cả 10 mặt hàng'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(keyItems),
        matchesGoldenFile(_goldenPath('stocktake-create__items-sheet-390')),
      );

      getIt.unregister<StockRepository>();
      getIt.registerSingleton<StockRepository>(_GoldenTylosinStockRepo());
      final keyDetail = await pumpScreen(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock',
      );
      await tester.tap(find.byKey(const Key('stock_row_$kT7F6ProdTylosin')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text('Điều chỉnh lô hết hạn'),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(keyDetail),
        matchesGoldenFile(_goldenPath('stocktake-create__from-detail-1280')),
      );
    });
  });
}
