import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/widgets/profile_block/profile_block.dart';
import 'package:erp/core/widgets/profile_block/profile_block_tag.dart';
import 'package:erp/core/widgets/profile_block/profile_key_value.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/logic/partner_rules.dart';
import 'package:flutter/material.dart';

import '../../shared/partner_avatar.dart';
import '../../shared/partner_status.dart';
import '../../shared/partner_web_crumb_header.dart';
import '../partner_contact_add_method_sheet.dart';
import '../partner_detail_contacts_card.dart';
import '../partner_detail_formatters.dart';

/// Đầu trang web hồ sơ KH & NCC (`.wd-head`).
class PartnerDetailWideHeader extends StatelessWidget {
  const PartnerDetailWideHeader({
    super.key,
    required this.dto,
    required this.onBack,
    required this.onOpenHistory,
    required this.onEdit,
    required this.actionsMenuBuilder,
  });

  final PartnerDetailDto dto;
  final VoidCallback onBack;
  final VoidCallback onOpenHistory;
  final VoidCallback onEdit;
  final Widget Function(BuildContext context)? actionsMenuBuilder;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isPerson = dto.partnerType == PartnerType.person;
    final typeLabel = isPerson ? 'Cá nhân' : 'Tổ chức';
    final roleLabel = partnerDetailRoleLabel(dto.roles);
    final phone = PartnerDetailFormatters.primaryPhone(dto)?.trim() ?? '';
    final email = PartnerDetailFormatters.primaryEmail(dto)?.trim() ?? '';
    final taxCode = PartnerDetailFormatters.taxCode(dto)?.trim() ?? '';

    final quickItems = <(VIcons?, String, bool)>[
      if (phone.isNotEmpty) (VIcons.phone, phone, true),
      if (email.isNotEmpty) (VIcons.mail, email, false),
      if (taxCode.isNotEmpty) (null, 'MST $taxCode', true),
    ];

    final canEdit = dto.availableActions.contains(PartnerAvailableAction.update);

    return PartnerWebCrumbHeader(
      crumb: 'KH & NCC',
      current: 'Hồ sơ KH & NCC',
      onCrumb: onBack,
      leading: PartnerInitialsAvatar(name: dto.displayName, size: 56),
      title: Text(dto.displayName, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '$typeLabel · $roleLabel',
                style: VTypography.bodySmall.copyWith(color: colors.textSecondary),
              ),
              PartnerStatusDot(active: dto.status == PartnerStatus.active),
            ],
          ),
          if (quickItems.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var i = 0; i < quickItems.length; i++) ...[
                  if (i > 0) Container(width: 1, height: 14, color: colors.borderStrong),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (quickItems[i].$1 != null) ...[
                        VIcon(icon: quickItems[i].$1!, size: 14, color: colors.textSecondary),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        quickItems[i].$2,
                        style:
                            (quickItems[i].$3 ? VTypography.bodySmallMono : VTypography.bodySmall)
                                .copyWith(color: colors.textPrimary),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          VButton(
            label: 'Lịch sử thao tác',
            variant: VButtonVariant.secondary,
            onPressed: onOpenHistory,
          ),
          if (!dto.isSystem) ...[
            if (actionsMenuBuilder != null) ...[
              const SizedBox(width: VSpacing.space2),
              actionsMenuBuilder!(context),
            ],
            const SizedBox(width: VSpacing.space2),
            VButton(
              label: 'Chỉnh sửa',
              variant: VButtonVariant.primary,
              onPressed: canEdit ? onEdit : null,
            ),
          ],
        ],
      ),
    );
  }
}

/// Bố cục web ≥ 840 (`.wd`): đầu trang có đường dẫn, thân 2 cột (1.5fr / 1fr) hoặc 1 cột (max 720).
class PartnerDetailWide extends StatelessWidget {
  const PartnerDetailWide({
    super.key,
    required this.dto,
    required this.onBack,
    required this.onOpenHistory,
    required this.onEdit,
    required this.onOpenContacts,
    required this.onAddContact,
    this.actionsMenuBuilder,
    this.customerSection,
    this.supplierSections,
  });

  final PartnerDetailDto dto;
  final VoidCallback onBack;
  final VoidCallback onOpenHistory;
  final VoidCallback onEdit;
  final VoidCallback onOpenContacts;
  final ValueChanged<AddContactMethod?> onAddContact;
  final Widget Function(BuildContext context)? actionsMenuBuilder;
  final Widget Function(BuildContext, PartnerDetailDto, ProfileBlockLayout)? customerSection;
  final List<Widget> Function(BuildContext, PartnerDetailDto, ProfileBlockLayout)? supplierSections;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isPerson = dto.partnerType == PartnerType.person;
    final missingDesc = partnerMissingDescription(dto);
    final invoiceBadge = partnerInvoiceBadgeLabel(dto);
    final delivery = PartnerDetailFormatters.delivery(dto);
    final deliveryEmpty =
        (delivery?.province?.trim().isEmpty ?? true) &&
        (delivery?.commune?.trim().isEmpty ?? true) &&
        (delivery?.address?.trim().isEmpty ?? true);
    final note = PartnerDetailFormatters.note(dto)?.trim() ?? '';

