import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/widgets/profile_block/profile_block.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:flutter/material.dart';

import '../shared/partner_avatar.dart';
import '../shared/partner_menu.dart';
import '../shared/partner_status.dart';
import 'partner_contact_add_method_sheet.dart';

/// Card «Người liên hệ» (org) — luôn mở sẵn (Q2, Q11, Q12).
class PartnerDetailContactsCard extends StatelessWidget {
  const PartnerDetailContactsCard({
    super.key,
    required this.dto,
    this.layout = ProfileBlockLayout.narrow,
    this.first = false,
    this.onAdd,
    this.onTapViewAll,
  });

  final PartnerDetailDto dto;
  final ProfileBlockLayout layout;
  final bool first;
  final ValueChanged<AddContactMethod?>? onAdd;
  final VoidCallback? onTapViewAll;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final contacts = dto.contacts;
    final isNarrow = layout == ProfileBlockLayout.narrow;
    final showAdd = !dto.isSystem && onAdd != null;

    final trailing = contacts.isEmpty
        ? const PartnerStatusPill(label: 'Chưa có', tone: PartnerPillTone.warning)
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
            decoration: BoxDecoration(
              color: colors.surfaceAlt,
              borderRadius: BorderRadius.circular(VRadius.pill),
            ),
            child: Text(
              '${contacts.length}',
              style: VTypography.caption.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          );

    return ProfileBlock(
      layout: layout,
      title: 'Người liên hệ',
      icon: VIcons.people,
      trailing: trailing,
      first: first,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (contacts.isEmpty)
            Padding(
              padding: EdgeInsets.all(isNarrow ? VSpacing.space4 : 0),
              child: Text(
                'Chưa có người liên hệ.',
                style: VTypography.bodySmall.copyWith(color: colors.textSecondary),
              ),
            )
          else
            Padding(
              padding: EdgeInsets.all(isNarrow ? VSpacing.space4 : 0),
              child: _ContactsListBody(contacts: contacts, colors: colors),
            ),
          if (showAdd || onTapViewAll != null) ...[
            if (!isNarrow) const SizedBox(height: 14),
            Divider(color: colors.borderDefault, height: 1),
            if (isNarrow)
              _NarrowActionsRow(
                showAdd: showAdd,
                onAdd: () => onAdd?.call(null),
                onTapViewAll: onTapViewAll,
                count: contacts.length,
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  runAlignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    if (showAdd)
                      PartnerMenu(
                        width: 280,
                        alignEnd: false,
                        entries: [
                          PartnerMenuItem(
                            label: 'Tạo người liên hệ mới',
                            subtitle: 'Nhập thông tin người liên hệ mới cho tổ chức.',
                            icon: VIcons.personAdd,
                            onSelected: () => onAdd?.call(AddContactMethod.createNew),
                          ),
                          PartnerMenuItem(
                            label: 'Chọn từ cá nhân có sẵn',
                            subtitle: 'Gắn hồ sơ cá nhân đang có làm người liên hệ.',
                            icon: VIcons.people,
                            onSelected: () => onAdd?.call(AddContactMethod.selectExisting),
                          ),
                        ],
                        anchorBuilder: (context, controller) => ProfileBlockLink(
                          label: 'Thêm người liên hệ',
                          icon: VIcons.addCircle,
                          leadingIcon: true,
                          onTap: () =>
                              controller.isOpen ? controller.close() : controller.open(),
                        ),
                      ),
                    if (onTapViewAll != null)
                      ProfileBlockLink(
                        label: contacts.isEmpty ? 'Tất cả' : 'Xem tất cả (${contacts.length})',
                        onTap: onTapViewAll!,
                      ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _NarrowActionsRow extends StatelessWidget {
  const _NarrowActionsRow({
    required this.showAdd,
    required this.onAdd,
    required this.onTapViewAll,
    required this.count,
  });

  final bool showAdd;
  final VoidCallback onAdd;
  final VoidCallback? onTapViewAll;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Row(
      children: [
        if (showAdd)
          Expanded(
            child: InkWell(
              onTap: onAdd,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VIcon(icon: VIcons.addCircle, size: 16, color: colors.textBrand),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Thêm người liên hệ',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.textBrand,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (showAdd && onTapViewAll != null)
          Container(width: 1, height: 24, color: colors.borderDefault),
        if (onTapViewAll != null)
          Expanded(
            child: InkWell(
              onTap: onTapViewAll,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  mainAxisAlignment:
                      showAdd ? MainAxisAlignment.end : MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        count == 0 ? 'Tất cả' : 'Xem tất cả ($count)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.textBrand,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    VIcon(icon: VIcons.chevronRight, size: 16, color: colors.textBrand),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ContactsListBody extends StatelessWidget {
  const _ContactsListBody({
    required this.contacts,
    required this.colors,
  });

  final List<PartnerContactDto> contacts;
  final VColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final sorted = List<PartnerContactDto>.from(contacts)
      ..sort((a, b) => (b.isPrimary ? 1 : 0).compareTo(a.isPrimary ? 1 : 0));
    final displayContacts = sorted.take(2).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < displayContacts.length; i++) ...[
          if (i > 0) const SizedBox(height: VSpacing.space3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              PartnerInitialsAvatar(name: displayContacts[i].displayName, size: 36),
              const SizedBox(width: VSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          displayContacts[i].displayName,
                          style: VTypography.bodyDefault.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        if (displayContacts[i].isPrimary)
                          const PartnerStatusPill(
                            label: 'Chính',
                            tone: PartnerPillTone.success,
                          ),
                        if (displayContacts[i].status == PartnerStatus.inactive)
                          const PartnerStatusPill(
                            label: 'Ngừng hoạt động',
                            tone: PartnerPillTone.warning,
                          ),
                      ],
                    ),
                    if (_contactMeta(displayContacts[i]).isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        _contactMeta(displayContacts[i]),
                        style: VTypography.caption.copyWith(
                          color: colors.textSecondary,
                          height: 18 / 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  String _contactMeta(PartnerContactDto c) {
    return [
      if (c.contactRole != null && c.contactRole!.isNotEmpty) c.contactRole!,
      if (c.phone != null && c.phone!.isNotEmpty) c.phone!,
      if (c.email != null && c.email!.isNotEmpty) c.email!,
    ].join(' · ');
  }
}
