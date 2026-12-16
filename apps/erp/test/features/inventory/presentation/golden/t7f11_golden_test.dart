import 'dart:async';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/data/reports/reports_repository.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/reports/movement_detail_page.dart';
import 'package:erp/features/inventory/presentation/reports/report_period_sheet_narrow.dart';
import 'package:erp/features/inventory/presentation/reports/stock_card_page.dart';
import 'package:erp/features/inventory/presentation/reports/stock_report_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../support/inventory_test_surface.dart';
import '../../support/t7f8_test_fonts.dart';

const _phone = Size(390, 844);
const _web = Size(1280, 800);
const _web1024 = Size(1024, 800);

final _today = DateTime(2026, 12, 1);
final _asOf = DateTime(2026, 12, 1, 9, 41);

String _goldenPath(String name) {
  final root = Directory.current.path.endsWith('apps/erp')
      ? Directory.current.parent.parent.path
      : Directory.current.path;
  return '$root/apps/erp/test/goldens/T7/T7-F11/flutter-$name.png';
}

// ---------------------------------------------------------------------------
// Prototype sample data (report.js:95-112, 176-187, 267-272; code / available / cost.ledger = data.js:65-92)
// ---------------------------------------------------------------------------

List<StockReportRow> _reportRows({required bool lastMonth}) {
  // [id, name, code, uom, novOpen, novIn, novOut, novVal, decIn, decOut, avail, decVal]
  const raw = [
    ('nob', 'Nobivac DHPPi', 'SP-000184', 'hộp', 85, 31, 31, 15725000, 35, 0, 120, 22200000),
    ('amx', 'Amox 500', 'SP-000066', 'hộp', 50, 24, 33, 3915500, 0, 0, 41, 3915500),
    ('enro', 'Enrofloxacin 10%', 'SP-000091', 'chai', 6, 0, 6, 0, 0, 0, 0, 0),
    ('tylo', 'Tylosin 20%', 'SP-000122', 'lọ', 11, 0, 0, 814000, 3, 0, 3, 1029000),
    ('oxy', 'Oxytetracycline LA', 'SP-000147', 'chai', 0, 31, 20, 528000, 0, 0, 11, 528000),
    ('fro', 'Frontline Plus chó 10–20kg', 'SP-000203', 'tuýp', 18, 24, 6, 4662000, 0, 0, 36, 4662000),
    ('rc', 'Royal Canin Mini Adult 2kg', 'SP-000031', 'gói', 25, 0, 14, 3740000, 9, 2, 18, 6120000),
    ('wk', 'Pate Whiskas cá ngừ 85g', 'SP-000045', 'lon', 0, 96, 0, 1401600, 0, 0, 96, 1401600),
  ];
  return [
    for (final r in raw)
      if (lastMonth)
        StockReportRow(
          productId: r.$1,
          name: r.$2,
          code: r.$3,
          uom: r.$4,
          openingQty: r.$5,
          inQty: r.$6,
          outQty: r.$7,
          closingQty: r.$5 + r.$6 - r.$7,
          available: null,
          closingValue: r.$8,
        )
      else
        StockReportRow(
          productId: r.$1,
          name: r.$2,
          code: r.$3,
          uom: r.$4,
          openingQty: r.$5 + r.$6 - r.$7,
          inQty: r.$9,
          outQty: r.$10,
          closingQty: r.$5 + r.$6 - r.$7 + r.$9 - r.$10,
          available: r.$11,
          closingValue: r.$12,
        ),
  ];
}

StockReport _stockReport({required bool lastMonth, bool empty = false}) {
  final rows = empty ? const <StockReportRow>[] : _reportRows(lastMonth: lastMonth);
  final total = rows.fold<int>(0, (s, r) => s + (r.closingValue ?? 0));
  return StockReport(
    from: lastMonth ? DateTime(2026, 11, 1) : DateTime(2026, 12, 1),
    to: lastMonth ? DateTime(2026, 11, 30) : DateTime(2026, 12, 1),
    asOf: _asOf,
    showAvailable: !lastMonth,
    financialMasked: false,
    totalClosingValue: total,
    rows: rows,
  );
}

