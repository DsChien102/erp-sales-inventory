import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/config/wide_layout.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/logic/sales_draft_list_item_vm.dart';
import 'package:erp/features/sales/logic/sales_draft_list_view.dart';
import 'package:flutter/material.dart';

import 'web/sales_confirm_dialog_frame.dart';

/// O-01 — Xác nhận xóa đơn nháp (T5-F1 Q21):
/// - Hẹp (iPhone): `VBottomSheet` như cũ.
/// - Rộng (web): hộp thoại 480 `SalesConfirmDialogFrame` (← `.t5xd`).
Future<bool> showSalesDraftDiscardDialog(
  BuildContext context, {
  required SalesDraftListItemVm item,
  DateTime? now,
}) async {
  if (isWideLayout(context)) {
    final result = await showSalesConfirmDialog<bool>(
      context,
      semanticLabel: 'Xóa đơn nháp',
      builder: (dialogContext) => _WideDiscardDialog(
        item: item,
        now: now ?? DateTime.now(),
      ),
    );
    return result ?? false;
  }

  final buttonSize = context.vDensity.mode == VDensityMode.compact
      ? VButtonSize.medium
      : VButtonSize.large;
  final result = await showVBottomSheet<bool>(
    context: context,
    semanticLabel: 'Xóa đơn nháp',
    child: VPagePadding(
      child: Column(
        key: const Key('wgt_sg01_delete_draft_sheet'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VText(
            'Xóa đơn nháp?',
            variant: VTextVariant.headingH3,
            color: context.vColors.danger,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const VGap.md(),
          VText(
            'Đơn nháp của ${item.customerLabel} sẽ bị xóa và không thể khôi phục.',
            variant: VTextVariant.bodyDefault,
            color: context.vColors.textSecondary,
          ),
          const VGap.lg(),
          VButton(
            key: const Key('btn_delete_draft_confirm'),
            label: 'Xóa',
            variant: VButtonVariant.secondary,
            tone: VComponentTone.danger,
            size: buttonSize,
            fullWidth: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const VGap.sm(),
          VButton(
            key: const Key('btn_delete_draft_cancel'),
            label: 'Quay lại',
            variant: VButtonVariant.secondary,
            size: buttonSize,
            fullWidth: true,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    ),
  );
  return result ?? false;
}

class _WideDiscardDialog extends StatefulWidget {
  const _WideDiscardDialog({required this.item, required this.now});

  final SalesDraftListItemVm item;
  final DateTime now;

  @override
  State<_WideDiscardDialog> createState() => _WideDiscardDialogState();
}

class _WideDiscardDialogState extends State<_WideDiscardDialog> {
  bool _dangerHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final item = widget.item;
    final total = MoneyFormatter.format(
      amountMinor: item.total.amountMinor,
      currencyCode: item.total.currencyCode,
    );
    final at = draftTimestampLabel(item.updatedAt, now: widget.now);

    return SalesConfirmDialogFrame(
      key: const Key('wgt_sg01_delete_draft_sheet'),
      title: 'Xóa đơn nháp?',
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Đơn nháp này sẽ bị xóa và không thể khôi phục.',
            style: VTypography.bodyDefault.copyWith(
              height: 22 / 14, // t5.css:868
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 14), // t5.css:867
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // t5.css:869
            decoration: BoxDecoration(
              color: VColors.neutral50,
              borderRadius: BorderRadius.circular(VRadius.card),
              border: Border.all(color: colors.borderDefault),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.customerLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodyDefault.copyWith(
                          height: 22 / 14, // t5.css:870
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16), // t5.css:869
                    Text(
                      total,
                      style: VTypography.bodyDefaultMono.copyWith(
                        height: 22 / 14,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2), // t5.css:869
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        draftPhoneLine(item, showCreatedBy: false),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodySmall.copyWith(
                          height: 20 / 13, // t5.css:872
                          fontWeight: FontWeight.w500,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      '${item.lineCount} mặt hàng · $at',
                      style: VTypography.bodySmall.copyWith(
                        height: 20 / 13,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        SizedBox(
          height: 40, // t5.css:875
          child: VButton(
            key: const Key('btn_delete_draft_cancel'),
            label: 'Quay lại',
            variant: VButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ),
        MouseRegion(
          onEnter: (_) => setState(() => _dangerHovered = true),
          onExit: (_) => setState(() => _dangerHovered = false),
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            key: const Key('btn_delete_draft_confirm'),
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).pop(true),
            child: Container(
              height: 40, // t5.css:876
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: _dangerHovered ? VColors.red700 : colors.danger, // t5.css:876-877
                borderRadius: BorderRadius.circular(VRadius.button),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  VIcon(icon: VIcons.delete, size: 18, color: colors.textInverse), // t5.css:878
                  const SizedBox(width: 6), // t5.css:876
                  Text(
                    'Xóa',
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textInverse,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
