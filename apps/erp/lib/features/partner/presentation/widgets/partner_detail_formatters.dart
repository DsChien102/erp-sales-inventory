import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';

abstract final class PartnerDetailFormatters {
  static String roleBadgeLabel(List<PartnerRoleType> roles) {
    if (roles.length >= 2) return 'KH & NCC';
    if (roles.contains(PartnerRoleType.customer)) return 'KH';
    if (roles.contains(PartnerRoleType.supplier)) return 'NCC';
    return '';
  }

  static String? primaryPhone(PartnerDetailDto detail) {
    return switch (detail.partnerType) {
      PartnerType.person => detail.personProfile?.phone,
      PartnerType.organization => detail.organizationProfile?.phone,
    };
  }

  static String? primaryEmail(PartnerDetailDto detail) {
    return switch (detail.partnerType) {
      PartnerType.person => detail.personProfile?.email,
      PartnerType.organization => detail.organizationProfile?.email,
    };
  }

  static String? taxCode(PartnerDetailDto detail) {
    return switch (detail.partnerType) {
      PartnerType.person => detail.personProfile?.taxCode,
      PartnerType.organization => detail.organizationProfile?.taxCode,
    };
  }

  static InvoiceProfileInput? invoice(PartnerDetailDto detail) {
    return switch (detail.partnerType) {
      PartnerType.person => detail.personProfile?.invoice,
      PartnerType.organization => detail.organizationProfile?.invoice,
    };
  }

  static DeliveryAddressInput? delivery(PartnerDetailDto detail) {
    return switch (detail.partnerType) {
      PartnerType.person => detail.personProfile?.delivery,
      PartnerType.organization => detail.organizationProfile?.delivery,
    };
  }

  static String? note(PartnerDetailDto detail) {
    return switch (detail.partnerType) {
      PartnerType.person => detail.personProfile?.note,
      PartnerType.organization => detail.organizationProfile?.note,
    };
  }

  static String formatDeliveryAddress(DeliveryAddressInput? delivery) {
    if (delivery == null) return '';
    return [
      delivery.address,
      delivery.commune,
      delivery.province,
    ].where((part) => part != null && part.trim().isNotEmpty).join(', ');
  }

  static String? createdDateLabel(PartnerDetailDto detail) {
    return formatDateTime(detail.createdAt, dateOnly: true);
  }

  static String? formatDateTime(DateTime? value, {bool dateOnly = false}) {
    if (value == null) return null;
    if (dateOnly) return VDateTime.date(value);
    final ict = VDateTime.toIct(value);
    final date =
        '${ict.day.toString().padLeft(2, '0')}/'
        '${ict.month.toString().padLeft(2, '0')}/'
        '${ict.year}';
    final time =
        '${ict.hour.toString().padLeft(2, '0')}:'
        '${ict.minute.toString().padLeft(2, '0')}';
    return '$date $time';
  }

  static String createdActivityText(PartnerDetailDto detail) {
    return 'Tạo mới hồ sơ';
  }
}

/// Nhãn ngắn vai trò ở đầu hồ sơ (`KH & NCC` / `Khách hàng` / `Nhà cung cấp` / `Chưa có vai trò`).
String partnerDetailRoleLabel(List<PartnerRoleType> roles) {
  final hasCustomer = roles.contains(PartnerRoleType.customer);
  final hasSupplier = roles.contains(PartnerRoleType.supplier);
  if (hasCustomer && hasSupplier) return 'KH & NCC';
  if (hasCustomer) return 'Khách hàng';
  if (hasSupplier) return 'Nhà cung cấp';
  return 'Chưa có vai trò';
}

String? organizationTypeLabel(OrganizationType? type) => switch (type) {
      OrganizationType.company => 'Công ty',
      OrganizationType.businessHousehold => 'Hộ kinh doanh',
      OrganizationType.other => 'Khác',
      null => null,
    };

/// Nhãn thiếu ở mục Hóa đơn / thuế (chuyển từ `_invoiceBadgeLabel`, giữ chữ).
String? partnerInvoiceBadgeLabel(PartnerDetailDto dto) {
  final invoice = PartnerDetailFormatters.invoice(dto);
  final taxCode = PartnerDetailFormatters.taxCode(dto)?.trim() ?? '';
  final invoiceName = invoice?.invoiceName?.trim() ?? '';
  final invoiceAddress = invoice?.invoiceAddress?.trim() ?? '';

  final missing = <String>[];
  if (taxCode.isEmpty) missing.add('MST');

  if (dto.partnerType == PartnerType.person) {
    if (invoiceAddress.isEmpty) missing.add('địa chỉ');
  } else {
    if (invoiceName.isEmpty) missing.add('tên HĐ');
    if (invoiceAddress.isEmpty) missing.add('địa chỉ');
  }

  if (missing.isEmpty) return null;
  final joined = switch (missing.length) {
    1 => missing.single,
    2 => '${missing[0]} và ${missing[1]}',
    _ => '${missing.sublist(0, missing.length - 1).join(', ')} và ${missing.last}',
  };
  return 'Thiếu $joined';
}
