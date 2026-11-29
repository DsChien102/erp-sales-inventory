import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/logic/partner_rules.dart';
import 'package:flutter/material.dart';

import '../../shared/partner_avatar.dart';
import '../../shared/partner_menu.dart';
import '../../shared/partner_search_field.dart';
import '../../shared/partner_status.dart';
import '../../shared/partner_table.dart';
import '../../shared/partner_web_crumb_header.dart';
import '../partner_contact_empty_illustration.dart';
import '../partner_contacts_error_body.dart';
import 'partner_row_icon_button.dart';

/// Màn PT-08 Người liên hệ khổ web (Q2).
class PartnerContactsWide extends StatefulWidget {
  const PartnerContactsWide({
    super.key,
    required this.organization,
    required this.isLoading,
    required this.isNoPermission,
    required this.errorMessage,
    required this.allContacts,
    required this.filteredContacts,
    required this.searchQuery,
    required this.onBack,
    required this.onSearch,
    required this.onCreateNew,
    required this.onSelectExisting,
    required this.onEditContact,
    required this.onSetPrimary,
    required this.onRemoveContact,
  });

  final PartnerDetailDto? organization;
  final bool isLoading;
  final bool isNoPermission;
  final String? errorMessage;
  final List<PartnerContactDto> allContacts;
  final List<PartnerContactDto> filteredContacts;
  final String searchQuery;
  final VoidCallback onBack;
  final ValueChanged<String> onSearch;
  final VoidCallback onCreateNew;
  final VoidCallback onSelectExisting;
  final ValueChanged<PartnerContactDto> onEditContact;
  final ValueChanged<PartnerContactDto> onSetPrimary;
  final ValueChanged<PartnerContactDto> onRemoveContact;

  @override
  State<PartnerContactsWide> createState() => _PartnerContactsWideState();
}

class _PartnerContactsWideState extends State<PartnerContactsWide> {
  final Map<String, MenuController> _rowMenus = {};

