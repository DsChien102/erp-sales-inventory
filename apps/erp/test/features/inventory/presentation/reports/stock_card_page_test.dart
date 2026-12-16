import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/data/reports/reports_repository.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/presentation/reports/reports_ui.dart';
import 'package:erp/features/inventory/presentation/reports/stock_card_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

final _today = DateTime(2026, 12, 1);
final _asOf = DateTime(2026, 12, 1, 9, 41);

StockCard _sampleCard({
  bool lotTracked = true,
  String? lotId,
  int? closingValue = 15725000,
  bool empty = false,
}) {
  final isFiltered = lotId != null;
  final lines = empty
      ? const <StockCardLine>[]
      : isFiltered
          ? [
              StockCardLine(
                movementId: 'm-in',
                businessDate: DateTime(2026, 11, 28),
                recordedAt: DateTime(2026, 11, 28, 10, 5),
                movementKind: 'RECEIPT',
                intentType: 'GOODS_RECEIPT',
                docCode: 'PN-261128-02',
                lotCode: 'DH2507',
                quantityDelta: 30,
                balanceAfter: 35,
                actorName: 'Phạm Thu Hà',
              ),
            ]
          : [
              StockCardLine(
                movementId: 'm-out',
                businessDate: DateTime(2026, 11, 25),
                recordedAt: DateTime(2026, 11, 25, 15, 22),
                movementKind: 'SALE',
                intentType: 'SALES_ORDER',
                docCode: 'DH-261125-0047',
                lotCode: lotTracked ? 'DH2509' : null,
                quantityDelta: -13,
                balanceAfter: 55,
                actorName: 'Lê Quốc Bảo',
              ),
              StockCardLine(
                movementId: 'm-in',
                businessDate: DateTime(2026, 11, 28),
                recordedAt: DateTime(2026, 11, 28, 10, 5),
                movementKind: 'RECEIPT',
                intentType: 'GOODS_RECEIPT',
                docCode: 'PN-261128-02',
                lotCode: lotTracked ? 'DH2507' : null,
                quantityDelta: 30,
                balanceAfter: 85,
                actorName: 'Phạm Thu Hà',
              ),
            ];
  return StockCard(
    product: StockCardProduct(
      productId: lotTracked ? 'nob' : 'amx',
      name: lotTracked ? 'Nobivac DHPPi' : 'Amox 500',
      code: lotTracked ? 'SP-000184' : 'SP-000185',
      uom: 'hộp',
      isLotTracked: lotTracked,
    ),
    from: DateTime(2026, 11, 1),
    to: DateTime(2026, 11, 30),
    asOf: _asOf,
    financialMasked: closingValue == null && !isFiltered,
    lots: lotTracked
        ? const [
            StockCardLot(lotId: 'l1', lotCode: 'DH2509', closingQty: 50),
            StockCardLot(lotId: 'l2', lotCode: 'DH2507', closingQty: 35),
          ]
        : const [],
    summary: StockCardSummary(
      openingQty: isFiltered ? 5 : 85,
      inQty: empty ? 0 : 30,
      outQty: (empty || isFiltered) ? 0 : 13,
      closingQty: isFiltered ? 35 : 85,
    ),
    closingValue: isFiltered ? null : closingValue,
    rows: lines,
  );
}

class _FakeReportsRepository implements ReportsRepository {
  _FakeReportsRepository({this.onCard});

  Future<StockCard> Function(String productId, ReportPeriod p, String? lotId)?
      onCard;
  final List<({String productId, ReportPeriod p, String? lotId})> calls = [];

