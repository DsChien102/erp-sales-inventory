import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../web/sales_confirm_dialog_frame.dart';

/// Hộp hỏi nhỏ chồng lên hộp form / sheet chính (bỏ thay đổi, trùng SĐT/MST,
/// dưới sàn, ghi đè giá riêng) — Q2.
Future<T?> showSalesStackedPrompt<T>(
  BuildContext context, {
  required bool wide,
  required WidgetBuilder builder,
  required String semanticLabel,
  VComponentTone tone = VComponentTone.neutral,
}) {
  if (wide) {
    return showSalesConfirmDialog<T>(
      context,
      semanticLabel: semanticLabel,
      builder: (dialogContext) {
        final colors = dialogContext.vColors;
        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420), // t5.css:1084
          child: SizedBox(
            width: 420,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(VRadius.sheet), // t5.css:1084
                boxShadow: [
                  BoxShadow(
                    color: VColors.neutral900.withValues(alpha: 0.2), // t5.css:1084
                    blurRadius: 32,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 8), // t5.css:1084-1085
                child: builder(dialogContext),
              ),
            ),
          ),
        );
      },
    );
  }

  return showVBottomSheet<T>(
    context: context,
    tone: tone,
    semanticLabel: semanticLabel,
    child: Builder(builder: builder),
  );
}
