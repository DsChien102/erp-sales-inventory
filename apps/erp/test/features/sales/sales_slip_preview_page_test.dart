import 'dart:async';
import 'dart:typed_data';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:erp/features/sales/presentation/support/sales_return_slip_pdf_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:printing/printing.dart';

void main() {
  group('SalesSlipPreviewPage', () {
    testWidgets('renders PdfPreview from authoritative detail VM', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SalesSlipPreviewPage(
            detail: _detail(),
            orderNumber: 'SO-1',
            customerDisplayName: 'Khách A',
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('wgt_sg13_slip_preview_page')), findsOneWidget);
      expect(find.byType(PdfPreview), findsOneWidget);
      expect(find.byKey(const Key('btn_preview_options')), findsNothing);
      expect(find.text('Phiếu đổi/trả'), findsOneWidget);
      expect(find.text('RE-1 · Đơn SO-1'), findsOneWidget);
      expect(find.text('PDT-20260722-0018'), findsNothing);
    });

    testWidgets('bottom bar share and print call controller and disable while loading', (
      tester,
    ) async {
      final gate = Completer<Uint8List>();
      var shareCalls = 0;
      var printCalls = 0;
      final detail = _detail();
      final controller = SalesReturnSlipPdfController(
        state: SalesReturnExchangeDetailState(
          orderId: detail.salesOrderId,
          returnExchangeId: detail.returnExchangeId,
          detail: detail,
        ),
        generate: (_) => gate.future,
        printPdf: ({required context, required bytes, required name}) async {
          printCalls++;
        },
        sharePdf: ({required context, required bytes, required filename}) async {
          shareCalls++;
        },
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: SalesSlipPreviewPage(
            detail: detail,
            orderNumber: 'SO-1',
            customerDisplayName: 'Khách A',
            controller: controller,
          ),
        ),
      );
      await tester.pump();

      final shareBtnWhileLoading = tester.widget<VButton>(
        find.byKey(const Key('btn_slip_preview_share')),
      );
      final printBtnWhileLoading = tester.widget<VButton>(
        find.byKey(const Key('btn_slip_preview_print')),
      );
      expect(shareBtnWhileLoading.enabled, isFalse);
      expect(printBtnWhileLoading.enabled, isFalse);

      gate.complete(Uint8List.fromList([1, 2, 3]));
      await tester.pump();
      await tester.pump();

      await tester.tap(find.byKey(const Key('btn_slip_preview_share')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('btn_slip_preview_print')));
      await tester.pump();

      expect(shareCalls, 1);
      expect(printCalls, 1);
    });

    testWidgets('pdf built once across rebuilds', (tester) async {
      var genCalls = 0;
      final detail = _detail();
      final controller = SalesReturnSlipPdfController(
        state: SalesReturnExchangeDetailState(
          orderId: detail.salesOrderId,
          returnExchangeId: detail.returnExchangeId,
          detail: detail,
        ),
        generate: (_) async {
          genCalls++;
          return Uint8List.fromList([1, 2]);
        },
        printPdf: ({required context, required bytes, required name}) async {},
        sharePdf: ({required context, required bytes, required filename}) async {},
      );
      addTearDown(controller.dispose);

      Widget buildApp(int tick) => MaterialApp(
        home: SalesSlipPreviewPage(
          detail: detail,
          orderNumber: 'SO-1',
          customerDisplayName: 'Khách A $tick',
          controller: controller,
          preview: (_) => Text('preview-$tick'),
        ),
      );

      await tester.pumpWidget(buildApp(1));
      await tester.pump();
      await tester.pumpWidget(buildApp(2));
      await tester.pump();

      expect(genCalls, 1);
    });
  });
}

SalesReturnExchangeDetailVm _detail() {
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
  return SalesReturnExchangeDetailVm(
    returnExchangeId: 'return-1',
    salesOrderId: 'order-1',
    referenceNumber: 'RE-1',
    status: ReturnExchangeStatus.completed,
    version: 2,
    confirmedAt: DateTime.utc(2026, 8, 13, 10),
    lines: const [],
    valuation: const ReturnExchangeValuationDto(
      returnValue: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
      exchangeValue: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
      settlementDifference: MoneyDto(amountMinor: 0, currencyCode: 'VND'),
      settlementPlan: plan,
      sourceOrderVersion: 7,
    ),
    settlementPlan: plan,
    completionReady: false,
  );
}
