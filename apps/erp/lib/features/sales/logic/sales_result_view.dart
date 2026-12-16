import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/data/models.dart';

/// Mô tả phương thức thanh toán theo đơn gốc (chép từ `SalesResultHeaderCard._metaText`).
String resultMethodText(SalesOrderPaymentSummaryDto payment) {
  final original = payment.originalOrder;
  if (original != null) {
    if (original.paidCash.amountMinor > 0 && original.paidBank.amountMinor > 0) {
      return 'Tiền mặt + chuyển khoản';
    }
    if (original.paidBank.amountMinor > 0) {
      return 'Chuyển khoản';
    }
    if (original.paidCash.amountMinor > 0) {
      return 'Tiền mặt';
    }
    return 'Chưa thanh toán';
  }
  if (payment.paidTotal.amountMinor == 0) {
    return 'Chưa thanh toán';
  }
  return 'Tiền mặt';
}

/// Dòng meta SG-07: `<ngày giờ> · <phương thức>`.
/// Khi `payment == null` (nhánh `partial`), bỏ phần phương thức (T5-F4 Q14).
String resultMetaText({
  DateTime? committedAt,
  SalesOrderPaymentSummaryDto? payment,
}) {
  final datePart = committedAt == null
      ? 'Đang đồng bộ'
      : VDateTime.dateTime(committedAt);
  if (payment == null) return datePart;
  return '$datePart · ${resultMethodText(payment)}';
}
