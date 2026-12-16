import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Ô chọn dạng radio trong thẻ 720 web (Q14 — `.t7rn-opt`, `t7.css:1198-1207`).
class InventoryChoiceTile extends StatefulWidget {
  const InventoryChoiceTile({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.selected,
    required this.onTap,
    this.invalid = false,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool selected;
  final VoidCallback onTap;
  final bool invalid;

  @override
  State<InventoryChoiceTile> createState() => _InventoryChoiceTileState();
}

class _InventoryChoiceTileState extends State<InventoryChoiceTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final borderColor = widget.selected
        ? colors.primary
        : widget.invalid
        ? colors.danger
        : _hovered
        ? colors.borderBrand
        : colors.borderDefault; // t7.css:1198-1201

    return Semantics(
      button: true,
      selected: widget.selected,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(10), // t7.css:1198
          child: Container(
            padding: const EdgeInsets.all(12), // t7.css:1198
            decoration: BoxDecoration(
              color: widget.selected ? colors.surfaceBrand : colors.surface, // t7.css:1200
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center, // t7.css:1198
              children: [
                Container(
                  width: 18, // t7.css:1202
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: widget.selected
                          ? colors.primary
                          : colors.borderInput,
                      width: widget.selected ? 5 : 1.5, // t7.css:1202-1203
                    ),
                  ),
                ),
                const SizedBox(width: 10), // t7.css:1198
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.title,
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 20 / 13, // t7.css:1205
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      if (widget.subtitle != null &&
                          widget.subtitle!.isNotEmpty)
                        Text(
                          widget.subtitle!,
                          style: VTypography.caption.copyWith(
                            fontSize: 12,
                            height: 18 / 12, // t7.css:1206
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (widget.trailing != null) ...[
                  const SizedBox(width: 10), // t7.css:1198
                  widget.trailing!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
