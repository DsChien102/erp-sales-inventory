import 'dart:async';
import 'dart:typed_data';

import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_detail_state.dart';
import 'package:erp/features/sales/presentation/models/return_exchange_order/sales_return_exchange_detail_vm.dart';
import 'package:erp/features/sales/presentation/support/sales_return_slip_pdf_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

SalesReturnExchangeDetailState _state({bool withDetail = true, int version = 1}) {
  const plan = ReturnExchangeSettlementPlanDto(
    currencyCode: 'VND',
    netDifferenceMinor: 23000,
    collectAmountMinor: 23000,
    refundAmountMinor: 0,
    receivableCreateAmountMinor: 0,
    receivableReverseAmountMinor: 0,
    processedCollectMinor: 23000,
    processedRefundMinor: 0,
    pendingReceivableCreateMinor: 0,
    pendingReceivableReverseMinor: 0,
    remainderCollectMinor: 0,
    remainderRefundMinor: 0,
    sourceOrderVersion: 1,
    sourceSettlementVersion: 1,
  );
  return SalesReturnExchangeDetailState(
    orderId: 'order-1',
    returnExchangeId: 'ret-1',
    detail: withDetail
        ? SalesReturnExchangeDetailVm(
            returnExchangeId: 'ret-1',
            salesOrderId: 'order-1',
            referenceNumber: 'DT-100',
            status: ReturnExchangeStatus.completed,
            version: version,
            createdAt: DateTime.utc(2026, 11, 26, 7),
            confirmedAt: DateTime.utc(2026, 11, 26, 7),
            completedAt: DateTime.utc(2026, 11, 26, 7),
            lines: const [],
            valuation: const ReturnExchangeValuationDto(
              returnValue: MoneyDto(amountMinor: 100000, currencyCode: 'VND'),
              exchangeValue: MoneyDto(amountMinor: 123000, currencyCode: 'VND'),
              settlementDifference: MoneyDto(amountMinor: 23000, currencyCode: 'VND'),
              settlementPlan: plan,
              sourceOrderVersion: 1,
            ),
            settlementPlan: plan,
            completionReady: false,
          )
        : null,
    orderDetail: SalesOrderDetailDto(
      order: const SalesOrderDto(
        salesOrderId: 'order-1',
        orderNumber: 'DH-100',
        version: 1,
        lifecycleStatus: SalesOrderLifecycleStatus.completed,
        lockStatus: SalesOrderLockStatus.unlocked,
        total: MoneyDto(amountMinor: 100000, currencyCode: 'VND'),
      ),
      committedAt: DateTime.utc(2026, 11, 25),
      store: const StoreSnapshotDto(
        storeId: 's1',
        storeCode: 'CH-01',
        displayName: 'Cửa hàng 1',
      ),
      seller: const ActorSnapshotDto(actorId: 'a1', displayName: 'Minh'),
      customer: null,
      lines: const [],
    ),
  );
}

void main() {
  test('bytes generated once per version', () async {
    var genCalls = 0;
    final controller = SalesReturnSlipPdfController(
      state: _state(version: 1),
      generate: (state) async {
        genCalls++;
        expect(state.customerLabel, 'Khách lẻ');
        return Uint8List.fromList([1, 2, 3]);
      },
      printPdf: ({required context, required bytes, required name}) async {},
      sharePdf: ({required context, required bytes, required filename}) async {},
    );

    final first = await controller.bytes();
    final second = await controller.bytes();
    expect(first, equals(second));
    expect(genCalls, 1);

    controller.updateState(_state(version: 2));
    await controller.bytes();
    expect(genCalls, 2);
  });

  testWidgets('double run prints once', (tester) async {
    var genCalls = 0;
    var printCalls = 0;
    final gate = Completer<void>();

    final controller = SalesReturnSlipPdfController(
      state: _state(),
      generate: (_) async {
        genCalls++;
        await gate.future;
        return Uint8List.fromList([9]);
      },
      printPdf: ({required context, required bytes, required name}) async {
        printCalls++;
      },
      sharePdf: ({required context, required bytes, required filename}) async {},
    );

    late BuildContext capturedContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    final f1 = controller.run(capturedContext, SalesReturnSlipAction.print);
    final f2 = controller.run(capturedContext, SalesReturnSlipAction.print);
    gate.complete();
    final results = await Future.wait([f1, f2]);
    expect(results, [true, false]);
    expect(genCalls, 1);
    expect(printCalls, 1);
  });

  testWidgets('failure toast hides raw error', (tester) async {
    final controller = SalesReturnSlipPdfController(
      state: _state(),
      generate: (_) async => throw Exception('boom'),
      printPdf: ({required context, required bytes, required name}) async {},
      sharePdf: ({required context, required bytes, required filename}) async {},
    );

    late BuildContext capturedContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    final ok = await controller.run(capturedContext, SalesReturnSlipAction.share);
    await tester.pumpAndSettle();
    expect(ok, isFalse);
    expect(find.text('Không tạo được file PDF. Vui lòng thử lại.'), findsOneWidget);
    expect(find.textContaining('boom'), findsNothing);
    expect(find.textContaining('Exception'), findsNothing);
  });

  test('failure forgets cached bytes', () async {
    var attempts = 0;
    final controller = SalesReturnSlipPdfController(
      state: _state(),
      generate: (_) async {
        attempts++;
        if (attempts == 1) throw Exception('first-fail');
        return Uint8List.fromList([7]);
      },
      printPdf: ({required context, required bytes, required name}) async {},
      sharePdf: ({required context, required bytes, required filename}) async {},
    );

    await expectLater(controller.bytes(), throwsException);
    final recovered = await controller.bytes();
    expect(recovered, Uint8List.fromList([7]));
    expect(attempts, 2);
  });

  testWidgets('missing detail warns', (tester) async {
    final controller = SalesReturnSlipPdfController(
      state: _state(withDetail: false),
      generate: (_) async => Uint8List.fromList([1]),
      printPdf: ({required context, required bytes, required name}) async {},
      sharePdf: ({required context, required bytes, required filename}) async {},
    );

    late BuildContext capturedContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    final ok = await controller.run(capturedContext, SalesReturnSlipAction.print);
    await tester.pumpAndSettle();
    expect(ok, isFalse);
    expect(find.text('Không thể in/chia sẻ khi thiếu chi tiết.'), findsOneWidget);
  });
}
