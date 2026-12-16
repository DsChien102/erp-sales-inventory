// Chép kiểu từ apps/erp/lib/features/catalog/presentation/widgets/price/product_segmented_choice.dart (SCOPE 3.1, T4-F2 Q10).
import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

enum PricingSegmentStyle { narrow, wide }

/// Nút phân đoạn hai kiểu cho PR-02 Bộ lọc giá riêng (← `.t4mf-seg` iPhone, `.t4wf-seg` web).
class PricingSegmentedChoice<T> extends StatelessWidget {
  const PricingSegmentedChoice({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.style,
    this.semanticLabel,
    this.optionKeyBuilder,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final PricingSegmentStyle style;
  final String? semanticLabel;
  final Key Function(T value)? optionKeyBuilder;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isWide = style == PricingSegmentStyle.wide;

    final child = isWide
        ? Wrap(
            spacing: 2, // t4.css:527
            runSpacing: 2,
            children: [
              for (final option in options)
                _PricingSegmentItem(
                  key: optionKeyBuilder?.call(option.$1),
                  label: option.$2,
                  selected: option.$1 == selected,
                  wide: true,
                  onTap: () => onChanged(option.$1),
                ),
            ],
          )
        : Row(
            children: [
              for (var i = 0; i < options.length; i++) ...[
                if (i > 0) const SizedBox(width: 2), // t4.css:871
                Expanded(
                  child: _PricingSegmentItem(
                    key: optionKeyBuilder?.call(options[i].$1),
                    label: options[i].$2,
                    selected: options[i].$1 == selected,
                    wide: false,
                    onTap: () => onChanged(options[i].$1),
                  ),
                ),
              ],
            ],
          );

    return Semantics(
      container: true,
      label: semanticLabel,
      child: Container(
        padding: const EdgeInsets.all(3), // t4.css:527, 871
        decoration: BoxDecoration(
          color: isWide ? VColors.neutral50 : VColors.neutral150,
          border: isWide ? Border.all(color: colors.borderStrong) : null,
          borderRadius: BorderRadius.circular(
            isWide ? VRadius.input : 10, // t4.css:527, 871
          ),
        ),
        child: child,
      ),
    );
  }
}

class _PricingSegmentItem extends StatefulWidget {
  const _PricingSegmentItem({
    super.key,
    required this.label,
    required this.selected,
    required this.wide,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool wide;
  final VoidCallback onTap;

  @override
  State<_PricingSegmentItem> createState() => _PricingSegmentItemState();
}

class _PricingSegmentItemState extends State<_PricingSegmentItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final radius = BorderRadius.circular(
      widget.wide ? 6 : VRadius.input, // t4.css:528, 873
    );
    final shadow = widget.selected
        ? [
            BoxShadow(
              offset: const Offset(0, 1),
              blurRadius: widget.wide ? 2 : 3, // t4.css:530, 874
              color: VColors.neutral900.withValues(
                alpha: widget.wide ? 0.08 : 0.12, // t4.css:530, 874
              ),
            ),
          ]
        : null;

    final textColor = widget.selected
        ? colors.textBrand
        : (widget.wide && _hovered ? colors.textPrimary : colors.textSecondary);

    final text = Text(
      widget.label,
      textAlign: TextAlign.center,
      maxLines: widget.wide ? 1 : 2, // Q10: narrow 2 dòng chống tràn 320x2.0
      softWrap: !widget.wide,
      overflow: TextOverflow.ellipsis,
      style: VTypography.bodySmall.copyWith(
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
    );

    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: widget.selected,
      label: widget.label,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          onHover: widget.wide ? (v) => setState(() => _hovered = v) : null,
          borderRadius: radius,
          child: Container(
            constraints: BoxConstraints(
              minHeight: widget.wide ? 30 : 36, // t4.css:528, 873
            ),
            alignment: widget.wide ? null : Alignment.center,
            padding: EdgeInsets.symmetric(
              horizontal: widget.wide ? 10 : 4, // t4.css:528, 873
            ),
            decoration: BoxDecoration(
              color: widget.selected ? colors.surface : Colors.transparent,
              borderRadius: radius,
              border: widget.selected && widget.wide
                  ? Border.all(color: colors.borderDefault) // t4.css:530
                  : null,
              boxShadow: shadow,
            ),
            child: widget.wide
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [text],
                  )
                : text,
          ),
        ),
      ),
    );
  }
}
