import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Nút "Bộ lọc" (`.mp-filter` thu gọn 44×40 ở iPhone; `.wp-btn` có chữ ở web).
class PartnerFilterButton extends StatelessWidget {
  const PartnerFilterButton({
    super.key,
    required this.count,
    required this.onPressed,
    this.compact = false,
    this.enabled = true,
  });

  final int count;
  final VoidCallback onPressed;
  final bool compact;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final active = count > 0;
    final label = active ? 'Bộ lọc ($count đang áp)' : 'Bộ lọc';

    if (compact) {
      return Semantics(
        button: true,
        label: label,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            SizedBox(
              width: 44, // list-mobile.css:19
              height: 40,
              child: OutlinedButton(
                onPressed: enabled ? onPressed : null,
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  backgroundColor: active ? colors.surfaceBrand : colors.surface,
                  side: BorderSide(
                    color: active ? colors.primary : colors.borderInput,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(VRadius.button),
                  ),
                ),
                child: VIcon(
                  icon: VIcons.tune,
                  size: 20,
                  color: active ? colors.primary : colors.textPrimary,
                ),
              ),
            ),
            if (active)
              Positioned(
                top: -6, // list-mobile.css:21
                right: -6,
                child: ExcludeSemantics(
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      '$count',
                      style: VTypography.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 18 / 12,
                        color: colors.textInverse,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return SizedBox(
      height: 40, // list-web.css:20
      child: OutlinedButton(
        onPressed: enabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 14), // list-web.css:20
          backgroundColor: colors.surface,
          side: BorderSide(
            color: active ? colors.primary : colors.borderInput,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VRadius.button),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            VIcon(
              icon: VIcons.tune,
              size: 18,
              color: active ? colors.textBrand : colors.textPrimary,
            ),
            const SizedBox(width: VSpacing.space2),
            Text(
              'Bộ lọc',
              style: VTypography.bodyDefault.copyWith(
                fontWeight: FontWeight.w600,
                height: 20 / 14,
                color: active ? colors.textBrand : colors.textPrimary,
              ),
            ),
            if (active) ...[
              const SizedBox(width: VSpacing.space2),
              Container(
                key: const ValueKey('partner_filter_count_badge'),
                height:
                    20, // list-web.css:83 (không có height thì `alignment` giãn hết chiều cao nút)
                constraints: const BoxConstraints(minWidth: 20),
                padding: const EdgeInsets.symmetric(horizontal: 6), // list-web.css:83
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(VRadius.pill),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    color: colors.textInverse,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