    final hasSideColumn = partnerDetailHasSideColumn(
      dto,
      hasCustomerSection: customerSection != null,
      hasSupplierSections: supplierSections != null,
    );

    final showCustomer =
        customerSection != null && !dto.isSystem && dto.roles.contains(PartnerRoleType.customer);
    final showSupplier =
        supplierSections != null && !dto.isSystem && dto.roles.contains(PartnerRoleType.supplier);

    final leftColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileBlock(
          layout: ProfileBlockLayout.wide,
          title: isPerson ? 'Thông tin cá nhân' : 'Thông tin tổ chức',
          icon: isPerson ? VIcons.person : VIcons.apartment,
          child: ProfileKeyValueList(
            rows: _mainInfoRows(dto),
            layout: ProfileBlockLayout.wide,
          ),
        ),
        ProfileBlock(
          layout: ProfileBlockLayout.wide,
          title: 'Hóa đơn / thuế',
          icon: VIcons.receipt,
          trailing: invoiceBadge != null
              ? ProfileBlockTag(label: invoiceBadge, tone: ProfileBlockTone.danger)
              : null,
          child: ProfileKeyValueList(
            rows: _invoiceRows(dto),
            layout: ProfileBlockLayout.wide,
          ),
        ),
        ProfileBlock(
          layout: ProfileBlockLayout.wide,
          title: 'Địa chỉ giao hàng',
          icon: VIcons.location,
          trailing: deliveryEmpty
              ? const ProfileBlockTag(label: 'Chưa có', tone: ProfileBlockTone.warning)
              : null,
          child: ProfileKeyValueList(
            rows: _deliveryRows(dto),
            layout: ProfileBlockLayout.wide,
          ),
        ),
        ProfileBlock(
          layout: ProfileBlockLayout.wide,
          title: 'Ghi chú',
          icon: VIcons.stickyNote,
          trailing: note.isEmpty
              ? const ProfileBlockTag(label: 'Chưa có', tone: ProfileBlockTone.warning)
              : null,
          child: Text(
            note.isEmpty ? '—' : note,
            style: VTypography.bodyDefault.copyWith(
              color: note.isEmpty ? colors.textMuted : colors.textPrimary,
            ),
          ),
        ),
      ],
    );

    final rightChildren = <Widget>[
      if (showCustomer) customerSection!(context, dto, ProfileBlockLayout.wide),
      if (!isPerson)
        PartnerDetailContactsCard(
          dto: dto,
          layout: ProfileBlockLayout.wide,
          onAdd: onAddContact,
          onTapViewAll: onOpenContacts,
        ),
      if (showSupplier) ...supplierSections!(context, dto, ProfileBlockLayout.wide),
    ];

    final notes = <Widget>[
      if (dto.status == PartnerStatus.inactive)
        const VBanner(
          key: Key('wgt_e02_u01_fr02_01'),
          status: VBannerStatus.warning,
          title: 'KH & NCC này sẽ không được chọn cho giao dịch mới.',
        ),
      if (dto.isSystem)
        const VBanner(
          status: VBannerStatus.info,
          title: 'Đối tác hệ thống, dùng cho phiếu nhận mua lẻ. Không sửa hoặc xoá được.',
        )
      else if (missingDesc != null && dto.status == PartnerStatus.active)
        VBanner(
          status: VBannerStatus.warning,
          title: 'Hồ sơ còn thiếu thông tin',
          description: missingDesc,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PartnerDetailWideHeader(
          dto: dto,
          onBack: onBack,
          onOpenHistory: onOpenHistory,
          onEdit: onEdit,
          actionsMenuBuilder: actionsMenuBuilder,
        ),
        Expanded(
          // `.wd-wrap`: max 1120 (gồm đệm 32 hai bên), canh giữa. Mọi khối có lề trên
          // 16 (`ProfileBlock`), kể cả khối đầu cột ⇒ đệm trên 24 − 16 = 8, sau banner
          // không thêm khe; hai cột luôn thẳng hàng dù khối đầu cột phải tự ẩn.
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(32, 24 - _blockGap, 32, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120 - 64),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (notes.isNotEmpty) ...[
                      const SizedBox(height: _blockGap),
                      for (var i = 0; i < notes.length; i++) ...[
                        if (i > 0) const SizedBox(height: 8),
                        notes[i],
                      ],
                    ],
                    if (hasSideColumn)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 15, child: leftColumn),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 10,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: rightChildren,
                            ),
                          ),
                        ],
                      )
                    else
                      Align(
                        alignment: Alignment.topLeft,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 720),
                          child: leftColumn,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

const double _blockGap = VSpacing.space4;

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
