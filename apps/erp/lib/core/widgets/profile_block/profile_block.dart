import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

enum ProfileBlockLayout { narrow, wide }

class ProfileBlock extends StatelessWidget {
  const ProfileBlock({
    super.key,
    required this.layout,
    this.title,
    this.icon,
    this.trailing,
    required this.child,
    this.padding,
    this.first = false,
  });

  final ProfileBlockLayout layout;
  final String? title;
  final VIcons? icon;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets? padding;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final topMargin = first ? 0.0 : VSpacing.space4;
    final hasHeader = title != null || trailing != null;

    if (layout == ProfileBlockLayout.wide) {
      return Padding(
        padding: EdgeInsets.only(top: topMargin),
        child: Container(
          padding: padding ?? const EdgeInsets.fromLTRB(20, 16, 20, 20),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(VRadius.card),
            border: Border.all(color: colors.borderStrong),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasHeader) ...[
                Row(
                  children: [
                    if (icon != null) ...[
                      VIcon(icon: icon!, size: 18, color: colors.textSecondary),
                      const SizedBox(width: VSpacing.space2),
                    ],
                    if (title != null)
                      Expanded(
                        child: Text(
                          title!,
                          style: VTypography.bodyDefault.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    ?trailing,
                  ],
                ),
                const SizedBox(height: VSpacing.space3),
              ],
              child,
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(top: topMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasHeader) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: VSpacing.space2),
              child: Row(
                children: [
                  if (title != null)
                    Expanded(
                      child: Text(
                        title!,
                        style: VTypography.bodyDefault.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                    )
                  else
                    const Spacer(),
                  ?trailing,
                ],
              ),
            ),
          ],
          Container(
            padding: padding ?? EdgeInsets.zero,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(VRadius.card),
              border: Border.all(color: colors.borderStrong),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(VRadius.card),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileBlockLink extends StatelessWidget {
  const ProfileBlockLink({
    super.key,
    required this.label,
    this.icon = VIcons.chevronRight,
    required this.onTap,
    this.leadingIcon = false,
  });

  final String label;
  final VIcons icon;
  final VoidCallback onTap;
  final bool leadingIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final iconWidget = VIcon(icon: icon, size: 16, color: colors.textBrand);
    final textWidget = Text(
      label,
      style: VTypography.bodySmall.copyWith(
        fontWeight: FontWeight.w600,
        color: colors.textBrand,
      ),
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(VRadius.r6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: leadingIcon
              ? [iconWidget, const SizedBox(width: 4), textWidget]
              : [textWidget, const SizedBox(width: 4), iconWidget],
        ),
      ),
    );
  }
}
