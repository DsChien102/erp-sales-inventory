import 'dart:async';
import 'dart:typed_data';

import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/data/return_exchange_repository.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_detail_state.dart';
import 'package:erp/features/sales/presentation/pages/sales_return_exchange_result_page.dart';
import 'package:erp/features/sales/presentation/support/sales_return_slip_pdf_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../iam/support/iam_test_session.dart';
import 'support/fake_return_exchange_repository.dart';
import 'support/fake_sales_order_repository.dart';
import 'support/sales_contract_error.dart';
import 'support/t5f8_sample_slips.dart';

void main() {
  late FakeReturnExchangeRepository returnExchange;
  late FakeSalesOrderRepository orders;

  setUp(() async {
    await GetIt.instance.reset();
    returnExchange = FakeReturnExchangeRepository()..detailResult = _detail();
    orders = FakeSalesOrderRepository()
      ..detailResult = _orderDetail()
      ..returnSummaryResult = SalesOrderReturnSummaryDto(
        salesOrderId: 'order-1',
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

  Future<void> pumpResult(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    SalesReturnSlipPdfController? controller,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: SalesReturnExchangeResultPage(
          orderId: 'order-1',
          returnExchangeId: 'return-1',
          pdfController: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('loads authoritative result without demo customer defaults', (tester) async {
    await pumpResult(tester);

    expect(find.byKey(const Key('wgt_sg13_return_result_page')), findsOneWidget);
    expect(find.text('Kết quả đổi/trả'), findsOneWidget);
    expect(find.text('Đã ghi nhận đổi/trả'), findsOneWidget);
    expect(find.textContaining('RE-1'), findsOneWidget);
    expect(find.text('Khách A'), findsOneWidget);
    expect(find.textContaining('Nguyễn Văn An'), findsNothing);
    expect(find.text('0903 456 789'), findsNothing);
    expect(returnExchange.detailCalls, hasLength(1));
  });

  testWidgets('result shows offset rows', (tester) async {
    returnExchange.detailResult = _detail(offsetMinor: 500000);
    await pumpResult(tester, size: const Size(1280, 800));

    expect(find.text('Cấn trừ vào DH-002: 500.000đ'), findsOneWidget);
    expect(find.textContaining('DH-003'), findsNothing);
    expect(find.text('Xem công nợ của khách'), findsOneWidget);
  });

  testWidgets('result shows actual split after untick', (tester) async {
    returnExchange.detailResult = _detail(refundMinor: 500000);
    await pumpResult(tester, size: const Size(1280, 800));

    expect(find.text('Hoàn cho khách: 500.000đ'), findsOneWidget);
    expect(find.textContaining('Cấn trừ vào'), findsNothing);
    expect(find.text('Xem công nợ của khách'), findsNothing);
  });

  testWidgets('shows failure state without fabricated slip number', (tester) async {
    returnExchange.detailError = salesContractError(
      'DEPENDENCY_UNAVAILABLE',
      message: 'Không tải được kết quả.',
    );

    await pumpResult(tester);

    expect(find.byKey(const Key('wgt_sg13_failure')), findsOneWidget);
    expect(find.text('Không tải được kết quả đổi/trả'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
    expect(find.textContaining('DT-00018'), findsNothing);
  });

  testWidgets('result_body_has_no_complete_button', (tester) async {
    returnExchange.detailResult = _detail(completionReady: true);
    await pumpResult(tester);

    expect(find.byKey(const Key('wgt_sg13_return_result_page')), findsOneWidget);
    expect(find.text('Hoàn tất phiếu'), findsNothing);
    expect(find.byKey(const Key('btn_sg13_complete')), findsNothing);
  });

  testWidgets('no back button and system back goes home', (tester) async {
    for (final size in const [Size(390, 844), Size(1280, 800)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(body: Text('home-page')),
          ),
          GoRoute(
            path: '/result',
            builder: (_, _) => const SalesReturnExchangeResultPage(
              orderId: 'order-1',
              returnExchangeId: 'return-1',
            ),
          ),
        ],
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      router.push('/result');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('btn_return_result_back')), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('home-page'), findsOneWidget);

      router.dispose();
    }
    tester.view.reset();
  });

  testWidgets('processing strip warns and disables slip actions', (tester) async {
    returnExchange.detailResult = t5f8CollectSlip(status: ReturnExchangeStatus.processing);
    orders.detailResult = t5f8SampleOrderDetail();

    // Narrow
    await pumpResult(tester, size: const Size(390, 844));
    expect(find.text('Đang xử lý đổi/trả'), findsOneWidget);
    expect(find.text('Đang đồng bộ dữ liệu'), findsNothing);
    final narrowViewOpacity = tester.widget<Opacity>(
      find.ancestor(
        of: find.byKey(const Key('btn_sg13_view_slip')),
        matching: find.byType(Opacity),
      ).first,
    );
    expect(narrowViewOpacity.opacity, lessThan(1));

    // Wide
    await pumpResult(tester, size: const Size(1280, 800));
    expect(find.text('Đang xử lý đổi/trả'), findsOneWidget);
    expect(find.text('Đang đồng bộ dữ liệu'), findsNothing);
    final wideBtn = tester.widget<TextButton>(find.byKey(const Key('btn_sg13_view_slip')));
    expect(wideBtn.onPressed, isNull);
  });

  testWidgets('narrow offset shows receivable row and no-arising pay', (tester) async {
    returnExchange.detailResult = t5f8OffsetSlip();
    orders.detailResult = t5f8SampleOrderDetail();
    await pumpResult(tester, size: const Size(390, 844));

    expect(find.byKey(const Key('btn_return_result_view_receivable')), findsOneWidget);
    expect(find.text('Cấn trừ vào DH-000118'), findsOneWidget);
    expect(find.text('Cấn trừ vào DH-000122'), findsOneWidget);
    expect(find.text('Thu/hoàn tiền'), findsOneWidget);
    expect(find.text('Không phát sinh'), findsNWidgets(2));
  });

  testWidgets('wide offset shows zero refund and receivable button', (tester) async {
    returnExchange.detailResult = t5f8OffsetSlip();
    orders.detailResult = t5f8SampleOrderDetail();
    await pumpResult(tester, size: const Size(1280, 800));

    expect(find.text('Hoàn cho khách: 0đ'), findsOneWidget);
    expect(find.byKey(const Key('btn_return_result_view_receivable')), findsOneWidget);
  });

  testWidgets('narrow view slip opens preview', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/sales/orders/order-1/returns/return-1/result',
      routes: [
        GoRoute(
          path: '/sales/orders/:orderId/returns/:returnExchangeId/result',
          builder: (_, state) => SalesReturnExchangeResultPage(
            orderId: state.pathParameters['orderId']!,
            returnExchangeId: state.pathParameters['returnExchangeId']!,
          ),
        ),
        GoRoute(
          path: '/sales/orders/:orderId/returns/:returnExchangeId/preview',
          builder: (_, _) => const Scaffold(body: Text('preview-screen')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_sg13_view_slip')));
    await tester.pumpAndSettle();
    expect(find.text('preview-screen'), findsOneWidget);
  });

  testWidgets('wide view slip opens detail', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/sales/orders/order-1/returns/return-1/result',
      routes: [
        GoRoute(
          path: '/sales/orders/:orderId/returns/:returnExchangeId/result',
          builder: (_, state) => SalesReturnExchangeResultPage(
            orderId: state.pathParameters['orderId']!,
            returnExchangeId: state.pathParameters['returnExchangeId']!,
          ),
        ),
        GoRoute(
          path: '/sales/orders/:orderId/returns/:returnExchangeId/detail',
          builder: (_, _) => const Scaffold(body: Text('detail-screen')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_sg13_view_slip')));
    await tester.pumpAndSettle();
    expect(find.text('detail-screen'), findsOneWidget);
  });

  testWidgets('narrow tiles print and share via controller', (tester) async {
    var printCalls = 0;
    var shareCalls = 0;
    final controller = SalesReturnSlipPdfController(
      state: const SalesReturnExchangeDetailState(
        orderId: 'order-1',
        returnExchangeId: 'return-1',
      ),
      generate: (_) async => Uint8List.fromList([1, 2]),
      printPdf: ({required context, required bytes, required name}) async {
        printCalls++;
      },
      sharePdf: ({required context, required bytes, required filename}) async {
        shareCalls++;
      },
    );
    addTearDown(controller.dispose);

    await pumpResult(tester, size: const Size(390, 844), controller: controller);

    await tester.tap(find.byKey(const Key('btn_sg13_print_slip')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_sg13_share_slip')));
    await tester.pumpAndSettle();

    expect(printCalls, 1);
    expect(shareCalls, 1);
  });

  testWidgets('loading keeps footer', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final gate = Completer<void>();
    await GetIt.instance.unregister<ReturnExchangeRepository>();
    GetIt.instance.registerSingleton<ReturnExchangeRepository>(
      _NeverCompletingReturnExchangeRepository(gate),
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: SalesReturnExchangeResultPage(
          orderId: 'order-1',
          returnExchangeId: 'return-1',
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('wgt_sg13_loading')), findsOneWidget);
    expect(find.byKey(const Key('btn_return_result_go_home')), findsOneWidget);
    expect(find.byKey(const Key('btn_return_result_view_detail')), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('not found has no retry', (tester) async {
    returnExchange.detailError = salesContractError('NOT_FOUND', message: 'Not found');

    await pumpResult(tester, size: const Size(390, 844));
    expect(find.byKey(const Key('wgt_sg13_not_found')), findsOneWidget);
    expect(find.byKey(const Key('btn_sg13_retry')), findsNothing);

    await pumpResult(tester, size: const Size(1280, 800));
    expect(find.byKey(const Key('wgt_sg13_not_found')), findsOneWidget);
    expect(find.byKey(const Key('btn_sg13_retry')), findsNothing);
  });

  testWidgets('walk-in shows Khách lẻ', (tester) async {
    orders.detailResult = t5f8SampleOrderDetail(walkIn: true);
    await pumpResult(tester, size: const Size(390, 844));
    expect(find.text('Khách lẻ'), findsOneWidget);
    expect(find.text('Không có số điện thoại'), findsOneWidget);
  });
}

final class _NeverCompletingReturnExchangeRepository
    extends FakeReturnExchangeRepository {
  _NeverCompletingReturnExchangeRepository(this.gate);

  final Completer<void> gate;

  @override
  Future<ReturnExchangeDetailDto> getDetail({required String returnExchangeId}) async {
    await gate.future;
    return _detail();
  }
}

SalesOrderDetailDto _orderDetail() {
  return SalesOrderDetailDto(
    order: const SalesOrderDto(
      salesOrderId: 'order-1',
      orderNumber: 'SO-1',
      version: 7,
      lifecycleStatus: SalesOrderLifecycleStatus.completed,
      lockStatus: SalesOrderLockStatus.unlocked,
      total: MoneyDto(amountMinor: 1000000, currencyCode: 'VND'),
    ),
    committedAt: DateTime.utc(2026, 8, 12),
    store: const StoreSnapshotDto(
      storeId: 'store-1',
      storeCode: 'HCM-01',
      displayName: 'Chi nhánh 1',
    ),
    seller: const ActorSnapshotDto(actorId: 'actor-1', displayName: 'Minh'),
    customer: const CustomerSnapshotDto(
      customerId: 'customer-1',
      displayName: 'Khách A',
    ),
    lines: const [],
  );
}

ReturnExchangeDetailDto _detail({
  bool completionReady = false,
  int offsetMinor = 0,
  int refundMinor = 0,
}) {
  final plan = ReturnExchangeSettlementPlanDto(
    currencyCode: 'VND',
    netDifferenceMinor: -(offsetMinor + refundMinor),
    collectAmountMinor: 0,
    refundAmountMinor: refundMinor,
    receivableCreateAmountMinor: 0,
    receivableReverseAmountMinor: 0,
    processedCollectMinor: 0,
    processedRefundMinor: refundMinor,
    pendingReceivableCreateMinor: 0,
    pendingReceivableReverseMinor: 0,
    remainderCollectMinor: 0,
    remainderRefundMinor: 0,
    sourceOrderVersion: 7,
    sourceSettlementVersion: 3,
    offsetAmountMinor: offsetMinor,
    offsetCandidates: [
      ReturnExchangeOffsetCandidateDto(
        salesOrderId: 'o2',
        orderCode: 'DH-002',
        completedAt: DateTime.utc(2026, 11, 1),
        outstandingMinor: 2000000,
        offsetAmountMinor: offsetMinor,
        overdueDays: 0,
        settlementVersion: 1,
      ),
      ReturnExchangeOffsetCandidateDto(
        salesOrderId: 'o3',
        orderCode: 'DH-003',
        completedAt: DateTime.utc(2026, 11, 2),
        outstandingMinor: 6000000,
        offsetAmountMinor: 0,
        overdueDays: 0,
        settlementVersion: 1,
      ),
    ],
  );
  final valuation = ReturnExchangeValuationDto(
    returnValue: const MoneyDto(amountMinor: 100000, currencyCode: 'VND'),
    exchangeValue: const MoneyDto(amountMinor: 100000, currencyCode: 'VND'),
    settlementDifference: MoneyDto(amountMinor: plan.netDifferenceMinor, currencyCode: 'VND'),
    settlementPlan: plan,
    sourceOrderVersion: 7,
  );
  return ReturnExchangeDetailDto(
    result: const ReturnExchangeResultDto(
      returnExchangeId: 'return-1',
      salesOrderId: 'order-1',
      version: 2,
      status: ReturnExchangeStatus.confirmed,
    ),
    referenceNumber: 'RE-1',
    entrySource: ReturnExchangeEntrySource.standard,
    createdAt: DateTime.utc(2026, 8, 13),
    confirmedByActorId: 'actor-1',
    confirmedAt: DateTime.utc(2026, 8, 13, 10),
    completedAt: null,
    lines: const [],
    valuation: valuation,
    settlementPlan: plan,
    completionReady: completionReady,
  );
}
