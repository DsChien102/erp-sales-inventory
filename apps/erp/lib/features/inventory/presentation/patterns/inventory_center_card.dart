import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_icon_box.dart';
import 'package:flutter/material.dart';

/// Khối giữa thẻ web (Q7d — `.t7sd-center`, `t7.css:684-686`).
class InventoryCenterCard extends StatelessWidget {
  const InventoryCenterCard({
    super.key,
    required this.icon,
    this.tone = InventoryIconTone.brand,
    required this.title,
    this.description,
    this.action,
  });

  final VIcons icon;
  final InventoryIconTone tone;
  final String title;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40), // t7.css:684
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InventoryIconBox(icon: icon, tone: tone),
          const SizedBox(height: 6), // t7.css:684
          Text(
            title,
            textAlign: TextAlign.center,
            style: VTypography.bodyDefault.copyWith(
              fontSize: 16, // t7.css:685
              height: 24 / 16,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          if (description != null && description!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(bottom: 10), // t7.css:686
              child: Text(
                description!,
                textAlign: TextAlign.center,
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 14, // t7.css:686
                  height: 20 / 14,
                  fontWeight: FontWeight.w400,
                  color: colors.textSecondary,
                ),
              ),
            ),
          ] else if (action != null) ...[
            const SizedBox(height: 10),
          ],
          ?action,
        ],
      ),
    );
  }
}
