import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/inventory/data/core/inventory_command_result.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/models/lot_date.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/stock/stock_repository.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:c45_design_system/design_system.dart';

import '../../support/inventory_router_harness.dart';
import '../../support/t7f6_samples.dart';

class _FlowStocktakeRepository extends Fake implements StocktakeRepository {
  final Map<String, StocktakeSession> _sessions = {};
  final Map<String, Map<String, num>> _bookBySession = {};
  int _seq = 1;
  bool throwLockLostOnSubmit = false;

  void seedSession(
    StocktakeSession session, {
    Map<String, num> bookQuantities = const {},
  }) {
    _sessions[session.id] = session;
    if (bookQuantities.isNotEmpty) {
      _bookBySession[session.id] = Map<String, num>.from(bookQuantities);
    }
  }

  @override
  Future<List<StocktakeListRow>> list() async {
    return _sessions.values
        .map((s) {
          final countedCount = s.status == StocktakeStatus.counting
              ? s.lines.where((l) => l.draftQty != null).length
              : s.lines.length;
          final varianceCount = s.lines.where((l) => l.needsRecount).length;
          return StocktakeListRow(
            id: s.id,
            code: s.code,
            scopeLabel: s.scopeLabel,
            counterName: s.counterName,
            status: s.status,
            openedAt: s.openedAt,
            lineCount: s.lines.length,
            countedCount: countedCount,
            varianceCount: varianceCount,
          );
        })
        .toList(growable: false);
  }

  @override
  Future<StocktakeFormOptions> formOptions() async => const StocktakeFormOptions(
    allCount: 2,
    products: [
      StocktakeProductOption(
        id: 'p-oxy',
        name: 'Oxytetracycline LA',
        code: 'SP-000147',
        uom: 'chai',
        lineCount: 1,
      ),
      StocktakeProductOption(
        id: 'p-ty',
        name: 'Tylosin 20%',
        code: 'SP-000122',
        uom: 'lọ',
        lineCount: 1,
      ),
    ],
    lots: [],
    members: [
      StocktakeMember(userId: 'u1', name: 'Nguyễn Văn An'),
    ],
    me: 'u1',
  );

  @override
  Future<OpenStocktakeResult> open({
    required String idempotencyKey,
    required StocktakeScopeKind kind,
    String? productId,
    String? lotId,
    required String counterUserId,
    required String reason,
  }) async {
    final id = 'st-${_seq++}';
    final code = 'KK-261112-0${_seq - 1}';
    const lines = [
      StocktakeLine(
        lineId: 'line-oxy',
        productId: 'p-oxy',
        productName: 'Oxytetracycline LA',
        productCode: 'SP-000147',
        isExpired: false,
        uom: 'chai',
        isUnexpected: false,
        needsRecount: false,
      ),
      StocktakeLine(
        lineId: 'line-ty',
        productId: 'p-ty',
        productName: 'Tylosin 20%',
        productCode: 'SP-000122',
        isExpired: false,
        uom: 'lọ',
        isUnexpected: false,
        needsRecount: false,
      ),
    ];
    _bookBySession[id] = {'line-oxy': 12, 'line-ty': 5};
    _sessions[id] = StocktakeSession(
      id: id,
      code: code,
      scopeKind: kind,
      scopeLabel: 'Toàn kho',
      counterName: 'Nguyễn Văn An',
      reason: reason,
      status: StocktakeStatus.counting,
      openedAt: DateTime(2026, 11, 12, 18, 30),
      lines: lines,
    );
    return OpenStocktakeResult(sessionId: id, code: code);
  }

  @override
  Future<StocktakeSession> get(String sessionId) async => _sessions[sessionId]!;

