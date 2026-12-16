import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Grouped link row on SG-07 iPhone result screen (`.t5rs-grp` + `.t5rs-row`, t5.css:1828-1830, 1852-1855).
class SalesResultLinkRow extends StatelessWidget {
  const SalesResultLinkRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.subtitleWarn = false,
    this.badgeLabel,
    this.badgeTone = VComponentTone.neutral,
    this.onTap,
  });

  final VIcons icon;
  final String title;
  final String subtitle;
  final bool subtitleWarn;
  final String? badgeLabel;
  final VComponentTone badgeTone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    // Viền do Material vẽ (vẽ trên nền), không để nền tô đè viền 1px (`.t5rs-grp`, t5.css:1852).
    return Material(
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56), // t5.css:1828
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 12, 8), // t5.css:1828
            child: Row(
              children: [
                Container(
                  width: 32, // t5.css:1829
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.surfaceBrand,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: VIcon(
                    icon: icon,
                    size: 18, // t5.css:1829
                    color: colors.textBrand,
                  ),
                ),
                const SizedBox(width: 12), // t5.css:1828
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 15,
                          height: 20 / 15,
                          fontWeight: FontWeight.w600, // t5.css:1853
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: VTypography.caption.copyWith(
                          fontSize: 12,
                          height: 16 / 12,
                          fontWeight: FontWeight.w400, // t5.css:1854
                          color: subtitleWarn ? colors.warning : colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (badgeLabel != null) ...[
                  const SizedBox(width: 8),
                  VBadge(label: badgeLabel!, tone: badgeTone),
                ],
                const SizedBox(width: 8),
                VIcon(
                  icon: VIcons.chevronRight,
                  size: 18, // t5.css:1855
                  color: colors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
