import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/partner/data/models/partner_enums.dart';
import 'package:erp/features/partner/data/models/partner_list_item.dart';
import 'package:erp/features/pricing/data/models.dart';

/// Nhãn vai trò khách hàng (T4-F4 Q18).
String priceRuleCustomerRoleLabel(List<PartnerRoleType> roles) {
  final hasCustomer = roles.contains(PartnerRoleType.customer);
  final hasSupplier = roles.contains(PartnerRoleType.supplier);
  if (hasCustomer && hasSupplier) return 'KH & NCC';
  if (hasCustomer) return 'Khách hàng';
  if (hasSupplier) return 'Nhà cung cấp';
  return 'Chưa có vai trò';
}

/// Dòng phụ khách hàng trên sheet iPhone (T4-F4 Q18).
String? priceRuleCustomerSubline(PartnerListItemDto customer) {
  final contact = _nonEmpty(customer.email) ?? _nonEmpty(customer.phone);
  final isSupplier = customer.roles.contains(PartnerRoleType.supplier);
  final parts = <String>[
    ?contact,
    if (isSupplier) 'Cũng là NCC',
  ];
  if (parts.isEmpty) return null;
  return parts.join(' · ');
}

/// Dòng giá sàn của đơn vị trên sheet iPhone (T4-F4 Q18).
String? priceRuleUnitFloorLine(
  PriceRuleUnitOption unit, {
  String currencyCode = 'VND',
}) {
  if (unit.floorPriceHidden) return null;
  final floor = unit.floorPriceMinor;
  if (floor == null) return 'Không có giá sàn';
  final formatted = MoneyFormatter.format(
    amountMinor: floor,
    currencyCode: currencyCode,
  );
  return 'Giá sàn $formatted';
}

/// Số đơn vị ở tiêu đề nhóm sheet iPhone (T4-F4 Q18).
String priceRuleUnitCountText(int count) => count > 0 ? '$count đơn vị' : '';

String? _nonEmpty(String? s) {
  if (s == null) return null;
  final trimmed = s.trim();
  return trimmed.isEmpty ? null : trimmed;
}
