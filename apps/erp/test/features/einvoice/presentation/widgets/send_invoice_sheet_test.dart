import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/einvoice/data/einvoice_errors.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/logic/order_einvoice_idempotency_key_factory.dart';
import 'package:erp/features/einvoice/logic/order_invoice_delivery_cubit.dart';
import 'package:erp/features/einvoice/presentation/support/order_invoice_delivery_copy.dart';
import 'package:erp/features/einvoice/presentation/widgets/send_invoice_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_einvoice_repository.dart';

void main() {
  SendInvoiceSheetContextDto suggestedCtx({bool locked = false}) =>
      SendInvoiceSheetContextDto(
        mode: SendInvoiceSheetMode.send,
        suggestedEmail: 'buyer@fake.test',
        suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
        history: const [],
        operationLocked: locked,
        displayState: DeliveryDisplayState.notSent,
      );

  Widget wrap({
    required OrderInvoiceDeliveryCubit cubit,
    required SendInvoiceSheetContextDto ctx,
    required bool wide,
  }) {
    return MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(
        body: BlocProvider.value(
          value: cubit,
          child: Center(
            child: OrderInvoiceSendSheet(
              sheetContext: ctx,
              wide: wide,
              orderCode: 'DH-000130',
              invoiceNumber: '00000057',
              customerLabel: 'Nguyễn Văn Hùng',
            ),
          ),
        ),
      ),
    );
  }

  for (final wide in [false, true]) {
    testWidgets('send failure shows inline banner (wide=$wide)', (tester) async {
      final repo = FakeEInvoiceRepository(
        sendContext: suggestedCtx(),
        throwOn: {
          'send': const AppException(EInvoiceErrorCodes.providerUnavailable),
        },
      );
      final cubit = OrderInvoiceDeliveryCubit(
        salesOrderId: 'order-1',
        repository: repo,
        idempotencyKeyFactory: const OrderEInvoiceIdempotencyKeyFactory(),
      );
      await cubit.loadContext();
      addTearDown(cubit.close);

      await tester.pumpWidget(
        wrap(cubit: cubit, ctx: suggestedCtx(), wide: wide),
      );
      await tester.tap(find.byKey(const Key('action_send_invoice')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('wgt_einvoice_inline_error')).hitTestable(),
        findsOneWidget,
      );
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  testWidgets('locked shows explanation', (tester) async {
    final repo = FakeEInvoiceRepository();
    final cubit = OrderInvoiceDeliveryCubit(
      salesOrderId: 'order-1',
      repository: repo,
      idempotencyKeyFactory: const OrderEInvoiceIdempotencyKeyFactory(),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(
      wrap(cubit: cubit, ctx: suggestedCtx(locked: true), wide: false),
    );
    expect(find.byKey(const Key('wgt_einvoice_send_locked')), findsOneWidget);
    expect(find.text(OrderInvoiceDeliveryCopy.operationLocked), findsOneWidget);
  });

  testWidgets('submitting shows Đang gửi and disables cancel', (tester) async {
    final gate = Completer<void>();
    final repo = FakeEInvoiceRepository(
      sendContext: suggestedCtx(),
      holdOn: {'send': gate},
    );
    final cubit = OrderInvoiceDeliveryCubit(
      salesOrderId: 'order-1',
      repository: repo,
      idempotencyKeyFactory: const OrderEInvoiceIdempotencyKeyFactory(),
    );
    await cubit.loadContext();
    addTearDown(cubit.close);

    await tester.pumpWidget(
      wrap(cubit: cubit, ctx: suggestedCtx(), wide: false),
    );
    await tester.tap(find.byKey(const Key('action_send_invoice')));
    await tester.pump();

    expect(find.text('Đang gửi'), findsOneWidget);
    final cancelBtn = tester.widget<VButton>(
      find.byKey(const Key('action_cancel_send')),
    );
    expect(cancelBtn.onPressed, isNull);

    gate.complete();
    await tester.pump();
  });

  testWidgets('other email validates format before enabling submit', (tester) async {
    final repo = FakeEInvoiceRepository();
    final cubit = OrderInvoiceDeliveryCubit(
      salesOrderId: 'order-1',
      repository: repo,
      idempotencyKeyFactory: const OrderEInvoiceIdempotencyKeyFactory(),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(
      wrap(cubit: cubit, ctx: suggestedCtx(), wide: false),
    );
    await tester.tap(find.byKey(const Key('radio_recipient_other')));
    await tester.pump();

    await tester.enterText(
      find.byKey(const Key('field_recipient_email')),
      'bad@',
    );
    await tester.pump();
    expect(find.text('Email không đúng định dạng.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('field_recipient_email')),
      'ok@fake.test',
    );
    await tester.pump();
    expect(find.text('Email không đúng định dạng.'), findsNothing);
    final sendBtn = tester.widget<VButton>(
      find.byKey(const Key('action_send_invoice')),
    );
    expect(sendBtn.onPressed, isNotNull);
  });
}
