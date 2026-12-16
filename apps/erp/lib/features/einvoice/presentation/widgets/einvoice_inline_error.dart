import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Inline error banner displayed inside E-Invoice sheets / dialogs (Q7).
class EInvoiceInlineError extends StatelessWidget {
  const EInvoiceInlineError({
    super.key,
    required this.message,
    required this.wide,
    this.title,
  });

  final String message;
  final bool wide;
  final String? title;

  @override
  Widget build(BuildContext context) {
    if (wide) {
      return KeyedSubtree(
        key: const Key('wgt_einvoice_inline_error'),
        child: VBanner(
          status: VBannerStatus.error,
          title: title ?? 'Không thực hiện được',
          description: message,
        ),
      );
    }

    final colors = context.vColors;
    return Container(
      key: const Key('wgt_einvoice_inline_error'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), // t5.css:2262
      decoration: BoxDecoration(
        color: colors.dangerBg, // t5.css:146
        border: Border.all(color: colors.danger), // t5.css:146
        borderRadius: BorderRadius.circular(VRadius.r12), // t5.css:142 radius-4 = 12 (tokens.css:120)
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1), // t5.css:2263
            child: VIcon(icon: VIcons.error, size: 16, color: colors.danger),
          ),
          const SizedBox(width: 8), // t5.css:2262
          Expanded(
            child: Text(
              message,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                height: 18 / 13,
                fontWeight: FontWeight.w400, // t5.css:2264
                color: colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
