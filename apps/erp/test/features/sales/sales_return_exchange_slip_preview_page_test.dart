import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/data/return_exchange_repository.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/presentation/pages/sales_return_exchange_slip_preview_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:printing/printing.dart';

import '../iam/support/iam_test_session.dart';
import 'support/fake_return_exchange_repository.dart';
import 'support/fake_sales_order_repository.dart';
import 'support/sales_contract_error.dart';

void main() {
  late FakeReturnExchangeRepository returnExchange;

  setUp(() async {
    await GetIt.instance.reset();
    returnExchange = FakeReturnExchangeRepository()..detailResult = _detail();
    final orders = FakeSalesOrderRepository()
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

  testWidgets('preview route loads detail by ID before rendering PDF', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SalesReturnExchangeSlipPreviewPage(
          orderId: 'order-1',
          returnExchangeId: 'return-1',
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byKey(const Key('wgt_sg13_slip_preview_page')), findsOneWidget);
    expect(find.byType(PdfPreview), findsOneWidget);
    expect(returnExchange.detailCalls, hasLength(1));
    expect(find.text('PDT-20260722-0018'), findsNothing);
    expect(find.text('Nguyễn Văn An'), findsNothing);
  });

  testWidgets('loading shows disabled bar', (tester) async {
    final gate = Completer<void>();
    await GetIt.instance.unregister<ReturnExchangeRepository>();
    GetIt.instance.registerSingleton<ReturnExchangeRepository>(
      _GatedReturnExchangeRepository(gate),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: SalesReturnExchangeSlipPreviewPage(
          orderId: 'order-1',
          returnExchangeId: 'return-1',
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('wgt_sg13_slip_preview_loading')), findsOneWidget);
    final shareBtn = tester.widget<VButton>(find.text('Chia sẻ').evaluate().isNotEmpty
        ? find.ancestor(of: find.text('Chia sẻ'), matching: find.byType(VButton))
        : find.byType(VButton).first);
    expect(shareBtn.enabled, isFalse);

    gate.complete();
    await tester.pump();
  });

  testWidgets('missing authoritative detail shows error without fallback PDF and no bottom bar', (
    tester,
  ) async {
    returnExchange.detailError = salesContractError('NOT_FOUND');
    await tester.pumpWidget(
      const MaterialApp(
        home: SalesReturnExchangeSlipPreviewPage(
          orderId: 'order-1',
          returnExchangeId: 'missing',
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byKey(const Key('wgt_sg13_slip_preview_error')), findsOneWidget);
    expect(find.byType(PdfPreview), findsNothing);
    expect(find.byKey(const Key('btn_sg13_slip_preview_retry')), findsOneWidget);
    expect(find.text('Chia sẻ'), findsNothing);
    expect(find.text('In phiếu'), findsNothing);
  });
}

final class _GatedReturnExchangeRepository extends FakeReturnExchangeRepository {
  _GatedReturnExchangeRepository(this.gate);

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
    seller: const ActorSnapshotDto(
      actorId: 'actor-1',
      displayName: 'Minh',
    ),
    customer: const CustomerSnapshotDto(
      customerId: 'customer-1',
      displayName: 'Khách A',
    ),
    lines: const [],
  );
}

ReturnExchangeDetailDto _detail() {
  const plan = ReturnExchangeSettlementPlanDto(
    currencyCode: 'VND',
    netDifferenceMinor: 0,
    collectAmountMinor: 0,
    refundAmountMinor: 0,
    receivableCreateAmountMinor: 0,
    receivableReverseAmountMinor: 0,
    processedCollectMinor: 0,
    processedRefundMinor: 0,
    pendingReceivableCreateMinor: 0,
    pendingReceivableReverseMinor: 0,
    remainderCollectMinor: 0,
    remainderRefundMinor: 0,
    sourceOrderVersion: 7,
    sourceSettlementVersion: 3,
  );
  const valuation = ReturnExchangeValuationDto(
    returnValue: MoneyDto(amountMinor: 100000, currencyCode: 'VND'),
    exchangeValue: MoneyDto(amountMinor: 100000, currencyCode: 'VND'),
    settlementDifference: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
    settlementPlan: plan,
    sourceOrderVersion: 7,
  );
  return ReturnExchangeDetailDto(
    result: const ReturnExchangeResultDto(
      returnExchangeId: 'return-1',
      salesOrderId: 'order-1',
      version: 2,
      status: ReturnExchangeStatus.completed,
    ),
    referenceNumber: 'RE-1',
    entrySource: ReturnExchangeEntrySource.standard,
    createdAt: DateTime.utc(2026, 8, 13),
    confirmedByActorId: 'actor-1',
    confirmedAt: DateTime.utc(2026, 8, 13, 10),
    completedAt: DateTime.utc(2026, 8, 13, 11),
    lines: const [],
    valuation: valuation,
    settlementPlan: plan,
    completionReady: false,
  );
}
