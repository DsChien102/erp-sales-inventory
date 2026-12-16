import 'package:erp/features/einvoice/data/models.dart';
import '../../logic/order_einvoice_view.dart';

/// Copy strings for app-owned SG-07 send / resend sheets.
abstract final class OrderInvoiceDeliveryCopy {
  static const sendTitle = 'Gửi hóa đơn điện tử';
  static const resendTitle = 'Gửi lại hóa đơn điện tử';
  static const recipientLabel = 'Email người nhận';
  static const recipientPlaceholder = 'Nhập email';
  static const recipientHelper = 'Email chỉ áp dụng cho lần gửi này.';
  static const recipientInvalid = 'Email không đúng định dạng.';
  static const sendAction = 'Gửi hóa đơn';
  // T5-F9 (Q18): nút gửi lại đổi sang "Gửi lại" ở cả hai khổ.
  static const resendAction = 'Gửi lại';
  static const cancelAction = 'Hủy';
  static const viewHistory = 'Xem lịch sử gửi';
  static const historyPageTitle = 'Lịch sử gửi hóa đơn';
  static const historySectionTitle = 'Các lần gửi';
  static const historyEmpty = 'Chưa gửi hóa đơn lần nào';
  static const historyEmptyDescription =
      'Các lần gửi hóa đơn qua email sẽ hiện ở đây.';
  static const historyRetry = 'Thử lại';
  static const historyLoadFailed = 'Không tải được lịch sử gửi';
  static const historyLoadFailedDescription =
      'Kiểm tra kết nối rồi thử lại.';
  static const operationLocked = 'Yêu cầu gửi trước đang được xử lý. Vui lòng chờ kết quả.';

  static String latestDeliverySummary({
    required String email,
    required String dateTime,
  }) => 'Đã gửi gần nhất đến $email · $dateTime';

  static String? suggestionSource(DeliveryRecipientSource? source) =>
      deliverySuggestionSourceLabel(source);

  static bool isValidEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
  }
}
