// Sheet "Lọc theo tồn kho" (T2-F1, `app/list.js` stockSheet).
import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../logic/product_list_filter.dart';

/// Trả về lựa chọn (`all` = không lọc tồn) hoặc null khi đóng.
Future<ProductListFilter?> showProductStockFilterSheet(
  BuildContext context, {
  required ProductListFilter current,
  int? inStockCount,
  int? outOfStockCount,
}) {
  final selected = current == ProductListFilter.inStock || current == ProductListFilter.outOfStock
      ? current
      : ProductListFilter.all;
  return showVAdaptiveSheet<ProductListFilter>(
    context: context,
    title: 'Lọc theo tồn kho',
    child: Builder(
      builder: (sheetContext) {
        final colors = sheetContext.vColors;
        Widget option(ProductListFilter value, int? count, {double height = 52}) {
          final on = value == selected;
          return InkWell(
            key: ValueKey('stock_option_${value.name}'),
            onTap: () => Navigator.of(sheetContext).pop(value),
            child: Semantics(
              button: true,
              selected: on,
              child: Container(
                constraints: BoxConstraints(minHeight: height),
                padding: const EdgeInsets.symmetric(horizontal: VSpacing.space5),
                child: Row(
                  children: [
                    Text(
                      value.label,
                      style: VTypography.bodyDefault.copyWith(
                        fontWeight: FontWeight.w600,
                        color: on ? colors.textBrand : colors.textPrimary,
                      ),
                    ),
                    if (count != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        '$count',
                        style: VTypography.caption.copyWith(color: colors.textMuted),
                      ),
                    ],
                    const Spacer(),
                    if (on) VIcon(icon: VIcons.check, size: 20, color: colors.primary),
                  ],
                ),
              ),
            ),
          );
        }

        final divider = Divider(height: 1, thickness: 1, color: colors.borderDefault);
        // t2.css:1568-1570: đệm 4 / 8, dòng 52 tính cả viền trên.
        return Padding(
          padding: const EdgeInsets.only(top: VSpacing.space1, bottom: VSpacing.space2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              option(ProductListFilter.all, null),
              divider,
              option(ProductListFilter.inStock, inStockCount, height: 51),
              divider,
              option(ProductListFilter.outOfStock, outOfStockCount, height: 51),
            ],
          ),
        );
      },
    ),
  );
}
