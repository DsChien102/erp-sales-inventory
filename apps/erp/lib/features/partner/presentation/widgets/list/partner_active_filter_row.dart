import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Hàng "N kết quả phù hợp" + chip đang áp (×) + "Xóa lọc" ở web (`.wp-active`).
class PartnerActiveFilterRow extends StatelessWidget {
  const PartnerActiveFilterRow({
    super.key,
    required this.total,
    required this.chips,
    required this.hasQuery,
    required this.onRemove,
    required this.onClearAll,
  });

  final int total;
  final List<(String key, String label)> chips;
  final bool hasQuery;
  final ValueChanged<String> onRemove;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    if (chips.isEmpty && !hasQuery) return const SizedBox.shrink();

    return Wrap(
      spacing: VSpacing.space2,
      runSpacing: VSpacing.space2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: VSpacing.space2),
          child: Text(
            '$total kết quả phù hợp',
            style: VTypography.bodyDefault.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
        ),
        for (final (key, label) in chips)
          Container(
            height: 30, // list-web.css:86
            padding: const EdgeInsets.only(left: VSpacing.space3, right: 4),
            decoration: BoxDecoration(
              color: colors.surfaceBrand,
              border: Border.all(color: colors.borderBrand),
              borderRadius: BorderRadius.circular(VRadius.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textBrand,
                  ),
                ),
                const SizedBox(width: 2),
                Semantics(
                  button: true,
                  label: 'Bỏ lọc $label',
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => onRemove(key),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: Center(
                        child: VIcon(
                          icon: VIcons.close,
                          size: 14,
                          color: colors.textBrand,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (chips.isNotEmpty)
          TextButton(
            onPressed: onClearAll,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: VSpacing.space2, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: colors.textBrand,
            ),
            child: Text(
              'Xóa lọc',
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textBrand,
              ),
            ),
          ),
      ],
    );
  }
}