  @override
  Future<void> saveDraft({
    required String sessionId,
    required String lineId,
    num? quantity,
  }) async {
    final current = _sessions[sessionId];
    if (current == null) return;
    final updatedLines = current.lines
        .map(
          (l) => l.lineId == lineId
              ? StocktakeLine(
                  lineId: l.lineId,
                  productId: l.productId,
                  productName: l.productName,
                  productCode: l.productCode,
                  lotId: l.lotId,
                  lotCode: l.lotCode,
                  expiryDate: l.expiryDate,
                  isExpired: l.isExpired,
                  uom: l.uom,
                  isUnexpected: l.isUnexpected,
                  draftQty: quantity,
                  needsRecount: l.needsRecount,
                  lossReason: l.lossReason,
                  firstQty: l.firstQty,
                  recountQty: l.recountQty,
                  bookQty: l.bookQty,
                  variance: l.variance,
                  adjustQty: l.adjustQty,
                  adjustValueVnd: l.adjustValueVnd,
                )
              : l,
        )
        .toList(growable: false);
    _sessions[sessionId] = StocktakeSession(
      id: current.id,
      code: current.code,
      scopeKind: current.scopeKind,
      scopeLabel: current.scopeLabel,
      counterName: current.counterName,
      reason: current.reason,
      status: current.status,
      resultKind: current.resultKind,
      openedAt: current.openedAt,
      lines: updatedLines,
    );
  }

  @override
  Future<StocktakeSubmitResult> submitFirst({
    required String idempotencyKey,
    required String sessionId,
    required List<StocktakeCountInput> counts,
  }) async {
    if (throwLockLostOnSubmit) {
      final cur = _sessions[sessionId]!;
      _sessions[sessionId] = StocktakeSession(
        id: cur.id,
        code: cur.code,
        scopeKind: cur.scopeKind,
        scopeLabel: cur.scopeLabel,
        counterName: cur.counterName,
        reason: cur.reason,
        status: StocktakeStatus.cancelled,
        openedAt: cur.openedAt,
        lines: cur.lines,
      );
      throw const AppException(
        InventoryErrorCode.stocktakeStateChanged,
        serverMessage: 'Phiên đã bị người khác hủy',
      );
    }
    final current = _sessions[sessionId]!;
    final books = _bookBySession[sessionId]!;
    final countById = {for (final c in counts) c.lineId: c.quantity};
    final updatedLines = current.lines.map((l) {
      final firstQty = countById[l.lineId]!;
      final book = books[l.lineId]!;
      final variance = firstQty - book;
      return StocktakeLine(
        lineId: l.lineId,
        productId: l.productId,
        productName: l.productName,
        productCode: l.productCode,
        lotId: l.lotId,
        lotCode: l.lotCode,
        expiryDate: l.expiryDate,
        isExpired: l.isExpired,
        uom: l.uom,
        isUnexpected: l.isUnexpected,
        needsRecount: variance != 0,
        firstQty: firstQty,
        bookQty: book,
        variance: variance,
      );
    }).toList(growable: false);

    final hasVariance = updatedLines.any((l) => l.needsRecount);
    final nextStatus =
        hasVariance ? StocktakeStatus.recount : StocktakeStatus.completed;
    _sessions[sessionId] = StocktakeSession(
      id: current.id,
      code: current.code,
      scopeKind: current.scopeKind,
      scopeLabel: current.scopeLabel,
      counterName: current.counterName,
      reason: current.reason,
      status: nextStatus,
      resultKind: hasVariance ? null : StocktakeResultKind.matched,
      openedAt: current.openedAt,
      firstSubmittedAt: DateTime(2026, 11, 12, 19, 0),
      completedAt: hasVariance ? null : DateTime(2026, 11, 12, 19, 0),
      lines: updatedLines,
    );
    return StocktakeSubmitResult(
      status: nextStatus,
      resultKind: hasVariance ? null : StocktakeResultKind.matched,
    );
  }

