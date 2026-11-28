import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/widgets/profile_block/profile_block.dart';
import 'package:erp/core/widgets/profile_block/profile_block_tag.dart';
import 'package:erp/core/widgets/profile_block/profile_key_value.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/logic/partner_rules.dart';
import 'package:flutter/material.dart';

import '../partner_contact_add_method_sheet.dart';
import '../partner_detail_contacts_card.dart';
import '../partner_detail_formatters.dart';
import 'partner_detail_hero.dart';
import 'partner_missing.dart';

/// Thân hồ sơ KH & NCC khổ iPhone (`.mdd-scroll`): mọi mục mở sẵn (Q2, Q3, Q12–Q15).
class PartnerDetailNarrow extends StatelessWidget {
  const PartnerDetailNarrow({
    super.key,
    required this.dto,
    required this.onRefresh,
    required this.onEdit,
    required this.onOpenContacts,
    required this.onOpenHistory,
    required this.onAddContact,
    this.customerSection,
    this.supplierSections,
  });

  final PartnerDetailDto dto;
  final Future<void> Function() onRefresh;
  final VoidCallback onEdit;
  final VoidCallback onOpenContacts;
  final VoidCallback onOpenHistory;
  final ValueChanged<AddContactMethod?> onAddContact;
  final Widget Function(BuildContext, PartnerDetailDto, ProfileBlockLayout)? customerSection;
  final List<Widget> Function(BuildContext, PartnerDetailDto, ProfileBlockLayout)?
      supplierSections;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isPerson = dto.partnerType == PartnerType.person;
    final missingDesc = partnerMissingDescription(dto);
    final canEdit = !dto.isSystem && dto.availableActions.contains(PartnerAvailableAction.update);

    final mainRows = _mainInfoRows(dto);
    final invoiceRows = _invoiceRows(dto);
    final deliveryRows = _deliveryRows(dto);
    final note = PartnerDetailFormatters.note(dto)?.trim() ?? '';

    final invoiceEmpty = invoiceRows.every((r) => r.value == null || r.value!.trim().isEmpty);
    final deliveryEmpty = deliveryRows.every((r) => r.value == null || r.value!.trim().isEmpty);
    final noteEmpty = note.isEmpty;
    final invoiceBadge = partnerInvoiceBadgeLabel(dto);

    final emptyItems = <PartnerEmptySectionItem>[
      if (invoiceEmpty) PartnerEmptySectionItem(title: 'Hóa đơn / thuế', subtitle: invoiceBadge),
      if (deliveryEmpty) const PartnerEmptySectionItem(title: 'Địa chỉ giao hàng'),
      if (noteEmpty) const PartnerEmptySectionItem(title: 'Ghi chú'),
    ];

