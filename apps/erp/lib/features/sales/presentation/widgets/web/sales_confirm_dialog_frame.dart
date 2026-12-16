import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Khung hộp thoại xác nhận / lựa chọn web (← `.t5xd`, `.t5lv`, `.t5un`).
class SalesConfirmDialogFrame extends StatelessWidget {
  const SalesConfirmDialogFrame({
    super.key,
    required this.title,
    this.subtitle,
    this.onClose,
    this.closeKey,
    required this.body,
    this.actions = const [],
    this.width = 480,
    this.bodyPadding,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onClose;
  final Key? closeKey;
  final Widget body;
  final List<Widget> actions;
  final double width;
  final EdgeInsetsGeometry? bodyPadding;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasClose = onClose != null;
    final headPadding = hasClose
        ? const EdgeInsets.fromLTRB(24, 16, 12, 12) // t5.css:682 / t5.css:706
        : const EdgeInsets.fromLTRB(24, 20, 24, 0); // t5.css:865
    final resolvedBodyPadding = bodyPadding ??
        const EdgeInsets.fromLTRB(24, 8, 24, 20); // t5.css:867

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: SizedBox(
        width: width,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(VRadius.sheet), // t5.css:864
            boxShadow: [
              BoxShadow(
                color: VColors.neutral900.withValues(alpha: 0.16), // t5.css:864
                blurRadius: 32,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: headPadding,
                child: Row(
                  crossAxisAlignment: subtitle != null
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: VTypography.headingH3.copyWith(
                              height: 26 / 18, // t5.css:866
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: 2), // t5.css:708
                            Text(
                              subtitle!,
                              style: VTypography.bodySmall.copyWith(
                                height: 20 / 13, // t5.css:708
                                fontWeight: FontWeight.w500,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (hasClose) ...[
                      const SizedBox(width: 12), // t5.css:682 / t5.css:706
                      Semantics(
                        button: true,
                        label: 'Đóng',
                        child: Material(
                          color: Colors.transparent,
                          shape: const CircleBorder(),
                          child: InkWell(
                            key: closeKey,
                            customBorder: const CircleBorder(),
                            hoverColor: VColors.neutral150, // t5.css:680 / 710
                            onTap: onClose,
                            child: SizedBox(
                              width: 36, // t5.css:679 / t5.css:709
                              height: 36,
                              child: Center(
                                child: VIcon(
                                  icon: VIcons.close,
                                  size: 20, // t5.css:681 / t5.css:711
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: resolvedBodyPadding,
                child: body,
              ),
              if (actions.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ), // t5.css:874
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: colors.borderDefault)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      for (var i = 0; i < actions.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8), // t5.css:874
                        actions[i],
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mở hộp xác nhận web trên root navigator với scrim `neutral900 α 0.48`.
Future<T?> showSalesConfirmDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? semanticLabel,
}) {
  return showDialog<T>(
    context: context,
    useRootNavigator: true,
    barrierColor: VColors.neutral900.withValues(alpha: 0.48),
    builder: (dialogContext) => Semantics(
      label: semanticLabel,
      scopesRoute: true,
      explicitChildNodes: true,
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.all(16),
        child: builder(dialogContext),
      ),
    ),
  );
}
