import 'package:flutter/material.dart';
import 'package:c45_design_system/design_system.dart';

import '../../../../core/config/wide_layout.dart';

/// Bottom sheet xác nhận thoát form khi còn thay đổi chưa lưu.
class UnsavedChangesConfirmSheet extends StatelessWidget {
  const UnsavedChangesConfirmSheet({super.key});

  /// Trả về `true` nếu người dùng chọn thoát.
  static Future<bool> show(BuildContext context) async {
    // Cùng ngưỡng với khu Sản phẩm (840): rộng → hộp thoại, hẹp → sheet đáy.
    const title = 'Thoát mà không lưu?';
    const child = UnsavedChangesConfirmSheet();
    final result = isWideLayout(context)
        ? await showDialog<bool>(
            context: context,
            builder: (_) => const VSheetDialog(title: title, child: child),
          )
        : await showVBottomSheet<bool>(context: context, title: title, child: child);
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final dynamicColors = context.vColors;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(VSpacing.space5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VText(
              'Thay đổi chưa lưu sẽ bị mất.',
              variant: VTextVariant.bodyDefault,
              color: dynamicColors.textSecondary,
            ),
            const SizedBox(height: VSpacing.space6),
            Row(
              children: [
                Expanded(
                  child: VButton(
                    key: const Key('btn_unsaved_stay'),
                    label: 'Ở lại',
                    onPressed: () => Navigator.of(context).pop(false),
                    variant: VButtonVariant.secondary,
                  ),
                ),
                const SizedBox(width: VSpacing.space4),
                Expanded(
                  child: VButton(
                    key: const Key('btn_unsaved_leave'),
                    label: 'Thoát',
                    onPressed: () => Navigator.of(context).pop(true),
                    variant: VButtonVariant.primary,
                    tone: VComponentTone.danger,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
