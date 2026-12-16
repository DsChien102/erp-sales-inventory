import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_list_view.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_rules.dart';
import 'package:flutter/material.dart';

/// Một dòng phiên kiểm kê trên Sổ phiên iPhone (Q8 — `.t7stm-list li`, `t7.css:1870-1888`).
class StocktakeSessionTile extends StatelessWidget {
  const StocktakeSessionTile({
    super.key,
    required this.row,
    required this.onTap,
  });

  final StocktakeListRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final date = stocktakeDateBlock(row.openedAt);
    final badge = stocktakeStatusBadge(row.status);
    final mobileRes = stocktakeMobileResult(row);

    final resultColor = switch (mobileRes.tone) {
      StocktakeResultTone.success => colors.success, // t7.css:1885
      StocktakeResultTone.secondary => colors.textSecondary, // t7.css:1886
      StocktakeResultTone.warning => colors.warning, // t7.css:1887
      StocktakeResultTone.muted => colors.textMuted, // t7.css:1888
    };

    return Semantics(
      button: true,
      child: InkWell(
        key: Key('stocktake_row_${row.id}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 14, 12), // t7.css:1870
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start, // t7.css:1870
            children: [
              Container(
                width: 44, // t7.css:1872
                padding: const EdgeInsets.symmetric(vertical: 6), // t7.css:1872
                decoration: BoxDecoration(
                  color: VColors.neutral150, // t7.css:1872
                  borderRadius: BorderRadius.circular(10), // t7.css:1872
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      date.day,
                      style: VTypography.monoNumeric.copyWith(
                        fontSize: 17,
                        height: 20 / 17, // t7.css:1873
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      date.month,
                      style: VTypography.caption.copyWith(
                        fontSize: 11,
                        height: 14 / 11, // t7.css:1874
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12), // t7.css:1870
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            row.scopeLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VTypography.bodyDefault.copyWith(
                              fontSize: 15,
                              height: 20 / 15, // t7.css:1877
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8), // t7.css:1876
                        VBadge(label: badge.$1, tone: badge.$2),
                      ],
                    ),
                    const SizedBox(height: 2), // t7.css:1875
                    Text.rich(
                      TextSpan(
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 18 / 13, // t7.css:1879
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                        children: [
                          TextSpan(
                            text: row.code,
                            style: VTypography.monoNumeric.copyWith(
                              fontSize: 13,
                              height: 18 / 13,
                              fontWeight: FontWeight.w400,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              color: colors.textSecondary,
                            ),
                          ),
                          TextSpan(text: ' · ${row.counterName}'),
                        ],
                      ),
                    ),
                    if (row.status == StocktakeStatus.counting) ...[
                      const SizedBox(height: 6), // t7.css:1880
                      Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              label: 'Đã đếm',
                              value: '${row.countedCount}/${row.lineCount}',
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(3), // t7.css:1881
                                child: SizedBox(
                                  height: 6, // t7.css:1881
                                  child: ColoredBox(
                                    color: VColors.neutral150, // t7.css:1881
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: FractionallySizedBox(
                                        widthFactor: stocktakeProgress(row),
                                        heightFactor: 1,
                                        child: ColoredBox(
                                          color: colors.primary, // t7.css:1882
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10), // t7.css:1880
                          Text(
                            '${row.countedCount}/${row.lineCount}',
                            style: VTypography.monoNumeric.copyWith(
                              fontSize: 13,
                              height: 18 / 13, // t7.css:1883
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              color: colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      const SizedBox(height: 2), // t7.css:1875
                      Text(
                        mobileRes.text,
                        style: VTypography.caption.copyWith(
                          fontSize: 12,
                          height: 16 / 12, // t7.css:1884
                          fontWeight: FontWeight.w600,
                          color: resultColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
