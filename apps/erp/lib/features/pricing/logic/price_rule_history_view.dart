import 'package:c45_design_system/design_system.dart';

import '../../../core/formatting/money_formatter.dart';
import '../data/models.dart';
import 'price_rule_history_filter.dart';

/// Nhãn ngắn (web, bảng) — nguồn duy nhất, `PriceRuleHistoryShared` dùng lại.
String priceRuleActivityLabel(CustomerPriceRuleActivityType type) => switch (type) {
  CustomerPriceRuleActivityType.created => 'Tạo giá riêng',
  CustomerPriceRuleActivityType.updated => 'Sửa giá',
  CustomerPriceRuleActivityType.disabled => 'Tắt',
  CustomerPriceRuleActivityType.reenabled => 'Bật lại',
  CustomerPriceRuleActivityType.deleted => 'Xóa',
  CustomerPriceRuleActivityType.importCreated ||
  CustomerPriceRuleActivityType.importUpdated => 'Nhập Excel',
  CustomerPriceRuleActivityType.memoryCreated ||
  CustomerPriceRuleActivityType.memoryUpdated => 'Từ đơn hàng',
};

/// Nhãn chi tiết (iPhone, sheet) — nguồn duy nhất.
String priceRuleActivityLabelDetail(CustomerPriceRuleActivityType type) => switch (type) {
  CustomerPriceRuleActivityType.created => 'Tạo giá riêng',
  CustomerPriceRuleActivityType.updated => 'Sửa giá riêng',
  CustomerPriceRuleActivityType.disabled => 'Tắt giá riêng',
  CustomerPriceRuleActivityType.reenabled => 'Bật lại giá riêng',
  CustomerPriceRuleActivityType.deleted => 'Xóa giá riêng',
  CustomerPriceRuleActivityType.importCreated => 'Tạo từ nhập Excel',
  CustomerPriceRuleActivityType.importUpdated => 'Cập nhật từ nhập Excel',
  CustomerPriceRuleActivityType.memoryCreated => 'Ghi nhận nhớ giá',
  CustomerPriceRuleActivityType.memoryUpdated => 'Cập nhật giá nhớ',
};

bool priceRuleHistoryMatchesQuick(
  CustomerPriceRuleActivityType t,
  PriceRuleHistoryQuick q,
) {
  return switch (q) {
    PriceRuleHistoryQuick.all => true,
    PriceRuleHistoryQuick.priceEdit =>
      t == CustomerPriceRuleActivityType.created || t == CustomerPriceRuleActivityType.updated,
    PriceRuleHistoryQuick.toggle =>
      t == CustomerPriceRuleActivityType.disabled || t == CustomerPriceRuleActivityType.reenabled,
  };
}

bool priceRuleHistoryMatchesType(
  CustomerPriceRuleActivityType t,
  PriceRuleHistoryType f,
) {
  return switch (f) {
    PriceRuleHistoryType.all => true,
    PriceRuleHistoryType.created => t == CustomerPriceRuleActivityType.created,
    PriceRuleHistoryType.updated => t == CustomerPriceRuleActivityType.updated,
    PriceRuleHistoryType.disabled => t == CustomerPriceRuleActivityType.disabled,
    PriceRuleHistoryType.reenabled => t == CustomerPriceRuleActivityType.reenabled,
  };
}

bool priceRuleHistoryMatchesQuery(CustomerPriceRuleActivityDto a, String q) {
  final needle = q.trim().toLowerCase();
  if (needle.isEmpty) return true;
  return priceRuleActivityLabel(a.activityType).toLowerCase().contains(needle) ||
      priceRuleActivityLabelDetail(a.activityType).toLowerCase().contains(needle) ||
      a.actor.displayName.toLowerCase().contains(needle);
}

List<CustomerPriceRuleActivityDto> priceRuleHistoryApply(
  List<CustomerPriceRuleActivityDto> items,
  PriceRuleHistoryFilter f, {
  required DateTime now,
}) {
  final days = f.time.days;
  final cutoff = days == null ? null : now.subtract(Duration(days: days));

  final filtered = items.where((a) {
    if (!priceRuleHistoryMatchesQuick(a.activityType, f.quick)) return false;
    if (!priceRuleHistoryMatchesType(a.activityType, f.type)) return false;
    if (cutoff != null && !a.createdAt.isAfter(cutoff)) return false;
    if (!priceRuleHistoryMatchesQuery(a, f.query)) return false;
    return true;
  }).toList();

  return f.newestFirst ? filtered : filtered.reversed.toList();
}

