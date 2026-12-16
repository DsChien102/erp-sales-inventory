import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/logic/costing/cost_run_view.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dialog_frame.dart';
import 'package:flutter/material.dart';

/// Hộp thoại 560 "Công bố giá vốn kỳ …?" web (Q8d — `webCostPublishDialog`, `t7.css:1399-1406`).
Future<bool?> showCostPublishDialog(
  BuildContext context, {
  required CostRunView run,
  Future<bool> Function()? onConfirm,
}) {
  return showDialog<bool>(
    context: context,
    useRootNavigator: true,
    builder: (dialogCtx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      elevation: 0,
      child: CostPublishDialog(
        run: run,
        onCancel: () => Navigator.of(dialogCtx).pop(false),
        onConfirm: () async {
          if (onConfirm != null) {
            final ok = await onConfirm();
            if (dialogCtx.mounted) Navigator.of(dialogCtx).pop(ok);
          } else {
            Navigator.of(dialogCtx).pop(true);
          }
        },
      ),
    ),
  );
}

class CostPublishDialog extends StatefulWidget {
  const CostPublishDialog({
    super.key,
    required this.run,
    required this.onCancel,
    required this.onConfirm,
    this.publishing = false,
  });

  final CostRunView run;
  final VoidCallback onCancel;
  final Future<void> Function() onConfirm;
  final bool publishing;

  @override
  State<CostPublishDialog> createState() => _CostPublishDialogState();
}

class _CostPublishDialogState extends State<CostPublishDialog> {
  bool _submitting = false;

  Future<void> _handleConfirm() async {
    if (_submitting || widget.publishing) return;
    setState(() => _submitting = true);
    try {
      await widget.onConfirm();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final run = widget.run;
    final adj = adjustedLines(run.lines);
    final busy = _submitting || widget.publishing;

    return InventoryDialogFrame(
      width: 560,
      title: 'Công bố giá vốn kỳ ${periodLabel(run.periodMonth)}?',
      onClose: widget.onCancel,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Kết quả đã rà soát sẽ có hiệu lực. Hệ thống chỉ ghi phần chênh lệch, không sửa chứng từ lịch sử.',
            style: VTypography.bodySmall.copyWith(
              fontSize: 13, // t7.css:1402
              height: 1.55,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10), // t7.css:1403
              border: Border.all(color: colors.borderDefault),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Giá vốn xuất',
                            style: VTypography.caption.copyWith(
                              fontSize: 12,
                              height: 1.55,
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            signedMoney(run.totals.cogsAdjust),
                            style: VTypography.monoNumeric.copyWith(
                              fontSize: 20, // t7.css:1404
                              height: 30 / 20,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(width: 1, color: colors.borderDefault),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Giá trị tồn',
                            style: VTypography.caption.copyWith(
                              fontSize: 12,
                              height: 1.55,
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            signedMoney(run.totals.valueAdjust),
                            style: VTypography.monoNumeric.copyWith(
                              fontSize: 20,
                              height: 30 / 20,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            productsCaption(run.lines).toUpperCase(),
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:1405
              height: 1.55,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          for (final l in adj)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10), // t7.css:1406
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: colors.borderDefault),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.name,
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13,
                            height: 1.55,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          oldToNew(l),
                          style: VTypography.monoNumeric.copyWith(
                            fontSize: 12,
                            height: 1.55,
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    signedMoney(l.lineAdjust),
                    style: VTypography.monoNumeric.copyWith(
                      fontSize: 13,
                      height: 1.55,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      footer: [
        VButton(
          label: 'Quay lại',
          variant: VButtonVariant.secondary,
          onPressed: busy ? null : widget.onCancel,
        ),
        VButton(
          label: 'Công bố giá vốn',
          variant: VButtonVariant.primary,
          isLoading: busy,
          onPressed: busy ? null : _handleConfirm,
        ),
      ],
    );
  }
}
