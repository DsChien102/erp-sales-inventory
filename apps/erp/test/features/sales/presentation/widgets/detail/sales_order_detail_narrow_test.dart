import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_order_detail_state.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_detail_narrow.dart';
import 'package:erp/features/sales/presentation/widgets/sales_result_receipt_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont;
import '../../../support/t5f6_sample_detail.dart';

Widget _wrapNarrow(
  WidgetTester tester, {
  required SalesOrderDetailState state,
  int selectedTab = 1,
  ValueChanged<int>? onTab,
  VoidCallback? onClose,
  VoidCallback? onOpenActions,
  VoidCallback? onOpenCustomerReceivable,
  VoidCallback? onRetryPayment,
  VoidCallback? onRetryHistory,
  VoidCallback? onRetryCancellation,
  VoidCallback? onRetryLoad,
  Size size = const Size(390, 844),
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  return MaterialApp(
    theme: VTheme.lightTheme,
    home: SalesOrderDetailNarrow(
      state: state,
      selectedTab: selectedTab,
      onTab: onTab ?? (_) {},
      onClose: onClose ?? () {},
      onOpenActions: onOpenActions ?? () {},
      onReturnExchange: () {},
      onCancel: () {},
      onOpenPaymentDebt: () {},
      onOpenReturnList: () {},
      onOpenHistory: () {},
      onOpenReceipt: () {},
      onOpenCustomerReceivable: onOpenCustomerReceivable,
      onRetryPayment: onRetryPayment ?? () {},
      onRetryHistory: onRetryHistory ?? () {},
      onRetryCancellation: onRetryCancellation ?? () {},
      onRetryLoad: onRetryLoad ?? () {},
    ),
  );
}

void main() {
  setUpAll(() async => loadInterFont());

  testWidgets('band + summary', (tester) async {
    await tester.pumpWidget(
      _wrapNarrow(
        tester,
        state: SalesOrderDetailState(
          status: SalesOrderDetailStatus.loaded,
          core: t5f6OrderO1(),
          payment: t5f6PayPaid,
          paymentStatus: SalesOrderDetailSectionStatus.loaded,
          history: t5f6HistoryDefault(),
          historyStatus: SalesOrderDetailSectionStatus.loaded,
          actions: t5f6ActionsPaid,
          actionsStatus: SalesOrderDetailSectionStatus.loaded,
        ),
        onOpenCustomerReceivable: () {},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg08_order_detail_page')), findsOneWidget);
    expect(find.text('DH-000130'), findsOneWidget);
    expect(find.text('Hoàn tất'), findsOneWidget);
    expect(find.text('22/11/2026 · 10:32'), findsOneWidget);
    expect(find.text('NH'), findsOneWidget);
    expect(find.text('Công nợ ›'), findsOneWidget);
    expect(find.text('Tổng đơn'), findsOneWidget);
    expect(find.text('441.000đ'), findsNWidgets(2));
    expect(find.text('Chi tiết thanh toán & công nợ'), findsOneWidget);
  });

  testWidgets('outstanding warns', (tester) async {
    await tester.pumpWidget(
      _wrapNarrow(
        tester,
        state: SalesOrderDetailState(
          status: SalesOrderDetailStatus.loaded,
          core: t5f6OrderO2(),
          payment: t5f6PayDebt,
          paymentStatus: SalesOrderDetailSectionStatus.loaded,
          history: t5f6HistoryDefault(),
          historyStatus: SalesOrderDetailSectionStatus.loaded,
          actions: t5f6ActionsCanCancel,
          actionsStatus: SalesOrderDetailSectionStatus.loaded,
        ),
        onOpenCustomerReceivable: () {},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Còn phải thu'), findsOneWidget);
    final texts = tester
        .widgetList<Text>(find.descendant(
          of: find.byKey(const Key('wgt_sg08_payment')),
          matching: find.text('441.000đ'),
        ))
        .toList();
    expect(texts, isNotEmpty);
    final warningColor = VTheme.lightTheme.extension<VColorScheme>()!.warning;
    expect(texts.last.style?.color, warningColor);
  });

  testWidgets('walk in', (tester) async {
    await tester.pumpWidget(
      _wrapNarrow(
        tester,
        state: SalesOrderDetailState(
          status: SalesOrderDetailStatus.loaded,
          core: t5f6OrderWalkIn(),
          payment: t5f6PayWalkIn,
          paymentStatus: SalesOrderDetailSectionStatus.loaded,
          history: t5f6HistoryDefault(),
          historyStatus: SalesOrderDetailSectionStatus.loaded,
          actions: t5f6ActionsPaid,
          actionsStatus: SalesOrderDetailSectionStatus.loaded,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Khách lẻ'), findsOneWidget);
    expect(find.text('Không có số điện thoại'), findsOneWidget);
    expect(find.text('Công nợ ›'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (w) => w is VIcon && w.icon == VIcons.person,
      ),
      findsOneWidget,
    );
  });

  testWidgets('products', (tester) async {
    await tester.pumpWidget(
      _wrapNarrow(
        tester,
        state: SalesOrderDetailState(
          status: SalesOrderDetailStatus.loaded,
          core: t5f6OrderO1(),
          payment: t5f6PayPaid,
          paymentStatus: SalesOrderDetailSectionStatus.loaded,
          history: t5f6HistoryDefault(),
          historyStatus: SalesOrderDetailSectionStatus.loaded,
          actions: t5f6ActionsPaid,
          actionsStatus: SalesOrderDetailSectionStatus.loaded,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sản phẩm · 3 mặt hàng'), findsOneWidget);
    expect(find.byKey(const Key('wgt_sg08_products_grouped')), findsOneWidget);
    expect(find.textContaining('6 Lon ×'), findsOneWidget);
    expect(find.textContaining('18.000đ'), findsOneWidget);
    expect(find.textContaining('16.000đ'), findsOneWidget);
  });

  testWidgets('documents rows', (tester) async {
    await tester.pumpWidget(
      _wrapNarrow(
        tester,
        state: SalesOrderDetailState(
          status: SalesOrderDetailStatus.loaded,
          core: t5f6OrderO1(returned: true),
          payment: t5f6PayReturned,
          paymentStatus: SalesOrderDetailSectionStatus.loaded,
          history: t5f6HistoryReturned(),
          historyStatus: SalesOrderDetailSectionStatus.loaded,
          actions: t5f6ActionsPaid,
          actionsStatus: SalesOrderDetailSectionStatus.loaded,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg08_documents_grouped')), findsOneWidget);
    expect(find.byKey(const Key('btn_sg08_receipt')), findsOneWidget);
    expect(find.byKey(const Key('btn_sg08_einvoice')), findsOneWidget);
    expect(find.byKey(const Key('btn_sg08_returns_entry')), findsOneWidget);
    expect(find.byKey(const Key('btn_sg08_history_entry')), findsOneWidget);
    expect(find.text('2 phiếu · Mới nhất 26/11'), findsOneWidget);
  });

  testWidgets('tabs default after', (tester) async {
    var selected = 1;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = SalesOrderDetailState(
      status: SalesOrderDetailStatus.loaded,
      core: t5f6OrderO1(returned: true),
      payment: t5f6PayReturned,
      paymentStatus: SalesOrderDetailSectionStatus.loaded,
      history: t5f6HistoryReturned(),
      historyStatus: SalesOrderDetailSectionStatus.loaded,
      actions: t5f6ActionsPaid,
      actionsStatus: SalesOrderDetailSectionStatus.loaded,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: StatefulBuilder(
          builder: (context, setState) => SalesOrderDetailNarrow(
            state: state,
            selectedTab: selected,
            onTab: (i) => setState(() => selected = i),
            onClose: () {},
            onOpenActions: () {},
            onReturnExchange: () {},
            onCancel: () {},
            onOpenPaymentDebt: () {},
            onOpenReturnList: () {},
            onOpenHistory: () {},
            onOpenReceipt: () {},
            onRetryPayment: () {},
            onRetryHistory: () {},
            onRetryCancellation: () {},
            onRetryLoad: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg08_order_detail_tabs')), findsOneWidget);
    expect(find.text('369.000đ'), findsNWidgets(2));

    await tester.tap(find.text('Đơn gốc'));
    await tester.pumpAndSettle();
    expect(selected, 0);
    expect(find.text('441.000đ'), findsNWidgets(2));
  });

  testWidgets('cancelled', (tester) async {
    await tester.pumpWidget(
      _wrapNarrow(
        tester,
        state: SalesOrderDetailState(
          status: SalesOrderDetailStatus.loaded,
          core: t5f6OrderO5(),
          payment: t5f6PayCancelled,
          paymentStatus: SalesOrderDetailSectionStatus.loaded,
          history: t5f6HistoryCancelled(),
          historyStatus: SalesOrderDetailSectionStatus.loaded,
          cancellation: t5f6CancelReason,
          cancellationStatus: SalesOrderDetailSectionStatus.loaded,
        ),
        onOpenCustomerReceivable: () {},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Đã hủy'), findsOneWidget);
    expect(find.byKey(const Key('card_sg08_cancellation')), findsOneWidget);
    expect(find.text('Phạm Thu Hà · 21/11/2026 15:40'), findsOneWidget);
    expect(find.byKey(const Key('btn_sg08_actions')), findsNothing);
    expect(find.text('Chi tiết thanh toán & công nợ'), findsNothing);
    expect(find.byKey(const Key('btn_sg08_receipt')), findsNothing);
    expect(find.byKey(const Key('btn_sg08_einvoice')), findsNothing);
  });

  testWidgets('sections loading and error', (tester) async {
    var retriedPayment = 0;
    var retriedHistory = 0;
    await tester.pumpWidget(
      _wrapNarrow(
        tester,
        state: SalesOrderDetailState(
          status: SalesOrderDetailStatus.loaded,
          core: t5f6OrderO1(),
          paymentStatus: SalesOrderDetailSectionStatus.loading,
          historyStatus: SalesOrderDetailSectionStatus.loading,
          actionsStatus: SalesOrderDetailSectionStatus.loading,
        ),
        onRetryPayment: () => retriedPayment++,
        onRetryHistory: () => retriedHistory++,
      ),
    );
    await tester.pump();

    expect(find.text('Đang tải thanh toán & công nợ…'), findsOneWidget);
    expect(find.text('Đang tải lịch sử…'), findsOneWidget);
    final actionBtn = tester.widget<VButton>(find.byKey(const Key('btn_sg08_actions')));
    expect(actionBtn.onPressed, isNull);

    await tester.pumpWidget(
      _wrapNarrow(
        tester,
        state: SalesOrderDetailState(
          status: SalesOrderDetailStatus.loaded,
          core: t5f6OrderO1(),
          paymentStatus: SalesOrderDetailSectionStatus.error,
          historyStatus: SalesOrderDetailSectionStatus.error,
          actionsStatus: SalesOrderDetailSectionStatus.error,
        ),
        onRetryPayment: () => retriedPayment++,
        onRetryHistory: () => retriedHistory++,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Không tải được thanh toán & công nợ.'), findsOneWidget);
    expect(find.text('Không tải được lịch sử.'), findsOneWidget);
    final retries = find.text('Thử lại');
    await tester.tap(retries.first);
    await tester.tap(retries.last);
    expect(retriedPayment, 1);
    expect(retriedHistory, 1);
  });

  testWidgets('status views', (tester) async {
    var retried = 0;
    await tester.pumpWidget(
      _wrapNarrow(
        tester,
        state: const SalesOrderDetailState(
          status: SalesOrderDetailStatus.blocked,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_sg08_blocked')), findsOneWidget);
    expect(find.text('Quay lại'), findsOneWidget);

    await tester.pumpWidget(
      _wrapNarrow(
        tester,
        state: const SalesOrderDetailState(
          status: SalesOrderDetailStatus.error,
        ),
        onRetryLoad: () => retried++,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_sg08_error')), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    expect(retried, 1);
  });

  testWidgets('receipt sheet t5ra', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => showSalesResultReceiptSheet(
                ctx,
                subtitle: 'PBH-20261122-ABCD1234 · Đơn DH-000130',
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Phiếu bán hàng'), findsOneWidget);
    expect(find.text('PBH-20261122-ABCD1234 · Đơn DH-000130'), findsOneWidget);
    expect(find.byKey(const Key('btn_receipt_action_view')), findsOneWidget);
    expect(find.byKey(const Key('btn_receipt_action_print')), findsOneWidget);
    expect(find.byKey(const Key('btn_receipt_action_share')), findsOneWidget);
  });
}
