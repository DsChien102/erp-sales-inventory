import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Khuôn hộp thoại web cho PR-04 form, màn chặn, và 3 hộp con (T4-F3 Q15, `t4.css:542-560`).
class PricingDialogFrame extends StatelessWidget {
  const PricingDialogFrame({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    required this.onClose,
    this.closeButtonKey,
    required this.body,
    this.footer,
    this.width,
    this.scrollBody = true,
    this.alignHeaderTop = false,
    this.bodyPadding = const EdgeInsets.fromLTRB(24, 8, 24, 20), // t4.css:551
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final VoidCallback? onClose;
  final Key? closeButtonKey;
  final Widget body;
  final Widget? footer;
  final double? width;
  final bool scrollBody;
  final bool alignHeaderTop;
  final EdgeInsets bodyPadding;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasSub = subtitle != null && subtitle!.isNotEmpty;

    final content = Container(
      width: width,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.sheet),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 16), // t4.css:544
            blurRadius: 32, // t4.css:544
            color: VColors.neutral900.withValues(alpha: 0.16), // t4.css:544
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(
                onBack != null ? 12 : 24, // t4.css:546, 754 (.t4hw-hl)
                14,
                12,
                14,
              ),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colors.borderDefault)),
              ),
              child: Row(
                crossAxisAlignment: alignHeaderTop
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                children: [
                  if (onBack != null) ...[
                    Semantics(
                      button: true,
                      label: 'Quay lại chi tiết',
                      child: InkWell(
                        key: const Key('btn_price_rule_history_back'),
                        onTap: onBack,
                        customBorder: const CircleBorder(),
                        hoverColor: VColors.neutral50,
                        child: SizedBox(
                          width: 40, // t4.css:549
                          height: 40, // t4.css:549
                          child: Center(
                            child: VIcon(
                              icon: VIcons.arrowBack,
                              size: 20, // t4.css:549
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4), // t4.css:754
                  ],
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: VTypography.headingH3.copyWith(
                              height: 26 / 18, // t4.css:547
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        if (hasSub)
                          Padding(
                            padding: EdgeInsets.only(
                              top: alignHeaderTop ? 2 : 0, // t4.css:617
                            ),
                            child: Text(
                              subtitle!,
                              style: VTypography.bodySmall.copyWith(
                                height: 20 / 13, // t4.css:548
                                fontWeight: FontWeight.w500,
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12), // t4.css:546
                  Semantics(
                    button: true,
                    label: 'Đóng',
                    child: InkWell(
                      key: closeButtonKey,
                      onTap: onClose,
                      customBorder: const CircleBorder(),
                      hoverColor: VColors.neutral50,
                      child: SizedBox(
                        width: 40, // t4.css:549
                        height: 40, // t4.css:549
                        child: Center(
                          child: VIcon(
                            icon: VIcons.close,
                            size: 20, // t4.css:549
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: scrollBody
                  ? SingleChildScrollView(padding: bodyPadding, child: body)
                  : Padding(padding: bodyPadding, child: body),
            ),
            if (footer != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24, // t4.css:558
                  vertical: 12, // t4.css:558
                ),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: colors.borderDefault)),
                ),
                child: footer,
              ),
          ],
        ),
      ),
    );

    return content;
  }
}
