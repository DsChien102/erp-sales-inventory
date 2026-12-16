import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_settlement_state.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_view.dart';
import 'package:erp/features/sales/presentation/widgets/return_exchange/sales_return_settle_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/return_exchange/sales_return_settle_wide.dart';
import 'package:erp/features/sales/presentation/widgets/sales_return_confirm_settlement_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t5f7_sample_returns.dart';

Widget _wrap(Widget child, {Size size = const Size(390, 844)}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(size: size),
      child: child,
    ),
  );
}

void main() {
  testWidgets('primary amount shows collect (narrow)', (tester) async {
    final state = T5f7Samples.settleCollectState(collect: 23000, settledNow: 23000);
    await tester.pumpWidget(
      _wrap(
        SalesReturnSettleNarrow(
          state: state,
          showConfirmBar: true,
          onBack: () {},
          onBackToReturn: () {},
          onReload: () {},
          onSettledNowChanged: (_) {},
          onPaymentMethodChanged: (_) {},
          onPickDueDate: () {},
          onToggleOffsetTarget: (_) {},
          onConfirm: () {},
        ),
      ),
    );

    expect(find.byKey(const Key('wgt_sg12_primary_amount')), findsOneWidget);
    expect(find.byKey(const Key('wgt_sg12_plan_collect')), findsOneWidget);
    expect(find.text('Phải thu thêm'), findsOneWidget);
    expect(find.text('23.000đ'), findsOneWidget);
  });

  testWidgets('primary amount shows collect (wide)', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = T5f7Samples.settleCollectState(collect: 23000, settledNow: 23000);
    await tester.pumpWidget(
      _wrap(
        SalesReturnSettleWide(
          state: state,
          onBack: () {},
          onBackToReturn: () {},
          onReload: () {},
          onSettledNowChanged: (_) {},
          onPaymentMethodChanged: (_) {},
          onDueDateChanged: (_) {},
          onToggleOffsetTarget: (_) {},
          onConfirm: () {},
        ),
        size: const Size(1280, 800),
      ),
    );

    expect(find.byKey(const Key('wgt_sg12_primary_amount')), findsOneWidget);
    expect(find.text('Tóm tắt đổi/trả'), findsOneWidget);
    expect(find.text('Phải thu thêm'), findsNWidgets(2));
  });

  testWidgets('zero shows check hero', (tester) async {
    final state = T5f7Samples.settleCollectState(collect: 0);
    await tester.pumpWidget(
      _wrap(
        SalesReturnSettleNarrow(
          state: state,
          showConfirmBar: true,
          onBack: () {},
          onBackToReturn: () {},
          onReload: () {},
          onSettledNowChanged: (_) {},
          onPaymentMethodChanged: (_) {},
          onPickDueDate: () {},
          onToggleOffsetTarget: (_) {},
          onConfirm: () {},
        ),
      ),
    );

    expect(find.byKey(const Key('wgt_sg12_plan_diff')), findsOneWidget);
    expect(
      find.text('Không cần thu thêm, hoàn tiền hoặc ghi nhận công nợ.'),
      findsOneWidget,
    );
  });

  testWidgets('due-date field appears only when outstanding > 0 and walk-in locks field', (
    tester,
  ) async {
    final partial = T5f7Samples.settleCollectState(collect: 23000, settledNow: 10000);
    await tester.pumpWidget(
      _wrap(
        SalesReturnSettleNarrow(
          state: partial,
          showConfirmBar: true,
          onBack: () {},
          onBackToReturn: () {},
          onReload: () {},
          onSettledNowChanged: (_) {},
          onPaymentMethodChanged: (_) {},
          onPickDueDate: () {},
          onToggleOffsetTarget: (_) {},
          onConfirm: () {},
        ),
      ),
    );
    expect(find.byKey(const Key('fld_sg12_due_date')), findsOneWidget);
    expect(
      tester.widget<VButton>(find.byKey(const Key('btn_sg12_confirm_settlement'))).onPressed,
      isNull,
    );

    final walkIn = T5f7Samples.settleCollectState(collect: 23000, walkIn: true);
    await tester.pumpWidget(
      _wrap(
        SalesReturnSettleNarrow(
          state: walkIn,
          showConfirmBar: true,
          onBack: () {},
          onBackToReturn: () {},
          onReload: () {},
          onSettledNowChanged: (_) {},
          onPaymentMethodChanged: (_) {},
          onPickDueDate: () {},
          onToggleOffsetTarget: (_) {},
          onConfirm: () {},
        ),
      ),
    );
    expect(find.byKey(const Key('fld_sg12_due_date')), findsNothing);
    expect(find.text('Thu đủ, không phát sinh công nợ.'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byKey(const Key('txt_sg12_settlement_amount'))).readOnly,
      isTrue,
    );
  });

  testWidgets('price changed banner pops back and confirm disabled', (tester) async {
    var wentBack = false;
    final state = T5f7Samples.settleCollectState(
      status: SalesReturnExchangeSettlementStatus.stale,
      priceChanged: true,
      screenError: 'Giá món đổi đã thay đổi. Vui lòng quay lại màn đổi/trả để cập nhật giá.',
    );
    await tester.pumpWidget(
      _wrap(
        SalesReturnSettleNarrow(
          state: state,
          showConfirmBar: true,
          onBack: () {},
          onBackToReturn: () => wentBack = true,
          onReload: () {},
          onSettledNowChanged: (_) {},
          onPaymentMethodChanged: (_) {},
          onPickDueDate: () {},
          onToggleOffsetTarget: (_) {},
          onConfirm: () {},
        ),
      ),
    );

    expect(
      tester.widget<VButton>(find.byKey(const Key('btn_sg12_confirm_settlement'))).onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const Key('btn_sg12_back_to_return')));
    expect(wentBack, isTrue);
  });

  testWidgets('price changed on first load shows back button', (tester) async {
    var wentBack = false;
    const state = SalesReturnExchangeSettlementState(
      orderId: 'o1',
      returnExchangeId: 'r2',
      status: SalesReturnExchangeSettlementStatus.stale,
      priceChanged: true,
      screenError: 'Giá món đổi đã thay đổi. Vui lòng quay lại màn đổi/trả để cập nhật giá.',
    );
    await tester.pumpWidget(
      _wrap(
        SalesReturnSettleNarrow(
          state: state,
          showConfirmBar: false,
          onBack: () {},
          onBackToReturn: () => wentBack = true,
          onReload: () {},
          onSettledNowChanged: (_) {},
          onPaymentMethodChanged: (_) {},
          onPickDueDate: () {},
          onToggleOffsetTarget: (_) {},
          onConfirm: () {},
        ),
      ),
    );

    expect(find.byKey(const Key('wgt_sg12_failure')), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_sg12_back_to_return')));
    expect(wentBack, isTrue);
  });

  testWidgets('deselect offset shows refund method (narrow)', (tester) async {
    final state = T5f7Samples.settleEntitledState(
      candidates: T5f7Samples.offsetCandidates,
      selectedIds: const {'o18'},
    );
    await tester.pumpWidget(
      _wrap(
        SalesReturnSettleNarrow(
          state: state,
          showConfirmBar: true,
          onBack: () {},
          onBackToReturn: () {},
          onReload: () {},
          onSettledNowChanged: (_) {},
          onPaymentMethodChanged: (_) {},
          onPickDueDate: () {},
          onToggleOffsetTarget: (_) {},
          onConfirm: () {},
          today: DateTime(2026, 11, 26),
        ),
      ),
    );

    expect(find.text('Phương thức hoàn'), findsOneWidget);
    expect(find.text('Trừ 0'), findsOneWidget);
  });

  testWidgets('deselect offset shows refund method (wide)', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = T5f7Samples.settleEntitledState(
      candidates: T5f7Samples.offsetCandidates,
      selectedIds: const {'o18'},
    );
    await tester.pumpWidget(
      _wrap(
        SalesReturnSettleWide(
          state: state,
          onBack: () {},
          onBackToReturn: () {},
          onReload: () {},
          onSettledNowChanged: (_) {},
          onPaymentMethodChanged: (_) {},
          onDueDateChanged: (_) {},
          onToggleOffsetTarget: (_) {},
          onConfirm: () {},
          today: DateTime(2026, 11, 26),
        ),
        size: const Size(1280, 800),
      ),
    );

    expect(find.text('Phương thức hoàn'), findsOneWidget);
    expect(find.text('Trừ 0'), findsOneWidget);
  });

  testWidgets('web confirm dialog shows recap cells', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = T5f7Samples.settleCollectState(
      collect: 23000,
      settledNow: 10000,
      dueDate: DateTime(2026, 11, 30),
    );
    final copy = returnConfirmCopy(state, wide: true);

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Center(child: SalesReturnConfirmSettlementDialog(copy: copy)),
        ),
        size: const Size(1280, 800),
      ),
    );

    expect(find.text('Xác nhận đổi/trả?'), findsOneWidget);
    expect(find.text('Thu ngay'), findsOneWidget);
    expect(find.text('Phương thức thu'), findsOneWidget);
    expect(find.text('Ghi nợ'), findsOneWidget);
    expect(find.text('13.000đ, hẹn 30/11/2026'), findsOneWidget);
  });

  testWidgets('narrow confirm sheet shows recap line', (tester) async {
    final state = T5f7Samples.settleCollectState(
      collect: 23000,
      settledNow: 10000,
      dueDate: DateTime(2026, 11, 30),
    );
    final copy = returnConfirmCopy(state, wide: false);

    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: SalesReturnConfirmSettlementSheet(copy: copy),
        ),
      ),
    );

    expect(
      find.text('Thu thêm 10.000đ từ khách và ghi nhận công nợ 13.000đ.'),
      findsOneWidget,
    );
    expect(
      find.text('Thu ngay 10.000đ (Tiền mặt) · Ghi nợ 13.000đ, hẹn 30/11/2026'),
      findsOneWidget,
    );
  });

  testWidgets('settlement transfer shows no qr', (tester) async {
    final state = T5f7Samples.settleCollectState(
      collect: 23000,
      method: SalesPaymentMethod.manualBankTransfer,
    );
    await tester.pumpWidget(
      _wrap(
        SalesReturnSettleNarrow(
          state: state,
          showConfirmBar: true,
          onBack: () {},
          onBackToReturn: () {},
          onReload: () {},
          onSettledNowChanged: (_) {},
          onPaymentMethodChanged: (_) {},
          onPickDueDate: () {},
          onToggleOffsetTarget: (_) {},
          onConfirm: () {},
        ),
      ),
    );

    expect(find.textContaining('VietQR'), findsNothing);
    expect(find.textContaining('Quét mã'), findsNothing);
  });

  testWidgets('back blocked while confirming', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PopScope(
          canPop: false,
          child: SalesReturnSettleNarrow(
            state: T5f7Samples.settleCollectState(
              status: SalesReturnExchangeSettlementStatus.confirming,
            ),
            showConfirmBar: true,
            onBack: () {},
            onBackToReturn: () {},
            onReload: () {},
            onSettledNowChanged: (_) {},
            onPaymentMethodChanged: (_) {},
            onPickDueDate: () {},
            onToggleOffsetTarget: (_) {},
            onConfirm: () {},
          ),
        ),
      ),
    );

    final backBtn = tester.widget<IconButton>(find.byKey(const Key('btn_sg12_back')));
    expect(backBtn.onPressed, isNull);
    expect(find.text('Đang xử lý...'), findsOneWidget);
  });
}
