import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/config/wide_layout.dart';

/// Sheet xác nhận của khu Sản phẩm: rộng (≥ 840, cùng ngưỡng khu) → hộp thoại, hẹp → sheet đáy.
/// Không dùng `showVAdaptiveSheet` (ngưỡng 1024 → cửa sổ 840–1023 ra sheet đáy dưới hộp thoại).
/// [title] null: không tiêu đề ở đầu (tiêu đề tự vẽ trong [child]).
Future<T?> showCatalogConfirmSheet<T>(
  BuildContext context, {
  String? title,
  required Widget child,
}) {
  if (isWideLayout(context)) {
    return showDialog<T>(
      context: context,
      builder: (_) => VSheetDialog(title: title, child: child),
    );
  }
  return showVBottomSheet<T>(context: context, title: title, child: child);
}
