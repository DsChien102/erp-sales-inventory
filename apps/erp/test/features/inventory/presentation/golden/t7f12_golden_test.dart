import 'dart:async';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/data/reports/reports_repository.dart';
import 'package:erp/features/inventory/logic/reports/gross_profit_state.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/presentation/reports/gross_profit_page.dart';
import 'package:erp/features/inventory/presentation/reports/report_period_sheet_narrow.dart';
import 'package:erp/features/inventory/presentation/reports/supplier_purchase_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../support/inventory_test_surface.dart';
import '../../support/t7f8_test_fonts.dart';

const _phone = Size(390, 844);
const _web = Size(1280, 800);
const _web1024 = Size(1024, 800);

final _today = DateTime(2026, 12, 1, 9, 41);
final _asOf = DateTime(2026, 12, 1, 9, 41);
final _lastMonth = ReportPeriod.lastMonth(_today);

String _goldenPath(String name) {
  final root = Directory.current.path.endsWith('apps/erp')
      ? Directory.current.parent.parent.path
      : Directory.current.path;
  return '$root/apps/erp/test/goldens/T7/T7-F12/flutter-$name.png';
}

// ---------------------------------------------------------------------------
// Dữ liệu mẫu đúng profit.js (xem plan T7-F12 mục "Dữ liệu mẫu")
// ---------------------------------------------------------------------------

List<GrossProfitRow> _gpRows() => const [
      GrossProfitRow(
        productId: 'nob',
        name: 'Nobivac DHPPi',
        code: 'SP-000184',
        uom: 'hộp',
        revenueVnd: 7540000,
        deductionVnd: 260000,
        netRevenueVnd: 7280000,
        cogsAtSaleVnd: 5152000,
        cogsAdjustVnd: 31000,
        rebateVnd: 0,
        cogsAfterVnd: 5183000,
        grossProfitVnd: 2097000,
        marginPct: 28.8,
      ),
      GrossProfitRow(
        productId: 'amx',
        name: 'Amox 500',
        code: 'SP-000066',
        uom: 'hộp',
        revenueVnd: 4455000,
        deductionVnd: 0,
        netRevenueVnd: 4455000,
        cogsAtSaleVnd: 3151500,
        cogsAdjustVnd: 0,
        rebateVnd: 120000,
        cogsAfterVnd: 3031500,
        grossProfitVnd: 1423500,
        marginPct: 32.0,
      ),
      GrossProfitRow(
        productId: 'enro',
        name: 'Enrofloxacin 10%',
        code: 'SP-000091',
        uom: 'chai',
        revenueVnd: 570000,
        deductionVnd: 0,
        netRevenueVnd: 570000,
        cogsAtSaleVnd: 366000,
        cogsAdjustVnd: 0,
        rebateVnd: 0,
        cogsAfterVnd: 366000,
        grossProfitVnd: 204000,
        marginPct: 35.8,
      ),
      GrossProfitRow(
        productId: 'oxy',
        name: 'Oxytetracycline LA',
        code: 'SP-000147',
        uom: 'chai',
        revenueVnd: 1440000,
        deductionVnd: 0,
        netRevenueVnd: 1440000,
        cogsAtSaleVnd: 960000,
        cogsAdjustVnd: 0,
        rebateVnd: 0,
        cogsAfterVnd: 960000,
        grossProfitVnd: 480000,
        marginPct: 33.3,
      ),
      GrossProfitRow(
        productId: 'fro',
        name: 'Frontline Plus chó 10–20kg',
        code: 'SP-000203',
        uom: 'tuýp',
        revenueVnd: 1110000,
        deductionVnd: 0,
        netRevenueVnd: 1110000,
        cogsAtSaleVnd: 768000,
        cogsAdjustVnd: 9000,
        rebateVnd: 0,
        cogsAfterVnd: 777000,
        grossProfitVnd: 333000,
        marginPct: 30.0,
      ),
      GrossProfitRow(
        productId: 'rc',
        name: 'Royal Canin Mini Adult 2kg',
        code: 'SP-000031',
        uom: 'gói',
        revenueVnd: 2100000,
        deductionVnd: 0,
        netRevenueVnd: 2100000,
        cogsAtSaleVnd: 1710000,
        cogsAdjustVnd: -10000,
        rebateVnd: 0,
        cogsAfterVnd: 1700000,
        grossProfitVnd: 400000,
        marginPct: 19.0,
      ),
    ];