Map<PriceRuleHistoryQuick, int> priceRuleHistoryQuickCounts(
  List<CustomerPriceRuleActivityDto> items,
  PriceRuleHistoryFilter f, {
  required DateTime now,
}) {
  return {
    for (final q in PriceRuleHistoryQuick.values)
      q: priceRuleHistoryApply(items, f.copyWith(quick: q), now: now).length,
  };
}

List<({String label, List<CustomerPriceRuleActivityDto> items})> priceRuleHistoryGroupByMonth(
  List<CustomerPriceRuleActivityDto> items,
) {
  final out = <({String label, List<CustomerPriceRuleActivityDto> items})>[];
  for (final a in items) {
    final ict = VDateTime.toIct(a.createdAt);
    final label = 'Tháng ${ict.month}/${ict.year}';
    if (out.isNotEmpty && out.last.label == label) {
      out.last.items.add(a);
    } else {
      out.add((label: label, items: [a]));
    }
  }
  return out;
}

String priceRuleHistoryRowTime(DateTime at) {
  final ict = VDateTime.toIct(at);
  final dd = ict.day.toString().padLeft(2, '0');
  final mm = ict.month.toString().padLeft(2, '0');
  final hh = ict.hour.toString().padLeft(2, '0');
  final min = ict.minute.toString().padLeft(2, '0');
  return '$dd/$mm · $hh:$min';
}

bool _has(Map<String, Object?>? m, String k) => m != null && m.containsKey(k);

int? priceRuleActivityOldPrice(CustomerPriceRuleActivityDto a) =>
    (a.oldValue?['rule_price_minor'] as num?)?.toInt();

int? priceRuleActivityNewPrice(CustomerPriceRuleActivityDto a) =>
    (a.newValue['rule_price_minor'] as num?)?.toInt();

bool priceRuleActivityHasPeriod(CustomerPriceRuleActivityDto a) =>
    _has(a.newValue, 'effective_from');

String _formatMoney(int amountMinor) =>
    MoneyFormatter.format(amountMinor: amountMinor, currencyCode: 'VND');

({String? old, String current}) priceRuleHistoryPriceCell(
  CustomerPriceRuleActivityDto a,
) {
  final oldPrice = priceRuleActivityOldPrice(a);
  final newPrice = priceRuleActivityNewPrice(a);
  if (oldPrice != null && newPrice != null && oldPrice != newPrice) {
    return (old: _formatMoney(oldPrice), current: _formatMoney(newPrice));
  }
  return (old: null, current: newPrice != null ? _formatMoney(newPrice) : '—');
}

({String current, String? previous}) priceRuleHistoryPeriodCell(
  CustomerPriceRuleActivityDto a,
) {
  if (!priceRuleActivityHasPeriod(a)) {
    return (current: '—', previous: null);
  }
  final newFrom = a.newValue['effective_from'] as String?;
  final newTo = a.newValue['effective_to'] as String?;
  final current =
      '${VDateTime.parseAndFormatCalendarDate(newFrom)} – ${VDateTime.parseAndFormatCalendarDate(newTo)}';

  if (!_has(a.oldValue, 'effective_from')) {
    return (current: current, previous: null);
  }
  final oldFrom = a.oldValue?['effective_from'] as String?;
  final oldTo = a.oldValue?['effective_to'] as String?;
  if (oldFrom != newFrom || oldTo != newTo) {
    final prev =
        'Trước: ${VDateTime.parseAndFormatCalendarDate(oldFrom)} – ${VDateTime.parseAndFormatCalendarDate(oldTo)}';
    return (current: current, previous: prev);
  }
  return (current: current, previous: null);
}

String priceRuleHistoryCountText(int n, {required bool wide}) =>
    wide ? '$n kết quả' : '$n hoạt động';
