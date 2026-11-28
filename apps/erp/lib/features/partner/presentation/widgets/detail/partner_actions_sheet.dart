import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/logic/partner_rules.dart';
import 'package:flutter/material.dart';

/// Sheet "Thao tác hồ sơ" khổ iPhone (Q6).
Future<PartnerDetailAction?> showPartnerActionsSheet(
  BuildContext context,
  PartnerDetailDto dto,
) {
  return showVAdaptiveSheet<PartnerDetailAction>(
    context: context,
    child: PartnerActionsSheet(dto: dto),
  );
}

class PartnerActionsSheet extends StatelessWidget {
  const PartnerActionsSheet({super.key, required this.dto});

  final PartnerDetailDto dto;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final actions = partnerDetailActionsFor(dto);
    final isInactive = dto.status == PartnerStatus.inactive;

    final mainActions = <Widget>[
      if (actions.contains(PartnerDetailAction.transform))
        _ActionRow(
          key: const Key('action_transform'),
          icon: VIcons.apartment,
          iconBg: colors.successBg,
          iconColor: colors.success,
          title: 'Chuyển thành tổ chức',
          subtitle: 'Chuyển hồ sơ cá nhân hiện tại sang hồ sơ tổ chức.',
          onTap: () => Navigator.of(context).pop(PartnerDetailAction.transform),
        ),
      if (actions.contains(PartnerDetailAction.toggleStatus))
        _ActionRow(
          key: const Key('action_toggle_status'),
          icon: isInactive ? VIcons.power : VIcons.pause,
          iconBg: isInactive ? colors.successBg : colors.warningBg,
          iconColor: isInactive ? colors.success : colors.warning,
          title: isInactive ? 'Kích hoạt lại' : 'Ngừng hoạt động',
          subtitle: isInactive
              ? 'Cho phép sử dụng lại trong hệ thống.'
              : 'Tạm ngừng sử dụng trong hệ thống.',
          onTap: () => Navigator.of(context).pop(PartnerDetailAction.toggleStatus),
        ),
    ];

    final hasDelete = actions.contains(PartnerDetailAction.delete);

    return Material(
      key: const Key('wgt_e02_u01_fr01_01'),
      color: Colors.transparent,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            VSpacing.space4,
            0,
            VSpacing.space4,
            VSpacing.space4,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Thao tác hồ sơ',
                      style: VTypography.headingH3.copyWith(
                        fontSize: 18,
                        height: 26 / 18,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: 'Đóng',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: VIcon(
                        icon: VIcons.close,
                        size: 22,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              if (mainActions.isNotEmpty) ...[
                const SizedBox(height: VSpacing.space2),
                _ActionGroup(children: mainActions),
              ],
              if (hasDelete) ...[
                const SizedBox(height: VSpacing.space3),
                _ActionGroup(
                  children: [
                    _ActionRow(
                      key: const Key('action_delete'),
                      icon: VIcons.delete,
                      iconBg: colors.dangerBg,
                      iconColor: colors.danger,
                      title: 'Xóa hồ sơ',
                      subtitle: 'Xóa mềm, không hiển thị trong danh sách.',
                      titleColor: colors.danger,
                      onTap: () => Navigator.of(context).pop(PartnerDetailAction.delete),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionGroup extends StatelessWidget {
  const _ActionGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderStrong),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(VRadius.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) Divider(height: 1, thickness: 1, color: colors.borderDefault),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    super.key,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.titleColor,
  });

  final VIcons icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: VIcon(icon: icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w600,
                      color: titleColor ?? colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: VTypography.caption.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            VIcon(icon: VIcons.chevronRight, size: 18, color: colors.textMuted),
          ],
        ),
      ),
    );
  }
}
