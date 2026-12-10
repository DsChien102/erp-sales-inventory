import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

enum ProductSegmentStyle { web, iphone }

/// Nút phân đoạn "Cách tính" (← `.t2eb-seg` web, `.t2ek-seg` iPhone). Không dùng `VSegmentedControl`
/// (cao 44, chữ tối, không có kiểu viền web).
class ProductSegmentedChoice<T> extends StatelessWidget {
  const ProductSegmentedChoice({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.style,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final ProductSegmentStyle style;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final web = style == ProductSegmentStyle.web;
    final shadow = [
      BoxShadow(
        offset: const Offset(0, 1),
        blurRadius: 2,
        color: VColors.neutral900.withValues(alpha: .08), // t2.css:959, 1375
      ),
    ];
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: web ? VColors.neutral50 : VColors.neutral150,
          border: web ? Border.all(color: colors.borderStrong) : null,
          borderRadius: BorderRadius.circular(web ? 8 : 10), // t2.css:956, 1373
        ),
        child: Row(
          children: [
            for (var i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(width: 2),
              Expanded(
                child: _Segment(
                  label: options[i].$2,
                  selected: options[i].$1 == selected,
                  web: web,
                  shadow: shadow,
                  onTap: () => onChanged(options[i].$1),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.web,
    required this.shadow,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool web;
  final List<BoxShadow> shadow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final radius = BorderRadius.circular(web ? 6 : 8);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? colors.surface : Colors.transparent,
            borderRadius: radius,
            border: selected && web ? Border.all(color: colors.borderDefault) : null,
            boxShadow: selected ? shadow : null,
          ),
          child: VText(
            label,
            variant: VTextVariant.bodySmall,
            color: selected ? (web ? colors.textBrand : colors.textPrimary) : colors.textSecondary,
            textAlign: TextAlign.center,
            maxLines: web ? 1 : 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
