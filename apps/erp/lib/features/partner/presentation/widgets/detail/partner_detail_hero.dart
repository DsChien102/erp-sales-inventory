import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:flutter/material.dart';

import '../../shared/partner_avatar.dart';
import '../../shared/partner_status.dart';
import '../partner_detail_formatters.dart';

/// Đầu hồ sơ khổ iPhone (`.mdd-hero`): avatar 56 + tên + "Loại · Vai trò" + chấm trạng thái.
class PartnerDetailHero extends StatelessWidget {
  const PartnerDetailHero({super.key, required this.dto});

  final PartnerDetailDto dto;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final typeLabel = dto.partnerType == PartnerType.person ? 'Cá nhân' : 'Tổ chức';
    final roleLabel = partnerDetailRoleLabel(dto.roles);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        PartnerInitialsAvatar(name: dto.displayName, size: 56),
        const SizedBox(width: VSpacing.space4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                dto.displayName,
                style: VTypography.headingH3.copyWith(
                  fontSize: 20,
                  height: 28 / 20,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$typeLabel · $roleLabel',
                style: VTypography.bodySmall.copyWith(color: colors.textSecondary),
              ),
              const SizedBox(height: 4),
              PartnerStatusDot(active: dto.status == PartnerStatus.active),
            ],
          ),
        ),
      ],
    );
  }
}

/// Dòng thông tin nhanh SĐT / email / MST (`.mdd-quick`).
class PartnerQuickLine extends StatelessWidget {
  const PartnerQuickLine({super.key, required this.dto});

  final PartnerDetailDto dto;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final phone = PartnerDetailFormatters.primaryPhone(dto)?.trim() ?? '';
    final email = PartnerDetailFormatters.primaryEmail(dto)?.trim() ?? '';
    final taxCode = PartnerDetailFormatters.taxCode(dto)?.trim() ?? '';

    final items = <(VIcons, String, bool)>[
      if (phone.isNotEmpty) (VIcons.phone, phone, true),
      if (email.isNotEmpty) (VIcons.mail, email, false),
      if (taxCode.isNotEmpty) (VIcons.receipt, 'MST $taxCode', true),
    ];

    if (items.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 16,
      runSpacing: 6,
      children: [
        for (final (icon, text, mono) in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              VIcon(icon: icon, size: 16, color: colors.textSecondary),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  text,
                  style: (mono ? VTypography.bodySmallMono : VTypography.bodySmall).copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
