import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/receivable/logic/receivable_format.dart';
import 'package:erp/features/sales/logic/return_settlement_preview.dart';
import 'package:erp/features/sales/logic/sales_compose_view.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_view.dart';
import 'package:flutter/material.dart';

import 'web/sales_confirm_dialog_frame.dart';

/// Các dòng tóm tắt cách chia tiền khi khách được hưởng (SG-13).
List<String> buildEntitledSettlementLines(ReturnSettlementPreview preview) => [
  if (preview.reduceOwnDebtMinor > 0)
    'Giảm nợ đơn này ${formatVnd(preview.reduceOwnDebtMinor)}',
  for (final o in preview.offsets)
    if (o.amountMinor > 0) 'Cấn trừ ${formatVnd(o.amountMinor)} vào đơn ${o.orderCode}',
  if (preview.refundMinor > 0) 'Hoàn ${formatVnd(preview.refundMinor)} cho khách',
];

/// SG-13 — Mở hộp/sheet "Xác nhận đổi/trả?" rẽ khổ (T5-F7 Q21).
/// Hẹp → bottom sheet; rộng (≥ 1024) → hộp 460 có lưới ô tóm tắt (`.t5cf`).
Future<bool?> showSalesReturnConfirmSettlement(
  BuildContext context, {
  required SalesReturnConfirmCopy copy,
}) {
  if (composeUsesWebLayout(MediaQuery.sizeOf(context))) {
    return showSalesConfirmDialog<bool>(
      context,
      semanticLabel: 'Xác nhận đổi/trả',
      builder: (dialogContext) => SalesReturnConfirmSettlementDialog(copy: copy),
    );
  }
  return showVBottomSheet<bool>(
    context: context,
    semanticLabel: 'Xác nhận đổi/trả',
    child: SalesReturnConfirmSettlementSheet(copy: copy),
  );
}

class SalesReturnConfirmSettlementSheet extends StatelessWidget {
  const SalesReturnConfirmSettlementSheet({
    super.key,
    required this.copy,
  });

  final SalesReturnConfirmCopy copy;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return VPagePadding(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VText(
            'Xác nhận đổi/trả?',
            variant: VTextVariant.headingH3,
            color: colors.textPrimary,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const VGap.xs(),
          if (copy.bullets.isNotEmpty)
            Column(
              key: const Key('wgt_confirm_settlement_lines'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final line in copy.bullets)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('•  ', style: TextStyle(color: colors.textPrimary)),
                      Expanded(
                        child: Text(
                          line,
                          style: VTypography.bodyDefault.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            )
          else if (copy.message != null)
            VText(
              copy.message!,
              variant: VTextVariant.bodyDefault,
              color: colors.textSecondary,
            ),
          if (copy.recapLine != null) ...[
            const SizedBox(height: 8), // t5.css:2350
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: colors.background,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                copy.recapLine!,
                style: VTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ],
          const VGap.lg(),
          VButton(
            key: const Key('btn_confirm_settlement_submit'),
            label: 'Xác nhận đổi/trả',
            size: VButtonSize.large,
            fullWidth: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const VGap.sm(),
          VButton(
            key: const Key('btn_confirm_settlement_back'),
            label: 'Quay lại',
            variant: VButtonVariant.secondary,
            size: VButtonSize.large,
            fullWidth: true,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}

class SalesReturnConfirmSettlementDialog extends StatelessWidget {
  const SalesReturnConfirmSettlementDialog({
    super.key,
    required this.copy,
  });

  final SalesReturnConfirmCopy copy;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return SalesConfirmDialogFrame(
      width: 460, // t5.css:1511
      title: 'Xác nhận đổi/trả?',
      onClose: () => Navigator.of(context).pop(false),
      closeKey: const Key('btn_confirm_settlement_close'),
      bodyPadding: const EdgeInsets.fromLTRB(24, 6, 24, 20), // t5.css:1515
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (copy.bullets.isNotEmpty)
            Column(
              key: const Key('wgt_confirm_settlement_lines'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final line in copy.bullets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('•  ', style: TextStyle(color: colors.textSecondary)),
                        Expanded(
                          child: Text(
                            line,
                            style: VTypography.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            )
          else if (copy.message != null)
            Text(
              copy.message!,
              style: VTypography.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
          if (copy.cells.isNotEmpty) ...[
            const SizedBox(height: 16), // t5.css:1517
            _RecapGrid(cells: copy.cells),
          ],
        ],
      ),
      actions: [
        SizedBox(
          height: 40, // t5.css:1523
          child: VButton(
            key: const Key('btn_confirm_settlement_back'),
            label: 'Quay lại',
            variant: VButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ),
        SizedBox(
          height: 40, // t5.css:1523
          child: VButton(
            key: const Key('btn_confirm_settlement_submit'),
            label: 'Xác nhận đổi/trả',
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ),
      ],
    );
  }
}

class _RecapGrid extends StatelessWidget {
  const _RecapGrid({required this.cells});

  final List<(String, String)> cells;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final rows = <List<(String, String)>>[];
    for (var i = 0; i < cells.length; i += 3) {
      rows.add(cells.sublist(i, (i + 3).clamp(0, cells.length)));
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var r = 0; r < rows.length; r++) ...[
            if (r > 0) Divider(height: 1, color: colors.borderDefault),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var c = 0; c < 3; c++) ...[
                    if (c > 0) VerticalDivider(width: 1, color: colors.borderDefault),
                    Expanded(
                      child: c < rows[r].length
                          ? Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ), // t5.css:1518
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    rows[r][c].$1,
                                    style: VTypography.caption.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    rows[r][c].$2,
                                    style: VTypography.bodySmallMono.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
