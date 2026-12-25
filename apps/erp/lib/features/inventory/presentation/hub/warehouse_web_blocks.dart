import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Thẻ trắng viền 1 bo 12 cắt góc dùng chung cho các tab web Kho (`.t7hw-card`, `t7.css:543`).
class WarehouseWebCard extends StatelessWidget {
  const WarehouseWebCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;
    return Container(
      decoration: BoxDecoration(
        color: vColors.surface,
        borderRadius: BorderRadius.circular(12), // t7.css:543
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: vColors.borderDefault),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

/// Khối "Không có kết quả phù hợp" trong thẻ bảng web (`.t7sw-none`, `t7.css:630-632`).
class WarehouseNoResult extends StatelessWidget {
  const WarehouseNoResult({
    super.key,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onReset,
  });

  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 48,
      ), // t7.css:630
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: vColors.borderDefault), // t7.css:630
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: VTypography.bodyDefault.copyWith(
              fontSize: 16, // t7.css:631
              height: 24 / 16, // t7.css:631
              fontWeight: FontWeight.w700, // t7.css:631
              color: vColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4), // t7.css:630
          Padding(
            padding: const EdgeInsets.only(bottom: 12), // t7.css:632
            child: description.isEmpty
                ? const SizedBox.shrink()
                : Text(
                    description,
                    textAlign: TextAlign.center,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 14, // t7.css:632 --sh-fs-md
                      height: 20 / 14,
                      fontWeight: FontWeight.w400, // t7.css:632
                      color: vColors.textSecondary,
                    ),
                  ),
          ),
          if (actionLabel != null && onReset != null)
            VButton(
              label: actionLabel!,
              variant: VButtonVariant.secondary,
              onPressed: onReset,
            ),
        ],
      ),
    );
  }
}

/// Thẻ trạng thái rỗng / lỗi khởi đầu trên tab web (`.t7hw1-start`, `t7.css:573-575`).
class WarehouseStartCard extends StatelessWidget {
  const WarehouseStartCard({
    super.key,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.actionVariant,
    required this.onAction,
    this.actionIcon,
  });

  final VIcons icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String description;
  final String actionLabel;
  final VButtonVariant actionVariant;
  final VoidCallback onAction;
  final VIcons? actionIcon;

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;
    final card = WarehouseWebCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 20,
        ), // t7.css:573
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36, // t7.css:546
              height: 36, // t7.css:546
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(8), // t7.css:546
              ),
              child: VIcon(icon: icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 12), // t7.css:573
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 16, // t7.css:574
                      height: 24 / 16, // t7.css:574
                      fontWeight: FontWeight.w600, // t7.css:574
                      color: vColors.textPrimary,
                    ),
                  ),
                  if (description.isEmpty)
                    const SizedBox(height: 12)
                  else
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 4,
                        bottom: 12,
                      ), // t7.css:575
                      child: Text(
                        description,
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 14, // t7.css:575 --sh-fs-md
                          height: 20 / 14, // t7.css:575
                          fontWeight: FontWeight.w400, // t7.css:575
                          color: vColors.textSecondary,
                        ),
                      ),
                    ),
                  VButton(
                    label: actionLabel,
                    leading: actionIcon,
                    variant: actionVariant,
                    onPressed: onAction,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return SingleChildScrollView(child: card);
  }
}
