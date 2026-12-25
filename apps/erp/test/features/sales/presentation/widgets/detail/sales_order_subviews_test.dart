import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_order_detail_vm.dart';
import 'package:erp/features/sales/presentation/models/sales_order_settlement/sales_order_payment_vm.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_history_view.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_payment_debt_view.dart';
import 'package:erp/features/sales/presentation/widgets/detail/sales_order_return_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont;
import '../../../support/t5f6_sample_detail.dart';

Widget _wrap(WidgetTester tester, Size size, Widget child) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  return MaterialApp(
    theme: VTheme.lightTheme,
    home: child,
  );
}

void main() {
  setUpAll(() async => loadInterFont());

  testWidgets('payment narrow paid', (tester) async {
    await tester.pumpWidget(
      _wrap(
        tester,
        const Size(390, 844),
        const SalesOrderPaymentDebtNarrow(
          orderNumber: 'DH-000130',
          customerName: 'Nguyễn Văn Hùng',
          payment: t5f6PayPaid,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg08_payment_debt_page')), findsOneWidget);
    expect(find.textContaining('DH-000130'), findsWidgets);
    expect(find.text('Đã thanh toán'), findsOneWidget);
    expect(find.text('Còn phải thu'), findsOneWidget);
    expect(find.text('0đ'), findsWidgets);
    expect(find.textContaining('Đã thu'), findsOneWidget);
    expect(find.text('Tiền mặt'), findsWidgets);
    expect(find.text('Chuyển khoản'), findsOneWidget);
    expect(find.text('Giao dịch · 1'), findsOneWidget);
    expect(find.text('Thu tiền'), findsOneWidget);
    expect(find.text('+441.000đ'), findsOneWidget);
  });

  testWidgets('payment narrow debt', (tester) async {
    await tester.pumpWidget(
      _wrap(
        tester,
        const Size(390, 844),
        const SalesOrderPaymentDebtNarrow(
          orderNumber: 'DH-000129',
          customerName: 'Trần Thị Mai',
          payment: t5f6PayDebt,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Hẹn thanh toán'), findsOneWidget);
    expect(find.textContaining('05/12/2026'), findsOneWidget);
    expect(find.byKey(const Key('wgt_sg08_payment_debt_transactions')), findsNothing);
    final warning = VTheme.lightTheme.extension<VColorScheme>()!.warning;
    final amt = tester.widget<Text>(find.text('441.000đ').first);
    expect(amt.style?.color, warning);
  });

  testWidgets('payment returned direction', (tester) async {
    await tester.pumpWidget(
      _wrap(
        tester,
        const Size(390, 844),
        const SalesOrderPaymentDebtNarrow(
          orderNumber: 'DH-000130',
          customerName: 'Nguyễn Văn Hùng',
          payment: t5f6PayReturned,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Từ phiếu đổi/trả DT-000014'), findsOneWidget);
    expect(find.text('Khách trả thêm'), findsOneWidget);
    expect(find.text('+23.000đ'), findsWidgets);
    expect(find.text('Từ phiếu đổi/trả DT-000012'), findsOneWidget);
    expect(find.text('Hoàn cho khách'), findsOneWidget);
    expect(find.text('−95.000đ'), findsWidgets);

    final y14 = tester.getTopLeft(find.text('Từ phiếu đổi/trả DT-000014')).dy;
    final y12 = tester.getTopLeft(find.text('Từ phiếu đổi/trả DT-000012')).dy;
    expect(y14, lessThan(y12));
  });

  testWidgets('payment slip fallback', (tester) async {
    const legacyPay = SalesOrderPaymentVm(
      orderTotalMinor: 346000,
      paidTotalMinor: 346000,
      outstandingMinor: 0,
      paidCashAmountMinor: 346000,
      paidBankAmountMinor: 0,
      settlementStatus: SalesSettlementStatus.fullyPaid,
      hasMoreTransactions: false,
      returnSlipBreakdowns: [
        SalesOrderPaymentReturnSlipBreakdownVm(
          slipNumber: 'DT-000012',
          customerPaysExtraMinor: 0,
          netDifferenceMinor: null,
        ),
      ],
      transactions: [],
    );
    await tester.pumpWidget(
      _wrap(
        tester,
        const Size(390, 844),
        const SalesOrderPaymentDebtNarrow(
          orderNumber: 'DH-000130',
          customerName: 'Nguyễn Văn Hùng',
          payment: legacyPay,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Không chênh lệch'), findsOneWidget);
  });

  testWidgets('payment offset', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    String? pushedId;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const SalesOrderPaymentDebtNarrow(
            orderNumber: 'DH-000129',
            customerName: 'Trần Thị Mai',
            payment: t5f6PayOffset,
          ),
        ),
        GoRoute(
          path: '/orders/:id',
          builder: (_, s) {
            pushedId = s.pathParameters['id'];
            return const Scaffold(body: Text('counterpart'));
          },
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    expect(find.text('Đã cấn trừ'), findsOneWidget);
    expect(find.text('120.000đ'), findsOneWidget);
    expect(find.text('Cấn trừ'), findsOneWidget);
    expect(find.text('Từ DH-000118'), findsOneWidget);
    await tester.tap(find.byKey(const Key('wgt_sg09b_offset_tx_txo1')));
    await tester.pumpAndSettle();
    expect(pushedId, 'o118');
  });

  testWidgets('payment wide grid', (tester) async {
    await tester.pumpWidget(
      _wrap(
        tester,
        const Size(1280, 800),
        Scaffold(
          body: Center(
            child: SalesOrderPaymentDebtWide(
              orderNumber: 'DH-000130',
              customerName: 'Nguyễn Văn Hùng',
              payment: t5f6PayPaid,
              onBack: () {},
              onClose: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tình trạng hiện tại'), findsOneWidget);
    expect(find.text('Trạng thái'), findsOneWidget);
    expect(find.text('Đã thanh toán'), findsOneWidget);
    expect(find.text('Đã thanh toán (Tiền mặt)'), findsOneWidget);
    expect(find.text('Thu tiền · Tiền mặt'), findsOneWidget);
  });

  testWidgets('payment wide offset replaces detail', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    String? currentPath;
    final router = GoRouter(
      initialLocation: '/orders/o2',
      routes: [
        GoRoute(
          path: '/orders/:id',
          builder: (ctx, s) {
            currentPath = s.uri.path;
            return Scaffold(
              body: ElevatedButton(
                key: const Key('open_pay'),
                onPressed: () => openSalesOrderPaymentDebt(
                  ctx,
                  orderNumber: 'DH-000129',
                  customerName: 'Trần Thị Mai',
                  payment: t5f6PayOffset,
                  onCloseDetail: () {},
                ),
                child: Text('order ${s.pathParameters['id']}'),
              ),
            );
          },
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_pay')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('wgt_sg09b_offset_tx_txo1')));
    await tester.pumpAndSettle();
    expect(currentPath, '/orders/o118');
  });

  testWidgets('history narrow', (tester) async {
    await tester.pumpWidget(
      _wrap(
        tester,
        const Size(390, 844),
        SalesOrderHistoryNarrow(
          orderNumber: 'DH-000126',
          customerName: 'Đại lý Thuốc thú y Minh Tâm',
          history: t5f6HistoryCancelled(),
          fallbackActorName: 'Phạm Thu Hà',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg08_history_page')), findsOneWidget);
    expect(find.text('Hủy đơn hàng'), findsOneWidget);
    expect(find.text('Hoàn tất đơn hàng'), findsOneWidget);
    expect(find.text('Mới nhất ở trên.'), findsOneWidget);
    expect(find.textContaining('sales_reporting'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Hủy đơn hàng')).dy,
      lessThan(tester.getTopLeft(find.text('Hoàn tất đơn hàng')).dy),
    );
  });

  testWidgets('history wide', (tester) async {
    await tester.pumpWidget(
      _wrap(
        tester,
        const Size(1280, 800),
        Scaffold(
          body: Center(
            child: SalesOrderHistoryWide(
              orderNumber: 'DH-000126',
              customerName: 'Đại lý Thuốc thú y Minh Tâm',
              history: t5f6HistoryCancelled(),
              fallbackActorName: 'Phạm Thu Hà',
              onBack: () {},
              onClose: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('#DH-000126 · Đại lý Thuốc thú y Minh Tâm'), findsOneWidget);
    expect(find.text('Hủy đơn hàng'), findsOneWidget);
  });

  testWidgets('returns narrow', (tester) async {
    await tester.pumpWidget(
      _wrap(
        tester,
        const Size(390, 844),
        SalesOrderReturnListNarrow(
          orderId: 'o1',
          orderNumber: 'DH-000130',
          customerName: 'Nguyễn Văn Hùng',
          returns: t5f6OrderReturnSlips,
          onOpenReturnDetail: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg08_return_list_page')), findsOneWidget);
    expect(find.text('Số lần đổi/trả'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Chênh lệch cộng dồn'), findsOneWidget);
    expect(find.text('−72.000đ'), findsOneWidget);
    expect(find.text('+23.000đ'), findsOneWidget);
    expect(find.text('Hoàn lại khách'), findsOneWidget);
  });

  testWidgets('returns no identity', (tester) async {
    var tapped = 0;
    final slips = [
      SalesReturnExchangeSlipItemVm(
        returnExchangeId: '',
        slipNumber: 'DT-000014',
        typeText: 'Đổi/trả',
        dateFormatted: '26/11/2026 14:02',
        statusText: 'Hoàn tất',
        diffText: 'Khách trả thêm 23.000đ',
        differenceMinor: 23000,
        completedAt: DateTime.utc(2026, 11, 26, 7, 2),
      ),
      t5f6Slip12,
    ];
    await tester.pumpWidget(
      _wrap(
        tester,
        const Size(390, 844),
        SalesOrderReturnListNarrow(
          orderId: 'o1',
          orderNumber: 'DH-000130',
          customerName: 'Nguyễn Văn Hùng',
          returns: slips,
          onOpenReturnDetail: (_) => tapped++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final opacity = tester.widget<Opacity>(
      find.ancestor(of: find.text('DT-000014'), matching: find.byType(Opacity)).first,
    );
    expect(opacity.opacity, 0.5);
    await tester.tap(find.text('DT-000014'));
    expect(tapped, 0);
  });

  testWidgets('returns wide table', (tester) async {
    await tester.pumpWidget(
      _wrap(
        tester,
        const Size(1280, 800),
        Scaffold(
          body: Center(
            child: SalesOrderReturnListWide(
              orderId: 'o1',
              orderNumber: 'DH-000130',
              customerName: 'Nguyễn Văn Hùng',
              returns: t5f6OrderReturnSlips,
              onOpenReturnDetail: (_) {},
              onBack: () {},
              onClose: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Các lần đổi/trả (2)'), findsOneWidget);
    expect(find.text('Số phiếu'), findsOneWidget);
    expect(find.text('Thời gian'), findsOneWidget);
    expect(find.text('Trạng thái'), findsOneWidget);
    expect(find.text('Chênh lệch'), findsOneWidget);
    expect(find.text('Hoàn lại 95.000đ'), findsOneWidget);
  });

  testWidgets('sub dialog back vs close', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var detailClosed = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              key: const Key('open_sub'),
              onPressed: () => openSalesOrderHistory(
                ctx,
                orderNumber: 'DH-000130',
                customerName: 'Nguyễn Văn Hùng',
                history: t5f6HistoryDefault(),
                onCloseDetail: () => detailClosed++,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open_sub')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_sg08_history_page')), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_sg09_sub_back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_sg08_history_page')), findsNothing);
    expect(detailClosed, 0);

    await tester.tap(find.byKey(const Key('open_sub')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_sg09_sub_close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_sg08_history_page')), findsNothing);
    expect(detailClosed, 1);
  });
}