  @override
  Future<StocktakeSubmitResult> submitRecount({
    required String idempotencyKey,
    required String sessionId,
    required List<StocktakeCountInput> counts,
  }) async {
    final current = _sessions[sessionId]!;
    final countById = {for (final c in counts) c.lineId: c};
    final stockChanges = <InventoryStockChange>[];
    final updatedLines = current.lines.map((l) {
      final input = countById[l.lineId];
      if (input == null) {
        return l;
      }
      final book = l.bookQty!;
      final delta = input.quantity - book;
      if (delta != 0) {
        stockChanges.add(
          InventoryStockChange(
            productId: l.productId,
            productName: l.productName,
            baseUom: l.uom,
            before: book,
            after: input.quantity,
          ),
        );
      }
      return StocktakeLine(
        lineId: l.lineId,
        productId: l.productId,
        productName: l.productName,
        productCode: l.productCode,
        lotId: l.lotId,
        lotCode: l.lotCode,
        expiryDate: l.expiryDate,
        isExpired: l.isExpired,
        uom: l.uom,
        isUnexpected: l.isUnexpected,
        needsRecount: l.needsRecount,
        lossReason: delta < 0
            ? (input.lossReason ?? StocktakeLossReason.loss)
            : null,
        firstQty: l.firstQty,
        recountQty: input.quantity,
        bookQty: book,
        variance: delta,
        adjustQty: delta,
      );
    }).toList(growable: false);

    final adjusted = stockChanges.isNotEmpty;
    final resultKind = adjusted
        ? StocktakeResultKind.adjusted
        : StocktakeResultKind.matched;
    _sessions[sessionId] = StocktakeSession(
      id: current.id,
      code: current.code,
      scopeKind: current.scopeKind,
      scopeLabel: current.scopeLabel,
      counterName: current.counterName,
      reason: current.reason,
      status: StocktakeStatus.completed,
      resultKind: resultKind,
      openedAt: current.openedAt,
      firstSubmittedAt: current.firstSubmittedAt,
      completedAt: DateTime(2026, 11, 12, 20, 10),
      completedByName: 'Chủ cửa hàng',
      adjustmentValueVnd: adjusted ? -110000 : null,
      stockChanges: stockChanges,
      lines: updatedLines,
    );
    return StocktakeSubmitResult(
      status: StocktakeStatus.completed,
      resultKind: resultKind,
    );
  }

  @override
  Future<StocktakeStatus> cancel({
    required String idempotencyKey,
    required String sessionId,
    required String reason,
  }) async {
    final current = _sessions[sessionId]!;
    _sessions[sessionId] = StocktakeSession(
      id: current.id,
      code: current.code,
      scopeKind: current.scopeKind,
      scopeLabel: current.scopeLabel,
      counterName: current.counterName,
      reason: current.reason,
      status: StocktakeStatus.cancelled,
      openedAt: current.openedAt,
      completedAt: DateTime(2026, 11, 12, 20, 10),
      completedByName: 'Chủ cửa hàng',
      cancelReason: reason,
      lines: current.lines,
    );
    return StocktakeStatus.cancelled;
  }
}

