import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/data/reports/reports_repository.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_mobile_switch.dart';
import 'package:erp/features/inventory/presentation/reports/stock_report_page.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

final _today = DateTime(2026, 12, 1);
final _asOf = DateTime(2026, 12, 1, 9, 41);

StockReport _sampleReport({
  required DateTime from,
  required DateTime to,
  bool showAvailable = true,
  bool financialMasked = false,
  List<StockReportRow>? rows,
  int? totalClosingValue = 39856100,
}) =>
    StockReport(
      from: from,
      to: to,
      asOf: _asOf,
      showAvailable: showAvailable,
      financialMasked: financialMasked,
      totalClosingValue: financialMasked ? null : totalClosingValue,
      rows: rows ??
          [
            StockReportRow(
              productId: 'nob',
              name: 'Nobivac DHPPi',
              code: 'SP-000184',
              uom: 'hộp',
              openingQty: 85,
              inQty: 35,
              outQty: 0,
              closingQty: 120,
              available: showAvailable ? 118 : null,
              closingValue: financialMasked ? null : 22200000,
            ),
            StockReportRow(
              productId: 'amx',
              name: 'Amox 500',
              code: 'SP-000185',
              uom: 'hộp',
              openingQty: 41,
              inQty: 0,
              outQty: 0,
              closingQty: 41,
              available: showAvailable ? 41 : null,
              closingValue: financialMasked ? null : 3915500,
            ),
            StockReportRow(
              productId: 'rc',
              name: 'Royal Canin Mini',
              code: 'SP-000190',
              uom: 'gói',
              openingQty: 11,
              inQty: 9,
              outQty: 2,
              closingQty: 18,
              available: showAvailable ? 18 : null,
              closingValue: financialMasked ? null : 3740000,
            ),
          ],
    );

class _FakeReportsRepository implements ReportsRepository {
  _FakeReportsRepository({this.onStockReport});

  Future<StockReport> Function({
    required DateTime from,
    required DateTime to,
    String? search,
  })? onStockReport;

  final List<({DateTime from, DateTime to, String? search})> calls = [];

