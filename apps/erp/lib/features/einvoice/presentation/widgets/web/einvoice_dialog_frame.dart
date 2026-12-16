import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Opens a web E-Invoice dialog using the prototype barrier and root navigator.
Future<T?> showEInvoiceDialog<T>(
  BuildContext context, {
  required double maxWidth,
  required WidgetBuilder builder,
}) {
  return showDialog<T>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierColor: VColors.neutral900.withValues(alpha: 0.48),
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      elevation: 0,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.85,
        ),
        child: builder(dialogContext),
      ),
    ),
  );
}

/// Shared web dialog frame (`.t5hdw`, einvoice.css:33-44, 74).
class EInvoiceDialogFrame extends StatelessWidget {
  const EInvoiceDialogFrame({
    super.key,
    required this.title,
    this.subtitle,
    this.badge,
    this.maxWidth = 540,
    required this.body,
    this.footer,
    this.onClose,
    this.scrollableBody = true,
  });

  final String title;
  final Widget? subtitle;
  final Widget? badge;
  final double maxWidth;
  final Widget body;
  final Widget? footer;
  final VoidCallback? onClose;
  final bool scrollableBody;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final closeHandler = onClose ?? () => Navigator.of(context).pop();

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(VRadius.sheet),
            boxShadow: const [
              // einvoice.css:33 / --c45-v2-elevation-e4
              BoxShadow(
                offset: Offset(0, 24),
                blurRadius: 56,
                color: Color(0x330E1116),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(VRadius.sheet),
            child: Material(
              color: colors.surface,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(24, 18, 12, 14), // einvoice.css:36
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: colors.borderDefault),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                style: VTypography.headingH3.copyWith(
                                  color: colors.textPrimary,
                                ), // einvoice.css:38
                              ),
                              if (subtitle != null) ...[
                                const SizedBox(height: 2), // einvoice.css:39
                                subtitle!,
                              ],
                            ],
                          ),
                        ),
                        if (badge != null) ...[
                          const SizedBox(width: 12), // einvoice.css:36
                          Padding(
                            padding: const EdgeInsets.only(top: 3), // einvoice.css:41
                            child: badge!,
                          ),
                        ],
                        const SizedBox(width: 12), // einvoice.css:36
                        Semantics(
                          button: true,
                          label: 'Đóng',
                          child: Tooltip(
                            message: 'Đóng',
                            child: SizedBox.square(
                              dimension: 40, // einvoice.css:42
                              child: IconButton(
                                key: const Key('btn_einvoice_dialog_close'),
                                onPressed: closeHandler,
                                padding: EdgeInsets.zero,
                                icon: VIcon(
                                  icon: VIcons.close,
                                  size: 20,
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
                    child: scrollableBody ? SingleChildScrollView(child: body) : body,
                  ),
                  if (footer != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ), // einvoice.css:74
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: colors.borderDefault),
                        ),
                      ),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: footer!,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Renders the web dialog subtitle (`.t5hdw-ctx`, einvoice.css:39-40) with mono tabular spans.
class EInvoiceDialogContextText extends StatelessWidget {
  const EInvoiceDialogContextText({
    super.key,
    required this.parts,
  });

  final List<({String text, bool mono})> parts;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final baseStyle = VTypography.bodySmall.copyWith(
      fontSize: 13,
      height: 20 / 13,
      fontWeight: FontWeight.w400, // einvoice.css:39
      color: colors.textSecondary,
    );
    final monoStyle = baseStyle.copyWith(
      fontFamily: VTypography.bodySmallMono.fontFamily,
      fontFeatures: const [FontFeature.tabularFigures()], // einvoice.css:40
    );

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          for (final part in parts)
            TextSpan(
              text: part.text,
              style: part.mono ? monoStyle : baseStyle,
            ),
        ],
      ),
    );
  }
}

/// Standard 40px web button wrapper matching `.t5hdw-btn` (einvoice.css:42).
class EInvoiceWebButton extends StatelessWidget {
  const EInvoiceWebButton({
    super.key,
    required this.label,
    this.variant = VButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.onPressed,
    this.height = 40,
  });

  final String label;
  final VButtonVariant variant;
  final VIcons? icon;
  final bool isLoading;
  final VoidCallback? onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height, // einvoice.css:42 (40) / 84 (32)
      child: VButton(
        label: label,
        variant: variant,
        size: height <= 32 ? VButtonSize.small : VButtonSize.medium,
        leading: icon, // VButton tự chọn cỡ icon theo size: small 16, medium 18
        isLoading: isLoading,
        onPressed: onPressed,
      ),
    );
  }
}