const _bao = 'Lê Quốc Bảo';
const _ha = 'Phạm Thu Hà';

StockCard _stockCard(String state) {
  if (state == 'no-lot') {
    return StockCard(
      product: const StockCardProduct(
        productId: 'amx',
        name: 'Amox 500',
        code: 'SP-000066',
        uom: 'hộp',
        isLotTracked: false,
      ),
      from: DateTime(2026, 11, 1),
      to: DateTime(2026, 11, 30),
      asOf: _asOf,
      financialMasked: false,
      lots: const [],
      summary: const StockCardSummary(
        openingQty: 50,
        inQty: 24,
        outQty: 33,
        closingQty: 41,
      ),
      closingValue: 3915500,
      rows: [
        StockCardLine(
          movementId: 'm1',
          businessDate: DateTime(2026, 11, 5),
          recordedAt: DateTime(2026, 11, 5, 9, 0),
          movementKind: 'SALE',
          intentType: 'SALES_ORDER',
          docCode: 'DH-261105-0018',
          quantityDelta: -12,
          balanceAfter: 38,
          actorName: _bao,
        ),
        StockCardLine(
          movementId: 'm2',
          businessDate: DateTime(2026, 11, 14),
          recordedAt: DateTime(2026, 11, 14, 11, 0),
          movementKind: 'SALE',
          intentType: 'SALES_ORDER',
          docCode: 'DH-261114-0026',
          quantityDelta: -9,
          balanceAfter: 29,
          actorName: _bao,
        ),
        StockCardLine(
          movementId: 'm3',
          businessDate: DateTime(2026, 11, 21),
          recordedAt: DateTime(2026, 11, 21, 17, 48),
          movementKind: 'SALE',
          intentType: 'SALES_ORDER',
          docCode: 'DH-261121-0040',
          quantityDelta: -9,
          balanceAfter: 20,
          actorName: _ha,
        ),
        StockCardLine(
          movementId: 'm4',
          businessDate: DateTime(2026, 11, 24),
          recordedAt: DateTime(2026, 11, 24, 10, 0),
          movementKind: 'RECEIPT',
          intentType: 'GOODS_RECEIPT',
          docCode: 'PN-261124-01',
          quantityDelta: 24,
          balanceAfter: 44,
          actorName: _bao,
        ),
        StockCardLine(
          movementId: 'm5',
          businessDate: DateTime(2026, 11, 30),
          recordedAt: DateTime(2026, 11, 30, 14, 0),
          movementKind: 'SALE',
          intentType: 'SALES_ORDER',
          docCode: 'DH-261130-0058',
          quantityDelta: -3,
          balanceAfter: 41,
          actorName: _bao,
        ),
      ],
    );
  }
  if (state == 'tylo') {
    return StockCard(
      product: const StockCardProduct(
        productId: 'tylo',
        name: 'Tylosin 20%',
        code: 'SP-000122',
        uom: 'lọ',
        isLotTracked: true,
      ),
      from: DateTime(2026, 11, 1),
      to: DateTime(2026, 12, 1),
      asOf: _asOf,
      financialMasked: false,
      lots: const [
        StockCardLot(lotId: 'ty1', lotCode: 'TY2408', closingQty: 0),
      ],
      summary: const StockCardSummary(
        openingQty: 11,
        inQty: 0,
        outQty: 11,
        closingQty: 0,
      ),
      closingValue: 0,
      rows: [
        StockCardLine(
          movementId: 'm-count',
          businessDate: DateTime(2026, 12, 1),
          recordedAt: DateTime(2026, 12, 1, 8, 30),
          movementKind: 'COUNT_LOSS',
          reason: 'EXPIRED',
          intentType: 'STOCKTAKE',
          docCode: 'KK-261201-02',
          lotCode: 'TY2408',
          quantityDelta: -11,
          balanceAfter: 0,
          actorName: _bao,
        ),
      ],
    );
  }
  final filtered = state == 'lot-filter';
  final empty = state == 'empty';
  return StockCard(
    product: const StockCardProduct(
      productId: 'nob',
      name: 'Nobivac DHPPi',
      code: 'SP-000184',
      uom: 'hộp',
      isLotTracked: true,
    ),
    from: DateTime(2026, 11, 1),
    to: DateTime(2026, 11, 30),
    asOf: _asOf,
    financialMasked: false,
    lots: const [
      StockCardLot(lotId: 'DH2509', lotCode: 'DH2509', closingQty: 50),
      StockCardLot(lotId: 'DH2507', lotCode: 'DH2507', closingQty: 35),
    ],
    summary: StockCardSummary(
      openingQty: filtered ? 5 : 85,
      inQty: empty ? 0 : (filtered ? 30 : 31),
      outQty: (empty || filtered) ? 0 : 31,
      closingQty: filtered ? 35 : 85,
    ),
    closingValue: filtered ? null : 15725000,
    rows: empty
        ? const []
        : filtered
            ? [
                StockCardLine(
                  movementId: 'm-rcp',
                  businessDate: DateTime(2026, 11, 28),
                  recordedAt: DateTime(2026, 11, 28, 10, 5),
                  movementKind: 'RECEIPT',
                  intentType: 'GOODS_RECEIPT',
                  docCode: 'PN-261128-02',
                  lotCode: 'DH2507',
                  quantityDelta: 30,
                  balanceAfter: 35,
                  actorName: _ha,
                ),
              ]
            : [
                StockCardLine(
                  movementId: 'm1',
                  businessDate: DateTime(2026, 11, 3),
                  recordedAt: DateTime(2026, 11, 3, 9, 0),
                  movementKind: 'SALE',
                  intentType: 'SALES_ORDER',
                  docCode: 'DH-261103-0012',
                  lotCode: 'DH2509',
                  quantityDelta: -6,
                  balanceAfter: 79,
                  actorName: _bao,
                ),
                StockCardLine(
                  movementId: 'm2',
                  businessDate: DateTime(2026, 11, 12),
                  recordedAt: DateTime(2026, 11, 12, 10, 0),
                  movementKind: 'SALE',
                  intentType: 'SALES_ORDER',
                  docCode: 'DH-261112-0031',
                  lotCode: 'DH2509',
                  quantityDelta: -10,
                  balanceAfter: 69,
                  actorName: _bao,
                ),
                StockCardLine(
                  movementId: 'm3',
                  businessDate: DateTime(2026, 11, 15),
                  recordedAt: DateTime(2026, 11, 15, 11, 0),
                  movementKind: 'COUNT_LOSS',
                  intentType: 'STOCKTAKE',
                  docCode: 'KK-261115-01',
                  lotCode: 'DH2509',
                  quantityDelta: -2,
                  balanceAfter: 67,
                  actorName: _ha,
                ),
                StockCardLine(
                  movementId: 'm4',
                  businessDate: DateTime(2026, 11, 22),
                  recordedAt: DateTime(2026, 11, 22, 14, 0),
                  movementKind: 'RETURN_IN',
                  intentType: 'RETURN_EXCHANGE',
                  docCode: 'TH-261122-0003',
                  lotCode: 'DH2509',
                  quantityDelta: 1,
                  balanceAfter: 68,
                  actorName: _bao,
                ),
                StockCardLine(
                  movementId: 'm-sale',
                  businessDate: DateTime(2026, 11, 25),
                  recordedAt: DateTime(2026, 11, 25, 15, 22),
                  movementKind: 'SALE',
                  intentType: 'SALES_ORDER',
                  docCode: 'DH-261125-0047',
                  lotCode: 'DH2509',
                  quantityDelta: -13,
                  balanceAfter: 55,
                  actorName: _bao,
                ),
                StockCardLine(
                  movementId: 'm-rcp',
                  businessDate: DateTime(2026, 11, 28),
                  recordedAt: DateTime(2026, 11, 28, 10, 5),
                  movementKind: 'RECEIPT',
                  intentType: 'GOODS_RECEIPT',
                  docCode: 'PN-261128-02',
                  lotCode: 'DH2507',
                  quantityDelta: 30,
                  balanceAfter: 85,
                  actorName: _ha,
                ),
              ],
  );
}

