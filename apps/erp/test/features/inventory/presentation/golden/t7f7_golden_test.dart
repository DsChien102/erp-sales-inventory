// T7-F7 Task 10 — Golden tests cho Kiểm kê: Đếm mù (SCR-044), Đếm lại (SCR-045), Kết quả (SCR-047).
// Run: cd apps/erp && flutter test test/features/inventory/presentation/golden/t7f7_golden_test.dart --update-goldens
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/stock/stock_repository.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_result_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont, repoRoot;
import '../../support/inventory_router_harness.dart';
import '../../support/t7f6_samples.dart';
import '../../support/t7f7_samples.dart';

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
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

String _goldenPath(String name) =>
    '${repoRoot()}/apps/erp/test/goldens/T7/T7-F7/flutter-$name.png';

class _GoldenHubRepo extends Fake implements WarehouseHubRepository {
  @override
  WarehouseHubSummary? get lastSummary => WarehouseHubSummary(
    activated: true,
    warehouseName: 'Kho chính',
    productCount: 8,
    openStocktakes: 1,
    asOf: DateTime(2026, 12, 1, 9, 41),
  );

  @override
  Future<WarehouseHubSummary> getSummary() async => lastSummary!;
}

class _GoldenStockRepo extends Fake implements StockRepository {
  @override
  Future<StockOverview> loadOverview() async => StockOverview(
    asOf: DateTime(2026, 12, 1, 9, 41),
    warehouseName: 'Kho chính',
    products: const [],
  );

  @override
  Future<StockDetail> loadDetail(String productId) async =>
      throw UnimplementedError();
}

class _PendingStocktakeRepo extends T7F7StocktakeRepository {
  final Completer<StocktakeSession> completer = Completer();

  @override
  Future<StocktakeSession> get(String sessionId) => completer.future;
}

StocktakeSession _allCountedSession() {
  final base = t7f7CountingSession();
  return StocktakeSession(
    id: base.id,
    code: base.code,
    scopeKind: base.scopeKind,
    scopeLabel: base.scopeLabel,
    counterName: base.counterName,
    reason: base.reason,
    status: base.status,
    openedAt: base.openedAt,
    lines: [
      for (var i = 0; i < base.lines.length; i++)
        StocktakeLine(
          lineId: base.lines[i].lineId,
          productId: base.lines[i].productId,
          productName: base.lines[i].productName,
          productCode: base.lines[i].productCode,
          lotId: base.lines[i].lotId,
          lotCode: base.lines[i].lotCode,
          expiryDate: base.lines[i].expiryDate,
          isExpired: base.lines[i].isExpired,
          uom: base.lines[i].uom,
          isUnexpected: base.lines[i].isUnexpected,
          draftQty: base.lines[i].draftQty ?? (i + 2),
          needsRecount: base.lines[i].needsRecount,
        ),
    ],
  );
}

StocktakeSession _unexpectedSession() {
  return t7f7CountingSession(
    extraLines: const [
      StocktakeLine(
        lineId: kT7F7LineX,
        productId: kT7F7ProdBravecto,
        productName: 'Bravecto 250mg',
        productCode: 'SP-000188',
        uom: 'viên',
        isExpired: false,
        isUnexpected: true,
        draftQty: 2,
        needsRecount: false,
      ),
    ],
  );
}

StocktakeSession _surplusThenLossRecountSession() {
  return StocktakeSession(
    id: kT7F6Session1Id,
    code: 'KK-261201-01',
    scopeKind: StocktakeScopeKind.all,
    scopeLabel: 'Toàn kho',
    counterName: 'Lê Quốc Bảo',
    reason: 'Kiểm kê định kỳ',
    status: StocktakeStatus.recount,
    openedAt: DateTime(2026, 12, 1, 9, 41),
    firstSubmittedAt: DateTime(2026, 12, 1, 10, 15),
    lines: const [
      StocktakeLine(
        lineId: kT7F7LineB,
        productId: kT7F6ProdTylosin,
        productName: 'Tylosin 20%',
        productCode: 'SP-000122',
        lotId: kT7F6LotTY2408,
        lotCode: 'TY2408',
        isExpired: true,
        uom: 'lọ',
        isUnexpected: false,
        needsRecount: true,
        bookQty: 11,
        firstQty: 13,
        variance: 2,
      ),
    ],
  );
}

