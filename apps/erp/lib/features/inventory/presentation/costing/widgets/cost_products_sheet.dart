import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/logic/costing/cost_run_view.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_canvas_sheet.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_compact_segmented.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_inset_group.dart';
import 'package:flutter/material.dart';

/// Sheet "Theo sản phẩm" nền canvas iPhone (Q9e — `.t7psm`, `t7.css:2213-2232`).
Future<void> showCostProductsSheet(
  BuildContext context, {
  required List<CostRunLineView> lines,
}) {
  final adj = adjustedLines(lines);
  final filter = ValueNotifier<bool>(true); // true = Có điều chỉnh

  return showInventoryCanvasSheet<void>(
    context,
    title: 'Theo sản phẩm',
    subtitle: '${lines.length} sản phẩm',
    child: ValueListenableBuilder<bool>(
      valueListenable: filter,
      builder: (sheetCtx, onlyAdj, _) {
        final colors = sheetCtx.vColors;
        final shown = onlyAdj ? adj : lines;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), // t7.css:2229
              child: InventoryCompactSegmented<bool>(
                items: [
                  (true, 'Có điều chỉnh', adj.length),
                  (false, 'Tất cả', lines.length),
                ],
                selected: onlyAdj,
                onChanged: (v) => filter.value = v,
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), // t7.css:2219
                child: InventoryInsetGroup(
                  rows: [
                    for (final l in shown)
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 56), // t7.css:2221
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      l.name,
                                      style: VTypography.bodyDefault.copyWith(
                                        fontSize: 15, // t7.css:2224
                                        height: 20 / 15,
                                        fontWeight: FontWeight.w600,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      l.changed ? oldToNew(l) : keepOld(l),
                                      style: VTypography.monoNumeric.copyWith(
                                        fontSize: 12, // t7.css:2225
                                        height: 18 / 12,
                                        fontWeight: FontWeight.w400,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              if (l.lineAdjust != 0)
                                Text(
                                  signedMoney(l.lineAdjust),
                                  style: VTypography.monoNumeric.copyWith(
                                    fontSize: 15, // t7.css:2226
                                    height: 1.55,
                                    fontWeight: FontWeight.w700,
                                    color: l.lineAdjust < 0
                                        ? colors.warning // t7.css:2228
                                        : colors.textPrimary,
                                  ),
                                )
                              else
                                Text(
                                  'Không đổi',
                                  style: VTypography.bodySmall.copyWith(
                                    fontSize: 13, // t7.css:2227
                                    height: 1.55,
                                    fontWeight: FontWeight.w400,
                                    color: colors.textMuted,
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
          ],
        );
      },
    ),
  );
}
