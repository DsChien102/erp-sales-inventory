import 'package:c45_design_system/design_system.dart';

import '../../../core/formatting/money_formatter.dart';

DateTime _deviceToday() {
  final d = VDateTime.currentBusinessDate();
  return DateTime.utc(d.year, d.month, d.day);
}

/// Ngày "hôm nay" cho form giá riêng (mặc định theo thiết bị; gán lại được trong test — Q8).
DateTime Function() priceRuleToday = _deviceToday;

/// Chênh lệch có dấu đủ: "−10.741đ (−9,3%)" (dấu trừ U+2212), "+14.259đ (+15,7%)".
/// Khi `baseMinor` là 0 hoặc `null` → chỉ trả phần tiền (Q10).
String signedDiff(
  int diffMinor,
  int? baseMinor, {
  String currencyCode = 'VND',
}) {
  final sign = diffMinor > 0
      ? '+'
      : diffMinor < 0
      ? '−'
      : '';
  final amount = MoneyFormatter.format(
    amountMinor: diffMinor.abs(),
    currencyCode: currencyCode,
  );
  final label = '$sign$amount';
  if (baseMinor == null || baseMinor == 0) return label;
  final pct = ((diffMinor / baseMinor) * 100)
      .abs()
      .toStringAsFixed(1)
      .replaceAll('.', ',');
  return '$label ($sign$pct%)';
}

/// Giá trị dài hơn 20 ký tự → thẻ so sánh xếp 2 dòng (nhãn trên, giá trị dưới canh phải).
bool isLongValue(String value) => value.length > 20;

/// Định dạng số nguyên nhóm 3 chữ số bằng dấu chấm (VD: 105000 → "105.000", Q9).
String dottedAmount(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buf.write('.');
    }
    buf.write(digits[i]);
  }
  return negative ? '-$buf' : buf.toString();
}

/// Đọc số nguyên từ chuỗi dấu chấm (VD: "105.000" → 105000; rỗng → `null`, Q9).
int? parseDottedAmount(String raw) {
  final cleaned = raw.replaceAll('.', '').trim();
  if (cleaned.isEmpty) return null;
  return int.tryParse(cleaned);
}

/// Lưới ô ngày trong tháng, tuần bắt đầu Thứ Hai (`null` = ô trống đầu tuần, Q10).
List<int?> monthGridCells(int year, int month) {
  final offset = (DateTime.utc(year, month, 1).weekday + 6) % 7;
  final days = DateTime.utc(year, month + 1, 0).day;
  return [
    for (var i = 0; i < offset; i++) null,
    for (var d = 1; d <= days; d++) d,
  ];
}

/// Chuỗi "Cập nhật gần nhất" một dòng: `<name> · dd/MM/yyyy · HH:mm` (giờ địa phương, Q10).
String priceRuleLastUpdatedText(String name, DateTime at) {
  final local = at.toLocal();
  final dd = local.day.toString().padLeft(2, '0');
  final mm = local.month.toString().padLeft(2, '0');
  final yyyy = local.year.toString().padLeft(4, '0');
  final hh = local.hour.toString().padLeft(2, '0');
  final min = local.minute.toString().padLeft(2, '0');
  return '$name · $dd/$mm/$yyyy · $hh:$min';
}

bool _sameCalendarDate(DateTime? a, DateTime? b) {
  if (a == null && b == null) return true;
  if (a == null || b == null) return false;
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

/// So sánh hai cặp khoảng hiệu lực theo ngày lịch (Q10).
bool priceRuleDatesChanged({
  required DateTime? fromA,
  required DateTime? toA,
  required DateTime? fromB,
  required DateTime? toB,
}) {
  return !_sameCalendarDate(fromA, fromB) || !_sameCalendarDate(toA, toB);
}
