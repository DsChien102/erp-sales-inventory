import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:flutter/material.dart';

import '../../shared/partner_avatar.dart';
import '../../shared/partner_list_group.dart';
import '../../shared/partner_narrow_bar.dart';
import '../../shared/partner_search_field.dart';
import '../../shared/partner_status.dart';
import '../partner_contact_empty_illustration.dart';
import '../partner_contacts_error_body.dart';

/// Màn PT-08 Người liên hệ khổ iPhone "Danh bạ gọn" (Q1).
class PartnerContactsNarrow extends StatelessWidget {
  const PartnerContactsNarrow({
    super.key,
    required this.organizationName,
    required this.isLoading,
    required this.isNoPermission,
    required this.errorMessage,
    required this.allContacts,
    required this.filteredContacts,
    required this.searchQuery,
    required this.onBack,
    required this.onSearch,
    required this.onAddContact,
    required this.onContactTap,
  });

  final String? organizationName;
  final bool isLoading;
  final bool isNoPermission;
  final String? errorMessage;
  final List<PartnerContactDto> allContacts;
  final List<PartnerContactDto> filteredContacts;
  final String searchQuery;
  final VoidCallback onBack;
  final ValueChanged<String> onSearch;
  final VoidCallback onAddContact;
  final ValueChanged<PartnerContactDto> onContactTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final showFab = !isLoading && errorMessage == null;

    return Scaffold(
      backgroundColor: colors.background,
      floatingActionButton: showFab
          ? VFloatingActionButton(
              key: const Key('btn_add_contact_fab'),
              onTap: onAddContact,
              icon: VIcons.add,
            )
          : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PartnerNarrowBar(
            title: 'Người liên hệ',
            subtitle: organizationName,
            onBack: onBack,
          ),
          Expanded(child: _buildBody(context)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final colors = context.vColors;

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return PartnerContactsErrorBody(
        isNoPermission: isNoPermission,
        message: errorMessage!,
      );
    }

    if (allContacts.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            VSpacing.space4,
            VSpacing.space4,
            VSpacing.space4,
            34,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const PartnerContactEmptyIllustration(),
              const SizedBox(height: VSpacing.space6),
              Text(
                'Chưa có người liên hệ',
                textAlign: TextAlign.center,
                style: VTypography.headingH3.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: VSpacing.space2),
              Text(
                'Thêm người liên hệ để liên kết làm việc\nvới tổ chức này.',
                textAlign: TextAlign.center,
                style: VTypography.bodyDefault.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: VSpacing.space4),
              VButton(
                label: 'Gợi ý thêm người liên hệ',
                variant: VButtonVariant.secondary,
                foregroundColor: colors.success,
                onPressed: onAddContact,
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        VSpacing.space4,
        VSpacing.space3,
        VSpacing.space4,
        88,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PartnerSearchField(
            fieldKey: const Key('input_contact_search'),
            hint: 'Tìm kiếm người liên hệ',
            initial: searchQuery,
            onChanged: onSearch,
            height: 44,
          ),
          const SizedBox(height: VSpacing.space4),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, VSpacing.space2),
            child: Text(
              '${filteredContacts.length} người liên hệ',
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
          ),
          if (filteredContacts.isNotEmpty)
            KeyedSubtree(
              key: const Key('list_contacts_view'),
              child: PartnerListGroup(
                dividerIndent: 62,
                children: [
                  for (final contact in filteredContacts)
                    _NarrowContactRow(
                      contact: contact,
                      onTap: () => onContactTap(contact),
                    ),
                ],
              ),
            )
          else
            const SizedBox(
              key: Key('list_contacts_view'),
              height: 120,
              child: Center(
                child: VText('Không tìm thấy người liên hệ nào.'),
              ),
            ),
        ],
      ),
    );
  }
}

class _NarrowContactRow extends StatelessWidget {
  const _NarrowContactRow({required this.contact, required this.onTap});

  final PartnerContactDto contact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final muted = contact.status != PartnerStatus.active;
    final rolePhone = [
      if (contact.contactRole != null && contact.contactRole!.isNotEmpty)
        contact.contactRole!,
      if (contact.phone != null && contact.phone!.isNotEmpty) contact.phone!,
    ].join(' · ');

    return PartnerListRow(
      muted: muted,
      onTap: onTap,
      leading: PartnerInitialsAvatar(
        name: contact.displayName,
        size: 36,
        muted: muted,
      ),
      trailing: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: VIcon(
          icon: VIcons.chevronRight,
          size: 20,
          color: colors.textSecondary,
        ),
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                contact.displayName,
                style: VTypography.bodyDefault.copyWith(
                  fontWeight: FontWeight.w600,
                  color: muted ? colors.textSecondary : colors.textPrimary,
                ),
              ),
              if (contact.isPrimary)
                const PartnerStatusPill(
                  label: 'Chính',
                  tone: PartnerPillTone.success,
                ),
              if (muted)
                const PartnerStatusPill(
                  label: 'Ngừng hoạt động',
                  tone: PartnerPillTone.warning,
                ),
            ],
          ),
          if (rolePhone.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              rolePhone,
              style: VTypography.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
          if (contact.email != null && contact.email!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              contact.email!,
              style: VTypography.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
