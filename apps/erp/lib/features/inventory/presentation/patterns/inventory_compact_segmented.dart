import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Phân đoạn gọn trên iPhone (Q7b — `.t7bcm-seg` `t7.css:1941-1944`, `.t7rcv-rs` `t7.css:1973-1975`, `.t7gv-seg` `t7.css:2069-2072`).
class InventoryCompactSegmented<T> extends StatelessWidget {
  const InventoryCompactSegmented({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.semanticsLabel,
  });

  final List<(T, String, int?)> items;
  final T selected;
  final ValueChanged<T> onChanged;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Semantics(
      label: semanticsLabel,
      child: Container(
        padding: const EdgeInsets.all(2), // t7.css:1941, 1973, 2069
        decoration: BoxDecoration(
          color: VColors.neutral150, // t7.css:1941, 1973, 2069
          borderRadius: BorderRadius.circular(9), // t7.css:1941, 1973, 2069
        ),
        child: Row(
          children: [
            for (final (value, label, count) in items)
              Expanded(
                child: _SegmentItem(
                  label: label,
                  count: count,
                  isSelected: value == selected,
                  colors: colors,
                  onTap: () => onChanged(value),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SegmentItem extends StatelessWidget {
  const _SegmentItem({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final int? count;
  final bool isSelected;
  final VColorScheme colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: isSelected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(7), // t7.css:1942, 2070
        child: Container(
          height: 32, // t7.css:1942, 1974, 2070
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? colors.surface : Colors.transparent, // t7.css:1943, 2071
            borderRadius: BorderRadius.circular(7), // t7.css:1942, 2070
            boxShadow: isSelected
                ? const [
                    BoxShadow(
                      color: Color(0x0A0E1116), // --c45-v2-shadow-1
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 18 / 13, // t7.css:1942
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? colors.textPrimary
                        : colors.textSecondary,
                  ),
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: 2), // t7.css:1944, 2072
                Text(
                  '$count',
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 18 / 13,
                    fontWeight: FontWeight.w700,
                    color: colors.textMuted, // t7.css:1944, 2072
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
