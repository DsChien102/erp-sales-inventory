import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/logic/reports/report_view.dart';
import 'package:erp/features/inventory/logic/reports/reports_rules.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_icon_box.dart';
import 'package:flutter/material.dart';

/// D1 + Q9: Hộp 520 "Phép tính có dấu" cho chi tiết sản phẩm Lãi gộp web
/// (`profit-web.js:53-64`, `t7.css:1552-1562`).
Future<void> showGrossProfitDetailDialog(
  BuildContext context,
  GrossProfitRow row,
  ReportPeriod period,
) {
  return showDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierColor: const Color(0x660E1116),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      elevation: 0,
      child: GrossProfitDetailDialogBody(
        row: row,
        period: period,
        onClose: () => Navigator.of(ctx).pop(),
      ),
    ),
  );
}

class GrossProfitDetailDialogBody extends StatelessWidget {
  const GrossProfitDetailDialogBody({
    super.key,
    required this.row,
    required this.period,
    required this.onClose,
  });

  final GrossProfitRow row;
  final ReportPeriod period;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final subtitle = [
      row.code,
      row.uom,
      reportPeriodLabel(period),
    ].where((e) => e.isNotEmpty).join(' · ');
    final neg = profitIsNegative(row.grossProfitVnd);

    return InventoryDialogFrame(
      width: 520,
      leading: const InventoryIconBox(
        icon: VIcons.coins,
        tone: InventoryIconTone.brand,
      ),
      title: row.name,
      subtitle: subtitle,
      bodyPadding: const EdgeInsets.fromLTRB(24, 16, 24, 20), // t7.css:1552
      onClose: onClose,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _CalcGroup(
            title: 'Doanh thu',
            lines: [
              _CalcLine('', 'Doanh thu', moneyWithSpace(row.revenueVnd)),
              _CalcLine(
                '−',
                'Giảm trừ (trả / huỷ)',
                moneyWithSpace(row.deductionVnd),
              ),
              _CalcLine(
                '=',
                'Doanh thu thuần',
                moneyWithSpace(row.netRevenueVnd),
                isSum: true,
              ),
            ],
          ),
          const SizedBox(height: 16), // t7.css:1552
          _CalcGroup(
            title: 'Giá vốn',
            lines: [
              _CalcLine(
                '',
                'Giá vốn lúc bán',
                moneyWithSpace(row.cogsAtSaleVnd),
              ),
              _CalcLine(
                row.cogsAdjustVnd < 0 ? '−' : '+',
                'Điều chỉnh',
                moneyWithSpace(row.cogsAdjustVnd.abs()),
              ),
              _CalcLine(
                '−',
                'Chiết khấu NCC',
                moneyWithSpace(row.rebateVnd),
              ),
              _CalcLine(
                '=',
                'Giá vốn sau điều chỉnh',
                moneyWithSpace(row.cogsAfterVnd),
                isSum: true,
              ),
            ],
          ),
          const SizedBox(height: 16), // t7.css:1552
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ), // t7.css:1558
            decoration: BoxDecoration(
              color: colors.surfaceBrand, // t7.css:1558
              borderRadius: BorderRadius.circular(12), // t7.css:1558
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lãi gộp',
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 15, // t7.css:1559
                          height: 1.55,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2), // t7.css:1559
                      Text(
                        'Doanh thu thuần − Giá vốn sau điều chỉnh',
                        style: VTypography.caption.copyWith(
                          fontSize: 12, // t7.css:1561
                          height: 1.55,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      signedMoney(row.grossProfitVnd),
                      style: VTypography.monoNumeric.copyWith(
                        fontSize: 22, // t7.css:1562
                        height: 28 / 22, // t7.css:1562
                        fontWeight: FontWeight.w700,
                        color: neg ? colors.danger : colors.textBrand, // D2
                      ),
                    ),
                    const SizedBox(height: 2), // t7.css:1559
                    Text(
                      'Tỷ lệ ${marginText(row.marginPct)}',
                      style: VTypography.caption.copyWith(
                        fontSize: 12, // t7.css:1561
                        height: 1.55,
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      footer: [
        VButton(
          label: 'Đóng',
          variant: VButtonVariant.primary,
          onPressed: onClose,
        ),
      ],
    );
  }
}

class _CalcGroup extends StatelessWidget {
  const _CalcGroup({required this.title, required this.lines});

  final String title;
  final List<_CalcLine> lines;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4), // t7.css:1553
          child: Text(
            title,
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:1553
              height: 16 / 12, // t7.css:1553
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
        ),
        for (final line in lines) line,
      ],
    );
  }
}

class _CalcLine extends StatelessWidget {
  const _CalcLine(this.op, this.label, this.value, {this.isSum = false});

  final String op;
  final String label;
  final String value;
  final bool isSum;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      margin: isSum ? const EdgeInsets.only(top: 2) : EdgeInsets.zero, // t7.css:1557
      padding: EdgeInsets.only(
        top: isSum ? 9 : 7, // t7.css:1554, 1557
        bottom: 7,
      ),
      decoration: isSum
          ? BoxDecoration(
              border: Border(top: BorderSide(color: colors.borderDefault)),
            )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          SizedBox(
            width: 16, // t7.css:1554
            child: Text(
              op,
              textAlign: TextAlign.center,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13, // t7.css:1554
                height: 1.55,
                fontWeight: FontWeight.w600, // t7.css:1555
                color: colors.textMuted,
              ),
            ),
          ),
          const SizedBox(width: 8), // t7.css:1554
          Expanded(
            child: Text(
              label,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                height: 1.55,
                fontWeight: isSum ? FontWeight.w700 : FontWeight.w400,
                color: isSum ? colors.textPrimary : colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8), // t7.css:1554
          Text(
            value,
            style: VTypography.monoNumeric.copyWith(
              fontSize: 13,
              height: 1.55,
              fontWeight: isSum ? FontWeight.w700 : FontWeight.w600, // t7.css:1556, 1557
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
