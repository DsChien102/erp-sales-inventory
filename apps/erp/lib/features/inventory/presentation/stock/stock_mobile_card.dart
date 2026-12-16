import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../data/stock/stock_models.dart';
import '../../logic/inventory_format.dart';
import '../../logic/stock/stock_list_rules.dart';
import '../../logic/stock/stock_list_view.dart';
import 'stock_meter_bar.dart';

/// Thẻ sản phẩm iPhone (Q15; stock.js:101-112, t7.css:1611-1630).
class StockMobileCard extends StatelessWidget {
  const StockMobileCard({
    super.key,
    required this.item,
    required this.filter,
    required this.onTap,
  });

  final StockOverviewItem item;
  final StockFilter filter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;
    final primary = primaryIndicator(
      item.indicators,
      filter: filter.indicator,
    );
    final showBadge = primary != null && primary.tone != null;
    final note = stockLotNote(item);
    final meter = stockMeterView(item);
    final isZero = item.available == 0;

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: vColors.borderDefault), // t7.css:1611
        borderRadius: BorderRadius.circular(12), // t7.css:1611
      ),
      child: Material(
        color: vColors.surface, // t7.css:1611
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), // t7.css:1611
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Hàng trên: tên + mã | số khả dụng + đvt
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.name,
                            style: VTypography.bodyDefault.copyWith(
                              fontSize: 15, // t7.css:1614
                              height: 20 / 15, // t7.css:1614
                              fontWeight: FontWeight.w600, // t7.css:1614
                              color: vColors.textPrimary,
                            ),
                          ),
                          Text(
                            item.code,
                            style: VTypography.bodySmall.copyWith(
                              fontSize: 13, // t7.css:1615 --sh-fs-sm
                              height: 18 / 13, // t7.css:1615
                              fontWeight: FontWeight.w400, // t7.css:1615
                              color: vColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12), // t7.css:1612
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formatQuantity(item.available.toDouble()),
                          style: TextStyle(
                            fontFamily: VTypography.monoFontFamily,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            fontSize: 20, // t7.css:1617
                            height: 24 / 20, // t7.css:1617
                            fontWeight: FontWeight.w700, // t7.css:1617
                            color: isZero ? vColors.danger : vColors.textPrimary, // t7.css:1619
                          ),
                        ),
                        const SizedBox(width: 4), // t7.css:1616
                        Text(
                          item.uom,
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13, // t7.css:1618 --sh-fs-sm
                            height: 18 / 13,
                            fontWeight: FontWeight.w400, // t7.css:1618
                            color: vColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 5), // thước có padding dọc 3 => tổng ~8 (t7.css:1611)
                StockMeterBar(view: meter, uom: item.uom),
                if (showBadge || note != null) ...[
                  const SizedBox(height: 8), // t7.css:1611
                  Container(
                    padding: const EdgeInsets.only(top: 8), // t7.css:1627
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: vColors.borderDefault), // t7.css:1627
                      ),
                    ),
                    child: Wrap(
                      spacing: 8, // t7.css:1627
                      runSpacing: 6, // t7.css:1627
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (showBadge) _SmallIndicatorBadge(indicator: primary),
                        if (note != null)
                          Text(
                            note.text,
                            style: VTypography.caption.copyWith(
                              fontSize: 12, // t7.css:1628 --sh-fs-xs
                              height: 16 / 12, // t7.css:1628
                              fontWeight: FontWeight.w600, // t7.css:1628
                              color: note.tone == StockLotNoteTone.danger
                                  ? vColors.danger // t7.css:1629
                                  : vColors.warning, // t7.css:1630
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SmallIndicatorBadge extends StatelessWidget {
  const _SmallIndicatorBadge({required this.indicator});

  final StockIndicator indicator;

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;
    final isDanger = indicator.tone == VComponentTone.danger;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), // Q15
      decoration: BoxDecoration(
        color: isDanger ? vColors.dangerBg : vColors.warningBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        indicator.label,
        style: VTypography.caption.copyWith(
          fontSize: 12, // Q15
          height: 18 / 12,
          fontWeight: FontWeight.w600,
          color: isDanger ? vColors.danger : vColors.warning,
        ),
      ),
    );
  }
}
