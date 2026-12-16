import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/presentation/pages/invoice_delivery_history_page.dart';
import 'package:erp/features/einvoice/presentation/support/order_invoice_delivery_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_einvoice_repository.dart';

void main() {
  testWidgets('history page passes orderCode and invoiceNumber to view', (tester) async {
    final repo = FakeEInvoiceRepository(
      history: InvoiceDeliveryHistoryDto(
        deliveries: [
          InvoiceDeliveryItemDto(
            deliveryId: 'd1',
            deliveryNo: 1,
            kind: DeliveryKind.initial,
            triggerType: DeliveryTriggerType.automatic,
            recipientEmail: 'buyer@fake.test',
            status: DeliveryStatus.succeeded,
            initiatedByActorType: DeliveryActorType.system,
            initiatedByActorId: 'system',
            startedAt: DateTime(2026, 11, 22, 10, 41),
            completedAt: DateTime(2026, 11, 22, 10, 41),
            failureCode: null,
          ),
        ],
        displayState: DeliveryDisplayState.sent,
        hasSecondaryAttention: false,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: InvoiceDeliveryHistoryPage(
          salesOrderId: 'order-1',
          repository: repo,
          orderCode: 'DH-000130',
          invoiceNumber: '00000057',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(OrderInvoiceDeliveryCopy.historyPageTitle), findsOneWidget);
    expect(find.textContaining('00000057'), findsOneWidget);
    expect(find.textContaining('#DH-000130'), findsOneWidget);
    expect(find.byKey(const Key('history_row_d1')), findsOneWidget);
  });
}
