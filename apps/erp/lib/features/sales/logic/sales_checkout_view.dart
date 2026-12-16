import 'sales_checkout_state.dart';

/// Nhánh thân SG-06 theo thứ tự ưu tiên `attemptStatus` trước `status` (T5-F4 Q4).
enum SalesCheckoutBodyBranch {
  form,
  precheckError,
  recovering,
  unknown,
  blocked,
}

SalesCheckoutBodyBranch checkoutBodyBranch(SalesCheckoutState state) {
  switch (state.attemptStatus) {
    case SalesCheckoutAttemptStatus.recovering:
      return SalesCheckoutBodyBranch.recovering;
    case SalesCheckoutAttemptStatus.unknown:
      return SalesCheckoutBodyBranch.unknown;
    case SalesCheckoutAttemptStatus.blocked:
      return SalesCheckoutBodyBranch.blocked;
    case SalesCheckoutAttemptStatus.idle:
      if (state.status == SalesCheckoutStatus.failure) {
        return SalesCheckoutBodyBranch.precheckError;
      }
      return SalesCheckoutBodyBranch.form;
    case SalesCheckoutAttemptStatus.submitting ||
        SalesCheckoutAttemptStatus.succeeded ||
        SalesCheckoutAttemptStatus.conflict ||
        SalesCheckoutAttemptStatus.failure:
      return SalesCheckoutBodyBranch.form;
  }
}

/// Chỉ số ô phần trăm đang chọn: 0 = 0%, 1 = 50%, 2 = 100% (`checkout.js:percentIndex`).
int checkoutPercentIndex({
  required int paidMinor,
  required int totalMinor,
  required bool isWalkIn,
}) {
  if (isWalkIn) return 2;
  final percent = totalMinor == 0 ? 100 : (paidMinor * 100 / totalMinor).round();
  if (percent >= 75) return 2;
  if (percent >= 25) return 1;
  return 0;
}

/// Chuỗi hiển thị số tiền nhóm nghìn bằng dấu chấm, không có hậu tố "đ" (`checkout.js:digitsDot`).
String formatCheckoutDigitsDot(int amountMinor) {
  final raw = amountMinor.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < raw.length; i++) {
    final fromEnd = raw.length - i;
    buffer.write(raw[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) buffer.write('.');
  }
  return buffer.toString();
}
