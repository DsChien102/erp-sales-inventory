import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

enum SalesPillSegmentStyle { ios, outlined }

final class SalesPillSegmentItem {
  const SalesPillSegmentItem(this.label, {this.icon});

  final String label;
  final VIcons? icon;
}

/// Thanh phân đoạn dùng chung cho SG-04 (Cá nhân | Tổ chức) và SG-05
/// (Đơn giá | Giảm tiền | Giảm %):
/// - `ios`: `.t5qm-seg` / `.t5pa-seg` iPhone (rãnh `neutral100`, bo 9, đệm 2, ô cao 34)
/// - `outlined`: `.t5qc-seg` / `.t5pa-seg` web (viền `borderStrong`, nền `neutral150`, ô cao 32)
class SalesPillSegment extends StatelessWidget {
  const SalesPillSegment({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    this.style = SalesPillSegmentStyle.ios,
    this.expand = true,
  });

  final List<SalesPillSegmentItem> items;
  final int selectedIndex;
  final ValueChanged<int>? onChanged;
  final SalesPillSegmentStyle style;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isOutlined = style == SalesPillSegmentStyle.outlined;

    final decoration = isOutlined
        ? BoxDecoration(
            color: VColors.neutral150, // t5.css:1080 / 1099
            borderRadius: BorderRadius.circular(VRadius.input), // t5.css:1080
            border: Border.all(color: colors.borderStrong),
          )
        : BoxDecoration(
            color: VColors.neutral100, // t5.css:1703 / 1723
            borderRadius: BorderRadius.circular(9), // t5.css:1703
          );

    final padding = EdgeInsets.all(isOutlined ? 3 : 2); // t5.css:1080 / 1703
    final itemHeight = isOutlined ? 32.0 : 34.0; // t5.css:1081 / 1704
    final itemRadius = isOutlined ? 6.0 : 7.0; // t5.css:1081 / 1704

    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) children.add(const SizedBox(width: 2)); // t5.css:1080 / 1703
      final item = items[i];
      final selected = i == selectedIndex;

      final activeColor = isOutlined ? colors.textBrand : colors.textPrimary;
      final fgColor = selected ? activeColor : colors.textSecondary;
      final itemDecoration = selected
          ? BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(itemRadius),
              border: isOutlined ? Border.all(color: colors.borderDefault) : null,
              boxShadow: [
                BoxShadow(
                  color: VColors.neutral900
                      .withValues(alpha: isOutlined ? 0.08 : 0.12), // t5.css:1083 / 1705
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
                if (!isOutlined)
                  BoxShadow(
                    color: VColors.neutral900.withValues(alpha: 0.04),
                    blurRadius: 1,
                    offset: const Offset(0, 1),
                  ),
              ],
            )
          : BoxDecoration(
              borderRadius: BorderRadius.circular(itemRadius),
            );

      final pill = Semantics(
        button: true,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        enabled: onChanged != null,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(itemRadius),
          child: InkWell(
            borderRadius: BorderRadius.circular(itemRadius),
            onTap: onChanged == null ? null : () => onChanged!(i),
            child: Container(
              height: itemHeight,
              padding: EdgeInsets.symmetric(horizontal: isOutlined ? 14 : 8),
              decoration: itemDecoration,
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (item.icon != null) ...[
                    VIcon(
                      icon: item.icon!,
                      size: 16, // t5.css:1082
                      color: fgColor,
                    ),
                    const SizedBox(width: 6), // t5.css:1081
                  ],
                  Flexible(
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: (isOutlined
                              ? VTypography.bodyDefault
                              : VTypography.bodySmall)
                          .copyWith(
                        fontWeight: FontWeight.w600,
                        color: fgColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      children.add(expand ? Expanded(child: pill) : pill);
    }

    return Container(
      padding: padding,
      decoration: decoration,
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: children,
      ),
    );
  }
}