void main() {
  late _FlowStocktakeRepository repo;

  setUp(() async {
    await setUpInventoryRouterTest();
    repo = _FlowStocktakeRepository();
    if (getIt.isRegistered<StocktakeRepository>()) {
      getIt.unregister<StocktakeRepository>();
    }
    getIt.registerSingleton<StocktakeRepository>(repo);
  });

  tearDown(tearDownInventoryRouterTest);

  Future<void> openCountingSession(
    WidgetTester tester,
    Size size, {
    bool narrow = false,
  }) async {
    final hubRepo = _FlowHubRepository(repo);
    getIt.unregister<WarehouseHubRepository>();
    getIt.registerSingleton<WarehouseHubRepository>(hubRepo);

    await pumpInventoryApp(
      tester,
      size: size,
      location: '/warehouse/stocktakes',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tạo phiên kiểm kê'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(
        VButton,
        narrow ? 'Mở phiên · 2 mặt hàng' : 'Mở phiên kiểm kê',
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(VButton, 'Mở phiên'));
    await tester.pumpAndSettle();
  }

  Future<void> enterCountsAndSubmit(
    WidgetTester tester, {
    required String qty1,
    required String qty2,
  }) async {
    final inputs = find.byWidgetPredicate(
      (w) =>
          w is TextField &&
          w.keyboardType ==
              const TextInputType.numberWithOptions(decimal: true),
    );
    await tester.enterText(inputs.at(0), qty1);
    await tester.pump();
    await tester.enterText(inputs.at(1), qty2);
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.widgetWithText(VButton, 'Nộp kết quả đếm'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(VButton, 'Nộp kết quả'));
    await tester.pumpAndSettle();
  }

  testWidgets('flow_count_to_recount_wide', (tester) async {
    await openCountingSession(tester, const Size(1280, 800));
    expect(find.text('Đếm mù · KK-261112-01'), findsOneWidget);

    await enterCountsAndSubmit(tester, qty1: '10', qty2: '5');

    expect(
      appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/stocktakes/st-1/recount',
    );
    expect(find.text('Đếm lại · KK-261112-01'), findsOneWidget);
    expect(find.text('Đếm lại'), findsAtLeastNWidgets(1));
  });

  testWidgets('flow_record_wide_lands_on_tab_dialog', (tester) async {
    await openCountingSession(tester, const Size(1280, 800));
    await enterCountsAndSubmit(tester, qty1: '10', qty2: '5');

    await tester.tap(find.text('Vẫn 10'));
    await tester.pump();

    await tester.tap(find.widgetWithText(VButton, 'Ghi nhận điều chỉnh'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(VButton, 'Ghi nhận'));
    await tester.pumpAndSettle();

    expect(
      appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/stocktakes/st-1/result',
    );
    expect(
      find.text('Đã ghi nhận kiểm kê KK-261112-01 · tồn kho đã điều chỉnh'),
      findsOneWidget,
    );
    expect(find.text('Phiên '), findsOneWidget);

    await tester.tap(find.widgetWithText(VButton, 'Đóng'));
    await tester.pumpAndSettle();

    expect(
      appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/stocktakes',
    );
    expect(find.text('Đã xong'), findsAtLeastNWidgets(1));
    expect(find.textContaining('KK-261112-01'), findsOneWidget);
    final tabFinder = find.byKey(const Key('warehouse_tab_stocktakes'));
    expect(find.descendant(of: tabFinder, matching: find.text('1')), findsNothing);
  });

  testWidgets('flow_cancel_wide_warning_toast', (tester) async {
    await openCountingSession(tester, const Size(1280, 800));

    await tester.tap(find.text('Hủy phiên'));
    await tester.pumpAndSettle();
    final reasonField = find.byType(TextField).last;
    await tester.enterText(reasonField, 'Kiểm kê nhầm');
    await tester.pump();
    await tester.tap(find.widgetWithText(VButton, 'Hủy phiên'));
    await tester.pumpAndSettle();

    expect(
      appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/stocktakes/st-1/result',
    );
    expect(
      find.text('Đã hủy phiên KK-261112-01 · không tạo điều chỉnh'),
      findsOneWidget,
    );
    expect(
      find.text('Phiên đã hủy, không tạo điều chỉnh.'),
      findsOneWidget,
    );
  });

  testWidgets('result_from_list_no_toast', (tester) async {
    final hubRepo = _FlowHubRepository(repo);
    getIt.unregister<WarehouseHubRepository>();
    getIt.registerSingleton<WarehouseHubRepository>(hubRepo);
    repo.seedSession(
      StocktakeSession(
        id: 'st-done',
        code: 'KK-261112-88',
        scopeKind: StocktakeScopeKind.all,
        scopeLabel: 'Toàn kho',
        counterName: 'Nguyễn Văn An',
        reason: 'Kiểm kê định kỳ',
        status: StocktakeStatus.completed,
        resultKind: StocktakeResultKind.matched,
        openedAt: DateTime(2026, 11, 12, 18, 30),
        completedAt: DateTime(2026, 11, 12, 19, 0),
        completedByName: 'Chủ cửa hàng',
        lines: const [
          StocktakeLine(
            lineId: 'l1',
            productId: 'p1',
            productName: 'Oxytetracycline LA',
            productCode: 'SP-000147',
            isExpired: false,
            uom: 'chai',
            isUnexpected: false,
            needsRecount: false,
            bookQty: 12,
            firstQty: 12,
            variance: 0,
          ),
        ],
      ),
    );

    await pumpInventoryApp(
      tester,
      size: const Size(1280, 800),
      location: '/warehouse/stocktakes',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Xem kết quả'));
    await tester.pumpAndSettle();

    expect(
      appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/stocktakes/st-done/result',
    );
    expect(find.text('Kết quả thực tế khớp số sổ.'), findsOneWidget);
    expect(find.textContaining('Đã ghi nhận kiểm kê'), findsNothing);
    expect(find.textContaining('Đã hủy phiên'), findsNothing);
  });

  testWidgets('flow_count_matched_direct_result', (tester) async {
    await openCountingSession(tester, const Size(1280, 800));
    await enterCountsAndSubmit(tester, qty1: '12', qty2: '5');

    expect(
      appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/stocktakes/st-1/result',
    );
    expect(find.text('Kết quả thực tế khớp số sổ.'), findsOneWidget);
  });

  testWidgets('flow_narrow_count_recount_result', (tester) async {
    await openCountingSession(tester, const Size(390, 844), narrow: true);
    expect(find.text('Đếm mù'), findsOneWidget);

    await enterCountsAndSubmit(tester, qty1: '10', qty2: '5');

    expect(
      appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/stocktakes/st-1/recount',
    );
    expect(find.text('Chênh lệch và đếm lại'), findsOneWidget);

    await tester.tap(find.text('Vẫn 10 chai'));
    await tester.pump();

    await tester.tap(find.widgetWithText(VButton, 'Ghi nhận điều chỉnh'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(VButton, 'Ghi nhận'));
    await tester.pumpAndSettle();

    expect(
      appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/stocktakes/st-1/result',
    );
    expect(find.text('Đã hoàn tất kiểm kê'), findsOneWidget);

    final backToListBtn = find.widgetWithText(VButton, 'Về kiểm kê');
    await tester.ensureVisible(backToListBtn);
    await tester.tap(backToListBtn);
    await tester.pumpAndSettle();

    expect(
      appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/stocktakes',
    );
    expect(find.textContaining('KK-261112-01'), findsOneWidget);
  });

  testWidgets('flow_lock_lost_back', (tester) async {
    await openCountingSession(tester, const Size(1280, 800));
    repo.throwLockLostOnSubmit = true;

    await enterCountsAndSubmit(tester, qty1: '10', qty2: '5');

    expect(find.widgetWithText(VButton, 'Về kiểm kê'), findsOneWidget);
    await tester.tap(find.widgetWithText(VButton, 'Về kiểm kê'));
    await tester.pumpAndSettle();

    expect(
      appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/stocktakes',
    );
  });

  testWidgets(
    'deep_link_wrong_step redirects /count to /recount when session status is RECOUNT',
    (tester) async {
      repo.seedSession(
        StocktakeSession(
          id: 's1',
          code: 'KK-261112-99',
          scopeKind: StocktakeScopeKind.all,
          scopeLabel: 'Toàn kho',
          counterName: 'Nguyễn Văn An',
          reason: 'Kiểm kê định kỳ',
          status: StocktakeStatus.recount,
          openedAt: DateTime(2026, 11, 12, 18, 30),
          lines: const [
            StocktakeLine(
              lineId: 'l1',
              productId: 'p1',
              productName: 'Oxytetracycline LA',
              productCode: 'SP-000147',
              isExpired: false,
              uom: 'chai',
              isUnexpected: false,
              needsRecount: true,
              bookQty: 12,
              firstQty: 10,
              variance: -2,
            ),
          ],
        ),
      );

      await pumpInventoryApp(tester, location: '/warehouse/stocktakes/s1/count');

      expect(find.text('Chênh lệch và đếm lại'), findsOneWidget);
      expect(find.text('Thiếu 2 chai'), findsOneWidget);
    },
  );

  testWidgets('flow_tab_create_count_wide', (tester) async {
    final hubRepo = _FlowHubRepository(repo);
    getIt.unregister<WarehouseHubRepository>();
    getIt.registerSingleton<WarehouseHubRepository>(hubRepo);

    await pumpInventoryApp(
      tester,
      size: const Size(1280, 800),
      location: '/warehouse/stocktakes',
    );
    await tester.pumpAndSettle();

    final tabFinder = find.byKey(const Key('warehouse_tab_stocktakes'));
    expect(find.descendant(of: tabFinder, matching: find.text('1')), findsNothing);

    await tester.tap(find.text('Tạo phiên kiểm kê'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(VButton, 'Mở phiên kiểm kê'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(VButton, 'Mở phiên'));
    await tester.pumpAndSettle();

    expect(
      appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/stocktakes/st-1/count',
    );

    await tester.tap(find.text('Kho · Kiểm kê'));
    await tester.pumpAndSettle();
    expect(
      appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/stocktakes',
    );
    expect(
      find.descendant(of: tabFinder, matching: find.text('1')),
      findsOneWidget,
    );
  });

  testWidgets('flow_hub_create_narrow', (tester) async {
    await pumpInventoryApp(
      tester,
      size: const Size(390, 844),
      location: '/warehouse',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('hub_tile_stocktakes')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tạo phiên kiểm kê'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();

    expect(
      appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/stocktakes',
    );
  });

  testWidgets('from_stock_detail_wide_cancel_returns_dialog', (tester) async {
    getIt.unregister<StockRepository>();
    getIt.registerSingleton<StockRepository>(_FlowTylosinStockRepo());
    getIt.unregister<StocktakeRepository>();
    getIt.registerSingleton<StocktakeRepository>(FakeStocktakeRepository());

    await pumpInventoryApp(
      tester,
      size: const Size(1280, 800),
      location: '/warehouse/stock',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('stock_row_$kT7F6ProdTylosin')));
    await tester.pumpAndSettle();
    expect(find.text('Điều chỉnh lô hết hạn'), findsOneWidget);

    await tester.tap(find.text('Điều chỉnh lô hết hạn'));
    await tester.pumpAndSettle();

    expect(find.text('Tạo phiên kiểm kê'), findsOneWidget);
    expect(
      find.text('Hết hạn 31/10/2026 · mở từ Chi tiết tồn · 1 mặt hàng'),
      findsOneWidget,
    );
    expect(find.text('Điều chỉnh lô hết hạn'), findsNothing);

    await tester.tap(find.text('Huỷ'));
    await tester.pumpAndSettle();
    expect(find.text('Điều chỉnh lô hết hạn'), findsOneWidget);

    await tester.tap(find.text('Điều chỉnh lô hết hạn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kho · Kiểm kê'));
    await tester.pumpAndSettle();
    expect(
      appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/stocktakes',
    );
  });

  testWidgets('from_stock_detail_narrow', (tester) async {
    getIt.unregister<StockRepository>();
    getIt.registerSingleton<StockRepository>(_FlowTylosinStockRepo());
    getIt.unregister<StocktakeRepository>();
    getIt.registerSingleton<StocktakeRepository>(FakeStocktakeRepository());

    await pumpInventoryApp(
      tester,
      size: const Size(390, 844),
      location: '/warehouse/stock/$kT7F6ProdTylosin',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Điều chỉnh lô hết hạn'));
    await tester.pumpAndSettle();
    expect(find.text('Tạo phiên kiểm kê'), findsOneWidget);

    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();
    expect(
      appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
      '/warehouse/stock/$kT7F6ProdTylosin',
    );
  });
}

class _FlowHubRepository extends Fake implements WarehouseHubRepository {
  _FlowHubRepository(this.stocktakeRepo);

  final _FlowStocktakeRepository stocktakeRepo;
  WarehouseHubSummary? _last;

  @override
  WarehouseHubSummary? get lastSummary => _last;

  @override
  Future<WarehouseHubSummary> getSummary() async {
    final openCount = stocktakeRepo._sessions.values
        .where(
          (s) =>
              s.status == StocktakeStatus.counting ||
              s.status == StocktakeStatus.recount,
        )
        .length;
    final summary = WarehouseHubSummary(
      activated: true,
      warehouseName: 'Kho chính',
      productCount: 8,
      openStocktakes: openCount,
    );
    _last = summary;
    return summary;
  }
}

class _FlowTylosinStockRepo extends Fake implements StockRepository {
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