  @override
  Future<StockCard> stockCard(
    String productId,
    ReportPeriod p, {
    String? lotId,
  }) async {
    calls.add((productId: productId, p: p, lotId: lotId));
    if (onCard != null) return onCard!(productId, p, lotId);
    return _sampleCard(lotId: lotId);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pumpCard(
  WidgetTester tester, {
  required Size size,
  required _FakeReportsRepository repo,
  bool fromStock = false,
  String? initialName,
  ValueChanged<String>? onGo,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: '/warehouse/reports/stock/nob',
    routes: [
      GoRoute(
        path: '/warehouse/reports/stock/nob',
        builder: (_, _) => RepositoryProvider<ReportsRepository>.value(
          value: repo,
          child: StockCardPage(
            productId: 'nob',
            initialPeriod: ReportPeriod.lastMonth(_today),
            fromStock: fromStock,
            initialName: initialName,
            clock: () => _today,
          ),
        ),
      ),
      GoRoute(
        path: '/warehouse/stock/:id',
        builder: (_, state) {
          onGo?.call(state.uri.toString());
          return Scaffold(body: Text('STOCK:${state.pathParameters['id']}'));
        },
      ),
      GoRoute(
        path: '/warehouse/reports/stock',
        builder: (_, state) {
          onGo?.call(state.uri.toString());
          return const Scaffold(body: Text('NXT'));
        },
      ),
      GoRoute(
        path: '/warehouse/movements/:id',
        builder: (_, state) => Scaffold(
          body: ElevatedButton(
            onPressed: () => Navigator.of(state.extra as BuildContext? ?? tester.element(find.byType(Scaffold))).pop(),
            child: Text('MOVE:${state.pathParameters['id']}'),
          ),
        ),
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
  group('Web StockCard (1280)', () {
    testWidgets('flow_page_crumb_bao_cao', (tester) async {
      final repo = _FakeReportsRepository();
      await _pumpCard(tester, size: const Size(1280, 800), repo: repo);
      await tester.pumpAndSettle();

      expect(find.text('Kho · Báo cáo'), findsOneWidget);
      expect(find.text('Thẻ kho · Nobivac DHPPi'), findsOneWidget);
    });

    testWidgets('crumb_ton_kho_when_from_stock', (tester) async {
      String? dest;
      final repo = _FakeReportsRepository();
      await _pumpCard(
        tester,
        size: const Size(1280, 800),
        repo: repo,
        fromStock: true,
        onGo: (loc) => dest = loc,
      );
      await tester.pumpAndSettle();

      expect(find.text('Kho · Tồn kho'), findsOneWidget);
      await tester.tap(find.text('Kho · Tồn kho'));
      await tester.pumpAndSettle();
      expect(dest, '/warehouse/stock/nob');
    });

    testWidgets('title_uses_initial_name_while_loading', (tester) async {
      final repo = _FakeReportsRepository(
        onCard: (id, p, lotId) async {
          await Future<void>.delayed(const Duration(seconds: 5));
          return _sampleCard(lotId: lotId);
        },
      );
      await _pumpCard(
        tester,
        size: const Size(1280, 800),
        repo: repo,
        initialName: 'Nobivac DHPPi',
      );

      expect(find.text('Thẻ kho · Nobivac DHPPi'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('lot_segments_with_counts_and_filter_drops_value', (tester) async {
      final repo = _FakeReportsRepository();
      await _pumpCard(tester, size: const Size(1280, 800), repo: repo);
      await tester.pumpAndSettle();

      expect(find.text('Tất cả lô'), findsOneWidget);
      expect(find.text('85'), findsWidgets);
      expect(find.text('Lô DH2509'), findsOneWidget);
      expect(find.text('Lô DH2507'), findsOneWidget);
      expect(find.text('Giá trị cuối kỳ (đ)'), findsOneWidget);

      await tester.tap(find.text('Lô DH2507'));
      await tester.pumpAndSettle();

      expect(repo.calls.last.lotId, 'l2');
      expect(find.text('Giá trị cuối kỳ (đ)'), findsNothing);
    });

    testWidgets('no_lot_sentence_no_lot_column', (tester) async {
      final repo = _FakeReportsRepository(
        onCard: (id, p, lotId) async => _sampleCard(lotTracked: false),
      );
      await _pumpCard(tester, size: const Size(1280, 800), repo: repo);
      await tester.pumpAndSettle();

      expect(find.text('Sản phẩm không quản lý theo lô.'), findsOneWidget);
      expect(find.text('Lô'), findsNothing);
    });

    testWidgets('edge_rows_with_dates', (tester) async {
      final repo = _FakeReportsRepository();
      await _pumpCard(tester, size: const Size(1280, 800), repo: repo);
      await tester.pumpAndSettle();

      expect(find.text('Tồn đầu kỳ · 01/11/2026'), findsOneWidget);
      expect(find.text('Tồn cuối kỳ · 30/11/2026'), findsOneWidget);
    });

    testWidgets('empty_view_all_when_lot', (tester) async {
      final repo = _FakeReportsRepository(
        onCard: (id, p, lotId) async =>
            _sampleCard(lotId: lotId, empty: lotId != null),
      );
      await _pumpCard(tester, size: const Size(1280, 800), repo: repo);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lô DH2507'));
      await tester.pumpAndSettle();

      expect(find.text('Không có biến động trong kỳ'), findsOneWidget);
      await tester.tap(find.text('Xem tất cả'));
      await tester.pumpAndSettle();

      expect(repo.calls.last.lotId, isNull);
    });
  });

  group('iPhone StockCard (390)', () {
    testWidgets('chips_black_selected_and_strip_solo_when_no_value', (tester) async {
      final repo = _FakeReportsRepository();
      await _pumpCard(tester, size: const Size(390, 844), repo: repo);
      await tester.pumpAndSettle();

      expect(find.text('Giá trị cuối kỳ'), findsOneWidget);
      final allChip = tester.widget<Container>(
        find.byKey(const Key('stock_card_chip_ALL')),
      );
      final ctx = tester.element(find.byType(StockCardPage));
      expect((allChip.decoration! as BoxDecoration).color, ctx.vColors.textPrimary);

      await tester.ensureVisible(find.byKey(const Key('stock_card_chip_l2')));
      await tester.tap(find.byKey(const Key('stock_card_chip_l2')));
      await tester.pumpAndSettle();

      expect(find.text('Giá trị cuối kỳ'), findsNothing);
    });

    testWidgets('edge_rows_and_signed_colors', (tester) async {
      final repo = _FakeReportsRepository();
      await _pumpCard(tester, size: const Size(390, 844), repo: repo);
      await tester.pumpAndSettle();

      final ctx = tester.element(find.byType(StockCardPage));
      final colors = ctx.vColors;

      expect(find.text('Tồn đầu kỳ'), findsOneWidget);
      expect(find.text('Tồn cuối kỳ'), findsOneWidget);

      final plus30 = tester.widget<Text>(find.text('+30').first);
      expect(plus30.style?.color, colors.success);

      final minus13 = tester.widget<Text>(find.text('−13').first);
      expect(minus13.style?.color, colors.danger);
    });

    testWidgets('loading_keeps_old_frame', (tester) async {
      final repo = _FakeReportsRepository(
        onCard: (id, p, lotId) async {
          await Future<void>.delayed(const Duration(seconds: 5));
          return _sampleCard(lotId: lotId);
        },
      );
      await _pumpCard(tester, size: const Size(390, 844), repo: repo);

      expect(find.byType(ReportPeriodBar), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
    });
  });
}
