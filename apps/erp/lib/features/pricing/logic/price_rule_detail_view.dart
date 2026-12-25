import 'dart:math' as math;

import '../../../core/formatting/money_formatter.dart';
import '../data/models.dart';

int _utcDayNumber(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;

/// Vị trí 0–100 của mốc "Hôm nay" trên thanh hiệu lực (`detail.js:89-96`, T4-F5 Q14).
int priceRuleTodayPosition({
  required DateTime from,
  DateTime? to,
  required DateTime today,
}) {
  final f = _utcDayNumber(from);
  final t0 = _utcDayNumber(today);
  final double end = to != null
      ? _utcDayNumber(to).toDouble()
      : math.max(t0, f) + math.max(30.0, (t0 - f) / 2.0);
  if (t0 <= f) return 0;
  if (t0 >= end) return 100;
  return (((t0 - f) / (end - f)) * 100.0 + 0.5).floor();
}

/// Chênh lệch % so với giá niêm yết (`detail.js:107-108`, T4-F5 Q14).
String? priceRulePercentVsListText(int priceMinor, int? listMinor) {
  if (listMinor == null || listMinor == 0) return null;
  final pct = ((priceMinor - listMinor) / listMinor) * 100.0;
  final sign = pct > 0
      ? '+'
      : pct < 0
      ? '\u2212'
      : '';
  final formatted = pct.abs().toStringAsFixed(1).replaceAll('.', ',');
  return '$sign$formatted%';
}

/// Đổi mã lỗi tham chiếu thành câu tiếng Việt (T4-F5 Q14).
String priceRuleIssueText(String code) => switch (code) {
  'customer_reference_missing' => 'Khách hàng không còn tồn tại',
  'customer_reference_inactive' => 'Khách hàng đã ngừng hoạt động',
  'product_unit_reference_missing' =>
    'Sản phẩm hoặc đơn vị bán không còn tồn tại',
  'product_unit_reference_inactive' => 'Đơn vị bán của sản phẩm đã ngừng sử dụng',
  'price_band_minor_units_invalid' => 'Khung giá của sản phẩm không hợp lệ',
  'price_band_currency_mismatch' =>
    'Đơn vị tiền tệ không khớp với sản phẩm hiện tại',
  _ => 'Thông tin tham chiếu cần kiểm tra lại',
};

/// Giá riêng đang thấp hơn giá sàn hiện tại hay không (T4-F5 Q14).
bool priceRuleIsBelowFloor(CustomerPriceRuleDetailDto r) =>
    r.validationOutcome.warningCodes.contains('below_floor_price');

/// Danh sách câu cảnh báo cần kiểm tra (T4-F5 Q14).
List<String> priceRuleReviewIssues(CustomerPriceRuleDetailDto r) => [
  if (priceRuleIsBelowFloor(r)) 'Giá riêng đang thấp hơn giá sàn hiện tại',
  ...r.referenceHealth.issueCodes.map(priceRuleIssueText),
];

/// Có hiển thị khối "Cần kiểm tra" hay không (T4-F5 Q14).
/// Giá đã tắt không còn áp dụng nên chỉ hiện banner "Giá riêng đã tắt".
bool priceRuleShowsReview(CustomerPriceRuleDetailDto r) =>
    r.derivedStatus != CustomerPriceRuleDerivedStatus.disabled &&
    (r.derivedStatus == CustomerPriceRuleDerivedStatus.needsReview ||
        priceRuleIsBelowFloor(r)) &&
    priceRuleReviewIssues(r).isNotEmpty;

/// Nhãn hiển thị giá sàn theo khổ hẹp/rộng (T4-F5 Q14).
({String text, bool money}) priceRuleFloorText(
  CustomerPriceRuleDetailDto r, {
  required bool wide,
}) {
  if (r.validationOutcome.floorPriceHidden) {
    return (text: wide ? 'Ẩn theo quyền' : 'Ẩn', money: false);
  }
  final floor = r.validationOutcome.floorPrice;
  if (floor == null) {
    return (text: '—', money: false);
  }
  return (
    text: MoneyFormatter.format(
      amountMinor: floor.amountMinor,
      currencyCode: floor.currencyCode,
    ),
    money: true,
  );
}

/// Tóm tắt 1 dòng cho lịch sử gần đây ở khổ hẹp (`detail.js:98`, T4-F5 Q14).
String priceRuleRecentLine(CustomerPriceRuleActivityDto a) {
  final oldPrice = (a.oldValue?['rule_price_minor'] as num?)?.toInt();
  final newPrice = (a.newValue['rule_price_minor'] as num?)?.toInt();
  if (a.activityType == CustomerPriceRuleActivityType.updated &&
      oldPrice != null &&
      newPrice != null) {
    final oldText = MoneyFormatter.format(
      amountMinor: oldPrice,
      currencyCode: 'VND',
    );
    final newText = MoneyFormatter.format(
      amountMinor: newPrice,
      currencyCode: 'VND',
    );
    return '$oldText → $newText';
  }
  final reason = a.reason?.trim() ?? '';
  if (reason.isNotEmpty) return reason;
  if (newPrice != null) {
    final newText = MoneyFormatter.format(
      amountMinor: newPrice,
      currencyCode: 'VND',
    );
    return 'Giá $newText';
  }
  return '';
}

/// Văn bản lý do tắt (T4-F5 Q14).
String priceRuleDisabledReasonText(String? r) {
  final trimmed = r?.trim() ?? '';
  return trimmed.isEmpty ? 'Không có' : trimmed;
}

/// Tập quyền thao tác của màn chi tiết (T4-F5 Q14).
({bool edit, bool disable, bool reenable, bool history}) priceRuleDetailActions(
  List<String> a,
) => (
  edit: a.contains(CustomerPriceRuleAvailableActions.edit),
  disable: a.contains(CustomerPriceRuleAvailableActions.disable),
  reenable: a.contains(CustomerPriceRuleAvailableActions.reenable),
  history: a.contains(CustomerPriceRuleAvailableActions.history),
);

/// Bị chặn bật lại vì hết hiệu lực và có quyền sửa hay không (T4-F5 Q14).
bool priceRuleReenableOffersEdit(
  RuleValidationOutcomeDto o,
  List<String> actions,
) =>
    o.outcome == 'blocked' &&
    o.blockingCodes.contains('effective_period_expired') &&
    actions.contains(CustomerPriceRuleAvailableActions.edit);