GrossProfitByProduct _gpByProduct({bool empty = false}) => GrossProfitByProduct(
      from: DateTime(2026, 11, 1),
      to: DateTime(2026, 11, 30),
      asOf: _asOf,
      rows: empty ? const [] : _gpRows(),
      lossVnd: empty ? 0 : 368000,
      totals: empty
          ? const GrossProfitTotals(
              revenue: 0,
              deduction: 0,
              netRevenue: 0,
              cogsAtSale: 0,
              cogsAdjust: 0,
              rebate: 0,
              cogsAfter: 0,
              grossProfit: 0,
              loss: 0,
              profitAfterLoss: 0,
            )
          : const GrossProfitTotals(
              revenue: 17215000,
              deduction: 260000,
              netRevenue: 16955000,
              cogsAtSale: 12107500,
              cogsAdjust: 30000,
              rebate: 120000,
              cogsAfter: 12017500,
              grossProfit: 4937500,
              marginPct: 29.1,
              loss: 368000,
              profitAfterLoss: 4569500,
            ),
    );

GrossProfitByProduct _gpNegative() => GrossProfitByProduct(
      from: DateTime(2026, 11, 1),
      to: DateTime(2026, 11, 30),
      asOf: _asOf,
      rows: const [
        GrossProfitRow(
          productId: 'nob',
          name: 'Nobivac DHPPi',
          code: 'SP-000184',
          uom: 'hộp',
          revenueVnd: 1000000,
          deductionVnd: 0,
          netRevenueVnd: 1000000,
          cogsAtSaleVnd: 1200000,
          cogsAdjustVnd: 0,
          rebateVnd: 0,
          cogsAfterVnd: 1200000,
          grossProfitVnd: -200000,
          marginPct: -20.0,
        ),
      ],
      lossVnd: 150000,
      totals: const GrossProfitTotals(
        revenue: 1000000,
        deduction: 0,
        netRevenue: 1000000,
        cogsAtSale: 1200000,
        cogsAdjust: 0,
        rebate: 0,
        cogsAfter: 1200000,
        grossProfit: -200000,
        marginPct: -20.0,
        loss: 150000,
        profitAfterLoss: -350000,
      ),
    );

