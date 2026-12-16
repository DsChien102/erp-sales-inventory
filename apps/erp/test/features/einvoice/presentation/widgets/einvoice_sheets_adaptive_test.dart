import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/logic/order_einvoice_idempotency_key_factory.dart';
import 'package:erp/features/einvoice/logic/order_invoice_delivery_cubit.dart';
import 'package:erp/features/einvoice/presentation/widgets/issue_invoice_confirmation_sheet.dart';
import 'package:erp/features/einvoice/presentation/widgets/post_issue_einvoice_action_sheet.dart';
import 'package:erp/features/einvoice/presentation/widgets/pre_issue_einvoice_action_sheet.dart';
import 'package:erp/features/einvoice/presentation/widgets/resend_invoice_sheet.dart';
import 'package:erp/features/einvoice/presentation/widgets/send_invoice_sheet.dart';
import 'package:erp/features/einvoice/presentation/widgets/web/einvoice_dialog_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_einvoice_repository.dart';

void main() {
  const desktopSize = Size(1280, 800);
  const mobileSize = Size(390, 844);
  const summary = IssueInvoiceConfirmationSummary(
    orderReference: '#DH-000130',
    orderTotal: '441.000đ',
    templateNumber: 'C26TAA',
    templateSymbol: '1C26TAA',
    authorityMode: 'Có mã CQT',
  );

  Future<void> pumpHost(
    WidgetTester tester, {
    required Size size,
    required Future<void> Function(BuildContext) onOpen,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => onOpen(context),
              child: const Text('Mở'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();
  }

  testWidgets('desktop opens EInvoiceDialogFrame with expected widths', (tester) async {
    await pumpHost(
      tester,
      size: desktopSize,
      onOpen: (ctx) => showPreIssueEInvoiceActionSheet(ctx, orderCode: 'DH-000130'),
    );
    expect(tester.getSize(find.byType(EInvoiceDialogFrame)).width, 540);
    await tester.tap(find.byKey(const Key('btn_einvoice_dialog_close')));
    await tester.pumpAndSettle();

    await pumpHost(
      tester,
      size: desktopSize,
      onOpen: (ctx) => showIssueInvoiceConfirmationSheet(ctx, summary: summary),
    );
    expect(tester.getSize(find.byType(EInvoiceDialogFrame)).width, 520);
    await tester.tap(find.byKey(const Key('btn_einvoice_dialog_close')));
    await tester.pumpAndSettle();

    await pumpHost(
      tester,
      size: desktopSize,
      onOpen: (ctx) => showPostIssueEInvoiceActionSheet(ctx, orderCode: 'DH-000130'),
    );
    expect(tester.getSize(find.byType(EInvoiceDialogFrame)).width, 600);
    await tester.tap(find.byKey(const Key('btn_einvoice_dialog_close')));
    await tester.pumpAndSettle();

    final repo = FakeEInvoiceRepository();
    final sendCubit = OrderInvoiceDeliveryCubit(
      salesOrderId: 'order-1',
      repository: repo,
      idempotencyKeyFactory: const OrderEInvoiceIdempotencyKeyFactory(),
    );
    addTearDown(sendCubit.close);
    await pumpHost(
      tester,
      size: desktopSize,
      onOpen: (ctx) => showOrderInvoiceSendSheet(
        ctx,
        cubit: sendCubit,
        sheetContext: const SendInvoiceSheetContextDto(
          mode: SendInvoiceSheetMode.send,
          suggestedEmail: 'buyer@fake.test',
          suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
          history: [],
          operationLocked: false,
          displayState: DeliveryDisplayState.notSent,
        ),
      ),
    );
    expect(tester.getSize(find.byType(EInvoiceDialogFrame)).width, 520);
    await tester.tap(find.byKey(const Key('btn_einvoice_dialog_close')));
    await tester.pumpAndSettle();

    await pumpHost(
      tester,
      size: desktopSize,
      onOpen: (ctx) => showOrderInvoiceResendSheet(
        ctx,
        cubit: sendCubit,
        onViewHistory: (_) {},
        sheetContext: const SendInvoiceSheetContextDto(
          mode: SendInvoiceSheetMode.resend,
          suggestedEmail: 'buyer@fake.test',
          suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
          history: [],
          operationLocked: false,
          displayState: DeliveryDisplayState.sent,
        ),
      ),
    );
    expect(tester.getSize(find.byType(EInvoiceDialogFrame)).width, 600);
  });

  testWidgets('mobile opens VBottomSheet not EInvoiceDialogFrame', (tester) async {
    await pumpHost(
      tester,
      size: mobileSize,
      onOpen: (ctx) => showPreIssueEInvoiceActionSheet(ctx, orderCode: 'DH-000130'),
    );
    expect(find.byType(EInvoiceDialogFrame), findsNothing);
    expect(find.byKey(const Key('wgt_einvoice_pre_issue')), findsOneWidget);
  });
}
