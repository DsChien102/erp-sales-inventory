import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_compose_view.dart';
import 'package:flutter/material.dart';

import 'web/sales_confirm_dialog_frame.dart';

enum SalesCheckoutFinalizeAction { back, confirm }

const String _kFinalizeDescription =
    'Hệ thống sẽ ghi nhận các khoản đã thu, công nợ phát sinh nếu có và hoàn tất đơn. Vui lòng kiểm tra lại trước khi xác nhận.';

Future<SalesCheckoutFinalizeAction?> showSalesCheckoutFinalizeSheet(
  BuildContext context,
) {
  if (composeUsesWebLayout(MediaQuery.sizeOf(context))) {
    return showSalesConfirmDialog<SalesCheckoutFinalizeAction>(
      context,
      semanticLabel: 'Hoàn tất đơn',
      builder: (_) => const _WebFinalizeDialog(),
    );
  }
  return showVBottomSheet<SalesCheckoutFinalizeAction>(
    context: context,
    semanticLabel: 'Xác nhận hoàn tất đơn',
    child: const _MobileFinalizeSheet(),
  );
}

/// Sheet đáy "Hoàn tất đơn?" trên iPhone (← `finalizeSheetMobile`, `t5.css:1813-1818`).
class _MobileFinalizeSheet extends StatelessWidget {
  const _MobileFinalizeSheet();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 4, 16, 20), // t5.css:1813
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Hoàn tất đơn?',
            style: VTypography.headingH3.copyWith(
              fontSize: 20, // t5.css:1815
              height: 26 / 20,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12), // t5.css:1816
          Text(
            _kFinalizeDescription,
            style: VTypography.bodySmall.copyWith(
              height: 20 / 13, // t5.css:1816
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 20), // t5.css:1817
          Row(
            children: [
              Expanded(
                flex: 10, // tỉ lệ 1 : 1.6 (t5.css:1817)
                child: SizedBox(
                  height: 48, // t5.css:1818
                  child: VButton(
                    key: const Key('btn_sg05_finalize_back'),
                    label: 'Quay lại',
                    variant: VButtonVariant.secondary,
                    fullWidth: true,
                    onPressed: () =>
                        Navigator.of(context).pop(SalesCheckoutFinalizeAction.back),
                  ),
                ),
              ),
              const SizedBox(width: 8), // t5.css:1817
              Expanded(
                flex: 16,
                child: SizedBox(
                  height: 48,
                  child: VButton(
                    key: const Key('btn_sg05_finalize_confirm'),
                    label: 'Hoàn tất đơn',
                    tone: VComponentTone.success,
                    fullWidth: true,
                    onPressed: () =>
                        Navigator.of(context).pop(SalesCheckoutFinalizeAction.confirm),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Hộp xác nhận 420 trên web (← `webFinalizeDialog`, `t5.css:1084`).
class _WebFinalizeDialog extends StatelessWidget {
  const _WebFinalizeDialog();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return SalesConfirmDialogFrame(
      width: 420, // t5.css:1084
      title: 'Hoàn tất đơn?',
      bodyPadding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _kFinalizeDescription,
            style: VTypography.bodySmall.copyWith(
              height: 20 / 13,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          VButton(
            key: const Key('btn_sg05_finalize_confirm'),
            label: 'Hoàn tất đơn',
            tone: VComponentTone.success,
            fullWidth: true,
            onPressed: () =>
                Navigator.of(context).pop(SalesCheckoutFinalizeAction.confirm),
          ),
          const SizedBox(height: 8),
          VButton(
            key: const Key('btn_sg05_finalize_back'),
            label: 'Quay lại',
            variant: VButtonVariant.secondary,
            fullWidth: true,
            onPressed: () =>
                Navigator.of(context).pop(SalesCheckoutFinalizeAction.back),
          ),
        ],
      ),
    );
  }
}
