import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_view.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_canvas_sheet.dart';
import 'package:flutter/material.dart';
import '../../patterns/inventory_meta_text.dart';

/// Sheet "Mặt hàng khớp" iPhone (Q15b — `mobileMatchedSheet`, `stocktake.js:288-298`, `t7.css:2013-2028`).
Future<void> showStocktakeMatchedSheet(
  BuildContext context,
  List<StocktakeLine> items,
) {
  return showInventoryCanvasSheet<void>(
    context,
    title: 'Mặt hàng khớp',
    subtitle: '${items.length} mặt hàng · Đếm được bằng số theo sổ',
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), // t7.css:2018
      child: _MatchedGroupList(items: items),
    ),
  );
}

class _MatchedGroupList extends StatelessWidget {
  const _MatchedGroupList({required this.items});

  final List<StocktakeLine> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12), // t7.css:2019
        border: Border.all(color: colors.borderDefault),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Material(
          color: colors.surface,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 16, // t7.css:2021
                    color: colors.borderDefault,
                  ),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56), // t7.css:2020
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ), // t7.css:2020
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                items[i].productName,
                                style: VTypography.bodyDefault.copyWith(
                                  fontSize: 15,
                                  height: 20 / 15, // t7.css:2023
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2), // t7.css:2022
                              Text(
                                joinMeta([stocktakeLotText(items[i]), items[i].productCode]),
                                style: VTypography.bodySmall.copyWith(
                                  fontSize: 13,
                                  height: 18 / 13, // t7.css:2024
                                  fontWeight: FontWeight.w400,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10), // t7.css:2020
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              formatStockQuantity(
                                items[i].bookQty ?? 0,
                                items[i].uom,
                              ),
                              style: VTypography.bodyDefault.copyWith(
                                fontSize: 15,
                                height: 20 / 15, // t7.css:2026
                                fontWeight: FontWeight.w700,
                                fontFamily: VTypography.monoFontFamily,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2), // t7.css:2025
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                VIcon(
                                  icon: VIcons.check,
                                  size: 14, // t7.css:2028
                                  color: colors.success,
                                ),
                                const SizedBox(width: 2), // t7.css:2027
                                Text(
                                  'Khớp',
                                  style: VTypography.caption.copyWith(
                                    fontSize: 12,
                                    height: 16 / 12, // t7.css:2027
                                    fontWeight: FontWeight.w600,
                                    color: colors.success,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
