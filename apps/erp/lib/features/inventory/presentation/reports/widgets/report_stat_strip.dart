import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Ô trong [ReportStatStrip].
class ReportStatCell {
  const ReportStatCell({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;
}

/// Dải số web báo cáo NXT (16) / Thẻ kho (18) — `.t7cr1-strip` (`t7.css:1382-1384, 1511, 1527`).
class ReportStatStrip extends StatelessWidget {
  const ReportStatStrip({
    super.key,
    required this.cells,
    this.valueSize = 16,
    this.margin = const EdgeInsets.fromLTRB(16, 0, 16, 12), // t7.css:1511, 1527
  });

  final List<ReportStatCell> cells;
  final double valueSize;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: colors.surface, // t7.css:1382
        border: Border.all(color: colors.borderDefault), // t7.css:1382
        borderRadius: BorderRadius.circular(12), // t7.css:1382
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < cells.length; i++) ...[
              if (i > 0)
                Container(
                  key: Key('report_stat_divider_$i'),
                  width: 1, // t7.css:1383
                  color: colors.borderDefault,
                ),
              Expanded(
                child: Padding(
                  key: Key('report_stat_cell_$i'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20, // t7.css:1383
                    vertical: 14, // t7.css:1383
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        cells[i].label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.caption.copyWith(
                          fontSize: 12, // t7.css:1384
                          height: 1.55,
                          fontWeight: FontWeight.w600, // t7.css:1384
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2), // t7.css:1383
                      Text(
                        cells[i].value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.monoNumeric.copyWith(
                          fontSize: valueSize, // t7.css:1511 (16) / 1527 (18)
                          height: 30 / valueSize, // t7.css:1384 line-height: 30px
                          fontWeight: FontWeight.w600, // t7.css:1384
                          color: cells[i].valueColor ?? colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