  @override
  Future<StockReport> stockReport(ReportPeriod p, {String? search}) async {
    calls.add((from: p.from, to: p.to, search: search));
    if (onStockReport != null) {
      return onStockReport!(from: p.from, to: p.to, search: search);
    }
    return _sampleReport(from: p.from, to: p.to);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHubRepo implements WarehouseHubRepository {
  static const _summary = WarehouseHubSummary(
    activated: true,
    productCount: 8,
  );

  @override
  WarehouseHubSummary? get lastSummary => _summary;

  @override
  Future<WarehouseHubSummary> getSummary() async => _summary;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pumpPage(
  WidgetTester tester, {
  required Size size,
  required _FakeReportsRepository repo,
  void Function(StockReportRow row, ReportPeriod period)? onOpenProduct,
  ReportPeriod? initialPeriod,
  ValueChanged<String>? onGo,
}) async {
  if (getIt.isRegistered<WarehouseHubRepository>()) {
    getIt.unregister<WarehouseHubRepository>();
  }
  getIt.registerSingleton<WarehouseHubRepository>(_FakeHubRepo());
  addTearDown(() {
    if (getIt.isRegistered<WarehouseHubRepository>()) {
      getIt.unregister<WarehouseHubRepository>();
    }
  });
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: '/warehouse/reports/stock',
    routes: [
      GoRoute(
        path: '/warehouse/reports/stock',
        builder: (context, state) => RepositoryProvider<ReportsRepository>.value(
          value: repo,
          child: StockReportPage(
            initialPeriod: initialPeriod ?? ReportPeriod.thisMonth(_today),
            onOpenProduct: onOpenProduct,
            clock: () => _today,
          ),
        ),
      ),
      GoRoute(
        path: '/warehouse/reports/stock/:id',
        builder: (_, state) => Scaffold(
          body: Text('CARD:${state.pathParameters['id']}:${state.extra}'),
        ),
      ),
      GoRoute(
        path: '/warehouse/reports/gross-profit',
        builder: (_, state) {
          onGo?.call(state.uri.toString());
          return Scaffold(body: Text('GP:${state.uri}'));
        },
      ),
      GoRoute(
        path: '/warehouse/reports/supplier-purchases',
        builder: (_, state) {
          onGo?.call(state.uri.toString());
          return Scaffold(body: Text('NCC:${state.uri}'));
        },
      ),
      GoRoute(
        path: '/warehouse',
        builder: (_, _) => const Scaffold(body: Text('HUB')),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
  );
  await tester.pump();
}

void main() {
  group('Web NXT (1280)', () {
    testWidgets('wide_in_warehouse_frame', (tester) async {
      final repo = _FakeReportsRepository();
      await _pumpPage(tester, size: const Size(1280, 800), repo: repo);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('warehouse_tab_reports')), findsOneWidget);
      expect(find.text('Nhập – xuất – tồn'), findsOneWidget);
      expect(find.text('Lãi gộp'), findsOneWidget);
      expect(find.text('Nhập hàng theo NCC'), findsOneWidget);
    });

    testWidgets('strip_four_cells', (tester) async {
      final repo = _FakeReportsRepository();
      await _pumpPage(tester, size: const Size(1280, 800), repo: repo);
      await tester.pumpAndSettle();

      expect(find.text('01/12 – 01/12/2026'), findsOneWidget);
      expect(find.text('2 / 3'), findsOneWidget);
      expect(find.text('39.856.100 đ'), findsNWidgets(2)); // strip + footer
      expect(find.text('01/12/2026 · 09:41'), findsOneWidget);
    });

    testWidgets('two_tier_header', (tester) async {
      final repo = _FakeReportsRepository();
      await _pumpPage(tester, size: const Size(1280, 800), repo: repo);
      await tester.pumpAndSettle();

      expect(find.text('SỐ LƯỢNG'), findsOneWidget);
      expect(find.text('GIÁ TRỊ'), findsOneWidget);
      expect(find.text('Khả dụng'), findsOneWidget);
    });

    testWidgets('available_only_this_month', (tester) async {
      final repo = _FakeReportsRepository(
        onStockReport: ({required from, required to, search}) async =>
            _sampleReport(from: from, to: to, showAvailable: false),
      );
      await _pumpPage(
        tester,
        size: const Size(1280, 800),
        repo: repo,
        initialPeriod: ReportPeriod.lastMonth(_today),
      );
      await tester.pumpAndSettle();

      expect(find.text('Khả dụng'), findsNothing);
    });

    testWidgets('in_out_signs_colors_and_idle_muted', (tester) async {
      final repo = _FakeReportsRepository();
      await _pumpPage(tester, size: const Size(1280, 800), repo: repo);
      await tester.pumpAndSettle();

      final ctx = tester.element(find.byType(StockReportPage));
      final colors = ctx.vColors;

      final plus35 = tester.widget<Text>(find.text('+35').first);
      expect(plus35.style?.color, colors.textBrand);

      final minus2 = tester.widget<Text>(find.text('−2'));
      expect(minus2.style?.color, colors.danger);

      // Amox 500 is idle (0 in, 0 out) -> name is textSecondary
      final idleName = tester.widget<Text>(find.text('Amox 500'));
      expect(idleName.style?.color, colors.textSecondary);
    });

    testWidgets('row_tap_pushes_card_with_period_and_name', (tester) async {
      final repo = _FakeReportsRepository();
      await _pumpPage(tester, size: const Size(1280, 800), repo: repo);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nobivac DHPPi'));
      await tester.pumpAndSettle();

      expect(find.text('CARD:nob:Nobivac DHPPi'), findsOneWidget);
    });

    testWidgets('search_debounced', (tester) async {
      final repo = _FakeReportsRepository();
      await _pumpPage(tester, size: const Size(1280, 800), repo: repo);
      await tester.pumpAndSettle();
      expect(repo.calls.length, 1);

      await tester.enterText(find.byType(TextField), 'Nob');
      await tester.pump(const Duration(milliseconds: 100));
      expect(repo.calls.length, 1);

      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(repo.calls.length, 2);
      expect(repo.calls.last.search, 'Nob');
    });

    testWidgets('search_empty_view_all_clears', (tester) async {
      final repo = _FakeReportsRepository(
        onStockReport: ({required from, required to, search}) async =>
            _sampleReport(
          from: from,
          to: to,
          rows: (search?.isNotEmpty ?? false) ? const [] : null,
        ),
      );
      await _pumpPage(tester, size: const Size(1280, 800), repo: repo);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Bravecto');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(find.text('Không có biến động trong kỳ'), findsOneWidget);
      await tester.tap(find.text('Xem tất cả'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(find.text('Nobivac DHPPi'), findsOneWidget);
    });

    testWidgets('empty_shows_last_month_action', (tester) async {
      final repo = _FakeReportsRepository(
        onStockReport: ({required from, required to, search}) async =>
            _sampleReport(
          from: from,
          to: to,
          rows: from.month == 12 ? const [] : null,
        ),
      );
      await _pumpPage(tester, size: const Size(1280, 800), repo: repo);
      await tester.pumpAndSettle();

      expect(find.text('Không có biến động trong kỳ'), findsOneWidget);
      await tester.tap(find.text('Xem tháng trước'));
      await tester.pumpAndSettle();

      expect(repo.calls.last.from, DateTime(2026, 11, 1));
    });

    testWidgets('error_retry', (tester) async {
      var fail = true;
      final repo = _FakeReportsRepository(
        onStockReport: ({required from, required to, search}) async {
          if (fail) throw const AppException('NET', serverMessage: 'Lỗi mạng');
          return _sampleReport(from: from, to: to);
        },
      );
      await _pumpPage(tester, size: const Size(1280, 800), repo: repo);
      await tester.pumpAndSettle();

      expect(
        find.text('Không tải được báo cáo nhập – xuất – tồn.'),
        findsOneWidget,
      );
      fail = false;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Nobivac DHPPi'), findsOneWidget);
    });

    testWidgets('segment_goes_gross_profit_keeps_period', (tester) async {
      String? dest;
      final repo = _FakeReportsRepository();
      await _pumpPage(
        tester,
        size: const Size(1280, 800),
        repo: repo,
        initialPeriod: ReportPeriod.lastMonth(_today),
        onGo: (loc) => dest = loc,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lãi gộp'));
      await tester.pumpAndSettle();

      expect(dest, '/warehouse/reports/gross-profit?from=2026-11-01&to=2026-11-30');
    });

    testWidgets('denied_renders_error_card', (tester) async {
      final repo = _FakeReportsRepository(
        onStockReport: ({required from, required to, search}) async {
          throw const AppException(
            InventoryErrorCode.permissionDenied,
            serverMessage: 'Bạn không có quyền.',
          );
        },
      );
      await _pumpPage(tester, size: const Size(1280, 800), repo: repo);
      await tester.pumpAndSettle();

      expect(
        find.text('Không tải được báo cáo nhập – xuất – tồn.'),
        findsOneWidget,
      );
      expect(find.text('Thử lại'), findsOneWidget);
    });
  });

  group('iPhone NXT (390)', () {
    testWidgets('narrow_appbar_bao_cao_switch_joined', (tester) async {
      final repo = _FakeReportsRepository();
      await _pumpPage(tester, size: const Size(390, 844), repo: repo);
      await tester.pumpAndSettle();

      expect(find.text('Báo cáo'), findsOneWidget);
      final sw = tester.widget<WarehouseMobileSwitch>(
        find.byType(WarehouseMobileSwitch),
      );
      expect(sw.joined, isTrue);
      expect(sw.selected, 0);
    });

    testWidgets('strip_three_cells_and_as_of_short', (tester) async {
      final repo = _FakeReportsRepository();
      await _pumpPage(tester, size: const Size(390, 844), repo: repo);
      await tester.pumpAndSettle();

      expect(find.text('Sản phẩm'), findsOneWidget);
      expect(find.text('Có biến động'), findsOneWidget);
      expect(find.text('Giá trị cuối kỳ'), findsOneWidget);
      expect(find.text('39.856.100đ'), findsOneWidget);
      expect(find.text('01/12 – 01/12/2026 · đến 09:41'), findsOneWidget);
    });

    testWidgets('io_line_colors', (tester) async {
      final repo = _FakeReportsRepository();
      await _pumpPage(tester, size: const Size(390, 844), repo: repo);
      await tester.pumpAndSettle();

      final ctx = tester.element(find.byType(StockReportPage));
      final colors = ctx.vColors;

      final plus35 = tester.widget<Text>(find.text('+35'));
      expect(plus35.style?.color, colors.success);

      final minus0 = tester.widget<Text>(find.text('−0').first);
      expect(minus0.style?.color, colors.textMuted);
    });

    testWidgets('value_dash_when_masked', (tester) async {
      final repo = _FakeReportsRepository(
        onStockReport: ({required from, required to, search}) async =>
            _sampleReport(from: from, to: to, financialMasked: true),
      );
      await _pumpPage(tester, size: const Size(390, 844), repo: repo);
      await tester.pumpAndSettle();

      expect(find.text('—'), findsWidgets);
    });

    testWidgets('period_pill_opens_sheet_narrow', (tester) async {
      final repo = _FakeReportsRepository();
      await _pumpPage(tester, size: const Size(390, 844), repo: repo);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('stock_report_narrow_period_pill')));
      await tester.pumpAndSettle();

      expect(find.text('Chọn kỳ'), findsOneWidget);
      expect(find.text('Báo cáo tính theo khoảng ngày này'), findsOneWidget);
    });

    testWidgets('empty_no_search', (tester) async {
      final repo = _FakeReportsRepository(
        onStockReport: ({required from, required to, search}) async =>
            _sampleReport(from: from, to: to, rows: const []),
      );
      await _pumpPage(tester, size: const Size(390, 844), repo: repo);
      await tester.pumpAndSettle();

      expect(find.text('Không có biến động trong kỳ'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('switch_to_gross_profit', (tester) async {
      String? dest;
      final repo = _FakeReportsRepository();
      await _pumpPage(
        tester,
        size: const Size(390, 844),
        repo: repo,
        onGo: (loc) => dest = loc,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('warehouse_switch_1')));
      await tester.pumpAndSettle();

      expect(dest, '/warehouse/reports/gross-profit?from=2026-12-01&to=2026-12-01');
    });
  });
}
