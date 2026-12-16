import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/config/wide_layout.dart';
import 'package:flutter/material.dart';

/// Toast dùng chung cho Theme 5 (T5-F1 Q22, T5-F4 Q25).
/// - Hẹp (iPhone): `VToast.show` (nổi trên FAB).
/// - Rộng (web): `SnackBar(width: 560, behavior: floating)` giữa đáy.
void showSalesToast(
  BuildContext context, {
  required String title,
  required String message,
  required VToastType type,
  VoidCallback? onTap,
}) {
  if (!isWideLayout(context)) {
    VToast.show(
      context,
      title: title,
      message: message,
      type: type,
      onTap: onTap,
    );
    return;
  }

  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();
  final toast = VToast(
    title: title,
    message: message,
    type: type,
  );
  messenger.showSnackBar(
    SnackBar(
      // t5.css:863 rộng 560; cộng lề ngang VSpacing.space4 mà VToast tự đặt mỗi bên.
      width: 560 + 2 * VSpacing.space4,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      padding: EdgeInsets.zero,
      duration: const Duration(seconds: 4),
      content: onTap == null
          ? toast
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                messenger.hideCurrentSnackBar();
                onTap();
              },
              child: toast,
            ),
    ),
  );
}