GrossProfitByOrder _gpByOrder() => GrossProfitByOrder(
      from: DateTime(2026, 11, 1),
      to: DateTime(2026, 11, 30),
      asOf: _asOf,
      rows: [
        GrossProfitOrderRow(
          orderId: 'o1',
          orderCode: 'DH-261103-0012',
          completedOn: DateTime(2026, 11, 3),
          revenueVnd: 1560000,
          cogsVnd: 1104000,
          grossProfitVnd: 456000,
          marginPct: 29.2,
          hasProvisional: true,
        ),
        GrossProfitOrderRow(
          orderId: 'o2',
          orderCode: 'DH-261105-0018',
          completedOn: DateTime(2026, 11, 5),
          revenueVnd: 1620000,
          cogsVnd: 1146000,
          grossProfitVnd: 474000,
          marginPct: 29.3,
          hasProvisional: false,
        ),
        GrossProfitOrderRow(
          orderId: 'o3',
          orderCode: 'DH-261108-0022',
          completedOn: DateTime(2026, 11, 8),
          revenueVnd: 1146000,
          cogsVnd: 750000,
          grossProfitVnd: 396000,
          marginPct: 34.6,
          hasProvisional: false,
        ),
        GrossProfitOrderRow(
          orderId: 'o4',
          orderCode: 'DH-261112-0031',
          completedOn: DateTime(2026, 11, 12),
          revenueVnd: 2600000,
          cogsVnd: 1840000,
          grossProfitVnd: 760000,
          marginPct: 29.2,
          hasProvisional: true,
        ),
        GrossProfitOrderRow(
          orderId: 'o5',
          orderCode: 'DH-261114-0026',
          completedOn: DateTime(2026, 11, 14),
          revenueVnd: 1215000,
          cogsVnd: 859500,
          grossProfitVnd: 355500,
          marginPct: 29.3,
          hasProvisional: false,
        ),
        GrossProfitOrderRow(
          orderId: 'o6',
          orderCode: 'DH-261118-0035',
          completedOn: DateTime(2026, 11, 18),
          revenueVnd: 1974000,
          cogsVnd: 1344000,
          grossProfitVnd: 630000,
          marginPct: 31.9,
          hasProvisional: false,
        ),
        GrossProfitOrderRow(
          orderId: 'o7',
          orderCode: 'DH-261121-0040',
          completedOn: DateTime(2026, 11, 21),
          revenueVnd: 1215000,
          cogsVnd: 859500,
          grossProfitVnd: 355500,
          marginPct: 29.3,
          hasProvisional: false,
        ),
        GrossProfitOrderRow(
          orderId: 'o8',
          orderCode: 'DH-261125-0047',
          completedOn: DateTime(2026, 11, 25),
          revenueVnd: 3380000,
          cogsVnd: 2392000,
          grossProfitVnd: 988000,
          marginPct: 29.2,
          hasProvisional: true,
        ),
        GrossProfitOrderRow(
          orderId: 'o9',
          orderCode: 'DH-261127-0051',
          completedOn: DateTime(2026, 11, 27),
          revenueVnd: 2100000,
          cogsVnd: 1710000,
          grossProfitVnd: 390000,
          marginPct: 18.6,
          hasProvisional: false,
        ),
        GrossProfitOrderRow(
          orderId: 'o10',
          orderCode: 'DH-261130-0058',
          completedOn: DateTime(2026, 11, 30),
          revenueVnd: 405000,
          cogsVnd: 286500,
          grossProfitVnd: 118500,
          marginPct: 29.3,
          hasProvisional: false,
        ),
      ],
      totals: const GrossProfitOrderTotals(
        revenue: 17215000,
        cogs: 12291500,
        grossProfit: 4923500,
        marginPct: 28.6,
      ),
    );

