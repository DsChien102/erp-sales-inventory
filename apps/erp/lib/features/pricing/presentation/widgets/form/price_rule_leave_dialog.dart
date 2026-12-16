import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Hộp xác nhận rời form cho web (`form-web.js:114-122`, `t4.css:605-614`, T4-F3 Q21).
class PriceRuleLeaveDialog extends StatelessWidget {
  const PriceRuleLeaveDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(16),
      child: Semantics(
        scopesRoute: true,
        explicitChildNodes: true,
        namesRoute: true,
        label: 'Rời khỏi màn hình?',
        child: Container(
          key: const Key('price_rule_leave_dialog'),
          width: 340, // t4.css:605
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 16), // t4.css:605
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(VRadius.sheet),
            boxShadow: [
              BoxShadow(
                offset: const Offset(0, 16), // t4.css:605
                blurRadius: 32, // t4.css:605
                color: VColors.neutral900.withValues(alpha: 0.16), // t4.css:605
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Rời khỏi màn hình?',
                  textAlign: TextAlign.center,
                  style: VTypography.headingH3.copyWith(
                    height: 26 / 18, // t4.css:606
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6), // t4.css:605
                Text(
                  'Những thay đổi chưa lưu sẽ bị mất.',
                  textAlign: TextAlign.center,
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20), // t4.css:608
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 40, // t4.css:609
                      child: VButton(
                        label: 'Ở lại chỉnh sửa',
                        variant: VButtonVariant.primary,
                        fullWidth: true,
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                    ),
                    const SizedBox(height: 4), // t4.css:608
                    SizedBox(
                      height: 40, // t4.css:609
                      child: VButton(
                        label: 'Rời khỏi',
                        variant: VButtonVariant.tertiary,
                        tone: VComponentTone.danger,
                        fullWidth: true,
                        onPressed: () => Navigator.of(context).pop(true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
