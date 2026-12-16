import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/logic/invoice_delivery_history_vm.dart';
import 'package:erp/features/einvoice/presentation/widgets/issue_invoice_confirmation_sheet.dart';

/// Sample data matching prototype `einvoice.js` / `einvoice-web.js` for golden comparisons.
/// (Allowed in `test/`, never imported into `lib/`.)
abstract final class T5F9Samples {
  static const orderCode = 'DH-000130';
  static const orderTotalFormatted = '441.000đ';
  static const customerLabel = 'Nguyễn Văn Hùng';
  static const invoiceNumber = '00000057';
  static const invoiceSeries = '1C26TAA';
  static final issuedAt = DateTime(2026, 11, 22, 10, 40);

  static const profileEmail = 'hung.nguyen@gmail.com';
  static const otherEmail = 'nvhung.shop@gmail.com';
  static const invalidEmail = 'hung.nguyen@gmail';
  static const invalidResendEmail = 'nvhung.shop@';
  static const providerRejectionMessage =
      'Ký hiệu hóa đơn 1C26TAA chưa được đăng ký sử dụng với cơ quan thuế.';
  static const sendFailureMessage =
      'Không thể gửi hóa đơn lúc này. Vui lòng thử lại.';

  static const confirmHsm = IssueInvoiceConfirmationSummary(
    orderReference: '#DH-000130',
    orderTotal: '441.000đ',
    templateNumber: 'C26TAA',
    templateSymbol: '1C26TAA',
    authorityMode: 'Có mã CQT',
  );

  static const confirmMtt = IssueInvoiceConfirmationSummary(
    orderReference: '#DH-000130',
    orderTotal: '441.000đ',
    templateNumber: 'C26TAA',
    templateSymbol: '1C26TAA',
    authorityMode: 'Máy tính tiền',
  );

  static List<InvoiceDeliveryItemDto> deliveries() => [
        InvoiceDeliveryItemDto(
          deliveryId: 'd1',
          deliveryNo: 1,
          kind: DeliveryKind.initial,
          triggerType: DeliveryTriggerType.automatic,
          recipientEmail: profileEmail,
          status: DeliveryStatus.succeeded,
          initiatedByActorType: DeliveryActorType.system,
          initiatedByActorId: 'system',
          startedAt: DateTime(2026, 11, 22, 10, 40),
          completedAt: DateTime(2026, 11, 22, 10, 41),
          failureCode: null,
        ),
        InvoiceDeliveryItemDto(
          deliveryId: 'd2',
          deliveryNo: 2,
          kind: DeliveryKind.resend,
          triggerType: DeliveryTriggerType.manual,
          recipientEmail: otherEmail,
          status: DeliveryStatus.failed,
          initiatedByActorType: DeliveryActorType.user,
          initiatedByActorId: 'u1',
          startedAt: DateTime(2026, 11, 23, 9, 2),
          completedAt: DateTime(2026, 11, 23, 9, 3),
          failureCode: 'PROVIDER_REJECTED',
        ),
        InvoiceDeliveryItemDto(
          deliveryId: 'd3',
          deliveryNo: 3,
          kind: DeliveryKind.resend,
          triggerType: DeliveryTriggerType.manual,
          recipientEmail: otherEmail,
          status: DeliveryStatus.unknown,
          initiatedByActorType: DeliveryActorType.user,
          initiatedByActorId: 'u1',
          startedAt: DateTime(2026, 11, 23, 9, 10),
          completedAt: null,
          failureCode: null,
        ),
      ];

  static List<InvoiceDeliveryItemDto> deliveriesNoSuccess() =>
      deliveries().where((d) => d.status != DeliveryStatus.succeeded).toList();

  static List<InvoiceDeliveryHistoryRowVm> historyRows() {
    final sorted = [...deliveries()]
      ..sort((a, b) => b.deliveryNo.compareTo(a.deliveryNo));
    return sorted.map(InvoiceDeliveryHistoryRowVm.fromDto).toList();
  }
}
