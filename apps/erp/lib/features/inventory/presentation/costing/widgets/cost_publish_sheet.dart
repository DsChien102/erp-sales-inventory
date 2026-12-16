import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_canvas_sheet.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_inset_group.dart';
import 'package:flutter/material.dart';

/// Sheet "Công bố giá vốn?" nền canvas iPhone (Q9e — `.t7pbm`, `t7.css:2198-2212`).
Future<bool?> showCostPublishSheet(
  BuildContext context, {
  required CostRunView run,
  Future<bool> Function()? onConfirm,
}) {
  final submitting = ValueNotifier<bool>(false);

  return showInventoryCanvasSheet<bool>(
    context,
    title: 'Công bố giá vốn?',
    subtitle:
        'Kết quả đã rà soát sẽ có hiệu lực. Hệ thống chỉ ghi phần chênh lệch, không sửa chứng từ lịch sử.',
    child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16), // t7.css:2204
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SheetSec('Sẽ ghi khi công bố', first: true),
          InventoryInsetGroup(
            rows: [
              _SheetKvRow(
                label: 'Điều chỉnh giá vốn xuất',
                value: signedMoney(run.totals.cogsAdjust),
                mono: true,
                warn: run.totals.cogsAdjust < 0,
              ),
              _SheetKvRow(
                label: 'Điều chỉnh giá trị tồn',
                value: signedMoney(run.totals.valueAdjust),
                mono: true,
                warn: run.totals.valueAdjust < 0,
              ),
            ],
          ),
          const _SheetSec('Lần tính'),
          InventoryInsetGroup(
            rows: [
              _SheetKvRow(
                label: 'Kỳ ghi nhận',
                value: periodLabel(run.periodMonth),
                mono: true,
              ),
              const _SheetKvRow(
                label: 'Phạm vi',
                value: 'Toàn bộ sản phẩm',
              ),
              _SheetKvRow(
                label: 'Phương pháp',
                value: methodCopy(run.method).$1,
              ),
            ],
          ),
        ],
      ),
    ),
    footer: ValueListenableBuilder<bool>(
      valueListenable: submitting,
      builder: (footerCtx, busy, _) => VButton(
        label: 'Công bố giá vốn',
        variant: VButtonVariant.primary,
        fullWidth: true,
        isLoading: busy,
        onPressed: busy
            ? null
            : () async {
                if (onConfirm != null) {
                  submitting.value = true;
                  final ok = await onConfirm();
                  if (footerCtx.mounted) Navigator.of(footerCtx).pop(ok);
                } else {
                  Navigator.of(footerCtx).pop(true);
                }
              },
      ),
    ),
  );
}

class _SheetSec extends StatelessWidget {
  const _SheetSec(this.text, {this.first = false});

  final String text;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: EdgeInsets.fromLTRB(4, first ? 0 : 12, 4, 8), // t7.css:2205-2206
      child: Text(
        text.toUpperCase(),
        style: VTypography.caption.copyWith(
          fontSize: 12, // t7.css:2205
          height: 16 / 12,
          fontWeight: FontWeight.w700,
          color: colors.textSecondary,
        ),
      ),
    );
  }
}

class _SheetKvRow extends StatelessWidget {
  const _SheetKvRow({
    required this.label,
    required this.value,
    this.mono = false,
    this.warn = false,
  });

  final String label;
  final String value;
  final bool mono;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 46), // t7.css:2208
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 14, // t7.css:2208
                  height: 1.55,
                  fontWeight: FontWeight.w400,
                  color: colors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              value,
              style: (mono ? VTypography.monoNumeric : VTypography.bodyDefault)
                  .copyWith(
                fontSize: 15, // t7.css:2210
                height: 1.55,
                fontWeight: FontWeight.w700,
                color: warn ? colors.warning : colors.textPrimary, // t7.css:2211
              ),
            ),
          ],
        ),
      ),
    );
  }
}
