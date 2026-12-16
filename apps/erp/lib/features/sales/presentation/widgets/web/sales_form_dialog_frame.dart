import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Khung hộp thoại form web dùng chung cho SG-04 (560 / 600) và SG-05 (520) (Q1).
class SalesFormDialogFrame extends StatelessWidget {
  const SalesFormDialogFrame({
    super.key,
    required this.width,
    this.height,
    required this.title,
    this.subtitle,
    this.monoSubtitle = false,
    this.headerDivider = false,
    this.onBack,
    this.backKey,
    required this.onClose,
    this.closeKey,
    required this.body,
    this.footer,
  });

  final double width;
  final double? height;
  final String title;
  final String? subtitle;
  final bool monoSubtitle;
  final bool headerDivider;
  final VoidCallback? onBack;
  final Key? backKey;
  final VoidCallback? onClose;
  final Key? closeKey;
  final Widget body;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.92; // t5.css:1026 / 1065
    final effectiveHeight = height?.clamp(0.0, maxHeight);
    final headPadding = headerDivider
        ? (onBack != null
            ? const EdgeInsets.fromLTRB(12, 14, 12, 12) // t5.css:1252
            : const EdgeInsets.fromLTRB(24, 18, 12, 14)) // t5.css:1069 / 1091
        : const EdgeInsets.fromLTRB(24, 16, 12, 8); // t5.css:1030

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: maxHeight,
      ),
      child: SizedBox(
        width: width,
        height: effectiveHeight,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(VRadius.sheet), // t5.css:1026
            boxShadow: [
              BoxShadow(
                color: VColors.neutral900.withValues(alpha: 0.16), // t5.css:1026
                blurRadius: 32,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(VRadius.sheet),
            child: Column(
              mainAxisSize:
                  effectiveHeight != null ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: headPadding,
                  decoration: headerDivider
                      ? BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: colors.borderDefault),
                          ),
                        )
                      : null,
                  child: Row(
                    crossAxisAlignment: subtitle != null
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.center,
                    children: [
                      if (onBack != null) ...[
                        Semantics(
                          button: true,
                          label: 'Quay lại',
                          child: Material(
                            color: Colors.transparent,
                            shape: const CircleBorder(),
                            child: InkWell(
                              key: backKey,
                              customBorder: const CircleBorder(),
                              hoverColor: VColors.neutral150,
                              onTap: onBack,
                              child: SizedBox(
                                width: 36,
                                height: 36,
                                child: Center(
                                  child: VIcon(
                                    icon: VIcons.arrowLeft,
                                    size: 20,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8), // t5.css:1252
                      ],
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: VTypography.headingH3.copyWith(
                                height: 26 / 18, // t5.css:1031 / 1070
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                            if (subtitle != null) ...[
                              const SizedBox(height: 2), // t5.css:1071
                              Text(
                                subtitle!,
                                style: (monoSubtitle
                                        ? VTypography.bodySmallMono
                                        : VTypography.bodySmall)
                                    .copyWith(
                                      height: 20 / 13, // t5.css:1071
                                      fontWeight: FontWeight.w500,
                                      color: colors.textSecondary,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 12), // t5.css:1030 / 1069
                      Semantics(
                        button: true,
                        label: 'Đóng',
                        enabled: onClose != null,
                        child: Opacity(
                          opacity: onClose != null ? 1.0 : 0.45,
                          child: Material(
                            color: Colors.transparent,
                            shape: const CircleBorder(),
                            child: InkWell(
                              key: closeKey,
                              customBorder: const CircleBorder(),
                              hoverColor: VColors.neutral150, // t5.css:1033
                              onTap: onClose,
                              child: SizedBox(
                                width: 36, // t5.css:1032 / 1072
                                height: 36,
                                child: Center(
                                  child: VIcon(
                                    icon: VIcons.close,
                                    size: 20, // t5.css:1034 / 1074
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (effectiveHeight != null)
                  Expanded(child: body)
                else
                  Flexible(
                    child: SingleChildScrollView(child: body),
                  ),
                if (footer != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ), // t5.css:1055 / 1078
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: colors.borderDefault),
                      ),
                    ),
                    child: footer,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
