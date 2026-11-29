import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Thanh đầu trang khổ iPhone (`.mfm-bar`): nút chevron trái 44, tiêu đề + phụ, nền trắng gạch dưới.
class PartnerNarrowBar extends StatelessWidget implements PreferredSizeWidget {
  const PartnerNarrowBar({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.backKey,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Key? backKey;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Material(
      color: colors.surface,
      child: SafeArea(
        bottom: false,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.fromLTRB(
            VSpacing.space1,
            4,
            VSpacing.space2,
            4,
          ),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(bottom: BorderSide(color: colors.borderDefault)),
          ),
          child: Row(
            children: [
              if (onBack != null)
                SizedBox(
                  width: 44,
                  height: 44,
                  child: IconButton(
                    key: backKey,
                    padding: EdgeInsets.zero,
                    tooltip: 'Quay lại',
                    onPressed: onBack,
                    style: IconButton.styleFrom(
                      shape: const CircleBorder(),
                      foregroundColor: colors.textPrimary,
                    ),
                    icon: VIcon(
                      icon: VIcons.chevronLeft,
                      size: 24,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: onBack == null ? VSpacing.space3 : 0),
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.5,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.headingH3.copyWith(
                            fontSize: 18,
                            height: 26 / 18,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VTypography.caption.copyWith(
                              fontSize: 12,
                              height: 18 / 12,
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}