    final showCustomer =
        customerSection != null && !dto.isSystem && dto.roles.contains(PartnerRoleType.customer);
    final showSupplier =
        supplierSections != null && !dto.isSystem && dto.roles.contains(PartnerRoleType.supplier);

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          VSpacing.space4,
          VSpacing.space4,
          VSpacing.space4,
          VSpacing.space6,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PartnerDetailHero(dto: dto),
            if ((PartnerDetailFormatters.primaryPhone(dto)?.trim().isNotEmpty ?? false) ||
                (PartnerDetailFormatters.primaryEmail(dto)?.trim().isNotEmpty ?? false) ||
                (PartnerDetailFormatters.taxCode(dto)?.trim().isNotEmpty ?? false)) ...[
              const SizedBox(height: VSpacing.space3),
              PartnerQuickLine(dto: dto),
            ],
            if (dto.status == PartnerStatus.inactive) ...[
              const SizedBox(height: VSpacing.space3),
              const VBanner(
                key: Key('wgt_e02_u01_fr02_01'),
                status: VBannerStatus.warning,
                title: 'KH & NCC này sẽ không được chọn cho giao dịch mới.',
              ),
            ],
            if (dto.isSystem) ...[
              const SizedBox(height: VSpacing.space3),
              const VBanner(
                status: VBannerStatus.info,
                title: 'Đối tác hệ thống, dùng cho phiếu nhận mua lẻ. Không sửa hoặc xoá được.',
              ),
            ] else if (missingDesc != null && dto.status == PartnerStatus.active) ...[
              const SizedBox(height: VSpacing.space3),
              PartnerMissingBanner(
                description: missingDesc,
                onFix: canEdit ? onEdit : null,
              ),
            ],
            if (showCustomer) customerSection!(context, dto, ProfileBlockLayout.narrow),
            ProfileBlock(
              layout: ProfileBlockLayout.narrow,
              title: isPerson ? 'Thông tin cá nhân' : 'Thông tin tổ chức',
              child: ProfileKeyValueList(
                rows: mainRows,
                layout: ProfileBlockLayout.narrow,
                hideEmpty: true,
              ),
            ),
            if (!isPerson)
              PartnerDetailContactsCard(
                dto: dto,
                layout: ProfileBlockLayout.narrow,
                onAdd: onAddContact,
                onTapViewAll: onOpenContacts,
              ),
            if (!invoiceEmpty)
              ProfileBlock(
                layout: ProfileBlockLayout.narrow,
                title: 'Hóa đơn / thuế',
                trailing: invoiceBadge != null
                    ? ProfileBlockTag(label: invoiceBadge, tone: ProfileBlockTone.danger)
                    : null,
                child: ProfileKeyValueList(
                  rows: invoiceRows,
                  layout: ProfileBlockLayout.narrow,
                  hideEmpty: true,
                ),
              ),
            if (!deliveryEmpty)
              ProfileBlock(
                layout: ProfileBlockLayout.narrow,
                title: 'Địa chỉ giao hàng',
                child: ProfileKeyValueList(
                  rows: deliveryRows,
                  layout: ProfileBlockLayout.narrow,
                  hideEmpty: true,
                ),
              ),
            if (!noteEmpty)
              ProfileBlock(
                layout: ProfileBlockLayout.narrow,
                title: 'Ghi chú',
                padding: const EdgeInsets.all(16),
                child: Text(
                  note,
                  style: VTypography.bodyDefault.copyWith(color: colors.textPrimary),
                ),
              ),
            PartnerEmptyGroup(
              items: emptyItems,
              canEdit: canEdit,
              onAdd: onEdit,
            ),
            if (showSupplier) ...supplierSections!(context, dto, ProfileBlockLayout.narrow),
            ProfileBlock(
              layout: ProfileBlockLayout.narrow,
              padding: EdgeInsets.zero,
              child: InkWell(
                onTap: onOpenHistory,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: VSpacing.minTouchTarget),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        VIcon(icon: VIcons.settings, size: 18, color: colors.textSecondary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Lịch sử thao tác',
                            style: VTypography.bodyDefault.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        VIcon(icon: VIcons.chevronRight, size: 18, color: colors.textMuted),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

List<ProfileKeyValueRow> _mainInfoRows(PartnerDetailDto dto) {
  if (dto.partnerType == PartnerType.person) {
    final p = dto.personProfile;
    return [
      ProfileKeyValueRow('Danh xưng', p?.title?.value),
      ProfileKeyValueRow('Họ và tên', p?.fullName),
      ProfileKeyValueRow('Tên thường gọi', p?.nickname),
      ProfileKeyValueRow('SĐT chính', p?.phone, mono: true),
      ProfileKeyValueRow('SĐT phụ', p?.phone2, mono: true),
      ProfileKeyValueRow('Email', p?.email),
    ];
  }
  final o = dto.organizationProfile;
  return [
    ProfileKeyValueRow('Loại tổ chức', organizationTypeLabel(o?.organizationType)),
    ProfileKeyValueRow('Tên tổ chức', o?.organizationName),
    ProfileKeyValueRow('Tên viết tắt', o?.shortName),
    ProfileKeyValueRow('Tên quốc tế', o?.intlName),
    ProfileKeyValueRow('SĐT chính', o?.phone, mono: true),
    ProfileKeyValueRow('Email', o?.email),
  ];
}

List<ProfileKeyValueRow> _invoiceRows(PartnerDetailDto dto) {
  final inv = PartnerDetailFormatters.invoice(dto);
  return [
    ProfileKeyValueRow('MST', PartnerDetailFormatters.taxCode(dto), mono: true),
    ProfileKeyValueRow('Tên xuất hóa đơn', inv?.invoiceName),
    ProfileKeyValueRow('Email nhận hóa đơn', inv?.invoiceEmail),
    ProfileKeyValueRow('Địa chỉ xuất hóa đơn', inv?.invoiceAddress),
  ];
}

List<ProfileKeyValueRow> _deliveryRows(PartnerDetailDto dto) {
  final del = PartnerDetailFormatters.delivery(dto);
  return [
    ProfileKeyValueRow('Tỉnh / Thành phố', del?.province),
    ProfileKeyValueRow('Xã / Phường', del?.commune),
    ProfileKeyValueRow('Địa chỉ chi tiết', del?.address),
  ];
}
