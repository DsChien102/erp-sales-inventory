import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../logic/sales_compose_view.dart';
import 'web/sales_confirm_dialog_frame.dart';

/// Dialog cảnh báo khi người dùng nhấn Back nhưng chưa lưu thay đổi phiếu đổi/trả (T5-F7 Q11).
/// Hẹp → sheet đáy; rộng (≥ 1024) → hộp 420 (`.t5qc-mini`).
Future<bool?> showSalesReturnDiscardDialog(BuildContext context) {
  if (composeUsesWebLayout(MediaQuery.sizeOf(context))) {
    return showSalesConfirmDialog<bool>(
      context,
      semanticLabel: 'Bỏ thay đổi?',
      builder: (dialogContext) => const _SalesReturnDiscardWebDialog(),
    );
  }
  return showVBottomSheet<bool>(
    context: context,
    semanticLabel: 'Bỏ thay đổi?',
    child: const _SalesReturnDiscardDialogBody(),
  );
}

class _SalesReturnDiscardWebDialog extends StatelessWidget {
  const _SalesReturnDiscardWebDialog();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return SizedBox(
      width: 420, // t5.css:1084
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(VRadius.sheet),
          boxShadow: [
            BoxShadow(
              color: VColors.neutral900.withValues(alpha: 0.2), // t5.css:1084
              blurRadius: 32,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: const Padding(
          padding: EdgeInsets.all(24),
          child: _SalesReturnDiscardContent(),
        ),
      ),
    );
  }
}

class _SalesReturnDiscardDialogBody extends StatelessWidget {
  const _SalesReturnDiscardDialogBody();

  @override
  Widget build(BuildContext context) {
    return const VPagePadding(
      child: _SalesReturnDiscardContent(),
    );
  }
}

class _SalesReturnDiscardContent extends StatelessWidget {
  const _SalesReturnDiscardContent();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VText(
          'Bỏ thay đổi?',
          variant: VTextVariant.headingH3,
          color: colors.danger,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const VGap.xs(),
        VText(
          'Hàng trả và hàng đổi vừa chọn chưa được lưu.',
          variant: VTextVariant.bodyDefault,
          color: colors.textSecondary,
        ),
        const VGap.lg(),
        VButton(
          key: const Key('btn_return_discard_continue_edit'),
          label: 'Tiếp tục đổi/trả',
          variant: VButtonVariant.secondary,
          size: VButtonSize.large,
          fullWidth: true,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        const VGap.sm(),
        VButton(
          key: const Key('btn_return_discard_confirm'),
          label: 'Bỏ thay đổi',
          variant: VButtonVariant.secondary,
          tone: VComponentTone.danger,
          size: VButtonSize.large,
          fullWidth: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
