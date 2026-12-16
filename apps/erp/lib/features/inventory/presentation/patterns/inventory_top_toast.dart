import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

class InventoryTopToastHandle {
  InventoryTopToastHandle._(this._dismiss);

  final VoidCallback _dismiss;

  void dismiss() => _dismiss();
}

/// Hiện toast ở Overlay gốc phía trên hộp thoại (Q12 — `.t7rd-toast`, `t7.css:1304`).
InventoryTopToastHandle showInventoryTopToast(
  BuildContext context, {
  required String message,
  VToastType type = VToastType.success,
  Duration duration = const Duration(seconds: 4),
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  late OverlayEntry entry;
  Timer? timer;
  var removed = false;

  void dismiss() {
    if (removed) return;
    removed = true;
    timer?.cancel();
    if (entry.mounted) {
      entry.remove();
    }
  }

  // VToast có margin mặc định horizontal: 16 (VSpacing.space4), vertical: 4 (VSpacing.space1).
  // Bù vào khung ngoài để hộp toast hiển thị đúng rộng 580 và đỉnh 12 (t7.css:1304).
  entry = OverlayEntry(
    builder: (ctx) => Positioned(
      top: 12 - VSpacing.space1, // t7.css:1304
      left: 0,
      right: 0,
      child: Center(
        child: SizedBox(
          key: const Key('inventory_top_toast_box'),
          width: 580 + VSpacing.space4 * 2, // t7.css:1304
          child: VToast(
            title: message,
            message: message,
            type: type,
            onClose: dismiss,
          ),
        ),
      ),
    ),
  );

  overlay.insert(entry);
  timer = Timer(duration, dismiss);

  return InventoryTopToastHandle._(dismiss);
}
