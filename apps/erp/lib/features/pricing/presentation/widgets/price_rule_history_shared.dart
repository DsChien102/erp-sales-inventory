import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_history_view.dart';

/// Shared formatters & labels cho SG-06 (D-01…D-08).
abstract final class PriceRuleHistoryShared {
  static String activityLabel(CustomerPriceRuleActivityType type) => priceRuleActivityLabel(type);

  static String activityLabelDetail(CustomerPriceRuleActivityType type) =>
      priceRuleActivityLabelDetail(type);

  static String sourceLabel(CustomerPriceRuleSourceType src) => switch (src) {
    CustomerPriceRuleSourceType.manual => 'Tạo thủ công',
    CustomerPriceRuleSourceType.excelImport => 'Nhập Excel',
    CustomerPriceRuleSourceType.salesOrder => 'Từ đơn hàng',
    CustomerPriceRuleSourceType.migration => 'Hệ thống',
  };

  static VIcons activityIcon(CustomerPriceRuleActivityType type) => switch (type) {
    CustomerPriceRuleActivityType.created => VIcons.addCircle,
    CustomerPriceRuleActivityType.updated => VIcons.edit,
    CustomerPriceRuleActivityType.disabled => VIcons.powerOff,
    CustomerPriceRuleActivityType.reenabled => VIcons.power,
    CustomerPriceRuleActivityType.deleted => VIcons.delete,
    CustomerPriceRuleActivityType.importCreated ||
    CustomerPriceRuleActivityType.importUpdated => VIcons.download,
    CustomerPriceRuleActivityType.memoryCreated ||
    CustomerPriceRuleActivityType.memoryUpdated => VIcons.receipt,
  };

  static VComponentTone activityTone(CustomerPriceRuleActivityType type) => switch (type) {
    CustomerPriceRuleActivityType.disabled ||
    CustomerPriceRuleActivityType.deleted => VComponentTone.danger,
    CustomerPriceRuleActivityType.reenabled => VComponentTone.success,
    CustomerPriceRuleActivityType.updated => VComponentTone.primary,
    CustomerPriceRuleActivityType.created ||
    CustomerPriceRuleActivityType.importCreated ||
    CustomerPriceRuleActivityType.memoryCreated => VComponentTone.info,
    _ => VComponentTone.neutral,
  };

  static String formatMoney(int amountMinor) => MoneyFormatter.formatMinor(amountMinor);

  static String formatDateTime(DateTime d) {
    final ict = VDateTime.toIct(d);
    return '${ict.day.toString().padLeft(2, '0')}/'
        '${ict.month.toString().padLeft(2, '0')}/'
        '${ict.year} '
        '${ict.hour.toString().padLeft(2, '0')}:'
        '${ict.minute.toString().padLeft(2, '0')}';
  }

  static String formatDateStr(String? dateStr) => VDateTime.parseAndFormatCalendarDate(dateStr);

  /// Tóm tắt thay đổi ngắn cho timeline item (D-01, D-02).
  static String? activitySummary(CustomerPriceRuleActivityDto activity) {
    final oldValue = activity.oldValue;
    final newValue = activity.newValue;
    final oldPrice = (oldValue?['rule_price_minor'] as num?)?.toInt();
    final newPrice = (newValue['rule_price_minor'] as num?)?.toInt();

    if (activity.activityType == CustomerPriceRuleActivityType.updated &&
        oldPrice != null &&
        newPrice != null) {
      return 'Giá đổi từ ${formatMoney(oldPrice)} → ${formatMoney(newPrice)}';
    }
    if (activity.reason != null && activity.reason!.isNotEmpty) {
      return 'Lý do: ${activity.reason}';
    }
    if (newPrice != null) return 'Giá áp dụng: ${formatMoney(newPrice)}';
    return null;
  }
}
