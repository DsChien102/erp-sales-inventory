import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Đầu trang web có đường dẫn quay lại (`.wcn-head` / `.wcn-crumb`).
class PartnerWebCrumbHeader extends StatelessWidget {
  const PartnerWebCrumbHeader({
    super.key,
    required this.crumb,
    required this.onCrumb,
    this.current,
    required this.title,
    this.subtitle,
    this.trailing,
    this.leading,
  });

  final String crumb;
  final VoidCallback onCrumb;
  final String? current;
  final Widget title;
  final Widget? subtitle;
  final Widget? trailing;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          VSpacing.space8,
          VSpacing.space3,
          VSpacing.space8,
          VSpacing.space4,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                TextButton(
                  onPressed: onCrumb,
                  style: TextButton.styleFrom(
                    foregroundColor: colors.textBrand,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      VIcon(
                        icon: VIcons.chevronLeft,
                        size: 16,
                        color: colors.textBrand,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        crumb,
                        style: VTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.textBrand,
                        ),
                      ),
                    ],
                  ),
                ),
                if (current != null) ...[
                  Text(
                    '/',
                    style: VTypography.bodySmall.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  Text(
                    current!,
                    style: VTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: VSpacing.space2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: VSpacing.space4),
                ],
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DefaultTextStyle.merge(
                        style: VTypography.headingH2.copyWith(
                          fontSize: 22, // detail-web.css:164
                          height: 32 / 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: colors.textPrimary,
                        ),
                        child: title,
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        DefaultTextStyle.merge(
                          style: VTypography.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                          child: subtitle!,
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: VSpacing.space4),
                  trailing!,
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