List<StocktakeListRow> _listRowsWithS1Done() {
  final rows = t7f6SampleSessions();
  return [
    StocktakeListRow(
      id: kT7F6Session1Id,
      code: 'KK-261201-01',
      scopeLabel: 'Toàn kho',
      counterName: 'Lê Quốc Bảo',
      status: StocktakeStatus.completed,
      openedAt: DateTime(2026, 12, 1, 9, 41),
      lineCount: 10,
      countedCount: 10,
      varianceCount: 2,
    ),
    ...rows.skip(1),
  ];
}

void main() {
  setUpAll(() async {
    await _loadFonts();
  });

  setUp(() async {
    await setUpInventoryRouterTest();
    getIt.unregister<WarehouseHubRepository>();
    getIt.registerSingleton<WarehouseHubRepository>(_GoldenHubRepo());
    getIt.unregister<StockRepository>();
    getIt.registerSingleton<StockRepository>(_GoldenStockRepo());
  });

  tearDown(() async {
    await tearDownInventoryRouterTest();
  });

  void setRepo(StocktakeRepository repo) {
    getIt.unregister<StocktakeRepository>();
    getIt.registerSingleton<StocktakeRepository>(repo);
  }

  Future<GlobalKey> pumpScreen(
    WidgetTester tester, {
    required Size size,
    required String location,
    Object? extra,
    bool settle = true,
  }) async {
    final key = GlobalKey();
    await pumpInventoryApp(
      tester,
      size: size,
      location: '/warehouse',
      repaintBoundaryKey: key,
    );
    appRouter.go(location, extra: extra);
    if (!settle) {
      await _settle(tester);
    } else {
      await tester.pumpAndSettle();
    }
    return key;
  }

  group('T7-F7 Golden — SCR-044 Đếm mù', () {
    testWidgets('stocktake-count__partial', (tester) async {
      setRepo(T7F7StocktakeRepository(session: t7f7CountingSession()));
      for (final size in const [
        Size(390, 844),
        Size(1280, 800),
        Size(1024, 800),
      ]) {
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session1Id/count',
        );
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-count__partial-${size.width.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-count__all-counted', (tester) async {
      setRepo(T7F7StocktakeRepository(session: _allCountedSession()));
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session1Id/count',
        );
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-count__all-counted-${size.width.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-count__filter-done', (tester) async {
      setRepo(T7F7StocktakeRepository(session: t7f7CountingSession()));
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session1Id/count',
        );
        await tester.tap(find.textContaining('Đã đếm').first);
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-count__filter-done-${size.width.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-count__no-result', (tester) async {
      setRepo(T7F7StocktakeRepository(session: t7f7CountingSession()));
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session1Id/count',
        );
        await tester.enterText(find.byType(TextField).first, 'xyz');
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-count__no-result-${size.width.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-count__unexpected', (tester) async {
      setRepo(T7F7StocktakeRepository(session: _unexpectedSession()));
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session1Id/count',
        );
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-count__unexpected-${size.width.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-count__unexpected-sheet', (tester) async {
      setRepo(T7F7StocktakeRepository(session: t7f7CountingSession()));
      final key390 = await pumpScreen(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/$kT7F6Session1Id/count',
      );
      await tester.tap(find.text('Thêm hàng thực tế'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key390),
        matchesGoldenFile(_goldenPath('stocktake-count__unexpected-sheet-390')),
      );

      final key1280 = await pumpScreen(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/$kT7F6Session1Id/count',
      );
      final addInput = find.byKey(const Key('count_unexpected_add_input'));
      await tester.tap(addInput);
      await tester.enterText(addInput, 'Brav');
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key1280),
        matchesGoldenFile(_goldenPath('stocktake-count__unexpected-sheet-1280')),
      );
    });

    testWidgets('stocktake-count__lot-step-1280', (tester) async {
      setRepo(T7F7StocktakeRepository(session: t7f7CountingSession()));
      final key = await pumpScreen(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/$kT7F6Session1Id/count',
      );
      final addInput = find.byKey(const Key('count_unexpected_add_input'));
      await tester.tap(addInput);
      await tester.enterText(addInput, 'Bravecto');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bravecto chó 10–20kg').last);
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key),
        matchesGoldenFile(_goldenPath('stocktake-count__lot-step-1280')),
      );
    });

    testWidgets('stocktake-count__more-menu-390', (tester) async {
      setRepo(T7F7StocktakeRepository(session: t7f7CountingSession()));
      final key = await pumpScreen(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/$kT7F6Session1Id/count',
      );
      await tester.tap(find.byTooltip('Thao tác khác: Hủy phiên'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key),
        matchesGoldenFile(_goldenPath('stocktake-count__more-menu-390')),
      );
    });

    testWidgets('stocktake-count__confirm', (tester) async {
      setRepo(T7F7StocktakeRepository(session: _allCountedSession()));
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session1Id/count',
        );
        await tester.tap(find.widgetWithText(VButton, 'Nộp kết quả đếm'));
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-count__confirm-${size.width.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-count__cancel', (tester) async {
      setRepo(T7F7StocktakeRepository(session: t7f7CountingSession()));
      final key390 = await pumpScreen(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/$kT7F6Session1Id/count',
      );
      await tester.tap(find.byTooltip('Thao tác khác: Hủy phiên'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hủy phiên'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key390),
        matchesGoldenFile(_goldenPath('stocktake-count__cancel-390')),
      );

      final key1280 = await pumpScreen(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/$kT7F6Session1Id/count',
      );
      await tester.tap(find.text('Hủy phiên'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key1280),
        matchesGoldenFile(_goldenPath('stocktake-count__cancel-1280')),
      );
    });

    testWidgets('stocktake-count__submit-error', (tester) async {
      final repo = T7F7StocktakeRepository(session: _allCountedSession())
        ..submitFirstError = const AppException(
          AppErrorCode.network,
          serverMessage: 'Mất kết nối mạng',
        );
      setRepo(repo);
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session1Id/count',
        );
        await tester.tap(find.widgetWithText(VButton, 'Nộp kết quả đếm'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(VButton, 'Nộp kết quả'));
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-count__submit-error-${size.width.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-count__lock-lost', (tester) async {
      final repo = T7F7StocktakeRepository(session: _allCountedSession())
        ..submitFirstError = const AppException(
          InventoryErrorCode.stocktakeStateChanged,
        );
      setRepo(repo);
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        repo.session = _allCountedSession();
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session1Id/count',
        );
        repo.session = t7f7CancelledSession();
        await tester.tap(find.widgetWithText(VButton, 'Nộp kết quả đếm'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(VButton, 'Nộp kết quả'));
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-count__lock-lost-${size.width.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-count__conflict', (tester) async {
      final repo = T7F7StocktakeRepository(session: _allCountedSession())
        ..submitFirstError = const AppException(
          InventoryErrorCode.stocktakeStateChanged,
        );
      setRepo(repo);
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        repo.session = _allCountedSession();
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session1Id/count',
        );
        repo.session = t7f7RecountSession();
        await tester.tap(find.widgetWithText(VButton, 'Nộp kết quả đếm'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(VButton, 'Nộp kết quả'));
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-count__conflict-${size.width.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-count__loading', (tester) async {
      setRepo(_PendingStocktakeRepo());
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session1Id/count',
          settle: false,
        );
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-count__loading-${size.width.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-count__error', (tester) async {
      final repo = T7F7StocktakeRepository(session: t7f7CountingSession())
        ..getError = const AppException(AppErrorCode.network);
      setRepo(repo);
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session1Id/count',
        );
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-count__error-${size.width.toInt()}'),
          ),
        );
      }
    });
  });

  group('T7-F7 Golden — SCR-045 Đếm lại', () {
    testWidgets('stocktake-recount__default', (tester) async {
      setRepo(T7F7StocktakeRepository(session: t7f7RecountSession()));
      for (final size in const [
        Size(390, 844),
        Size(1280, 800),
        Size(1024, 800),
      ]) {
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session1Id/recount',
        );
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-recount__default-${size.width.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-recount__filled', (tester) async {
      setRepo(T7F7StocktakeRepository(session: t7f7RecountSession()));
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session1Id/recount',
        );
        final keep1 = size.width < 1024 ? 'Vẫn 10 lọ' : 'Vẫn 10';
        final keep2 = size.width < 1024 ? 'Vẫn 39 hộp' : 'Vẫn 39';
        await tester.tap(find.text(keep1));
        await tester.pump();
        await tester.tap(find.text(keep2));
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-recount__filled-${size.width.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-recount__matched-sheet', (tester) async {
      setRepo(T7F7StocktakeRepository(session: t7f7RecountSession()));
      final key390 = await pumpScreen(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/$kT7F6Session1Id/recount',
      );
      await tester.tap(find.text('Khớp').first);
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key390),
        matchesGoldenFile(_goldenPath('stocktake-recount__matched-sheet-390')),
      );

      final key1280 = await pumpScreen(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/$kT7F6Session1Id/recount',
      );
      await tester.tap(find.textContaining('Khớp').first);
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key1280),
        matchesGoldenFile(
          _goldenPath('stocktake-recount__matched-sheet-1280'),
        ),
      );
    });

    testWidgets('stocktake-recount__all-1280', (tester) async {
      setRepo(T7F7StocktakeRepository(session: t7f7RecountSession()));
      final key = await pumpScreen(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/$kT7F6Session1Id/recount',
      );
      await tester.tap(find.textContaining('Tất cả').first);
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key),
        matchesGoldenFile(_goldenPath('stocktake-recount__all-1280')),
      );
    });

    testWidgets('stocktake-recount__surplus-then-loss-390', (tester) async {
      setRepo(
        T7F7StocktakeRepository(session: _surplusThenLossRecountSession()),
      );
      final key = await pumpScreen(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stocktakes/$kT7F6Session1Id/recount',
      );
      final input = find.byType(TextField).first;
      await tester.enterText(input, '9');
      await tester.pumpAndSettle();
      await expectLater(
        find.byKey(key),
        matchesGoldenFile(
          _goldenPath('stocktake-recount__surplus-then-loss-390'),
        ),
      );
    });

    testWidgets('stocktake-recount__confirm', (tester) async {
      setRepo(T7F7StocktakeRepository(session: t7f7RecountSession()));
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session1Id/recount',
        );
        final keep1 = size.width < 1024 ? 'Vẫn 10 lọ' : 'Vẫn 10';
        final keep2 = size.width < 1024 ? 'Vẫn 39 hộp' : 'Vẫn 39';
        await tester.tap(find.text(keep1));
        await tester.pump();
        await tester.tap(find.text(keep2));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(VButton, 'Ghi nhận điều chỉnh'));
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-recount__confirm-${size.width.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-recount__submit-error', (tester) async {
      final repo = T7F7StocktakeRepository(session: t7f7RecountSession())
        ..submitRecountError = const AppException(
          AppErrorCode.network,
          serverMessage: 'Mất kết nối mạng',
        );
      setRepo(repo);
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session1Id/recount',
        );
        final keep1 = size.width < 1024 ? 'Vẫn 10 lọ' : 'Vẫn 10';
        final keep2 = size.width < 1024 ? 'Vẫn 39 hộp' : 'Vẫn 39';
        await tester.tap(find.text(keep1));
        await tester.pump();
        await tester.tap(find.text(keep2));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(VButton, 'Ghi nhận điều chỉnh'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(VButton, 'Ghi nhận'));
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath(
              'stocktake-recount__submit-error-${size.width.toInt()}',
            ),
          ),
        );
      }
    });

    testWidgets('stocktake-recount__lock-lost', (tester) async {
      final repo = T7F7StocktakeRepository(session: t7f7RecountSession())
        ..submitRecountError = const AppException(
          InventoryErrorCode.stocktakeStateChanged,
        );
      setRepo(repo);
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        repo.session = t7f7RecountSession();
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session1Id/recount',
        );
        repo.session = t7f7CancelledSession();
        final keep1 = size.width < 1024 ? 'Vẫn 10 lọ' : 'Vẫn 10';
        final keep2 = size.width < 1024 ? 'Vẫn 39 hộp' : 'Vẫn 39';
        await tester.tap(find.text(keep1));
        await tester.pump();
        await tester.tap(find.text(keep2));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(VButton, 'Ghi nhận điều chỉnh'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(VButton, 'Ghi nhận'));
        await tester.pumpAndSettle();
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-recount__lock-lost-${size.width.toInt()}'),
          ),
        );
      }
    });
  });

  group('T7-F7 Golden — SCR-047 Kết quả', () {
    testWidgets('stocktake-result__adjusted', (tester) async {
      setRepo(
        T7F7StocktakeRepository(
          sessions: _listRowsWithS1Done(),
          session: t7f7AdjustedSession(),
        ),
      );
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session1Id/result',
          extra: const StocktakeFinished(),
        );
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-result__adjusted-${size.width.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-result__matched', (tester) async {
      setRepo(
        T7F7StocktakeRepository(
          sessions: _listRowsWithS1Done(),
          session: t7f7MatchedSession(),
        ),
      );
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session4Id/result',
          extra: const StocktakeFinished(),
        );
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-result__matched-${size.width.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-result__cancelled', (tester) async {
      setRepo(
        T7F7StocktakeRepository(
          sessions: _listRowsWithS1Done(),
          session: t7f7CancelledSession(),
        ),
      );
      for (final size in const [Size(390, 844), Size(1280, 800)]) {
        final key = await pumpScreen(
          tester,
          size: size,
          location: '/warehouse/stocktakes/$kT7F6Session5Id/result',
          extra: const StocktakeFinished(),
        );
        await expectLater(
          find.byKey(key),
          matchesGoldenFile(
            _goldenPath('stocktake-result__cancelled-${size.width.toInt()}'),
          ),
        );
      }
    });

    testWidgets('stocktake-result__from-list-1280', (tester) async {
      setRepo(
        T7F7StocktakeRepository(
          sessions: _listRowsWithS1Done(),
          session: t7f7AdjustedSession(),
        ),
      );
      final key = await pumpScreen(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/$kT7F6Session1Id/result',
      );
      await expectLater(
        find.byKey(key),
        matchesGoldenFile(_goldenPath('stocktake-result__from-list-1280')),
      );
    });

    testWidgets('stocktake-result__loading-1280', (tester) async {
      setRepo(_PendingStocktakeRepo());
      final key = await pumpScreen(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/$kT7F6Session1Id/result',
        settle: false,
      );
      await expectLater(
        find.byKey(key),
        matchesGoldenFile(_goldenPath('stocktake-result__loading-1280')),
      );
    });

    testWidgets('stocktake-result__error-1280', (tester) async {
      final repo = T7F7StocktakeRepository(
        sessions: _listRowsWithS1Done(),
        session: t7f7AdjustedSession(),
      )..getError = const AppException(AppErrorCode.network);
      setRepo(repo);
      final key = await pumpScreen(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stocktakes/$kT7F6Session1Id/result',
      );
      await expectLater(
        find.byKey(key),
        matchesGoldenFile(_goldenPath('stocktake-result__error-1280')),
      );
    });
  });
}
