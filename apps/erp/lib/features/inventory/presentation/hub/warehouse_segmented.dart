import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

class WarehouseSegment {
  const WarehouseSegment({required this.label, this.count});

  final String label;
  final int? count;
}

/// Nhóm nút viên lọc dùng chung web Kho (Q13, t7.css:1059-1064).
class WarehouseSegmented extends StatelessWidget {
  const WarehouseSegmented({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
    this.showCounts = true,
  });

  final List<WarehouseSegment> items;
  final int selected;
  final ValueChanged<int> onSelected;
  final bool showCounts;

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;

    return Container(
      padding: const EdgeInsets.all(3), // t7.css:1059
      decoration: BoxDecoration(
        color: vColors.background,
        border: Border.all(color: vColors.borderDefault),
        borderRadius: BorderRadius.circular(10), // t7.css:1059
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 2), // t7.css:1059
            _SegmentPill(
              item: items[i],
              isSelected: i == selected,
              showCount: showCounts && items[i].count != null,
              onTap: () => onSelected(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _SegmentPill extends StatefulWidget {
  const _SegmentPill({
    required this.item,
    required this.isSelected,
    required this.showCount,
    required this.onTap,
  });

  final WarehouseSegment item;
  final bool isSelected;
  final bool showCount;
  final VoidCallback onTap;

  @override
  State<_SegmentPill> createState() => _SegmentPillState();
}

class _SegmentPillState extends State<_SegmentPill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;
    final isSelected = widget.isSelected;
    final textColor = isSelected
        ? vColors.textPrimary
        : _hovered
            ? vColors.textPrimary
            : vColors.textSecondary;
    // t7.css:1530 `.t7k-seg .t7k-pill em` (đứng sau, đè :1062 / :1064):
    // số luôn text-secondary, kể cả viên đang chọn — khớp ảnh proto.
    final countColor = vColors.textSecondary;

    return Semantics(
      button: true,
      selected: isSelected,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Container(
            height: 32, // t7.css:1060
            padding: const EdgeInsets.symmetric(horizontal: 12), // t7.css:1060
            decoration: isSelected
                ? BoxDecoration(
                    color: vColors.surface,
                    borderRadius: BorderRadius.circular(7), // t7.css:1060
                    boxShadow: const [
                      BoxShadow(
                        offset: Offset(0, 1),
                        blurRadius: 2,
                        color: Color(0x1A0E1116), // t7.css:1063 rgb(14 17 22 / 10%)
                      ),
                    ],
                  )
                : BoxDecoration(
                    borderRadius: BorderRadius.circular(7),
                  ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.item.label,
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13, // t7.css:1060 --sh-fs-sm
                    height: 18 / 13,
                    fontWeight: FontWeight.w600, // t7.css:1060
                    color: textColor,
                  ),
                ),
                if (widget.showCount) ...[
                  const SizedBox(width: 12), // t7.css:1060 gap 6 + :1530 margin-left 6
                  Text(
                    '${widget.item.count}',
                    style: VTypography.caption.copyWith(
                      fontSize: 12, // t7.css:1062
                      height: 16 / 12,
                      fontWeight: FontWeight.w700, // t7.css:1062
                      color: countColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
