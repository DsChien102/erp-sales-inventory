import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Màn lỗi tải dùng chung (`.mp-error`): vòng 72 nền đỏ nhạt + icon 32 + tiêu đề + mô tả + nút "Thử lại".
class PartnerLoadError extends StatelessWidget {
  const PartnerLoadError({
    super.key,
    this.title,
    required this.message,
    this.onRetry,
  });

  final String? title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Center(
      child: Semantics(
        liveRegion: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            VSpacing.space8, // list-mobile.css:70
            VSpacing.space6,
            VSpacing.space8,
            96, // list-mobile.css:70
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72, // list-mobile.css:71
                height: 72,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.dangerBg,
                  shape: BoxShape.circle,
                ),
                child: VIcon(
                  icon: VIcons.cloudOff,
                  size: 32, // list-mobile.css:71
                  color: colors.danger,
                ),
              ),
              const SizedBox(height: VSpacing.space5), // list-mobile.css:71
              if (title != null) ...[
                Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: VTypography.headingH3.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 26 / 18,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: VSpacing.space2),
              ],
              Text(
                message,
                textAlign: TextAlign.center,
                style: VTypography.bodyDefault.copyWith(
                  fontWeight: FontWeight.w500,
                  height: 22 / 14,
                  color: colors.textSecondary,
                ),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: VSpacing.space6),
                VButton(
                  label: 'Thử lại',
                  leading: VIcons.refresh,
                  onPressed: onRetry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
