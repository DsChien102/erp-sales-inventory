import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Khung hộp thoại web của màn con PCC (← `.t2-dialog` + `.t2cl-head`).
/// Bề ngang / cao tối đa do `ProductSubroutePage` đặt.
class ProductRouteDialog extends StatelessWidget {
  const ProductRouteDialog({
    super.key,
    required this.title,
    this.subtitle,
    required this.body,
    this.footer,
  });

  final String title;
  final String? subtitle;
  final Widget body;

  /// Chân cố định dưới thân (không cuộn).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final radius = BorderRadius.circular(VRadius.r16);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: radius, boxShadow: VShadows.e4),
      child: Material(
        color: colors.surface,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(24, 20, 16, 16), // t2.css:817
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: colors.borderDefault)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: VTypography.headingH3.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w700,
                              height: 26 / VTypography.headingH3.fontSize!,
                            ),
                          ),
                          if (subtitle != null && subtitle!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              subtitle!,
                              style: VTypography.bodySmall.copyWith(
                                color: colors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: VSpacing.space3),
                    SizedBox.square(
                      dimension: 40,
                      child: IconButton(
                        tooltip: 'Đóng',
                        padding: EdgeInsets.zero,
                        style: IconButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(VRadius.button),
                          ),
                        ),
                        icon: VIcon(icon: VIcons.close, size: 20, color: colors.textSecondary),
                        // maybePop: đi qua PopScope của màn con (SP-08 hỏi khi rời).
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(child: body),
              ?footer,
            ],
          ),
        ),
      ),
    );
  }
}