MovementDetail _movement(String state) {
  switch (state) {
    case 'receipt':
      return MovementDetail(
        movementId: 'm-rcp',
        product: const StockCardProduct(
          productId: 'nob',
          name: 'Nobivac DHPPi',
          code: 'SP-000184',
          uom: 'hộp',
          isLotTracked: true,
        ),
        lotCode: 'DH2507',
        movementKind: 'RECEIPT',
        intentType: 'GOODS_RECEIPT',
        quantityDelta: 30,
        beforeQty: 55,
        afterQty: 85,
        businessDate: DateTime(2026, 11, 28),
        recordedAt: DateTime(2026, 11, 28, 10, 5),
        actorName: _ha,
        valueAmount: 30 * 188000,
        source: const MovementSource(
          kind: 'RECEIPT',
          docCode: 'PN-261128-02',
          receiptId: 'r1',
        ),
      );
    case 'count':
      return MovementDetail(
        movementId: 'm-count',
        product: const StockCardProduct(
          productId: 'tylo',
          name: 'Tylosin 20%',
          code: 'SP-000122',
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
        actorName: _bao,
        valueAmount: -11 * 74000,
        source: const MovementSource(
          kind: 'STOCKTAKE',
          docCode: 'KK-261201-02',
          stocktakeSessionId: 's1',
        ),
      );
    case 'no-lot':
      return MovementDetail(
        movementId: 'm3',
        product: const StockCardProduct(
          productId: 'amx',
          name: 'Amox 500',
          code: 'SP-000066',
          uom: 'hộp',
          isLotTracked: false,
        ),
        movementKind: 'SALE',
        intentType: 'SALES_ORDER',
        quantityDelta: -9,
        beforeQty: 39,
        afterQty: 30,
        businessDate: DateTime(2026, 11, 21),
        recordedAt: DateTime(2026, 11, 21, 17, 48),
        actorName: _ha,
        valueAmount: -9 * 95500,
        source: const MovementSource(
          kind: 'ORDER',
          docCode: 'DH-261121-0040',
          orderId: 'o1',
        ),
      );
    default:
      return MovementDetail(
        movementId: 'm-sale',
        product: const StockCardProduct(
          productId: 'nob',
          name: 'Nobivac DHPPi',
          code: 'SP-000184',
          uom: 'hộp',
          isLotTracked: true,
        ),
        lotCode: 'DH2509',
        movementKind: 'SALE',
        intentType: 'SALES_ORDER',
        quantityDelta: -13,
        beforeQty: 68,
        afterQty: 55,
        businessDate: DateTime(2026, 11, 25),
        recordedAt: DateTime(2026, 11, 25, 15, 22),
        actorName: _bao,
        valueAmount: -13 * 184000,
        source: const MovementSource(
          kind: 'ORDER',
          docCode: 'DH-261125-0047',
          orderId: 'o1',
        ),
      );
  }
}

class _FakeHubRepo implements WarehouseHubRepository {
  static final _summary = WarehouseHubSummary(
    activated: true,
    productCount: 8,
    warehouseName: 'Kho chính',
    asOf: _asOf,
  );

  @override
  WarehouseHubSummary? get lastSummary => _summary;

  @override
  Future<WarehouseHubSummary> getSummary() async => _summary;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRepo implements ReportsRepository {
  _FakeRepo({
    this.stockReportFn,
    this.stockCardFn,
    this.movementFn,
  });

  final Future<StockReport> Function(ReportPeriod p, String? search)? stockReportFn;
  final Future<StockCard> Function(String id, ReportPeriod p, String? lotId)? stockCardFn;
  final Future<MovementDetail> Function(String id)? movementFn;

  @override
  Future<StockReport> stockReport(ReportPeriod p, {String? search}) async {
    if (stockReportFn != null) return stockReportFn!(p, search);
    return _stockReport(lastMonth: p == ReportPeriod.lastMonth(_today));
  }

  @override
  Future<StockCard> stockCard(
    String productId,
    ReportPeriod p, {
    String? lotId,
  }) async {
    if (stockCardFn != null) return stockCardFn!(productId, p, lotId);
    return _stockCard(lotId != null ? 'lot-filter' : 'lots');
  }

  @override
  Future<MovementDetail> movementDetail(String movementId) async {
    if (movementFn != null) return movementFn!(movementId);
    return _movement('sale');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() async {
    await loadT7F8Fonts();
  });

  setUp(() async {
    await GetIt.I.reset();
    GetIt.I.registerSingleton<WarehouseHubRepository>(_FakeHubRepo());
  });

  tearDown(() async {
    await GetIt.I.reset();
  });

  Future<void> snap(WidgetTester tester, String name) async {
    try {
      await expectLater(
        find.byKey(const Key('golden_root')),
        matchesGoldenFile(_goldenPath(name)),
      );
    } finally {
      debugDisableShadows = true;
    }
  }

  Future<void> pump(
    WidgetTester tester,
    Size size,
    _FakeRepo repo,
    Widget child, {
    bool settle = true,
  }) async {
    debugDisableShadows = false;
    useInventoryTestSurface(size);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('golden_root'),
        child: RepositoryProvider<ReportsRepository>.value(
          value: repo,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: VTheme.lightTheme,
            home: child,
          ),
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> pumpMovementDialogWeb(
    WidgetTester tester,
    String state,
  ) async {
    final bgState = state == 'no-lot'
        ? 'no-lot'
        : state == 'count'
            ? 'tylo'
            : 'lots';
    final highlightId = state == 'receipt'
        ? 'm-rcp'
        : state == 'count'
            ? 'm-count'
            : state == 'no-lot'
                ? 'm3'
                : 'm-sale';
    final repo = _FakeRepo(
      stockCardFn: (_, _, _) async => _stockCard(bgState),
      movementFn: (_) async {
        if (state == 'loading') {
          await Completer<void>().future;
        }
        if (state == 'error') {
          throw const AppException('NET', serverMessage: 'Lỗi mạng');
        }
        return _movement(state);
      },
    );
    await pump(
      tester,
      _web,
      repo,
      Stack(
        children: [
          StockCardPage(
            productId: bgState == 'no-lot' ? 'amx' : (bgState == 'tylo' ? 'tylo' : 'nob'),
            initialPeriod: ReportPeriod.lastMonth(_today),
            initialHighlightedMovementId: highlightId,
            clock: () => _today,
          ),
          Positioned.fill(
            child: ColoredBox(
              color: const Color(0x520E1116),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 72, 16, 16),
                child: Center(
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: Container(
                      width: 640,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: kInventoryDialogShadow,
                      ),
                      child: InventorySubrouteScope(
                        isDialog: true,
                        maxWidth: 640,
                        child: MovementDetailPage(
                          movementId: highlightId,
                          onBack: () {},
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      settle: state != 'loading',
    );
  }

  // ==================== STOCK REPORT (9 cases × 2 + extras) ====================
  for (final size in [_phone, _web]) {
    final w = size.width.toInt();

    testWidgets('stock-report__this-month-$w', (tester) async {
      await pump(
        tester,
        size,
        _FakeRepo(),
        StockReportPage(clock: () => _today),
      );
      await snap(tester, 'stock-report__this-month-$w');
    });

    testWidgets('stock-report__last-month-$w', (tester) async {
      await pump(
        tester,
        size,
        _FakeRepo(),
        StockReportPage(
          initialPeriod: ReportPeriod.lastMonth(_today),
          clock: () => _today,
        ),
      );
      await snap(tester, 'stock-report__last-month-$w');
    });

    testWidgets('stock-report__search-empty-$w', (tester) async {
      await pump(
        tester,
        size,
        _FakeRepo(
          stockReportFn: (p, s) async => _stockReport(
            lastMonth: false,
            empty: s?.isNotEmpty ?? false,
          ),
        ),
        StockReportPage(clock: () => _today),
      );
      await tester.enterText(find.byType(TextField), 'Bravecto');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      await snap(tester, 'stock-report__search-empty-$w');
    });

    testWidgets('stock-report__empty-$w', (tester) async {
      await pump(
        tester,
        size,
        _FakeRepo(
          stockReportFn: (p, s) async => _stockReport(lastMonth: false, empty: true),
        ),
        StockReportPage(clock: () => _today),
      );
      await snap(tester, 'stock-report__empty-$w');
    });

    testWidgets('stock-report__loading-$w', (tester) async {
      await pump(
        tester,
        size,
        _FakeRepo(stockReportFn: (_, _) => Completer<StockReport>().future),
        StockReportPage(clock: () => _today),
        settle: false,
      );
      await snap(tester, 'stock-report__loading-$w');
    });

    testWidgets('stock-report__error-$w', (tester) async {
      await pump(
        tester,
        size,
        _FakeRepo(
          stockReportFn: (_, _) async =>
              throw const AppException('NET', serverMessage: 'Lỗi mạng'),
        ),
        StockReportPage(clock: () => _today),
      );
      await snap(tester, 'stock-report__error-$w');
    });
  }

  // Period pickers
  testWidgets('stock-report__period-sheet-1280', (tester) async {
    await pump(
      tester,
      _web,
      _FakeRepo(),
      StockReportPage(
        clock: () => _today,
        initiallyOpenPeriod: true,
      ),
    );
    await snap(tester, 'stock-report__period-sheet-1280');
  });

  testWidgets('stock-report__period-dropdown-last-1280', (tester) async {
    await pump(
      tester,
      _web,
      _FakeRepo(),
      StockReportPage(
        initialPeriod: ReportPeriod.lastMonth(_today),
        clock: () => _today,
        initiallyOpenPeriod: true,
      ),
    );
    await snap(tester, 'stock-report__period-dropdown-last-1280');
  });

  testWidgets('stock-report__period-custom-1280', (tester) async {
    await pump(
      tester,
      _web,
      _FakeRepo(),
      // Review R4a: kỳ hiện tại vẫn là tháng này (nút + dải), chỉ ô ngày đang nhập.
      StockReportPage(
        clock: () => _today,
        initiallyOpenPeriod: true,
        initialCustomExpanded: true,
      ),
    );
    await tester.enterText(
      find.byKey(const Key('report_period_from_input')),
      '01/11/2026',
    );
    await tester.enterText(
      find.byKey(const Key('report_period_to_input')),
      '15/11/2026',
    );
    // Bỏ con trỏ / tay nắm chọn chữ (proto không có ô đang gõ).
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await snap(tester, 'stock-report__period-custom-1280');
  });

  testWidgets('stock-report__period-error-1280', (tester) async {
    await pump(
      tester,
      _web,
      _FakeRepo(),
      StockReportPage(
        clock: () => _today,
        initiallyOpenPeriod: true,
        initialCustomExpanded: true,
      ),
    );
    await tester.enterText(
      find.byKey(const Key('report_period_from_input')),
      '20/11/2026',
    );
    await tester.enterText(
      find.byKey(const Key('report_period_to_input')),
      '10/11/2026',
    );
    // Bỏ con trỏ / tay nắm chọn chữ (proto không có ô đang gõ).
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await snap(tester, 'stock-report__period-error-1280');
  });

  for (final mode in ['sheet', 'custom', 'error']) {
    testWidgets('stock-report__period-$mode-390', (tester) async {
      await pump(
        tester,
        _phone,
        _FakeRepo(),
        Builder(
          builder: (ctx) => StockReportPage(clock: () => _today),
        ),
      );
      final ctx = tester.element(find.byType(StockReportPage));
      unawaited(
        showReportPeriodSheetNarrow(
          ctx,
          current: mode == 'error'
              ? ReportPeriod(
                  from: DateTime(2026, 11, 20),
                  to: DateTime(2026, 11, 10),
                )
              : mode == 'custom'
                  ? ReportPeriod(
                      from: DateTime(2026, 11, 1),
                      to: DateTime(2026, 11, 15),
                    )
                  : ReportPeriod.thisMonth(_today),
          today: _today,
          initialMode: mode == 'sheet'
              ? ReportPeriodInitialMode.auto
              : ReportPeriodInitialMode.custom,
        ),
      );
      await tester.pumpAndSettle();
      await snap(tester, 'stock-report__period-$mode-390');
    });
  }

  testWidgets('stock-report__this-month-1024', (tester) async {
    await pump(
      tester,
      _web1024,
      _FakeRepo(),
      StockReportPage(clock: () => _today),
    );
    await snap(tester, 'stock-report__this-month-1024');
  });

  // ==================== STOCK CARD (6 cases × 2 + 1024) ====================
  for (final state in ['lots', 'lot-filter', 'no-lot', 'empty', 'loading', 'error']) {
    for (final size in [_phone, _web]) {
      final w = size.width.toInt();
      testWidgets('stock-card__$state-$w', (tester) async {
        await pump(
          tester,
          size,
          _FakeRepo(
            stockCardFn: (_, _, lotId) async {
              if (state == 'loading') await Completer<void>().future;
              if (state == 'error') {
                throw const AppException('NET', serverMessage: 'Lỗi mạng');
              }
              return _stockCard(lotId != null ? 'lot-filter' : state);
            },
          ),
          StockCardPage(
            productId: state == 'no-lot' ? 'amx' : 'nob',
            initialPeriod: ReportPeriod.lastMonth(_today),
            initialName: state == 'no-lot' ? 'Amox 500' : 'Nobivac DHPPi',
            clock: () => _today,
          ),
          settle: state != 'loading',
        );
        if (state == 'lot-filter') {
          if (w >= 1024) {
            await tester.tap(find.text('Lô DH2507'));
          } else {
            await tester.ensureVisible(find.byKey(const Key('stock_card_chip_DH2507')));
            await tester.tap(find.byKey(const Key('stock_card_chip_DH2507')));
          }
          await tester.pumpAndSettle();
        }
        await snap(tester, 'stock-card__$state-$w');
      });
    }
  }

  testWidgets('stock-card__lots-1024', (tester) async {
    await pump(
      tester,
      _web1024,
      _FakeRepo(stockCardFn: (_, _, _) async => _stockCard('lots')),
      StockCardPage(
        productId: 'nob',
        initialPeriod: ReportPeriod.lastMonth(_today),
        initialName: 'Nobivac DHPPi',
        clock: () => _today,
      ),
    );
    await snap(tester, 'stock-card__lots-1024');
  });

  // ==================== MOVEMENT DETAIL (6 cases × 2) ====================
  for (final state in ['sale', 'count', 'receipt', 'no-lot', 'loading', 'error']) {
    testWidgets('movement__$state-1280', (tester) async {
      await pumpMovementDialogWeb(tester, state);
      await snap(tester, 'movement__$state-1280');
    });

    testWidgets('movement__$state-390', (tester) async {
      await pump(
        tester,
        _phone,
        _FakeRepo(
          movementFn: (_) async {
            if (state == 'loading') await Completer<void>().future;
            if (state == 'error') {
              throw const AppException('NET', serverMessage: 'Lỗi mạng');
            }
            return _movement(state);
          },
        ),
        const MovementDetailPage(movementId: 'm1'),
        settle: state != 'loading',
      );
      await snap(tester, 'movement__$state-390');
    });
  }
}
