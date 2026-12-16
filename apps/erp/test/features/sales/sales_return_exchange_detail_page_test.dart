import 'dart:typed_data';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/data/return_exchange_repository.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_detail_state.dart';
import 'package:erp/features/sales/presentation/navigation/sales_typed_routes.dart';
import 'package:erp/features/sales/presentation/pages/sales_return_exchange_detail_page.dart';
import 'package:erp/features/sales/presentation/routing/sales_subroute_page.dart';
import 'package:erp/features/sales/presentation/support/sales_return_slip_pdf_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../iam/support/iam_test_session.dart';
import 'support/fake_return_exchange_repository.dart';
import 'support/fake_sales_order_repository.dart';
import 'support/t5f8_sample_slips.dart';

void main() {
  late FakeReturnExchangeRepository returnExchange;
  late FakeSalesOrderRepository orders;

  setUp(() async {
    await GetIt.instance.reset();
    returnExchange = FakeReturnExchangeRepository()..detailResult = t5f8CollectSlip();
    orders = FakeSalesOrderRepository()
      ..detailResult = t5f8SampleOrderDetail()
      ..returnSummaryResult = SalesOrderReturnSummaryDto(
        salesOrderId: 'o1',
        returns: const [],
      );
    GetIt.instance.registerSingleton<ReturnExchangeRepository>(returnExchange);
    GetIt.instance.registerSingleton<SalesOrderRepository>(orders);
    GetIt.instance.registerSingleton<SessionController>(
      testSessionController(tenantId: 'tenant-1', userId: 'actor-1'),
    );
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  Future<void> pumpDetail(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    SalesReturnSlipPdfController? controller,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: SalesReturnExchangeDetailPage(
          key: UniqueKey(),
          orderId: 'o1',
          returnExchangeId: 'r2',
          pdfController: controller,
          slipPreview: (_) => const Text('fake-preview'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders slip detail sections from authoritative detail', (tester) async {
    await pumpDetail(tester);

    expect(find.byKey(const Key('wgt_sg13_return_detail_page')), findsOneWidget);
    expect(find.text('Chi tiết phiếu đổi/trả'), findsOneWidget);
    expect(find.byKey(const Key('wgt_sg13_detail_reference')), findsOneWidget);
    expect(find.textContaining('DT-000014'), findsOneWidget);
    expect(find.text('Hoàn tất'), findsOneWidget);
    expect(find.text('Nguyễn Văn Hùng'), findsOneWidget);
    expect(find.text('Khách trả thêm'), findsOneWidget);
    expect(find.text('Đơn hàng nguồn DH-000130'), findsOneWidget);
    expect(find.text('Đã trả một phần'), findsOneWidget);
    expect(find.text('Amoxicillin 500mg'), findsOneWidget);
    expect(find.text('Frontline Plus cho chó 10–20kg'), findsOneWidget);
    expect(find.byKey(const Key('btn_return_detail_actions')), findsNothing);
    expect(find.byKey(const Key('btn_return_action_view')), findsOneWidget);
    expect(find.byKey(const Key('btn_return_action_share')), findsOneWidget);
  });

  testWidgets('share button generates once and shares', (tester) async {
    var genCalls = 0;
    var shareCalls = 0;
    final controller = SalesReturnSlipPdfController(
      state: const SalesReturnExchangeDetailState(
        orderId: 'o1',
        returnExchangeId: 'r2',
      ),
      generate: (_) async {
        genCalls++;
        return Uint8List.fromList([1, 2, 3]);
      },
      printPdf: ({required context, required bytes, required name}) async {},
      sharePdf: ({required context, required bytes, required filename}) async {
        shareCalls++;
      },
    );
    addTearDown(controller.dispose);

    await pumpDetail(tester, controller: controller);

    await tester.tap(find.byKey(const Key('btn_return_action_share')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_return_action_share')));
    await tester.pumpAndSettle();

    expect(genCalls, 1);
    expect(shareCalls, 2);
  });

  testWidgets('narrow hero collect warns amount', (tester) async {
    await pumpDetail(tester);

    expect(find.text('Khách trả thêm'), findsOneWidget);
    final amountText = tester.widget<Text>(find.text('23.000đ'));
    expect(amountText.style?.color, VColorScheme.light.warning);
    expect(find.text('125.000đ'), findsWidgets);
    expect(find.text('148.000đ'), findsWidgets);
  });

  testWidgets('narrow refund amount is brand', (tester) async {
    returnExchange.detailResult = t5f8RefundSlip();
    await pumpDetail(tester);

    expect(find.text('Hoàn trả khách'), findsOneWidget);
    final amountText = tester.widget<Text>(find.text('95.000đ').first);
    expect(amountText.style?.color, VColorScheme.light.textBrand);
  });

  testWidgets('entitled when offset only', (tester) async {
    returnExchange.detailResult = t5f8OffsetSlip();
    await pumpDetail(tester, size: const Size(390, 844));
    expect(find.text('Khách được hưởng'), findsOneWidget);

    await pumpDetail(tester, size: const Size(1280, 800));
    expect(find.text('Khách được hưởng'), findsOneWidget);
  });

  testWidgets('wide dialog is 640 over previous page', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/prev',
      routes: [
        GoRoute(
          path: '/prev',
          builder: (_, _) => Scaffold(
            body: Center(
              child: TextButton(
                key: const Key('open_detail'),
                onPressed: () => const SalesReturnDetailRoute(
                  orderId: 'o1',
                  returnExchangeId: 'r2',
                ).push(tester.element(find.byKey(const Key('open_detail')))),
                child: const Text('prev-screen'),
              ),
            ),
          ),
        ),
        GoRoute(
          name: 'sales.orders.returns.detail',
          path: '/sales/orders/:orderId/returns/:returnExchangeId/detail',
          pageBuilder: (context, state) => SalesSubroutePage<void>(
            key: state.pageKey,
            name: 'sales.orders.returns.detail',
            maxWidth: 640,
            maxHeightFactor: 0.9,
            radius: VRadius.sheet,
            child: SalesReturnExchangeDetailPage(
              orderId: state.pathParameters['orderId']!,
              returnExchangeId: state.pathParameters['returnExchangeId']!,
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_detail')));
    await tester.pumpAndSettle();

    expect(find.text('prev-screen'), findsOneWidget);
    final boxSize = tester.getSize(find.byKey(const Key('wgt_sg13_return_detail_page')));
    expect(boxSize.width, lessThanOrEqualTo(640));
  });

  testWidgets('wide back returns to slips dialog', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/sales/orders/o1',
      routes: [
        GoRoute(
          name: 'sales.orders.detail',
          path: '/sales/orders/:orderId',
          builder: (context, _) => Scaffold(
            body: Center(
              child: TextButton(
                key: const Key('open_slips_dialog'),
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    useRootNavigator: false,
                    builder: (dialogCtx) => AlertDialog(
                      title: const Text('slips-dialog-600'),
                      actions: [
                        TextButton(
                          key: const Key('open_return_640'),
                          onPressed: () =>
                              context.push('/sales/orders/o1/returns/r2/detail'),
                          child: const Text('open'),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text('order-detail-900'),
              ),
            ),
          ),
        ),
        GoRoute(
          name: 'sales.orders.returns.detail',
          path: '/sales/orders/:orderId/returns/:returnExchangeId/detail',
          pageBuilder: (context, state) => SalesSubroutePage<void>(
            key: state.pageKey,
            name: 'sales.orders.returns.detail',
            maxWidth: 640,
            maxHeightFactor: 0.9,
            radius: VRadius.sheet,
            child: SalesReturnExchangeDetailPage(
              orderId: state.pathParameters['orderId']!,
              returnExchangeId: state.pathParameters['returnExchangeId']!,
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_slips_dialog')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open_return_640')));
    await tester.pumpAndSettle();

    // Ensure SG-15 back button is hittable (not buried underneath dialog).
    expect(find.byKey(const Key('btn_return_detail_back')).hitTestable(), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_return_detail_back')));
    await tester.pumpAndSettle();

    expect(find.text('slips-dialog-600'), findsOneWidget);
    expect(find.byKey(const Key('wgt_sg13_return_detail_page')), findsNothing);
  });

  testWidgets('wide close returns to order detail', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/sales/orders/o1',
      routes: [
        GoRoute(
          name: 'sales.orders.detail',
          path: '/sales/orders/:orderId',
          builder: (context, _) => Scaffold(
            body: Center(
              child: TextButton(
                key: const Key('open_return_640'),
                onPressed: () =>
                    context.push('/sales/orders/o1/returns/r2/detail'),
                child: const Text('order-detail-900'),
              ),
            ),
          ),
        ),
        GoRoute(
          name: 'sales.orders.returns.detail',
          path: '/sales/orders/:orderId/returns/:returnExchangeId/detail',
          pageBuilder: (context, state) => SalesSubroutePage<void>(
            key: state.pageKey,
            name: 'sales.orders.returns.detail',
            maxWidth: 640,
            child: SalesReturnExchangeDetailPage(
              orderId: state.pathParameters['orderId']!,
              returnExchangeId: state.pathParameters['returnExchangeId']!,
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_return_640')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_return_detail_close')));
    await tester.pumpAndSettle();

    expect(find.text('order-detail-900'), findsOneWidget);
  });

  testWidgets('wide close from result pops to result', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/result',
      routes: [
        GoRoute(
          path: '/result',
          builder: (context, _) => Scaffold(
            body: Center(
              child: TextButton(
                key: const Key('open_return_640'),
                onPressed: () =>
                    context.push('/sales/orders/o1/returns/r2/detail'),
                child: const Text('result-screen'),
              ),
            ),
          ),
        ),
        GoRoute(
          name: 'sales.orders.returns.detail',
          path: '/sales/orders/:orderId/returns/:returnExchangeId/detail',
          pageBuilder: (context, state) => SalesSubroutePage<void>(
            key: state.pageKey,
            name: 'sales.orders.returns.detail',
            maxWidth: 640,
            child: SalesReturnExchangeDetailPage(
              orderId: state.pathParameters['orderId']!,
              returnExchangeId: state.pathParameters['returnExchangeId']!,
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_return_640')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_return_detail_close')));
    await tester.pumpAndSettle();

    expect(find.text('result-screen'), findsOneWidget);
  });

  testWidgets('deep link back and scrim tap go to order detail', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/sales/orders/o1/returns/r2/detail',
      routes: [
        GoRoute(
          name: 'sales.orders.detail',
          path: '/orders/:orderId',
          builder: (_, _) => const Scaffold(body: Text('order-detail-target')),
        ),
        GoRoute(
          name: 'sales.orders.returns.detail',
          path: '/sales/orders/:orderId/returns/:returnExchangeId/detail',
          pageBuilder: (context, state) => SalesSubroutePage<void>(
            key: state.pageKey,
            name: 'sales.orders.returns.detail',
            maxWidth: 640,
            onDismiss: () => const SalesOrderDetailRoute(orderId: 'o1').go(context),
            child: SalesReturnExchangeDetailPage(
              orderId: state.pathParameters['orderId']!,
              returnExchangeId: state.pathParameters['returnExchangeId']!,
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sales_subroute_scrim')), warnIfMissed: false);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text('order-detail-target'), findsOneWidget);
  });

  testWidgets('narrow back returns to previous page', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/prev',
      routes: [
        GoRoute(
          path: '/prev',
          builder: (context, _) => Scaffold(
            body: Center(
              child: TextButton(
                key: const Key('open_detail'),
                onPressed: () =>
                    context.push('/sales/orders/o1/returns/r2/detail'),
                child: const Text('prev-screen'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/sales/orders/:orderId/returns/:returnExchangeId/detail',
          builder: (_, state) => SalesReturnExchangeDetailPage(
            orderId: state.pathParameters['orderId']!,
            returnExchangeId: state.pathParameters['returnExchangeId']!,
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_detail')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_return_detail_back')));
    await tester.pumpAndSettle();

    expect(find.text('prev-screen'), findsOneWidget);
  });

  testWidgets('customer row walk-in is not tappable', (tester) async {
    orders.detailResult = t5f8SampleOrderDetail(walkIn: true);
    await pumpDetail(tester);

    expect(find.text('Khách lẻ'), findsOneWidget);
    expect(find.byKey(const Key('btn_return_detail_customer')), findsNothing);
  });

  testWidgets('source order sub text partial / full / hidden', (tester) async {
    orders.detailResult = t5f8SampleOrderDetail(
      returnStatus: SalesOrderReturnProjectionStatus.partiallyReturned,
    );
    await pumpDetail(tester);
    expect(find.text('Đã trả một phần'), findsOneWidget);

    orders.detailResult = t5f8SampleOrderDetail(
      returnStatus: SalesOrderReturnProjectionStatus.fullyReturned,
    );
    await pumpDetail(tester);
    expect(find.text('Đã trả hết'), findsOneWidget);

    orders.detailResult = t5f8SampleOrderDetail(
      returnStatus: SalesOrderReturnProjectionStatus.none,
    );
    await pumpDetail(tester);
    expect(find.text('Đã trả một phần'), findsNothing);
    expect(find.text('Đã trả hết'), findsNothing);
  });

  testWidgets('toast on pdf failure hides raw error', (tester) async {
    final controller = SalesReturnSlipPdfController(
      state: const SalesReturnExchangeDetailState(
        orderId: 'o1',
        returnExchangeId: 'r2',
      ),
      generate: (_) async => throw Exception('raw-boom'),
      printPdf: ({required context, required bytes, required name}) async {},
      sharePdf: ({required context, required bytes, required filename}) async {},
    );
    addTearDown(controller.dispose);

    await pumpDetail(tester, size: const Size(390, 844), controller: controller);
    await tester.tap(find.byKey(const Key('btn_return_action_share')));
    await tester.pumpAndSettle();

    expect(
      find.text('Không tạo được file PDF. Vui lòng thử lại.'),
      findsOneWidget,
    );
    expect(find.textContaining('raw-boom'), findsNothing);
  });
}
