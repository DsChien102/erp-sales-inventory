import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../../../core/config/wide_layout.dart';
import '../../../data/models/partner_enums.dart';
import '../../shared/partner_dialog.dart';
import '../../shared/partner_list_group.dart';
import 'partner_create_type_dialog.dart';

Future<PartnerType?> showPartnerCreateType(BuildContext context) {
  if (isWideLayout(context)) {
    return showPartnerDialog<PartnerType>(
      context: context,
      maxWidth: 520,
      builder: (_) => const PartnerCreateTypeDialog(),
    );
  }
  return showVAdaptiveSheet<PartnerType>(
    context: context,
    child: const PartnerCreateTypeSheet(),
  );
}

/// PT-03 "Thêm KH & NCC mới" — sheet iPhone (`.mc-*`).
class PartnerCreateTypeSheet extends StatelessWidget {
  const PartnerCreateTypeSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Padding(
      padding: const EdgeInsets.only(bottom: VSpacing.space4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              VSpacing.space4,
              0,
              VSpacing.space2,
              VSpacing.space1,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Thêm KH & NCC mới',
                    style: VTypography.headingH3.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 26 / 18,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                SizedBox(
                  width: 44,
                  height: 44,
                  child: IconButton(
                    tooltip: 'Đóng',
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.of(context).pop(null),
                    icon: VIcon(
                      icon: VIcons.close,
                      size: 22,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              VSpacing.space4,
              VSpacing.space1,
              VSpacing.space4,
              0,
            ),
            child: PartnerListGroup(
              dividerIndent: 0,
              children: [
                _CreateTypeRow(
                  key: const Key('partner_create_person'),
                  icon: VIcons.person,
                  title: 'Tạo cá nhân',
                  desc: 'Dành cho khách hàng hoặc cá nhân không có pháp nhân',
                  onTap: () => Navigator.of(context).pop(PartnerType.person),
                ),
                _CreateTypeRow(
                  key: const Key('partner_create_organization'),
                  icon: VIcons.apartment,
                  title: 'Tạo tổ chức',
                  desc: 'Dành cho công ty, cửa hàng, đại lý, đơn vị kinh doanh',
                  onTap: () => Navigator.of(context).pop(PartnerType.organization),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateTypeRow extends StatelessWidget {
  const _CreateTypeRow({
    super.key,
    required this.icon,
    required this.title,
    required this.desc,
    required this.onTap,
  });

  final VIcons icon;
  final String title;
  final String desc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Semantics(
      button: true,
      label: title,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 12, 14), // list-mobile.css:101
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.surfaceBrand,
                  borderRadius: BorderRadius.circular(VRadius.iconBox),
                ),
                child: VIcon(icon: icon, size: 20, color: colors.primary),
              ),
              const SizedBox(width: VSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: VTypography.bodyDefault.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 22 / 14,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      desc,
                      style: VTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w500,
                        height: 20 / 13,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: VSpacing.space2),
              VIcon(icon: VIcons.chevronRight, size: 20, color: colors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
