import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/presentation/costing/widgets/cost_calc_table.dart';
import 'package:erp/features/inventory/presentation/costing/widgets/cost_detail_sheet.dart';
import 'package:erp/features/inventory/presentation/costing/widgets/cost_product_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_test_surface.dart';
import '../../support/t7f8_test_fonts.dart';

CostRunView _buildRun({
  required bool balanceOk,
  required int balanceDiff,
  String code = 'SP-01',
}) {
  return CostRunView(
    runId: 'run-1',
    code: 'GV-2611-01',
    kind: CostRunKind.periodClose,
    periodMonth: DateTime(2026, 11, 1),
    status: CostRunStatus.readyForReview,
    method: CostMethod.periodic,
    fromSequence: 1,
    cutOffSequence: 10,
    cutOffAt: DateTime(2026, 11, 12, 10, 0),
    createdAt: DateTime(2026, 11, 12, 10, 0),
    blockers: const [],
    productCount: 1,
    changedCount: 1,
    totals: CostTotals(
      closingValue: 880000,
      cogsValue: 750000,
      cogsAdjust: -20000,
      valueAdjust: -20000,
      balanceOk: balanceOk,
    ),
    alt: const CostAlt(
      method: CostMethod.moving,
      closingValue: 900000,
      cogsValue: 730000,
    ),
    lines: [
      CostRunLineView(
        productId: 'p1',
        name: 'Nobivac DHPPi',
        code: code,
        uom: 'liều',
        oldOfficialUnitCost: 11250,
        newUnitCost: 11000,
        openingQty: 0,
        openingValue: 0,
        inboundQty: 150,
        inboundValue: 1650000,
        rebateValue: 0,
        saleQty: 70,
        saleValueRecorded: 750000,
        lossQty: 0,
        lossValueRecorded: 0,
        closingQty: 80,
        movingAvgEnd: 11250,
        periodicAvg: 11000,
        cogsTrueUp: -20000,
        lossTrueUp: 0,
        roundingAdjust: 0,
        closingValueAfter: 880000,
        lineAdjust: -20000,
        balanceDiff: balanceDiff,
      ),
    ],
  );
}

void main() {
  setUpAll(() async => loadT7F8Fonts());

  group('CostCalcTable & CostDetailSheet', () {
    testWidgets('calc_table_balance_ok renders web 10-column table and Khớp badge',
        (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: CostCalcTable(
                run: _buildRun(balanceOk: true, balanceDiff: 0),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ĐẦU VÀO'), findsOneWidget);
      expect(find.text('ĐẦU RA'), findsOneWidget);
      expect(find.text('ĐƠN GIÁ'), findsOneWidget);
      expect(find.text('Nobivac DHPPi'), findsOneWidget);
      expect(find.text('Tổng'), findsOneWidget);
      expect(find.text('Kiểm cân bằng: Khớp'), findsOneWidget);
      expect(
        find.text(
          'Tồn đầu + Nhập − Chiết khấu NCC = Giá vốn xuất + Hao hụt + Tồn cuối',
        ),
        findsOneWidget,
      );
    });

    testWidgets('calc_table_keeps_product_column_when_scrolled', (tester) async {
      useInventoryTestSurface(const Size(1024, 800));
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 800,
                child: CostCalcTable(
                  run: _buildRun(balanceOk: true, balanceDiff: 0),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      const pinned = ['Sản phẩm', 'Nobivac DHPPi', 'liều', 'Tổng'];
      final before = [
        for (final t in pinned) tester.getTopLeft(find.text(t)),
      ];
      final openBefore = tester.getTopLeft(find.text('Tồn đầu')).dx;

      await tester.drag(find.text('Xuất bán'), const Offset(-200, 0));
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.text('Tồn đầu')).dx,
        lessThan(openBefore - 100),
      );
      expect(
        [for (final t in pinned) tester.getTopLeft(find.text(t))],
        before,
      );
    });

    testWidgets('product_table_without_code_centers_name', (tester) async {
      useInventoryTestSurface(const Size(1280, 800));
      Future<void> pump(String code) => tester.pumpWidget(
            MaterialApp(
              theme: VTheme.lightTheme,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: CostProductTable(
                    lines: _buildRun(
                      balanceOk: true,
                      balanceDiff: 0,
                      code: code,
                    ).lines,
                  ),
                ),
              ),
            ),
          );

      await pump('');
      expect(
        tester.getCenter(find.text('Nobivac DHPPi')).dy,
        moreOrLessEquals(tester.getCenter(find.text('80 liều')).dy, epsilon: 1),
      );

      await pump('SP-01');
      expect(find.text('SP-01'), findsOneWidget);
    });

    testWidgets('detail_sheet_balance_off renders mobile groups and Lệch badge',
        (tester) async {
      useInventoryTestSurface(const Size(390, 844));
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showCostDetailSheet(
                    context,
                    run: _buildRun(balanceOk: false, balanceDiff: -3),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Chi tiết tính'), findsOneWidget);
      expect(find.text('Nobivac DHPPi'), findsOneWidget);
      expect(find.text('Kiểm cân bằng: Lệch −3 đ'), findsOneWidget);
    });
  });
}
