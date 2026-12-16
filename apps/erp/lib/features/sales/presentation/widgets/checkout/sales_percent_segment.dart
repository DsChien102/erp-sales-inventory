import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Thanh phân đoạn tỷ lệ thanh toán "0% | 50% | 100%" (← `.t5co-seg`).
class SalesPercentSegment extends StatelessWidget {
  const SalesPercentSegment({
    super.key,
    required this.selectedIndex,
    required this.lowDisabled,
    this.onSelect,
    this.height = 32,
  });

  final int selectedIndex;
  final bool lowDisabled;
  final ValueChanged<int>? onSelect;
  final double height;

  static const _items = [
    (percent: 0, label: '0%'),
    (percent: 50, label: '50%'),
    (percent: 100, label: '100%'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Semantics(
      label: 'Tỷ lệ thanh toán',
      child: Container(
        padding: const EdgeInsets.all(2), // t5.css:1776
        decoration: BoxDecoration(
          color: colors.borderDefault, // t5.css:1791
          borderRadius: BorderRadius.circular(9), // t5.css:1776
        ),
        child: Row(
          children: [
            for (var i = 0; i < _items.length; i++) ...[
              if (i > 0) const SizedBox(width: 2), // t5.css:1776
              Expanded(
                child: _PercentSegmentItem(
                  key: Key('btn_sg05_percent_${_items[i].percent}'),
                  label: _items[i].label,
                  selected: i == selectedIndex,
                  disabled: lowDisabled && i < 2,
                  height: height,
                  onTap: (lowDisabled && i < 2) || onSelect == null
                      ? null
                      : () => onSelect!(_items[i].percent),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PercentSegmentItem extends StatelessWidget {
  const _PercentSegmentItem({
    super.key,
    required this.label,
    required this.selected,
    required this.disabled,
    required this.height,
    this.onTap,
  });

  final String label;
  final bool selected;
  final bool disabled;
  final double height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final fg = disabled
        ? colors.textMuted
        : (selected ? colors.textPrimary : colors.textSecondary);
    return Semantics(
      button: true,
      selected: selected,
      enabled: !disabled && onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Opacity(
          opacity: disabled ? 0.6 : 1.0, // t5.css:1779
          child: Container(
            height: height, // t5.css:1777
            alignment: Alignment.center,
            decoration: selected
                ? BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(7), // t5.css:1777
                    boxShadow: [
                      BoxShadow(
                        color: VColors.neutral900.withValues(alpha: 0.12), // t5.css:1778
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                      BoxShadow(
                        color: VColors.neutral900.withValues(alpha: 0.04), // t5.css:1778
                        blurRadius: 1,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  )
                : null,
            child: Text(
              label,
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                color: fg,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
