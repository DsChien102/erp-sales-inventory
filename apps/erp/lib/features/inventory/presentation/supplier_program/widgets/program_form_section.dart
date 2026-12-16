import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Thẻ khối đánh số trên P2 web (Q8 — `.t7pf-sec`, `t7.css:1445-1448, 1467`).
class ProgramFormSection extends StatelessWidget {
  const ProgramFormSection({
    super.key,
    this.number,
    required this.title,
    this.subtitle,
    required this.child,
  });

  final int? number;
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasNumber = number != null;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0), // t7.css:1445
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasNumber) ...[
                  Container(
                    width: 24, // t7.css:1445
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.surfaceBrand,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$number',
                      style: VTypography.monoNumeric.copyWith(
                        fontSize: 12, // t7.css:1445
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: colors.textBrand,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12), // t7.css:1445
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1), // t7.css:1446
                        child: Text(
                          title,
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 14, // t7.css:1446 --sh-fs-md
                            height: 1.55,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty)
                        Text(
                          subtitle!,
                          style: VTypography.caption.copyWith(
                            fontSize: 12, // t7.css:1446
                            height: 1.55,
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              hasNumber ? 56 : 20, // t7.css:1447, 1467
              14,
              20,
              18,
            ),
            child: child,
          ),
        ],
      ),
    );
  }
}
