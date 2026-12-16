import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/logic/costing/cost_run_view.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dialog_frame.dart';
import 'package:flutter/material.dart';

/// Hộp thoại 720 "Đối chiếu theo Bình quân cuối kỳ" web (Q8e — `webCostCompareDialog`, `t7.css:1408-1413`).
Future<void> showCostCompareDialog(
  BuildContext context, {
  required CostRunView run,
}) {
  return showDialog<void>(
    context: context,
    useRootNavigator: true,
    builder: (dialogCtx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      elevation: 0,
      child: CostCompareDialog(
        run: run,
        onClose: () => Navigator.of(dialogCtx).pop(),
      ),
    ),
  );
}

class CostCompareDialog extends StatelessWidget {
  const CostCompareDialog({
    super.key,
    required this.run,
    required this.onClose,
  });

  final CostRunView run;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final currentLabel = methodCopy(run.method).$1;
    final altLabel = methodCopy(run.alt.method).$1;
    final alt = altTotals(run);

    final headStyle = VTypography.caption.copyWith(
      fontSize: 12,
      height: 1.55,
      fontWeight: FontWeight.w600,
      color: colors.textSecondary,
    );
    final monoStyle = VTypography.monoNumeric.copyWith(
      fontSize: 13,
      height: 1.55,
      fontWeight: FontWeight.w400,
      color: colors.textPrimary,
    );

    final sums = [
      ('Giá trị tồn cuối', run.totals.closingValue, alt.closing),
      ('Giá vốn xuất', run.totals.cogsValue, alt.cogs),
    ];

    return InventoryDialogFrame(
      width: 720,
      title: 'Đối chiếu theo $altLabel',
      onClose: onClose,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: VIcon(
                  icon: VIcons.info,
                  size: 16,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Chỉ để đối chiếu; không dùng để công bố. Giá vốn công bố theo chính sách của cửa hàng.',
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 1.55,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Summary table
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: colors.borderDefault),
              ),
            ),
            child: Row(
              children: [
                const Expanded(flex: 24, child: SizedBox.shrink()),
                Expanded(
                  flex: 32,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Text(
                          currentLabel,
                          textAlign: TextAlign.right,
                          style: headStyle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const VBadge(
                        label: 'Đang dùng',
                        tone: VComponentTone.success,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 24,
                  child: Text(
                    altLabel,
                    textAlign: TextAlign.right,
                    style: headStyle,
                  ),
                ),
                Expanded(
                  flex: 20,
                  child: Text(
                    'Chênh lệch',
                    textAlign: TextAlign.right,
                    style: headStyle,
                  ),
                ),
              ],
            ),
          ),
          for (final (label, a, b) in sums)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: colors.borderDefault),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 24,
                    child: Text(
                      label,
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 1.55,
                        fontWeight: FontWeight.w400,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 32,
                    child: Text(
                      moneyWithSpace(a),
                      textAlign: TextAlign.right,
                      style: monoStyle.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Expanded(
                    flex: 24,
                    child: Text(
                      moneyWithSpace(b),
                      textAlign: TextAlign.right,
                      style: monoStyle,
                    ),
                  ),
                  Expanded(
                    flex: 20,
                    child: Text(
                      signedMoney(b - a),
                      textAlign: TextAlign.right,
                      style: monoStyle,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Text(
            'ĐƠN GIÁ THEO SẢN PHẨM',
            style: VTypography.caption.copyWith(
              fontSize: 12,
              height: 1.55,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: colors.borderDefault),
              ),
            ),
            child: Row(
              children: [
                Expanded(flex: 36, child: Text('Sản phẩm', style: headStyle)),
                Expanded(
                  flex: 22,
                  child: Text(
                    'Liên hoàn',
                    textAlign: TextAlign.right,
                    style: headStyle,
                  ),
                ),
                Expanded(
                  flex: 22,
                  child: Text(
                    'Cuối kỳ',
                    textAlign: TextAlign.right,
                    style: headStyle,
                  ),
                ),
                Expanded(
                  flex: 20,
                  child: Text(
                    'Chênh lệch',
                    textAlign: TextAlign.right,
                    style: headStyle,
                  ),
                ),
              ],
            ),
          ),
          for (final l in run.lines)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: colors.borderDefault),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 36,
                    child: Text(
                      l.name,
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 1.55,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 22,
                    child: Text(
                      '${moneyWithSpace(l.movingAvgEnd.round())}/${l.uom}',
                      textAlign: TextAlign.right,
                      style: monoStyle,
                    ),
                  ),
                  Expanded(
                    flex: 22,
                    child: Text(
                      l.periodicAvg != null
                          ? '${moneyWithSpace(l.periodicAvg!.round())}/${l.uom}'
                          : '—',
                      textAlign: TextAlign.right,
                      style: monoStyle,
                    ),
                  ),
                  Expanded(
                    flex: 20,
                    child: Text(
                      l.periodicAvg != null
                          ? signedMoney(
                              (l.periodicAvg! - l.movingAvgEnd).round(),
                            )
                          : '—',
                      textAlign: TextAlign.right,
                      style: monoStyle,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      footer: [
        VButton(
          label: 'Đóng',
          variant: VButtonVariant.secondary,
          onPressed: onClose,
        ),
      ],
    );
  }
}
