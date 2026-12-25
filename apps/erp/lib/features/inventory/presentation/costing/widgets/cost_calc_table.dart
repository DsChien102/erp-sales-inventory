import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/logic/costing/cost_run_view.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:flutter/material.dart';

const _wProd = 210.0;
const _wNum = 104.0;
const _padX = 20.0;

/// Bảng Chi tiết tính 10 cột cuộn ngang trong thẻ Chốt kỳ web (Q8a — `.t7cd-*`, `t7.css:1415-1424`).
/// Cột Sản phẩm đứng yên khi cuộn.
class CostCalcTable extends StatefulWidget {
  const CostCalcTable({
    super.key,
    required this.run,
  });

  final CostRunView run;

  @override
  State<CostCalcTable> createState() => _CostCalcTableState();
}

class _CostCalcTableState extends State<CostCalcTable> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final run = widget.run;
    final lines = run.lines;
    final diff = balanceDiffSum(lines);
    final balanceOk = diff == 0 && run.totals.balanceOk;

    final totOpen = lines.fold<int>(0, (s, l) => s + l.openingValue);
    final totIn = lines.fold<int>(0, (s, l) => s + l.inboundValue);
    final totRebate = lines.fold<int>(0, (s, l) => s + l.rebateValue);
    final totLoss = lines.fold<int>(
      0,
      (s, l) => s + l.lossValueRecorded + l.lossTrueUp,
    );
    final totAdj = lines.fold<int>(0, (s, l) => s + l.lineAdjust);

    final headStyle = VTypography.caption.copyWith(
      fontSize: 12, // t7.css:1418
      height: 1.55,
      fontWeight: FontWeight.w600,
      color: colors.textSecondary,
    );
    final grpStyle = VTypography.caption.copyWith(
      fontSize: 11, // t7.css:1419
      height: 1.55,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.22,
      color: colors.textSecondary,
    );

    Widget qmCell(num q, int v) {
      return SizedBox(
        width: _wNum,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              fmtCalcQty(q),
              style: VTypography.monoNumeric.copyWith(
                fontSize: 13,
                height: 1.55,
                fontWeight: FontWeight.w400,
                color: colors.textPrimary,
              ),
            ),
            Text(
              moneyWithSpace(v),
              style: VTypography.monoNumeric.copyWith(
                fontSize: 11, // t7.css:1422
                height: 1.55,
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    Widget moneyCell(String text, {bool bold = false}) {
      return SizedBox(
        width: _wNum,
        child: Text(
          text,
          textAlign: TextAlign.right,
          style: VTypography.monoNumeric.copyWith(
            fontSize: 13,
            height: 1.55,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
            color: colors.textPrimary,
          ),
        ),
      );
    }

    Widget grpHeader(String text, double width) {
      return Container(
        width: width,
        padding: const EdgeInsets.only(bottom: 4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: colors.borderDefault, width: 2), // t7.css:1419
          ),
        ),
        child: Text(text.toUpperCase(), style: grpStyle),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: _wProd + _wNum * 9 + _padX * 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Group header row
                _PinnedRow(
                  scroll: _scroll,
                  color: colors.background,
                  padding: const EdgeInsets.only(top: 8),
                  product: const SizedBox.shrink(),
                  cells: [
                    grpHeader('Đầu vào', _wNum * 3),
                    grpHeader('Đầu ra', _wNum * 3),
                    grpHeader('Đơn giá', _wNum * 2),
                    const SizedBox(width: _wNum),
                  ],
                ),
                // Column header row
                _PinnedRow(
                  scroll: _scroll,
                  color: colors.background,
                  border: Border(
                    bottom: BorderSide(color: colors.borderDefault),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  product: Text('Sản phẩm', style: headStyle),
                  cells: [
                    for (final label in const [
                      'Tồn đầu',
                      'Nhập',
                      'CK NCC',
                      'Xuất bán',
                      'Hao hụt',
                      'Tồn cuối',
                      'Liên hoàn',
                      'Cuối kỳ',
                      'Điều chỉnh',
                    ])
                      SizedBox(
                        width: _wNum,
                        child: Text(
                          label,
                          textAlign: TextAlign.right,
                          style: headStyle,
                        ),
                      ),
                  ],
                ),
                // Data rows
                for (final l in lines)
                  _PinnedRow(
                    scroll: _scroll,
                    color: colors.surface,
                    border: Border(
                      bottom: BorderSide(color: colors.borderDefault),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 8), // t7.css:1421
                    product: Column(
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
                          l.uom,
                          style: VTypography.caption.copyWith(
                            fontSize: 12,
                            height: 1.55,
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    cells: [
                      qmCell(l.openingQty, l.openingValue),
                      qmCell(l.inboundQty, l.inboundValue),
                      moneyCell(moneyWithSpace(l.rebateValue)),
                      qmCell(l.saleQty, l.saleValueRecorded + l.cogsTrueUp),
                      qmCell(l.lossQty, l.lossValueRecorded + l.lossTrueUp),
                      qmCell(l.closingQty, l.closingValueAfter),
                      moneyCell(moneyWithSpace(l.movingAvgEnd.round())),
                      moneyCell(
                        l.periodicAvg != null
                            ? moneyWithSpace(l.periodicAvg!.round())
                            : '—',
                      ),
                      moneyCell(signedMoney(l.lineAdjust)),
                    ],
                  ),
                // Total row
                _PinnedRow(
                  scroll: _scroll,
                  color: colors.surface,
                  border: Border(
                    top: BorderSide(color: colors.textPrimary, width: 2), // t7.css:1423
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  product: Text(
                    'Tổng',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 1.55,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  cells: [
                    moneyCell(moneyWithSpace(totOpen), bold: true),
                    moneyCell(moneyWithSpace(totIn), bold: true),
                    moneyCell(moneyWithSpace(totRebate), bold: true),
                    moneyCell(moneyWithSpace(run.totals.cogsValue), bold: true),
                    moneyCell(moneyWithSpace(totLoss), bold: true),
                    moneyCell(
                      moneyWithSpace(run.totals.closingValue),
                      bold: true,
                    ),
                    moneyCell('—', bold: true),
                    moneyCell('—', bold: true),
                    moneyCell(signedMoney(totAdj), bold: true),
                  ],
                ),
              ],
            ),
          ),
        ),
        // Balance check footer
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: colors.borderDefault)),
          ),
          child: Row(
            children: [
              VBadge(
                label: balanceOk
                    ? 'Kiểm cân bằng: Khớp'
                    : 'Kiểm cân bằng: Lệch ${signedMoney(diff)}',
                tone: balanceOk
                    ? VComponentTone.success
                    : VComponentTone.warning,
              ),
              const SizedBox(width: 10), // t7.css:1415
              Expanded(
                child: Text(
                  'Tồn đầu + Nhập \u2212 Chiết khấu NCC = Giá vốn xuất + Hao hụt + Tồn cuối',
                  style: VTypography.caption.copyWith(
                    fontSize: 12, // t7.css:1415
                    height: 1.55,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Một hàng của bảng: ô sản phẩm vẽ đè lên các ô số và dời theo vị trí cuộn
/// nên luôn nằm ở mép trái.
class _PinnedRow extends StatelessWidget {
  const _PinnedRow({
    required this.scroll,
    required this.color,
    required this.padding,
    required this.product,
    required this.cells,
    this.border,
  });

  final ScrollController scroll;
  final Color color;
  final EdgeInsets padding;
  final Widget product;
  final List<Widget> cells;
  final Border? border;

  @override
  Widget build(BuildContext context) {
    final divider = context.vColors.borderDefault;

    Widget pinned(Widget Function(bool scrolled) builder) {
      return AnimatedBuilder(
        animation: scroll,
        builder: (context, _) {
          final dx = scroll.hasClients && scroll.offset > 0 ? scroll.offset : 0.0;
          return Transform.translate(
            offset: Offset(dx, 0),
            child: builder(dx > 0),
          );
        },
      );
    }

    return Container(
      decoration: BoxDecoration(color: color, border: border),
      child: Stack(
        children: [
          Padding(
            padding: padding.copyWith(left: _padX + _wProd, right: _padX),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: cells,
            ),
          ),
          // Nền cao hết hàng để số trôi qua không lộ ra dưới tên.
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            width: _padX + _wProd,
            child: pinned(
              (scrolled) => DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  border: scrolled
                      ? Border(right: BorderSide(color: divider))
                      : null,
                ),
              ),
            ),
          ),
          pinned(
            (_) => Padding(
              padding: padding.copyWith(left: _padX),
              child: SizedBox(width: _wProd, child: product),
            ),
          ),
        ],
      ),
    );
  }
}
