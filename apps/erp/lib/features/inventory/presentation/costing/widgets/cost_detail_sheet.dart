import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/logic/costing/cost_run_view.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_canvas_sheet.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_inset_group.dart';
import 'package:flutter/material.dart';

/// Sheet "Chi tiết tính" nền canvas iPhone (Q9e — `.t7dtm`, `t7.css:2233-2252`).
Future<void> showCostDetailSheet(
  BuildContext context, {
  required CostRunView run,
}) {
  final diff = balanceDiffSum(run.lines);
  final ok = diff == 0 && run.totals.balanceOk;

  return showInventoryCanvasSheet<void>(
    context,
    title: 'Chi tiết tính',
    subtitle: '${run.lines.length} sản phẩm ·',
    subtitleTrailing: VBadge(
      label: ok
          ? 'Kiểm cân bằng: Khớp'
          : 'Kiểm cân bằng: Lệch ${signedMoney(diff)}',
      tone: ok ? VComponentTone.success : VComponentTone.warning,
    ),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), // t7.css:2239
      child: Builder(
        builder: (ctx) {
          final colors = ctx.vColors;
          String qm(num q, int m, String uom) =>
              '${fmtCalcQty(q)} $uom · ${moneyWithSpace(m)}';
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 12), // t7.css:2240
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: VIcon(
                        icon: VIcons.info,
                        size: 14, // t7.css:2241
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8), // t7.css:2240
                    Expanded(
                      child: Text(
                        'Tồn đầu + Nhập \u2212 Chiết khấu NCC = Giá vốn xuất + Hao hụt + Tồn cuối',
                        style: VTypography.caption.copyWith(
                          fontSize: 12, // t7.css:2240
                          height: 16 / 12,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              for (var i = 0; i < run.lines.length; i++) ...[
                if (i > 0) const SizedBox(height: 16), // t7.css:2247
                _ProductDetailGroup(
                  line: run.lines[i],
                  qm: qm,
                ),
              ],
            ],
          );
        },
      ),
    ),
  );
}

class _ProductDetailGroup extends StatelessWidget {
  const _ProductDetailGroup({
    required this.line,
    required this.qm,
  });

  final CostRunLineView line;
  final String Function(num q, int m, String uom) qm;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final rows = [
      ('Tồn đầu', qm(line.openingQty, line.openingValue, line.uom)),
      ('Nhập', qm(line.inboundQty, line.inboundValue, line.uom)),
      ('Chiết khấu NCC', moneyWithSpace(line.rebateValue)),
      (
        'Xuất bán',
        qm(
          line.saleQty,
          line.saleValueRecorded + line.cogsTrueUp,
          line.uom,
        ),
      ),
      (
        'Hao hụt',
        qm(
          line.lossQty,
          line.lossValueRecorded + line.lossTrueUp,
          line.uom,
        ),
      ),
      ('Tồn cuối', qm(line.closingQty, line.closingValueAfter, line.uom)),
      (
        'Bình quân liên hoàn',
        '${moneyWithSpace(line.movingAvgEnd.round())}/${line.uom}',
      ),
      (
        'Bình quân cuối kỳ',
        line.periodicAvg != null
            ? '${moneyWithSpace(line.periodicAvg!.round())}/${line.uom}'
            : '—',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8), // t7.css:2248
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  line.name,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 15, // t7.css:2248
                    height: 20 / 15,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                signedMoney(line.lineAdjust),
                style: VTypography.monoNumeric.copyWith(
                  fontSize: 15, // t7.css:2249
                  height: 1.55,
                  fontWeight: FontWeight.w700,
                  color: line.lineAdjust < 0
                      ? colors.warning // t7.css:2246
                      : colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        InventoryInsetGroup(
          rows: [
            for (final (k, v) in rows)
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 40), // t7.css:2243
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        k,
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13, // t7.css:2243
                          height: 1.55,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          v,
                          textAlign: TextAlign.right,
                          style: VTypography.monoNumeric.copyWith(
                            fontSize: 13, // t7.css:2245
                            height: 1.55,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
