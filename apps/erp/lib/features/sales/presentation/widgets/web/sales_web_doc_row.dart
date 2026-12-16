import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Dòng chứng từ web (← `.t5r-doc`, t5.css:1197-1206 / 1218-1219).
class SalesWebDocRow extends StatelessWidget {
  const SalesWebDocRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.subtitleColor,
    this.showTopBorder = true,
    this.onTap,
  });

  final VIcons icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final Color? subtitleColor;
  final bool showTopBorder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final content = Container(
      padding: const EdgeInsets.symmetric(vertical: 10), // t5.css:1218
      decoration: showTopBorder
          ? BoxDecoration(
              border: Border(top: BorderSide(color: colors.borderDefault)),
            )
          : null,
      child: Row(
        children: [
          Container(
            width: 40, // t5.css:1708
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: VColors.neutral150,
              borderRadius: BorderRadius.circular(VRadius.input),
            ),
            child: VIcon(
              icon: icon,
              size: 20, // t5.css:1709
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(width: 12), // t5.css:1218
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.bodyDefault.copyWith(
                    height: 22 / 14, // t5.css:1711
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.bodySmall.copyWith(
                    height: 20 / 13, // t5.css:1712
                    color: subtitleColor ?? colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 12),
            trailing!,
          ],
          const SizedBox(width: 8),
          VIcon(
            icon: VIcons.chevronRight,
            size: 18,
            color: colors.textMuted,
          ),
        ],
      ),
    );

    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      child: content,
    );
  }
}
