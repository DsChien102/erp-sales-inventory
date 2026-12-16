import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Thanh viên chuyển mục trên iPhone (Q7a, D4 — `.t7msw`, `t7.css:2739-2743`).
class WarehouseMobileSwitch extends StatelessWidget {
  const WarehouseMobileSwitch({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
    this.joined = false,
  });

  final List<String> items;
  final int selected;
  final ValueChanged<int> onSelected;

  /// `true` khi kề dải trắng bên dưới (không phải `.t7-scroll`): đệm dưới 2, không vạch (`t7.css:2739, 2743`).
  final bool joined;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface, // t7.css:2739
        border: joined
            ? null
            : Border(bottom: BorderSide(color: colors.borderDefault)), // t7.css:2743
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.fromLTRB(16, 10, 16, joined ? 2 : 12), // t7.css:2739, 2743
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(width: 8), // t7.css:2739
              _SwitchPill(
                key: Key('warehouse_switch_$i'),
                label: items[i],
                isSelected: i == selected,
                onTap: () => onSelected(i),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SwitchPill extends StatelessWidget {
  const _SwitchPill({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16), // t7.css:2741
        child: Container(
          height: 32, // t7.css:2741
          padding: const EdgeInsets.symmetric(horizontal: 14), // t7.css:2741
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? colors.textPrimary : colors.surface, // t7.css:2741-2742
            borderRadius: BorderRadius.circular(16), // t7.css:2741
            border: isSelected
                ? Border.all(color: Colors.transparent) // t7.css:2742
                : Border.all(color: colors.borderDefault), // t7.css:2741
          ),
          child: Text(
            label,
            maxLines: 1,
            style: VTypography.bodySmall.copyWith(
              fontSize: 13, // t7.css:2741 (--sh-fs-sm)
              height: 1.55,
              fontWeight: FontWeight.w600, // t7.css:2741
              color: isSelected ? colors.surface : colors.textSecondary, // t7.css:2741-2742
            ),
          ),
        ),
      ),
    );
  }
}
