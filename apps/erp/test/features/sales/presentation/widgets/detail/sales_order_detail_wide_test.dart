import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_order_detail_state.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_detail_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont;
import '../../../support/t5f6_sample_detail.dart';

Widget _wrapWide(
  WidgetTester tester, {
  required SalesOrderDetailState state,
  int selectedTab = 1,
  VoidCallback? onCancel,
  VoidCallback? onReturnExchange,
  VoidCallback? onOpenCustomerReceivable,
  Size size = const Size(1280, 800),
  double textScale = 1.0,
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  return MaterialApp(
    theme: VTheme.lightTheme,
    home: MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(
        body: Center(
          child: SalesOrderDetailWide(
            state: state,
            selectedTab: selectedTab,
            onTab: (_) {},
            onClose: () {},
            onOpenActions: () {},
            onReturnExchange: onReturnExchange ?? () {},
            onCancel: onCancel ?? () {},
            onOpenPaymentDebt: () {},
            onOpenReturnList: () {},
            onOpenHistory: () {},
            onOpenReceipt: () {},
            onOpenCustomerReceivable: onOpenCustomerReceivable,
            onRetryPayment: () {},
            onRetryHistory: () {},
            onRetryCancellation: () {},
            onRetryLoad: () {},
          ),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() async => loadInterFont());

  testWidgets('head body foot', (tester) async {
    await tester.pumpWidget(
      _wrapWide(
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
    expect(find.text('#DH-000130'), findsOneWidget);
    expect(find.text('Sản phẩm'), findsOneWidget);
    expect(find.text('SL'), findsOneWidget);
    expect(find.text('Đơn giá'), findsOneWidget);
    expect(find.text('Thành tiền'), findsOneWidget);
    expect(find.text('Tổng đơn'), findsOneWidget);
    expect(find.text('441.000đ'), findsNWidgets(2));
    expect(find.text('Xem công nợ của khách'), findsOneWidget);
    expect(
      find.text('Hủy đơn: Đơn đã có thanh toán, vui lòng đổi/trả'),
      findsOneWidget,
    );
    final cancelBtn = tester.widget<VButton>(
      find.byKey(const Key('btn_order_action_cancel')),
    );
    expect(cancelBtn.onPressed, isNull);
  });

  testWidgets('unpaid cancel enabled', (tester) async {
    var cancelled = 0;
    await tester.pumpWidget(
      _wrapWide(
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
        onCancel: () => cancelled++,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Hủy đơn: Đơn đã có thanh toán, vui lòng đổi/trả'),
      findsNothing,
    );
    await tester.tap(find.byKey(const Key('btn_order_action_cancel')));
    expect(cancelled, 1);
  });

  testWidgets('cancelled no foot', (tester) async {
    await tester.pumpWidget(
      _wrapWide(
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
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('btn_order_action_return')), findsNothing);
    expect(find.byKey(const Key('btn_order_action_cancel')), findsNothing);
  });

  testWidgets('1024 no overflow', (tester) async {
    await tester.pumpWidget(
      _wrapWide(
        tester,
        size: const Size(1024, 768),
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
        onOpenCustomerReceivable: () {},
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      _wrapWide(
        tester,
        size: const Size(1280, 800),
        textScale: 1.3,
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
        onOpenCustomerReceivable: () {},
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
