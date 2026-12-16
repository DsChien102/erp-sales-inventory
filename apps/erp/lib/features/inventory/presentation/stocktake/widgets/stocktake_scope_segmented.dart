import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:flutter/material.dart';

/// Phân đoạn chọn phạm vi iPhone (Q15 — `.t7stc-seg`, `t7.css:1897-1899`).
class StocktakeScopeSegmented extends StatelessWidget {
  const StocktakeScopeSegmented({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final StocktakeScopeKind selected;
  final ValueChanged<StocktakeScopeKind> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    const items = [
      (kind: StocktakeScopeKind.all, label: 'Toàn kho'),
      (kind: StocktakeScopeKind.product, label: 'Sản phẩm'),
      (kind: StocktakeScopeKind.lot, label: 'Lô'),
    ];

    return Container(
      padding: const EdgeInsets.all(2), // t7.css:1897
      decoration: BoxDecoration(
        color: VColors.neutral150, // t7.css:1897
        borderRadius: BorderRadius.circular(10), // t7.css:1897
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: _SegmentButton(
                label: item.label,
                isSelected: item.kind == selected,
                colors: colors,
                onTap: () => onSelected(item.kind),
              ),
            ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.isSelected,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VColorScheme colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8), // t7.css:1898
          child: Container(
            height: 36, // t7.css:1898
            decoration: isSelected
                ? BoxDecoration(
                    color: colors.surface, // t7.css:1899
                    borderRadius: BorderRadius.circular(8), // t7.css:1898
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A0E1116), // tokens.css:154 --c45-v2-shadow-1
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  )
                : null,
            alignment: Alignment.center,
            child: Text(
              label,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                height: 20 / 14, // t7.css:1898
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? colors.textPrimary // t7.css:1899
                    : colors.textSecondary, // t7.css:1898
              ),
            ),
          ),
        ),
      ),
    );
  }
}
