import 'dart:math' as math;

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/config/wide_layout.dart';
import 'package:flutter/material.dart';

/// Hiển thị toast cho khu hồ sơ đối tác:
/// - Hẹp: SnackBar floating mặc định (nổi trên `bottomNavigationBar` của `Scaffold` hồ sơ).
/// - Rộng: góc dưới phải vùng nội dung (`areaKey`), rộng 360, cách mép 24.
void showPartnerToast(
  BuildContext context, {
  required String title,
  required String message,
  required VToastType type,
  ScaffoldMessengerState? messenger,
  GlobalKey? areaKey,
  Key? toastKey,
}) {
  final target = messenger ?? ScaffoldMessenger.of(context);
  final wide = isWideLayout(context);

  EdgeInsets? margin;
  if (wide) {
    double width = MediaQuery.sizeOf(context).width;
    final box = areaKey?.currentContext?.findRenderObject();
    if (box is RenderBox && box.hasSize) {
      width = box.size.width;
    }
    margin = EdgeInsets.only(
      left: math.max(24, width - 360 - 24),
      right: 24,
      bottom: 24,
    );
  }

  target.clearSnackBars();
  target.showSnackBar(
    SnackBar(
      content: KeyedSubtree(
        key: toastKey,
        child: VToast(
          title: title,
          message: message,
          type: type,
          onClose: () => target.hideCurrentSnackBar(),
        ),
      ),
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      padding: EdgeInsets.zero,
      margin: margin,
      duration: const Duration(seconds: 4),
    ),
  );
}
