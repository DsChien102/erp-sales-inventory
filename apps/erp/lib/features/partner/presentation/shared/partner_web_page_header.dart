import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Đầu trang web dùng chung (`.wp-head`): nền trắng, gạch dưới, tiêu đề 22/32 w700 + phụ + hành động.
class PartnerWebPageHeader extends StatelessWidget {
  const PartnerWebPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: VSpacing.space8, // list-web.css:13
          vertical: VSpacing.space5,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.headingH2.copyWith(
                      fontSize: 22, // list-web.css:14
                      height: 32 / 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: colors.textPrimary,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodySmall.copyWith(
                        height: 20 / 13,
                        color: colors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (action != null) ...[
              const SizedBox(width: VSpacing.space4),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
