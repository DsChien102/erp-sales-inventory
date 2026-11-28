import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Khối danh sách trắng viền `borderStrong`, bo `card`, gạch ngăn lùi đầu `dividerIndent` (`.mp-group`).
class PartnerListGroup extends StatelessWidget {
  const PartnerListGroup({
    super.key,
    required this.children,
    this.dividerIndent = 60,
  });

  final List<Widget> children;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderStrong),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(VRadius.card),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: dividerIndent,
                  color: colors.borderDefault,
                ),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// Một dòng trong [PartnerListGroup] (`.mp-row`).
class PartnerListRow extends StatelessWidget {
  const PartnerListRow({
    super.key,
    required this.leading,
    required this.content,
    this.trailing,
    required this.onTap,
    this.semanticLabel,
    this.selected = false,
    this.muted = false,
  });

  final Widget leading;
  final Widget content;
  final Widget? trailing;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final bool selected;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Material(
        color: selected ? colors.surfaceBrand : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: VSpacing.space3, // list-mobile.css:36
              vertical: 10, // list-mobile.css:36
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2), // list-mobile.css:39
                  child: leading,
                ),
                const SizedBox(width: VSpacing.space3),
                Expanded(child: content),
                if (trailing != null) ...[
                  const SizedBox(width: VSpacing.space2),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
