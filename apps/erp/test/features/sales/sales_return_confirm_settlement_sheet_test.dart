import 'package:erp/features/sales/logic/return_settlement_preview.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_view.dart';
import 'package:erp/features/sales/presentation/widgets/sales_return_confirm_settlement_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/t5f7_sample_returns.dart';

void main() {
  test('buildEntitledSettlementLines formats non-zero entries', () {
    const preview = ReturnSettlementPreview(
      reduceOwnDebtMinor: 150000,
      distributableMinor: 250000,
      offsets: [
        ReturnOffsetShare(salesOrderId: 'o2', orderCode: 'DH-000118', amountMinor: 200000),
        ReturnOffsetShare(salesOrderId: 'o3', orderCode: 'DH-000122', amountMinor: 0),
      ],
      offsetTotalMinor: 200000,
      refundMinor: 50000,
      showOffsetBlock: true,
    );

    expect(buildEntitledSettlementLines(preview), [
      'Giảm nợ đơn này 150.000 ₫',
      'Cấn trừ 200.000 ₫ vào đơn DH-000118',
      'Hoàn 50.000 ₫ cho khách',
    ]);
  });

  testWidgets('narrow confirm sheet lists entitled lines and pops true/false', (tester) async {
    final state = T5f7Samples.settleEntitledState(
      candidates: T5f7Samples.offsetCandidates,
      selectedIds: const {'o18', 'o22'},
    );
    final copy = returnConfirmCopy(state, wide: false);
    bool? result;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showSalesReturnConfirmSettlement(context, copy: copy);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_confirm_settlement_lines')), findsOneWidget);
    expect(find.text('Cấn trừ 60.000đ vào đơn DH-000118'), findsOneWidget);
    expect(find.text('Cấn trừ 35.000đ vào đơn DH-000122'), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_confirm_settlement_submit')));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('wide confirm dialog shows close button and returns false on close', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = T5f7Samples.settleCollectState(
      collect: 23000,
      settledNow: 10000,
      dueDate: DateTime(2026, 11, 30),
    );
    final copy = returnConfirmCopy(state, wide: true);
    bool? result;

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(1280, 800)),
          child: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await showSalesReturnConfirmSettlement(context, copy: copy);
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('btn_confirm_settlement_close')), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_confirm_settlement_close')));
    await tester.pumpAndSettle();
    expect(result, isFalse);
  });
}
