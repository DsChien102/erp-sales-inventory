import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Chip chọn lý do dùng chung cho Tạo phiên (F6) và Đếm lại web (F7) (`.t7sc-chip`, `t7.css:1323-1325`).
class StocktakeChip extends StatefulWidget {
  const StocktakeChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<StocktakeChip> createState() => _StocktakeChipState();
}

class _StocktakeChipState extends State<StocktakeChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final borderColor = widget.selected || _hovered
        ? colors.borderBrand
        : colors.borderDefault; // t7.css:1323-1325
    final textColor = widget.selected
        ? colors.textBrand
        : _hovered
        ? colors.textPrimary
        : colors.textSecondary; // t7.css:1323-1325

    return Semantics(
      selected: widget.selected,
      button: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(999), // t7.css:1323
          child: Container(
            height: 28, // t7.css:1323
            padding: const EdgeInsets.symmetric(horizontal: 12), // t7.css:1323
            decoration: BoxDecoration(
              color: widget.selected
                  ? colors.surfaceBrand
                  : Colors.transparent, // t7.css:1325
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                widget.label,
                style: VTypography.caption.copyWith(
                  fontSize: 12,
                  height: 16 / 12, // t7.css:1323
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