  String _rolesLabel(List<PartnerRoleType> roles) {
    final hasCustomer = roles.contains(PartnerRoleType.customer);
    final hasSupplier = roles.contains(PartnerRoleType.supplier);
    if (hasCustomer && hasSupplier) return 'KH & NCC';
    if (hasCustomer) return 'Khách hàng';
    if (hasSupplier) return 'Nhà cung cấp';
    return 'Đối tác';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final loaded = !widget.isLoading && widget.errorMessage == null && widget.organization != null;

    return Scaffold(
      backgroundColor: colors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PartnerWebCrumbHeader(
            crumb: 'Hồ sơ KH & NCC',
            onCrumb: widget.onBack,
            title: const Text('Người liên hệ'),
            subtitle: loaded
                ? Text.rich(
                    TextSpan(
                      style: VTypography.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                      children: [
                        TextSpan(
                          text: widget.organization!.displayName,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        TextSpan(
                          text: ' · Tổ chức • ${_rolesLabel(widget.organization!.roles)}',
                        ),
                      ],
                    ),
                  )
                : null,
            trailing: loaded
                ? PartnerMenu(
                    width: 340,
                    semanticLabel: 'Thêm người liên hệ',
                    entries: [
                      PartnerMenuItem(
                        label: 'Tạo người liên hệ mới',
                        subtitle: 'Nhập thông tin để tạo người liên hệ mới',
                        icon: VIcons.personAdd,
                        onSelected: widget.onCreateNew,
                      ),
                      PartnerMenuItem(
                        label: 'Chọn từ cá nhân có sẵn',
                        subtitle: 'Tìm kiếm và liên kết cá nhân đã có trong hệ thống',
                        icon: VIcons.search,
                        onSelected: widget.onSelectExisting,
                      ),
                    ],
                    anchorBuilder: (context, controller) => VButton(
                      label: 'Thêm người liên hệ',
                      leading: VIcons.add,
                      onPressed: () {
                        if (controller.isOpen) {
                          controller.close();
                        } else {
                          controller.open();
                        }
                      },
                    ),
                  )
                : null,
          ),
          Expanded(child: _buildBody(context)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final colors = context.vColors;

    if (widget.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (widget.errorMessage != null) {
      return PartnerContactsErrorBody(
        isNoPermission: widget.isNoPermission,
        message: widget.errorMessage!,
      );
    }

    if (widget.allContacts.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 20, 32, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(VRadius.card),
                border: Border.all(color: colors.borderStrong),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const PartnerContactEmptyIllustration(),
                    const SizedBox(height: 16),
                    Text(
                      'Chưa có người liên hệ',
                      style: VTypography.headingH3.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Thêm người liên hệ để liên kết làm việc\nvới tổ chức này.',
                      textAlign: TextAlign.center,
                      style: VTypography.bodyDefault.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    VButton(
                      label: 'Gợi ý thêm người liên hệ',
                      variant: VButtonVariant.secondary,
                      foregroundColor: colors.success,
                      onPressed: widget.onCreateNew,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 20, 32, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 320,
                    child: PartnerSearchField(
                      fieldKey: const Key('input_contact_search'),
                      hint: 'Tìm kiếm người liên hệ',
                      initial: widget.searchQuery,
                      onChanged: widget.onSearch,
                      height: 40,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    '${widget.filteredContacts.length} người liên hệ',
                    style: VTypography.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Flexible(
                child: PartnerTable(
                  key: const Key('list_contacts_view'),
                  semanticLabel: 'Danh sách người liên hệ',
                  shrinkWrap: true,
                  columns: const [
                    PartnerTableColumn('Họ và tên'),
                    PartnerTableColumn('Vai trò', width: 170),
                    PartnerTableColumn('Số điện thoại', width: 150),
                    PartnerTableColumn('Email', width: 220),
                    PartnerTableColumn('', width: 128), // contacts-web.js: cột nút không có tiêu đề
                  ],
                  rows: [
                    for (final contact in widget.filteredContacts)
                      _buildRow(context, contact),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  PartnerTableRow _buildRow(BuildContext context, PartnerContactDto contact) {
    final colors = context.vColors;
    final muted = contact.status != PartnerStatus.active;
    final canPrimary = PartnerRules.canSetPrimary(contact);

    Widget dash() => Text(
      '—',
      style: VTypography.bodyDefault.copyWith(color: colors.textMuted),
    );

    return PartnerTableRow(
      muted: muted,
      semanticLabel: contact.displayName,
      onTap: () => _rowMenus[contact.personPartnerId]?.open(),
      cells: [
        Row(
          children: [
            PartnerInitialsAvatar(
              name: contact.displayName,
              size: 32,
              muted: muted,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                contact.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.bodyDefault.copyWith(
                  fontWeight: FontWeight.w600,
                  color: muted ? colors.textSecondary : colors.textPrimary,
                ),
              ),
            ),
            if (contact.isPrimary) ...[
              const SizedBox(width: 8),
              const PartnerStatusPill(
                label: 'Chính',
                tone: PartnerPillTone.success,
              ),
            ],
            if (muted) ...[
              const SizedBox(width: 8),
              const PartnerStatusPill(
                label: 'Ngừng hoạt động',
                tone: PartnerPillTone.warning,
              ),
            ],
          ],
        ),
        contact.contactRole != null && contact.contactRole!.isNotEmpty
            ? Text(
                contact.contactRole!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.bodyDefault.copyWith(
                  color: colors.textPrimary,
                ),
              )
            : dash(),
        contact.phone != null && contact.phone!.isNotEmpty
            ? Text(
                contact.phone!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.bodySmall.copyWith(
                  fontFamily: VTypography.monoFontFamily,
                  color: colors.textPrimary,
                ),
              )
            : dash(),
        contact.email != null && contact.email!.isNotEmpty
            ? Text(
                contact.email!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.bodyDefault.copyWith(
                  color: colors.textPrimary,
                ),
              )
            : dash(),
        Align(
          alignment: Alignment.centerRight,
          child: PartnerMenu(
            width: 240,
            semanticLabel: 'Thao tác',
            entries: [
              PartnerMenuItem(
                label: 'Chỉnh sửa liên hệ',
                icon: VIcons.edit,
                onSelected: () => widget.onEditContact(contact),
              ),
              if (canPrimary)
                PartnerMenuItem(
                  label: 'Đặt làm chính',
                  icon: VIcons.star,
                  onSelected: () => widget.onSetPrimary(contact),
                ),
              const PartnerMenuDivider(),
              PartnerMenuItem(
                label: 'Gỡ khỏi tổ chức',
                icon: VIcons.delete,
                danger: true,
                onSelected: () => widget.onRemoveContact(contact),
              ),
            ],
            anchorBuilder: (context, controller) {
              _rowMenus[contact.personPartnerId] = controller;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PartnerRowIconButton(
                    icon: VIcons.edit,
                    tooltip: 'Chỉnh sửa liên hệ',
                    onPressed: () => widget.onEditContact(contact),
                  ),
                  if (canPrimary)
                    PartnerRowIconButton(
                      icon: VIcons.star,
                      tooltip: 'Đặt làm chính',
                      onPressed: () => widget.onSetPrimary(contact),
                    )
                  else
                    const SizedBox(width: 32),
                  PartnerRowIconButton(
                    icon: VIcons.delete,
                    tooltip: 'Gỡ khỏi tổ chức',
                    danger: true,
                    onPressed: () => widget.onRemoveContact(contact),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
