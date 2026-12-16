import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Sheet xem toàn bộ mặt hàng sẽ được đếm trên iPhone (Q16).
Future<void> showStocktakeScopeItemsSheet(
  BuildContext context, {
  required List<({String name, String lot})> items,
}) {
  return showVAdaptiveSheet<void>(
    context: context,
    title: '${items.length} mặt hàng sẽ được đếm',
    child: Padding(
      padding: const EdgeInsets.all(VSpacing.space4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 360),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: items.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: VSpacing.space1),
              itemBuilder: (context, index) {
                final item = items[index];
                final colors = context.vColors;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4), // t7.css:1913
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          item.name,
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13,
                            height: 18 / 13, // t7.css:1913
                            fontWeight: FontWeight.w400,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8), // t7.css:1913
                      Text(
                        item.lot,
                        style: VTypography.caption.copyWith(
                          fontSize: 12,
                          height: 16 / 12, // t7.css:1914
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: VSpacing.space4),
          VButton(
            label: 'Đóng',
            variant: VButtonVariant.secondary,
            fullWidth: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    ),
  );
}
