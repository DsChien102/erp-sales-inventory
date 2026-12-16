import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Nút ⋯ trên thanh AppBar iPhone chứa một thao tác phá huỷ (Q7c — `.t7bcm-more` / `.t7crm-more`, `t7.css:1931, 2131, 2184`).
class InventoryMoreMenu extends StatelessWidget {
  const InventoryMoreMenu({
    super.key,
    required this.label,
    required this.onSelected,
    this.tooltip,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onSelected;
  final String? tooltip;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final semanticLabel = tooltip ?? 'Thao tác khác: $label';
    return Padding(
      padding: const EdgeInsets.only(right: 4), // t7.css:1931, 2131
      child: MenuAnchor(
        menuChildren: [
          MenuItemButton(
            onPressed: enabled ? onSelected : null,
            child: Text(
              label,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                height: 20 / 14,
                fontWeight: FontWeight.w600,
                color: colors.danger,
              ),
            ),
          ),
        ],
        builder: (context, controller, child) {
          return Semantics(
            button: true,
            label: semanticLabel,
            child: SizedBox(
              width: 40, // t7.css:1931, 2131
              height: 40,
              child: IconButton(
                padding: EdgeInsets.zero,
                tooltip: semanticLabel,
                onPressed: enabled
                    ? () {
                        if (controller.isOpen) {
                          controller.close();
                        } else {
                          controller.open();
                        }
                      }
                    : null,
                icon: VIcon(
                  icon: VIcons.moreVert,
                  size: 22, // t7.css:1931, 2131
                  color: colors.textPrimary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
