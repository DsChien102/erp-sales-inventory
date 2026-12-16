import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../logic/order_einvoice_view.dart';

/// Toast cho khu thiết lập HĐĐT (Q14).
///
/// - Hẹp (< 1024), không nút hành động → `VToast.show` (Scaffold floating tự đặt trên `bottomBar`).
/// - Rộng (≥ 1024) → `SnackBar` nổi rộng 420 (`overview-web.js:29`).
/// - Có [actionLabel] → [EInvoiceActionToast] (`t8.css:202-209, 411`).
void showEInvoiceSettingsToast(
  BuildContext context, {
  required String message,
  required VToastType type,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final wide = einvoiceUsesWebLayout(MediaQuery.sizeOf(context));
  final hasAction = actionLabel != null && actionLabel.isNotEmpty;

  if (!wide && !hasAction) {
    VToast.show(context, title: message, message: message, type: type);
    return;
  }

  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();

  final Widget content = hasAction
      ? EInvoiceActionToast(
          message: message,
          type: type,
          actionLabel: actionLabel,
          onAction: () {
            messenger.hideCurrentSnackBar();
            onAction?.call();
          },
          onClose: messenger.hideCurrentSnackBar,
        )
      : VToast(
          title: message,
          message: message,
          type: type,
          onClose: messenger.hideCurrentSnackBar,
        );

  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      padding: EdgeInsets.zero,
      duration: const Duration(seconds: 4),
      width: wide ? 420 + 2 * VSpacing.space4 : null,
      margin: wide ? null : const EdgeInsets.fromLTRB(31, 0, 31, 14), // t8.css:202 left/right 31
      content: wide
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: VSpacing.space4),
              child: content,
            )
          : content,
    ),
  );
}

/// Toast có nút hành động ("Tải lại"), chép khung `VToast` (`t8.css:202-209, 411`).
class EInvoiceActionToast extends StatelessWidget {
  const EInvoiceActionToast({
    super.key,
    required this.message,
    required this.type,
    required this.actionLabel,
    this.onAction,
    this.onClose,
  });

  final String message;
  final VToastType type;
  final String actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final (Color badgeColor, VIcons badgeIcon) = switch (type) {
      VToastType.success => (colors.primary, VIcons.check),
      VToastType.danger => (colors.danger, VIcons.close),
      VToastType.info => (colors.info, VIcons.info),
      VToastType.warning => (colors.warning, VIcons.warning),
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 4), // t8.css:202
      decoration: BoxDecoration(
        color: colors.toastSurface,
        borderRadius: BorderRadius.circular(16), // t8.css:202 radius-5
        boxShadow: VShadows.e2, // t8.css:202 --c45-v2-elevation-e2
      ),
      child: Row(
        children: [
          Container(
            width: 26, // t8.css:203
            height: 26,
            decoration: BoxDecoration(
              color: badgeColor,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: VIcon(
              icon: badgeIcon,
              size: 16, // t8.css:203
              color: colors.surface,
            ),
          ),
          const SizedBox(width: 12), // t8.css:202
          Expanded(
            child: Text(
              message,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                height: 22 / 14,
                fontWeight: FontWeight.w600, // t8.css:208
                color: colors.surface,
              ),
            ),
          ),
          SizedBox(
            height: 36, // t8.css:411
            child: TextButton(
              key: const Key('btn_toast_action'),
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8), // t8.css:411
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                actionLabel,
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: FontWeight.w700, // t8.css:411
                  color: colors.surfaceBrand,
                ),
              ),
            ),
          ),
          SizedBox.square(
            dimension: 44, // t8.css:209
            child: IconButton(
              onPressed: onClose,
              padding: EdgeInsets.zero,
              tooltip: 'Đóng',
              icon: VIcon(
                icon: VIcons.close,
                size: 20, // t8.css:209
                color: colors.surface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
