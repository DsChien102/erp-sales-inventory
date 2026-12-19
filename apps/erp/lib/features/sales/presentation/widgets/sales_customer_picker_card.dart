import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_draft_list_view.dart';
import 'package:flutter/material.dart';

import '../models/shared/sales_customer_selection.dart';
import 'package:erp/core/widgets/web_list/web_list.dart';

/// Hàng chọn khách hàng cho SG-04:
/// - iPhone (`wide: false`): `.t5cp-row` (Q4) — tròn 36, tên 15 w600, phụ 12/16, ✓ 20, mờ 0.5 khi ngừng hoạt động.
/// - Web (`wide: true`): `.t5ck-row` (Q5) — `WebListAvatar` 36, tên 14/22 w600, phụ 13/20, ✓ 18.
class SalesCustomerPickerCard extends StatelessWidget {
  const SalesCustomerPickerCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.wide,
    this.selected = false,
    this.enabled = true,
    this.walkIn = false,
  });

  factory SalesCustomerPickerCard.fromItem({
    Key? key,
    required SalesCustomerListItemVm item,
    required VoidCallback onTap,
    required bool wide,
    bool selected = false,
  }) {
    final phone = item.phone?.trim();
    final subtitleParts = <String>[
      if (phone != null && phone.isNotEmpty) phone,
      if (item.subtitle != null && item.subtitle!.trim().isNotEmpty)
        item.subtitle!.trim(),
    ];
    return SalesCustomerPickerCard(
      key: key ?? Key('card_sg04_customer_${item.partnerId}'),
      title: item.displayName,
      subtitle: subtitleParts.isEmpty ? '—' : subtitleParts.join(' · '),
      selected: selected,
      enabled: !item.isBlocked,
      wide: wide,
      onTap: onTap,
    );
  }

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool wide;
  final bool selected;
  final bool enabled;
  final bool walkIn;

  @override
  Widget build(BuildContext context) {
    final disabled = !enabled;
    final showCheck = selected && !disabled;

    if (wide) {
      return _buildWide(context, disabled, showCheck);
    }
    return _buildNarrow(context, disabled, showCheck);
  }

  Widget _buildWide(
    BuildContext context,
    bool disabled,
    bool showCheck,
  ) {
    final colors = context.vColors;
    final avatar = walkIn
        ? Container(
            width: 36, // t5.css:1044
            height: 36,
            decoration: const BoxDecoration(
              color: VColors.neutral150, // t5.css:1046
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: VIcon(
              icon: VIcons.person,
              size: 18, // t5.css:1045
              color: colors.textSecondary,
            ),
          )
        : disabled
            ? Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: VColors.neutral150, // t5.css:1047
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  draftInitials(title),
                  style: VTypography.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textMuted,
                  ),
                ),
              )
            : WebListAvatar(
                initials: draftInitials(title),
              );

    return Material(
      color: selected ? colors.surfaceBrand : Colors.transparent, // t5.css:1041
      borderRadius: BorderRadius.circular(VRadius.input), // t5.css:1039
      child: InkWell(
        borderRadius: BorderRadius.circular(VRadius.input),
        hoverColor: selected
            ? colors.surfaceBrand
            : disabled
                ? Colors.transparent
                : VColors.neutral50, // t5.css:1040 / 1043
        onTap: disabled ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ), // t5.css:1039
          child: Row(
            children: [
              avatar,
              const SizedBox(width: 12), // t5.css:1039
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodyDefault.copyWith(
                        height: 22 / 14, // t5.css:1049
                        fontWeight: FontWeight.w600,
                        color: disabled ? colors.textMuted : colors.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodySmall.copyWith(
                        height: 20 / 13, // t5.css:1050
                        color:
                            disabled ? colors.textMuted : colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 20, // t5.css:1039
                child: showCheck
                    ? VIcon(
                        icon: VIcons.check,
                        size: 18, // t5.css:1053
                        color: colors.primary,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNarrow(
    BuildContext context,
    bool disabled,
    bool showCheck,
  ) {
    final colors = context.vColors;
    final avatar = walkIn
        ? Container(
            width: 36, // t5.css:1688
            height: 36,
            decoration: BoxDecoration(
              color: colors.surface, // t5.css:1689
              shape: BoxShape.circle,
              border: Border.all(color: colors.borderBrand), // t5.css:1689
            ),
            alignment: Alignment.center,
            child: VIcon(
              icon: VIcons.person,
              size: 18, // t5.css:1689
              color: colors.textBrand,
            ),
          )
        : Container(
            width: 36, // t5.css:1688
            height: 36,
            decoration: BoxDecoration(
              color: colors.surfaceBrand, // t5.css:1688
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              draftInitials(title),
              style: VTypography.bodySmall.copyWith(
                fontSize: 13, // t5.css:1688
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
                color: colors.textBrand,
              ),
            ),
          );

    return Opacity(
      opacity: disabled ? 0.5 : 1.0, // t5.css:1686
      child: Material(
        color: selected ? colors.surfaceBrand : Colors.transparent, // t5.css:1685
        child: InkWell(
          onTap: disabled ? null : onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60), // t5.css:1683
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ), // t5.css:1683
              child: Row(
                children: [
                  avatar,
                  const SizedBox(width: 12), // t5.css:1683
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 15, // t5.css:1691
                            height: 20 / 15,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2), // t5.css:1690
                        Text(
                          subtitle,
                          style: VTypography.caption.copyWith(
                            height: 16 / 12, // t5.css:1692
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (showCheck) ...[
                    const SizedBox(width: 12),
                    VIcon(
                      icon: VIcons.check,
                      size: 20, // t5.css:1693
                      color: colors.textBrand,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