SupplierPurchaseReport _supplierReport({bool empty = false}) =>
    SupplierPurchaseReport(
      from: DateTime(2026, 11, 1),
      to: DateTime(2026, 11, 30),
      asOf: _asOf,
      suppliers: empty
          ? const []
          : const [
              SupplierPurchaseRow(
                supplierId: 'md',
                name: 'Đại lý Thuốc thú y Minh Dũng',
                isSystem: false,
                receiptCount: 1,
                purchaseVnd: 7460000,
                freightVnd: 0,
                tradeDiscountVnd: 0,
                landedVnd: 7460000,
                rebateVnd: 0,
                products: [
                  SupplierPurchaseProduct(
                    productId: 'nob',
                    name: 'Nobivac DHPPi',
                    code: 'SP-000184',
                    uom: 'hộp',
                    paidQty: 30,
                    freeQty: 0,
                    purchaseVnd: 5640000,
                    landedVnd: 5640000,
                    avgLandedUnitCost: 188000,
                  ),
                  SupplierPurchaseProduct(
                    productId: 'fro',
                    name: 'Frontline Plus chó 10–20kg',
                    code: 'SP-000203',
                    uom: 'tuýp',
                    paidQty: 14,
                    freeQty: 0,
                    purchaseVnd: 1820000,
                    landedVnd: 1820000,
                    avgLandedUnitCost: 130000,
                  ),
                ],
              ),
              SupplierPurchaseRow(
                supplierId: 'av',
                name: 'Công ty TNHH Thú y An Việt',
                isSystem: false,
                receiptCount: 1,
                purchaseVnd: 4636000,
                freightVnd: 26000,
                tradeDiscountVnd: 0,
                landedVnd: 4662000,
                rebateVnd: 0,
                products: [
                  SupplierPurchaseProduct(
                    productId: 'fro',
                    name: 'Frontline Plus chó 10–20kg',
                    code: 'SP-000203',
                    uom: 'tuýp',
                    paidQty: 24,
                    freeQty: 0,
                    purchaseVnd: 3072000,
                    landedVnd: 3089229,
                    avgLandedUnitCost: 128717.875,
                  ),
                  SupplierPurchaseProduct(
                    productId: 'amx',
                    name: 'Amox 500',
                    code: 'SP-000066',
                    uom: 'hộp',
                    paidQty: 17,
                    freeQty: 0,
                    purchaseVnd: 1564000,
                    landedVnd: 1572771,
                    avgLandedUnitCost: 92515.94,
                  ),
                ],
              ),
              SupplierPurchaseRow(
                supplierId: 'pn',
                name: 'Công ty CP Dược thú y Phương Nam',
                isSystem: false,
                receiptCount: 1,
                purchaseVnd: 1488000,
                freightVnd: 0,
                tradeDiscountVnd: 0,
                landedVnd: 1488000,
                rebateVnd: 176700,
                products: [
                  SupplierPurchaseProduct(
                    productId: 'oxy',
                    name: 'Oxytetracycline LA',
                    code: 'SP-000147',
                    uom: 'chai',
                    paidQty: 31,
                    freeQty: 0,
                    purchaseVnd: 1488000,
                    landedVnd: 1488000,
                    avgLandedUnitCost: 48000,
                  ),
                ],
              ),
              SupplierPurchaseRow(
                supplierId: 'sys',
                name: 'Mua lẻ / khác',
                isSystem: true,
                receiptCount: 1,
                purchaseVnd: 1392000,
                freightVnd: 0,
                tradeDiscountVnd: 0,
                landedVnd: 1392000,
                rebateVnd: 0,
                products: [
                  SupplierPurchaseProduct(
                    productId: 'wk',
                    name: 'Pate Whiskas cá ngừ 85g',
                    code: 'SP-000045',
                    uom: 'lon',
                    paidQty: 96,
                    freeQty: 0,
                    purchaseVnd: 1392000,
                    landedVnd: 1392000,
                    avgLandedUnitCost: 14500,
                  ),
                ],
              ),
            ],
      totals: empty
          ? const SupplierPurchaseTotals(
              purchase: 0,
              freight: 0,
              tradeDiscount: 0,
              landed: 0,
              rebate: 0,
            )
          : const SupplierPurchaseTotals(
              purchase: 14976000,
              freight: 26000,
              tradeDiscount: 0,
              landed: 15002000,
              rebate: 176700,
            ),
    );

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
  _FakeRepo({this.gpProductFn, this.supplierFn});

  final Future<GrossProfitByProduct> Function(ReportPeriod p)? gpProductFn;
  final Future<SupplierPurchaseReport> Function(ReportPeriod p)? supplierFn;

  @override
  Future<GrossProfitByProduct> grossProfitByProduct(ReportPeriod p) async =>
      gpProductFn != null ? gpProductFn!(p) : _gpByProduct();

  @override
  Future<GrossProfitByOrder> grossProfitByOrder(ReportPeriod p) async =>
      _gpByOrder();

  @override
  Future<SupplierPurchaseReport> supplierPurchases(ReportPeriod p) async =>
      supplierFn != null ? supplierFn!(p) : _supplierReport();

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

  Widget gpPage({
    GrossProfitMode mode = GrossProfitMode.product,
    bool openPeriod = false,
  }) =>
      GrossProfitPage(
        initialPeriod: _lastMonth,
        initialMode: mode,
        clock: () => _today,
        onBack: () {},
        onOpenOrder: (_) {},
        initiallyOpenPeriod: openPeriod,
      );

  Widget spPage({bool openPeriod = false, String? openSupplierId}) =>
      SupplierPurchasePage(
        initialPeriod: _lastMonth,
        clock: () => _today,
        onBack: () {},
        initiallyOpenPeriod: openPeriod,
        initialOpenSupplierId: openSupplierId,
      );

  // ---------------- Gross Profit (390 & 1280) ----------------

  testWidgets('gross-profit__product-390', (tester) async {
    await pump(tester, _phone, _FakeRepo(), gpPage());
    await snap(tester, 'gross-profit__product-390');
  });
  testWidgets('gross-profit__product-1280', (tester) async {
    await pump(tester, _web, _FakeRepo(), gpPage());
    await snap(tester, 'gross-profit__product-1280');
  });

  testWidgets('gross-profit__order-390', (tester) async {
    await pump(tester, _phone, _FakeRepo(), gpPage(mode: GrossProfitMode.order));
    await snap(tester, 'gross-profit__order-390');
  });
  testWidgets('gross-profit__order-1280', (tester) async {
    await pump(tester, _web, _FakeRepo(), gpPage(mode: GrossProfitMode.order));
    await snap(tester, 'gross-profit__order-1280');
  });

  testWidgets('gross-profit__product-sheet-390', (tester) async {
    await pump(tester, _phone, _FakeRepo(), gpPage());
    await tester.tap(find.text('Amox 500'));
    await tester.pumpAndSettle();
    await snap(tester, 'gross-profit__product-sheet-390');
  });
  testWidgets('gross-profit__product-sheet-1280', (tester) async {
    await pump(tester, _web, _FakeRepo(), gpPage());
    await tester.tap(find.text('Amox 500'));
    await tester.pumpAndSettle();
    await snap(tester, 'gross-profit__product-sheet-1280');
  });

  testWidgets('gross-profit__period-sheet-390', (tester) async {
    await pump(tester, _phone, _FakeRepo(), gpPage());
    final ctx = tester.element(find.byType(GrossProfitPage));
    unawaited(
      showReportPeriodSheetNarrow(ctx, current: _lastMonth, today: _today),
    );
    await tester.pumpAndSettle();
    await snap(tester, 'gross-profit__period-sheet-390');
  });
  testWidgets('gross-profit__period-sheet-1280', (tester) async {
    await pump(tester, _web, _FakeRepo(), gpPage(openPeriod: true));
    await snap(tester, 'gross-profit__period-sheet-1280');
  });

  testWidgets('gross-profit__empty-390', (tester) async {
    final repo = _FakeRepo(gpProductFn: (_) async => _gpByProduct(empty: true));
    await pump(tester, _phone, repo, gpPage());
    await snap(tester, 'gross-profit__empty-390');
  });
  testWidgets('gross-profit__empty-1280', (tester) async {
    final repo = _FakeRepo(gpProductFn: (_) async => _gpByProduct(empty: true));
    await pump(tester, _web, repo, gpPage());
    await snap(tester, 'gross-profit__empty-1280');
  });

  testWidgets('gross-profit__loading-390', (tester) async {
    final c = Completer<GrossProfitByProduct>();
    await pump(
      tester,
      _phone,
      _FakeRepo(gpProductFn: (_) => c.future),
      gpPage(),
      settle: false,
    );
    await snap(tester, 'gross-profit__loading-390');
  });
  testWidgets('gross-profit__loading-1280', (tester) async {
    final c = Completer<GrossProfitByProduct>();
    await pump(
      tester,
      _web,
      _FakeRepo(gpProductFn: (_) => c.future),
      gpPage(),
      settle: false,
    );
    await snap(tester, 'gross-profit__loading-1280');
  });

  testWidgets('gross-profit__error-390', (tester) async {
    final repo = _FakeRepo(
      gpProductFn: (_) async => throw const AppException('NETWORK'),
    );
    await pump(tester, _phone, repo, gpPage());
    await snap(tester, 'gross-profit__error-390');
  });
  testWidgets('gross-profit__error-1280', (tester) async {
    final repo = _FakeRepo(
      gpProductFn: (_) async => throw const AppException('NETWORK'),
    );
    await pump(tester, _web, repo, gpPage());
    await snap(tester, 'gross-profit__error-1280');
  });

  // ---------------- Supplier Purchase (390 & 1280) ----------------

  testWidgets('supplier-purchase__list-390', (tester) async {
    await pump(tester, _phone, _FakeRepo(), spPage());
    await snap(tester, 'supplier-purchase__list-390');
  });
  testWidgets('supplier-purchase__list-1280', (tester) async {
    await pump(tester, _web, _FakeRepo(), spPage());
    await snap(tester, 'supplier-purchase__list-1280');
  });

  testWidgets('supplier-purchase__supplier-sheet-390', (tester) async {
    await pump(tester, _phone, _FakeRepo(), spPage());
    await tester.tap(find.text('Đại lý Thuốc thú y Minh Dũng'));
    await tester.pumpAndSettle();
    await snap(tester, 'supplier-purchase__supplier-sheet-390');
  });
  testWidgets('supplier-purchase__supplier-sheet-1280', (tester) async {
    await pump(tester, _web, _FakeRepo(), spPage(openSupplierId: 'md'));
    await snap(tester, 'supplier-purchase__supplier-sheet-1280');
  });

  testWidgets('supplier-purchase__empty-390', (tester) async {
    final repo = _FakeRepo(supplierFn: (_) async => _supplierReport(empty: true));
    await pump(tester, _phone, repo, spPage());
    await snap(tester, 'supplier-purchase__empty-390');
  });
  testWidgets('supplier-purchase__empty-1280', (tester) async {
    final repo = _FakeRepo(supplierFn: (_) async => _supplierReport(empty: true));
    await pump(tester, _web, repo, spPage());
    await snap(tester, 'supplier-purchase__empty-1280');
  });

  testWidgets('supplier-purchase__loading-390', (tester) async {
    final c = Completer<SupplierPurchaseReport>();
    await pump(
      tester,
      _phone,
      _FakeRepo(supplierFn: (_) => c.future),
      spPage(),
      settle: false,
    );
    await snap(tester, 'supplier-purchase__loading-390');
  });
  testWidgets('supplier-purchase__loading-1280', (tester) async {
    final c = Completer<SupplierPurchaseReport>();
    await pump(
      tester,
      _web,
      _FakeRepo(supplierFn: (_) => c.future),
      spPage(),
      settle: false,
    );
    await snap(tester, 'supplier-purchase__loading-1280');
  });

  testWidgets('supplier-purchase__error-390', (tester) async {
    final repo = _FakeRepo(
      supplierFn: (_) async => throw const AppException('NETWORK'),
    );
    await pump(tester, _phone, repo, spPage());
    await snap(tester, 'supplier-purchase__error-390');
  });
  testWidgets('supplier-purchase__error-1280', (tester) async {
    final repo = _FakeRepo(
      supplierFn: (_) async => throw const AppException('NETWORK'),
    );
    await pump(tester, _web, repo, spPage());
    await snap(tester, 'supplier-purchase__error-1280');
  });

  // ---------------- 1024 ----------------

  testWidgets('gross-profit__product-1024', (tester) async {
    await pump(tester, _web1024, _FakeRepo(), gpPage());
    await snap(tester, 'gross-profit__product-1024');
  });
  testWidgets('gross-profit__order-1024', (tester) async {
    await pump(tester, _web1024, _FakeRepo(), gpPage(mode: GrossProfitMode.order));
    await snap(tester, 'gross-profit__order-1024');
  });
  testWidgets('supplier-purchase__supplier-sheet-1024', (tester) async {
    await pump(tester, _web1024, _FakeRepo(), spPage(openSupplierId: 'md'));
    await snap(tester, 'supplier-purchase__supplier-sheet-1024');
  });

  // ---------------- Extra cases (D2, D4) ----------------

  testWidgets('gross-profit__negative-1280', (tester) async {
    final repo = _FakeRepo(gpProductFn: (_) async => _gpNegative());
    await pump(tester, _web, repo, gpPage());
    await snap(tester, 'gross-profit__negative-1280');
  });
  testWidgets('gross-profit__negative-390', (tester) async {
    final repo = _FakeRepo(gpProductFn: (_) async => _gpNegative());
    await pump(tester, _phone, repo, gpPage());
    await snap(tester, 'gross-profit__negative-390');
  });
  testWidgets('supplier-purchase__two-open-1280', (tester) async {
    await pump(tester, _web, _FakeRepo(), spPage(openSupplierId: 'md'));
    await tester.tap(find.text('Công ty TNHH Thú y An Việt'));
    await tester.pumpAndSettle();
    await snap(tester, 'supplier-purchase__two-open-1280');
  });
}
