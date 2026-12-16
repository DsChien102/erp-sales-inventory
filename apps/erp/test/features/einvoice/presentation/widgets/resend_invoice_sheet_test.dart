import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/logic/order_einvoice_idempotency_key_factory.dart';
import 'package:erp/features/einvoice/logic/order_invoice_delivery_cubit.dart';
import 'package:erp/features/einvoice/presentation/widgets/resend_invoice_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_einvoice_repository.dart';

InvoiceDeliveryItemDto _item({
  required int no,
  required DeliveryStatus status,
  required String email,
  required DateTime at,
}) {
  return InvoiceDeliveryItemDto(
    deliveryId: 'del-$no',
    deliveryNo: no,
    kind: no == 1 ? DeliveryKind.initial : DeliveryKind.resend,
    triggerType: no == 1 ? DeliveryTriggerType.automatic : DeliveryTriggerType.manual,
    recipientEmail: email,
    status: status,
    initiatedByActorType:
        no == 1 ? DeliveryActorType.system : DeliveryActorType.user,
    initiatedByActorId: no == 1 ? 'system' : 'actor-1',
    startedAt: at,
    completedAt: at,
    failureCode: null,
  );
}

void main() {
  final sampleHistory = [
    _item(
      no: 1,
      status: DeliveryStatus.succeeded,
      email: 'profile@fake.test',
      at: DateTime(2026, 11, 22, 10, 41),
    ),
    _item(
      no: 2,
      status: DeliveryStatus.unknown,
      email: 'other@fake.test',
      at: DateTime(2026, 11, 23, 9, 10),
    ),
  ];

  Widget wrap({
    required OrderInvoiceDeliveryCubit cubit,
    required SendInvoiceSheetContextDto ctx,
    required bool wide,
    VoidCallback? onHistory,
  }) {
    return MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(
        body: BlocProvider.value(
          value: cubit,
          child: Center(
            child: OrderInvoiceResendSheet(
              sheetContext: ctx,
              wide: wide,
              orderCode: 'DH-000130',
              invoiceNumber: '00000057',
              customerLabel: 'Nguyễn Văn Hùng',
              onViewHistory: (_) => onHistory?.call(),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('resend default uses server suggestion not history.last', (tester) async {
    final repo = FakeEInvoiceRepository();
    final cubit = OrderInvoiceDeliveryCubit(
      salesOrderId: 'order-1',
      repository: repo,
      idempotencyKeyFactory: const OrderEInvoiceIdempotencyKeyFactory(),
    );
    addTearDown(cubit.close);

    // Server returns null suggestion even though history has items -> solo field, NOT history.last
    final ctx = SendInvoiceSheetContextDto(
      mode: SendInvoiceSheetMode.resend,
      suggestedEmail: null,
      suggestedEmailSource: null,
      history: sampleHistory,
      operationLocked: false,
      displayState: DeliveryDisplayState.unknown,
    );
    await tester.pumpWidget(wrap(cubit: cubit, ctx: ctx, wide: false));
    expect(find.byKey(const Key('radio_recipient_suggested')), findsNothing);
    expect(find.byKey(const Key('field_recipient_email')), findsOneWidget);
    final field = tester.widget<TextField>(
      find.byKey(const Key('field_recipient_email')),
    );
    expect(field.controller?.text, isEmpty);
  });

  testWidgets('resend latest success tile opens history and button label Gửi lại', (tester) async {
    var openedHistory = 0;
    final repo = FakeEInvoiceRepository();
    final cubit = OrderInvoiceDeliveryCubit(
      salesOrderId: 'order-1',
      repository: repo,
      idempotencyKeyFactory: const OrderEInvoiceIdempotencyKeyFactory(),
    );
    addTearDown(cubit.close);

    final ctx = SendInvoiceSheetContextDto(
      mode: SendInvoiceSheetMode.resend,
      suggestedEmail: 'profile@fake.test',
      suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
      history: sampleHistory,
      operationLocked: false,
      displayState: DeliveryDisplayState.unknown,
    );
    await tester.pumpWidget(
      wrap(
        cubit: cubit,
        ctx: ctx,
        wide: false,
        onHistory: () => openedHistory++,
      ),
    );
    expect(find.text('Gửi thành công gần nhất'), findsOneWidget);
    expect(find.text('Đã gửi · profile@fake.test'), findsOneWidget);
    expect(find.text('Gửi lại'), findsOneWidget);

    await tester.tap(find.byKey(const Key('action_view_delivery_history')));
    expect(openedHistory, 1);
  });

  testWidgets('resend no success tile', (tester) async {
    final repo = FakeEInvoiceRepository();
    final cubit = OrderInvoiceDeliveryCubit(
      salesOrderId: 'order-1',
      repository: repo,
      idempotencyKeyFactory: const OrderEInvoiceIdempotencyKeyFactory(),
    );
    addTearDown(cubit.close);

    final ctx = SendInvoiceSheetContextDto(
      mode: SendInvoiceSheetMode.resend,
      suggestedEmail: 'profile@fake.test',
      suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
      history: [sampleHistory.last],
      operationLocked: false,
      displayState: DeliveryDisplayState.unknown,
    );
    await tester.pumpWidget(wrap(cubit: cubit, ctx: ctx, wide: false));
    expect(find.text('Chưa có lần gửi thành công'), findsOneWidget);
    expect(find.textContaining('Lần gần nhất: Không xác định kết quả'), findsOneWidget);
  });

  testWidgets('wide resend table newest first with Không xác định and no history link', (tester) async {
    final repo = FakeEInvoiceRepository();
    final cubit = OrderInvoiceDeliveryCubit(
      salesOrderId: 'order-1',
      repository: repo,
      idempotencyKeyFactory: const OrderEInvoiceIdempotencyKeyFactory(),
    );
    addTearDown(cubit.close);

    final ctx = SendInvoiceSheetContextDto(
      mode: SendInvoiceSheetMode.resend,
      suggestedEmail: 'profile@fake.test',
      suggestedEmailSource: DeliveryRecipientSource.currentPartnerProfile,
      history: sampleHistory,
      operationLocked: false,
      displayState: DeliveryDisplayState.unknown,
    );
    await tester.pumpWidget(wrap(cubit: cubit, ctx: ctx, wide: true));
    expect(find.byKey(const Key('wgt_einvoice_delivery_table')), findsOneWidget);
    expect(find.text('Không xác định'), findsOneWidget);
    expect(find.byKey(const Key('action_view_delivery_history')), findsNothing);
    expect(find.text('Gửi lại'), findsOneWidget);

    final unkY = tester.getTopLeft(find.text('Không xác định')).dy;
    final okY = tester.getTopLeft(find.text('Đã gửi')).dy;
    expect(unkY, lessThan(okY));
  });
}
