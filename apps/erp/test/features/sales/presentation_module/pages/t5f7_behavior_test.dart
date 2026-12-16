import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/data/return_exchange_repository.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/presentation/pages/sales_return_exchange_create_page.dart';
import 'package:erp/features/sales/presentation/pages/sales_return_exchange_settlement_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../iam/support/iam_test_session.dart';
import '../../support/fake_return_exchange_repository.dart';
import '../../support/fake_sales_order_repository.dart';
import '../../support/sales_contract_error.dart';

void main() {
  late FakeReturnExchangeRepository returnRepo;
  late FakeSalesOrderRepository orderRepo;

  SalesOrderDetailDto _orderDetail({
    String id = 'ord_123',
    String orderNumber = 'DH-000130',
    int version = 7,
  }) {
    return SalesOrderDetailDto(
      order: SalesOrderDto(
        salesOrderId: id,
        orderNumber: orderNumber,
        version: version,
        lifecycleStatus: SalesOrderLifecycleStatus.completed,
        lockStatus: SalesOrderLockStatus.unlocked,
        total: const MoneyDto(amountMinor: 250000, currencyCode: 'VND'),
      ),
      committedAt: DateTime.utc(2026, 11, 20),
      store: const StoreSnapshotDto(
        storeId: 'store-demo',
        storeCode: 'HCM-01',
        displayName: 'Chi nhánh 1',
      ),
      seller: const ActorSnapshotDto(actorId: 'user-demo', displayName: 'Minh'),
      customer: const CustomerSnapshotDto(
        customerId: 'cus-1',
        displayName: 'Nguyễn Văn Hùng',
        phoneNumber: '0912345678',
      ),
      lines: const [],
    );
  }

  ReturnExchangeValuationDto _collectValuation({int collectMinor = 23000}) {
    final plan = ReturnExchangeSettlementPlanDto(
      currencyCode: 'VND',
      netDifferenceMinor: collectMinor,
      collectAmountMinor: collectMinor,
      refundAmountMinor: 0,
      receivableCreateAmountMinor: 0,
      receivableReverseAmountMinor: 0,
      processedCollectMinor: 0,
      processedRefundMinor: 0,
      pendingReceivableCreateMinor: 0,
      pendingReceivableReverseMinor: 0,
      remainderCollectMinor: collectMinor,
      remainderRefundMinor: 0,
      sourceOrderVersion: 7,
      sourceSettlementVersion: 3,
    );
    return ReturnExchangeValuationDto(
      returnValue: const MoneyDto(amountMinor: 125000, currencyCode: 'VND'),
      exchangeValue: MoneyDto(amountMinor: 125000 + collectMinor, currencyCode: 'VND'),
      settlementDifference: MoneyDto(amountMinor: collectMinor, currencyCode: 'VND'),
      settlementPlan: plan,
      sourceOrderVersion: 7,
    );
  }

  ReturnExchangeValuationDto _offsetValuation() {
    final plan = ReturnExchangeSettlementPlanDto(
      currencyCode: 'VND',
      netDifferenceMinor: -95000,
      collectAmountMinor: 0,
      refundAmountMinor: 95000,
      receivableCreateAmountMinor: 0,
      receivableReverseAmountMinor: 0,
      processedCollectMinor: 0,
      processedRefundMinor: 0,
      pendingReceivableCreateMinor: 0,
      pendingReceivableReverseMinor: 0,
      remainderCollectMinor: 0,
      remainderRefundMinor: 95000,
      sourceOrderVersion: 7,
      sourceSettlementVersion: 3,
      offsetCandidates: [
        ReturnExchangeOffsetCandidateDto(
          salesOrderId: 'o18',
          orderCode: 'DH-000118',
          completedAt: DateTime.utc(2026, 11, 15),
          outstandingMinor: 60000,
          offsetAmountMinor: 60000,
          overdueDays: 5,
          settlementVersion: 1,
        ),
      ],
    );
    return ReturnExchangeValuationDto(
      returnValue: const MoneyDto(amountMinor: 95000, currencyCode: 'VND'),
      exchangeValue: const MoneyDto(amountMinor: 0, currencyCode: 'VND'),
      settlementDifference: const MoneyDto(amountMinor: -95000, currencyCode: 'VND'),
      settlementPlan: plan,
      sourceOrderVersion: 7,
    );
  }

  ReturnExchangeDetailDto _draftDetail({
    String id = 'return-1',
    String orderId = 'ord_123',
    int version = 2,
    ReturnExchangeValuationDto? valuation,
  }) {
    final v = valuation ?? _collectValuation();
    return ReturnExchangeDetailDto(
      result: ReturnExchangeResultDto(
        returnExchangeId: id,
        salesOrderId: orderId,
        version: version,
        status: ReturnExchangeStatus.draft,
      ),
      referenceNumber: 'DT-000015',
      entrySource: ReturnExchangeEntrySource.standard,
      createdAt: DateTime.utc(2026, 11, 26),
      confirmedByActorId: null,
      confirmedAt: null,
      completedAt: null,
      lines: const <ReturnExchangeDetailLineDto>[],
      valuation: v,
      settlementPlan: v.settlementPlan,
      completionReady: false,
    );
  }

  GoRouter _createRouter() {
    return GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, _) => const Scaffold(
            key: Key('stub_home'),
            body: Text('home'),
          ),
        ),
        GoRoute(
          path: '/sales/orders/:orderId/returns/new',
          builder: (_, state) => SalesReturnExchangeCreatePage(
            orderId: state.pathParameters['orderId']!,
          ),
        ),
        GoRoute(
          path: '/sales/orders/:orderId/returns/:returnExchangeId/settle',
          builder: (_, state) => SalesReturnExchangeSettlementPage(
            orderId: state.pathParameters['orderId']!,
            returnExchangeId: state.pathParameters['returnExchangeId']!,
          ),
        ),
        GoRoute(
          path: '/sales/orders/:orderId/returns/:returnExchangeId/result',
          builder: (_, state) => Scaffold(
            key: const Key('stub_return_result'),
            body: Text(
              'result:${state.pathParameters['orderId']}:${state.pathParameters['returnExchangeId']}',
            ),
          ),
        ),
      ],
    );
  }

  setUp(() async {
    await GetIt.instance.reset();
    returnRepo = FakeReturnExchangeRepository();
    orderRepo = FakeSalesOrderRepository()..detailResult = _orderDetail();
    GetIt.instance.registerSingleton<ReturnExchangeRepository>(returnRepo);
    GetIt.instance.registerSingleton<SalesOrderRepository>(orderRepo);
    GetIt.instance.registerSingleton<SessionController>(
      testSessionController(
        tenantId: 'tenant-demo',
        userId: 'user-demo',
        activeStoreId: 'store-demo',
      ),
    );
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  testWidgets('back without edits pops', (tester) async {
    final router = _createRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    router.push('/sales/orders/ord_123/returns/new');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg11_return_create_page')), findsOneWidget);

    await tester.tap(find.byType(IconButton).first);
    await tester.pumpAndSettle();

    expect(find.text('Bỏ thay đổi?'), findsNothing);
    expect(find.byKey(const Key('stub_home')), findsOneWidget);
    expect(returnRepo.cancelCalls, isEmpty);
  });

  testWidgets('back with edits asks discard and cancels draft', (tester) async {
    returnRepo.startResult = ReturnExchangeDraftDto(
      returnExchangeId: 'draft-re-9',
      salesOrderId: 'ord_123',
      version: 1,
      status: ReturnExchangeStatus.draft,
      lines: const [],
    );
    returnRepo.cancelResult = const ReturnExchangeResultDto(
      returnExchangeId: 'draft-re-9',
      salesOrderId: 'ord_123',
      version: 2,
      status: ReturnExchangeStatus.cancelled,
    );
    returnRepo.detailResult = _draftDetail(id: 'draft-re-9', version: 1);
    returnRepo.evaluateResult = _collectValuation();

    final router = _createRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    router.push('/sales/orders/ord_123/returns/new');
    await tester.pumpAndSettle();

    // Increment return quantity for line-1
    await tester.tap(
      find
          .descendant(
            of: find.byKey(const Key('qty_return_line-1')),
            matching: find.byType(InkWell),
          )
          .last,
    );
    await tester.pumpAndSettle();

    // Proceed to save draft and push settle
    await tester.tap(find.byKey(const Key('btn_sg11_proceed_settle')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg12_return_settlement_page')), findsOneWidget);

    // Pop back to create page
    await tester.tap(find.byType(IconButton).first);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_sg11_return_create_page')), findsOneWidget);

    // Tap back on create page → discard dialog
    await tester.tap(find.byType(IconButton).first);
    await tester.pumpAndSettle();

    expect(find.text('Bỏ thay đổi?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_return_discard_confirm')));
    await tester.pumpAndSettle();

    expect(returnRepo.cancelCalls, hasLength(1));
    expect(returnRepo.cancelCalls.single.returnExchangeId, 'draft-re-9');
    expect(find.byKey(const Key('stub_home')), findsOneWidget);
  });

  testWidgets('receivable changed dialog reloads', (tester) async {
    final val = _offsetValuation();
    returnRepo.detailResult = _draftDetail(valuation: val);
    returnRepo.evaluateResult = val;
    returnRepo.confirmError = salesContractError(
      'OFFSET_TARGET_INVALID',
      message: 'Công nợ của khách vừa thay đổi. Hãy tải lại quyết toán.',
    );

    final router = _createRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    router.push('/sales/orders/ord_123/returns/return-1/settle');
    await tester.pumpAndSettle();

    expect(returnRepo.evaluateCalls, hasLength(1));

    await tester.tap(find.byKey(const Key('btn_sg12_confirm_settlement')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_confirm_settlement_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Đơn được chọn để cấn trừ không hợp lệ.'), findsOneWidget);
    expect(find.byKey(const Key('btn_sg13_reload')), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_sg13_reload')));
    await tester.pumpAndSettle();

    expect(returnRepo.evaluateCalls, hasLength(2));
  });

  testWidgets('confirm success replaces with result route', (tester) async {
    returnRepo.detailResult = _draftDetail();
    returnRepo.evaluateResult = _collectValuation();
    returnRepo.confirmResult = const ReturnExchangeResultDto(
      returnExchangeId: 'return-1',
      salesOrderId: 'ord_123',
      version: 3,
      status: ReturnExchangeStatus.confirmed,
    );

    final router = _createRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    router.push('/sales/orders/ord_123/returns/return-1/settle');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_sg12_confirm_settlement')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_confirm_settlement_submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('stub_return_result')), findsOneWidget);
    expect(find.text('result:ord_123:return-1'), findsOneWidget);
    expect(returnRepo.confirmCalls, hasLength(1));
  });
}
