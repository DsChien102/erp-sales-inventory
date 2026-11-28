import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'partner_dialog.dart';

enum PartnerTone { success, warning, danger }

/// Hộp cảnh báo canh trái web 440 (`.wrc` + `.wdc-foot`), dùng cho rời màn và các xác nhận 10-8n, 10-8o.
Future<T?> showPartnerAlertDialog<T>({
  required BuildContext context,
  required VIcons icon,
  required PartnerTone tone,
  required String title,
  required List<String> lines,
  Widget? extra,
  required List<Widget> Function(BuildContext dialogContext) actions,
}) {
  return showPartnerDialog<T>(
    context: context,
    maxWidth: 440,
    builder: (dialogContext) {
      final colors = dialogContext.vColors;
      final (bgColor, fgColor) = switch (tone) {
        PartnerTone.success => (colors.successBg, colors.success),
        PartnerTone.warning => (colors.warningBg, colors.warning),
        PartnerTone.danger => (colors.dangerBg, colors.danger),
      };
      final actionList = actions(dialogContext);

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 12, 20), // detail-web.css:236
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: bgColor,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: VIcon(icon: icon, size: 20, color: fgColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: VTypography.headingH3.copyWith(
                          fontSize: 18,
                          height: 26 / 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                          color: colors.textPrimary,
                        ),
                      ),
                      for (var i = 0; i < lines.length; i++) ...[
                        SizedBox(height: i == 0 ? 4 : 6),
                        Text(
                          lines[i],
                          style: VTypography.bodyDefault.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                      if (extra != null) ...[
                        const SizedBox(height: 12),
                        extra,
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Transform.translate(
                  offset: const Offset(0, -6),
                  child: const PartnerDialogCloseButton(),
                ),
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.borderDefault)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: VSpacing.space6,
                vertical: VSpacing.space3,
              ),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: VSpacing.space2,
                runSpacing: VSpacing.space2,
                children: actionList,
              ),
            ),
          ),
        ],
      );
    },
  );
}
