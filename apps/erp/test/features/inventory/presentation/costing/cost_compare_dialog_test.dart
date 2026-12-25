import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/presentation/costing/widgets/cost_compare_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_test_surface.dart';

CostRunLineView _line({
  required String name,
  required int inboundQty,
  required int inboundValue,
  required int saleQty,
  required int saleValueRecorded,
  required int closingQty,
  required num movingAvgEnd,
  required num periodicAvg,
  required int closingValueAfter,
  int rebateValue = 0,
  int adjust = 0,
}) {
  return CostRunLineView(
    productId: name,
    name: name,
    code: '',
    uom: 'hộp',
    openingQty: 0,
    openingValue: 0,
    inboundQty: inboundQty,
    inboundValue: inboundValue,
    rebateValue: rebateValue,
    saleQty: saleQty,
    saleValueRecorded: saleValueRecorded,
    lossQty: 0,
    lossValueRecorded: 0,
    closingQty: closingQty,
    movingAvgEnd: movingAvgEnd,
    periodicAvg: periodicAvg,
    cogsTrueUp: -adjust,
    lossTrueUp: 0,
    roundingAdjust: 0,
    closingValueAfter: closingValueAfter,
    lineAdjust: adjust,
    balanceDiff: 0,
  );
}

CostRunView _run(CostMethod method) {
  const periodic = (closing: 2372001, cogs: 1491150);
  const moving = (closing: 2392731, cogs: 1470420);
  final isPeriodic = method == CostMethod.periodic;
  final current = isPeriodic ? periodic : moving;
  final alt = isPeriodic ? moving : periodic;
  return CostRunView(
    runId: 'run-1',
    code: 'GV-2612-04',
    kind: CostRunKind.midPeriod,
    periodMonth: DateTime(2026, 12),
    status: CostRunStatus.readyForReview,
    method: method,
    fromSequence: 0,
    cutOffSequence: 93,
    cutOffAt: DateTime(2026, 12, 24, 23, 38),
    createdAt: DateTime(2026, 12, 24, 23, 38),
    blockers: const [],
    productCount: 3,
    changedCount: 3,
    totals: CostTotals(
      closingValue: current.closing,
      cogsValue: current.cogs,
      cogsAdjust: 0,
      valueAdjust: 0,
      balanceOk: true,
    ),
    alt: CostAlt(
      method: isPeriodic ? CostMethod.moving : CostMethod.periodic,
      closingValue: alt.closing,
      cogsValue: alt.cogs,
    ),
    lines: [
      _line(
        name: 'Nobivac',
        inboundQty: 150,
        inboundValue: 1650000,
        saleQty: 71,
        saleValueRecorded: 760420,
        closingQty: 79,
        movingAvgEnd: 11260.5042,
        periodicAvg: 11000,
        closingValueAfter: 869000,
        adjust: -20580,
      ),
      _line(
        name: 'Vòng cổ',
        inboundQty: 121,
        inboundValue: 1228151,
        saleQty: 1,
        saleValueRecorded: 10000,
        closingQty: 120,
        movingAvgEnd: 10151.2583,
        periodicAvg: 10150.0082644628,
        closingValueAfter: 1218001,
        adjust: -150,
      ),
      // Chiết khấu NCC đã trừ vào liên hoàn nhưng chưa trừ vào periodicAvg.
      _line(
        name: 'Thức ăn B',
        inboundQty: 10,
        inboundValue: 1000000,
        rebateValue: -15000,
        saleQty: 7,
        saleValueRecorded: 700000,
        closingQty: 3,
        movingAvgEnd: 95000,
        periodicAvg: 100000,
        closingValueAfter: 285000,
      ),
    ],
  );
}

Future<void> _pump(WidgetTester tester, CostMethod method) async {
  useInventoryTestSurface(const Size(1280, 900));
  await tester.pumpWidget(
    MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(
        body: Center(
          child: CostCompareDialog(run: _run(method), onClose: () {}),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

double _x(WidgetTester tester, String text) =>
    tester.getTopRight(find.text(text)).dx;

void main() {
  group('CostCompareDialog', () {
    testWidgets('periodic_policy_puts_periodic_first_and_same_sign',
        (tester) async {
      await _pump(tester, CostMethod.periodic);
      expect(_x(tester, 'Cuối kỳ'), lessThan(_x(tester, 'Liên hoàn')));
      expect(find.text('+20.730 đ'), findsOneWidget); // giá trị tồn cuối
      expect(find.text('+260,50 đ'), findsOneWidget); // đơn giá Nobivac
    });

    testWidgets('moving_policy_puts_moving_first_and_same_sign',
        (tester) async {
      await _pump(tester, CostMethod.moving);
      expect(_x(tester, 'Liên hoàn'), lessThan(_x(tester, 'Cuối kỳ')));
      expect(find.text('−20.730 đ'), findsOneWidget);
      expect(find.text('−260,50 đ'), findsOneWidget);
    });

    testWidgets('unit_cost_shows_decimals_only_when_needed', (tester) async {
      await _pump(tester, CostMethod.periodic);
      expect(find.text('11.000 đ/hộp'), findsOneWidget);
      expect(find.text('11.260,50 đ/hộp'), findsOneWidget);
      // Vòng cổ: 1,25 × 120 = 150; làm tròn thành 1 thì nhân lại ra 120.
      expect(find.text('10.150,01 đ/hộp'), findsOneWidget);
      expect(find.text('10.151,26 đ/hộp'), findsOneWidget);
      expect(find.text('+1,25 đ'), findsOneWidget);
    });

    for (final method in CostMethod.values) {
      testWidgets('rebate_is_not_a_difference_${method.name}', (tester) async {
        await _pump(tester, method);
        expect(find.text('95.000 đ/hộp'), findsNWidgets(2));
        expect(find.text('100.000 đ/hộp'), findsNothing);
        expect(find.text('0 đ'), findsOneWidget);
      });
    }
  });
}
