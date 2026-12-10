import '../../data/models.dart';
import 'package:c45_design_system/design_system.dart';

export '../../logic/product_change_history_labels.dart';

String formatProductChangeHistoryDateTime(DateTime occurredAt) {
  final ict = VDateTime.toIct(occurredAt);
  final year = ict.year.toString().padLeft(4, '0');
  final month = ict.month.toString().padLeft(2, '0');
  final day = ict.day.toString().padLeft(2, '0');
  final hour = ict.hour.toString().padLeft(2, '0');
  final minute = ict.minute.toString().padLeft(2, '0');
  return '$year-$month-$day $hour:$minute';
}

/// "dd/MM/yyyy" theo giờ ICT.
String productHistoryDay(DateTime occurredAt) {
  final date = formatProductChangeHistoryDateTime(occurredAt).substring(0, 10).split('-');
  return '${date[2]}/${date[1]}/${date[0]}';
}

/// "HH:mm" theo giờ ICT.
String productHistoryTime(DateTime occurredAt) =>
    formatProductChangeHistoryDateTime(occurredAt).substring(11);

const _statusLabels = {
  'active': 'Đang kinh doanh',
  'inactive': 'Ngừng kinh doanh',
  'soft_deleted': 'Đã xoá',
};

/// Giá trị trước — sau; trạng thái kinh doanh ghi bằng chữ, dữ liệu ẩn là "***".
String productHistoryValueText(ProductChangeHistoryEntryDto entry) {
  final isStatus = switch (entry.changeType) {
    ProductChangeHistoryAction.statusChanged ||
    ProductChangeHistoryAction.deactivated ||
    ProductChangeHistoryAction.reactivated => true,
    _ => false,
  };
  String? text(String? value) {
    if (entry.isSensitiveMasked) return '***';
    return isStatus ? _statusLabels[value] ?? value : value;
  }

  return [text(entry.valueBefore), text(entry.valueAfter)].nonNulls.join(' — ');
}

String formatProductPriceBandSourceType(PriceBandSourceType? sourceType) {
  return switch (sourceType) {
    PriceBandSourceType.ruleBased => 'Theo khung giá cửa hàng',
    PriceBandSourceType.customConfig => 'Tự động riêng theo cấu hình',
    PriceBandSourceType.manual => 'Nhập thủ công',
    null => 'Chưa có khung giá',
  };
}

String formatProductPriceBandHistoryTrigger(
  ProductPriceBandHistoryTrigger trigger,
) {
  return switch (trigger) {
    ProductPriceBandHistoryTrigger.direct => 'Thao tác trực tiếp',
    ProductPriceBandHistoryTrigger.basePriceChanged => 'Tự động do Giá cơ sở thay đổi',
    ProductPriceBandHistoryTrigger.storeRuleChanged => 'Tự động do khung giá cửa hàng thay đổi',
  };
}

String formatProductPriceBandHistoryMoney(int? value, String currency) {
  if (value == null) return '—';
  final formatted = VMoneyValidator.format(value).replaceAll(',', '.');
  return currency.toUpperCase() == 'VND' ? '$formatted đ' : '$formatted ${currency.toUpperCase()}';
}
