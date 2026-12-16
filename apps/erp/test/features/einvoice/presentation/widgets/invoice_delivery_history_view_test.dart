import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/logic/invoice_delivery_history_state.dart';
import 'package:erp/features/einvoice/logic/invoice_delivery_history_vm.dart';
import 'package:erp/features/einvoice/presentation/support/order_invoice_delivery_copy.dart';
import 'package:erp/features/einvoice/presentation/widgets/invoice_delivery_history_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(body: child),
      );

  testWidgets('history timeline newest first with context line', (tester) async {
    final rows = [
      InvoiceDeliveryHistoryRowVm(
        deliveryId: 'd2',
        deliveryNo: 2,
        statusLabel: 'Không xác định kết quả',
        recipientEmail: 'second@fake.test',
        occurredAt: DateTime(2026, 11, 23, 9, 10),
        actorLabel: 'Người dùng',
        tone: VComponentTone.warning,
      ),
      InvoiceDeliveryHistoryRowVm(
        deliveryId: 'd1',
        deliveryNo: 1,
        statusLabel: 'Đã gửi',
        recipientEmail: 'first@fake.test',
        occurredAt: DateTime(2026, 11, 22, 10, 41),
        actorLabel: 'Tự động',
        tone: VComponentTone.success,
      ),
    ];

    await tester.pumpWidget(
      wrap(
        InvoiceDeliveryHistoryView(
          state: InvoiceDeliveryHistoryState(
            status: InvoiceDeliveryHistoryStatus.loaded,
            rows: rows,
          ),
          orderCode: 'DH-000130',
          invoiceNumber: '00000057',
          onRetry: () {},
        ),
      ),
    );

    expect(find.textContaining('00000057'), findsOneWidget);
    expect(find.textContaining('#DH-000130'), findsOneWidget);
    expect(find.text('Mới nhất ở trên.'), findsOneWidget);

    final y2 = tester.getTopLeft(find.byKey(const Key('history_row_d2'))).dy;
    final y1 = tester.getTopLeft(find.byKey(const Key('history_row_d1'))).dy;
    expect(y2, lessThan(y1));
  });

  testWidgets('history empty copy', (tester) async {
    await tester.pumpWidget(
      wrap(
        InvoiceDeliveryHistoryView(
          state: const InvoiceDeliveryHistoryState(
            status: InvoiceDeliveryHistoryStatus.loaded,
            rows: [],
          ),
          orderCode: 'DH-000130',
          invoiceNumber: '00000057',
          onRetry: () {},
        ),
      ),
    );
    expect(find.byKey(const Key('history_empty_state')), findsOneWidget);
    expect(find.text(OrderInvoiceDeliveryCopy.historyEmpty), findsOneWidget);
    expect(
      find.text(OrderInvoiceDeliveryCopy.historyEmptyDescription),
      findsOneWidget,
    );
  });

  testWidgets('history error copy and retry', (tester) async {
    var retried = 0;
    await tester.pumpWidget(
      wrap(
        InvoiceDeliveryHistoryView(
          state: const InvoiceDeliveryHistoryState(
            status: InvoiceDeliveryHistoryStatus.failure,
            errorMessage: 'Network error',
          ),
          onRetry: () => retried++,
        ),
      ),
    );
    expect(find.byKey(const Key('history_error_state')), findsOneWidget);
    expect(find.text(OrderInvoiceDeliveryCopy.historyLoadFailed), findsOneWidget);
    expect(
      find.text(OrderInvoiceDeliveryCopy.historyLoadFailedDescription),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('action_retry_history')));
    expect(retried, 1);
  });

  testWidgets('history loading shows VLoading', (tester) async {
    await tester.pumpWidget(
      wrap(
        InvoiceDeliveryHistoryView(
          state: const InvoiceDeliveryHistoryState(
            status: InvoiceDeliveryHistoryStatus.loading,
          ),
          onRetry: () {},
        ),
      ),
    );
    expect(find.byType(VLoading), findsOneWidget);
    // Keep unused import warning clean
    expect(DeliveryStatus.values.isNotEmpty, isTrue);
  });
}
