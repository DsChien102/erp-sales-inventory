import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/config/wide_layout.dart';
import 'package:flutter/material.dart';

import '../shared/partner_alert_dialog.dart';
import '../shared/partner_avatar.dart';

/// Hộp / sheet xác nhận đổi người liên hệ chính (Q3).
Future<bool?> showPartnerChangePrimary(
  BuildContext context, {
  required String from,
  required String to,
}) {
  if (isWideLayout(context)) {
    return showPartnerAlertDialog<bool>(
      context: context,
      icon: VIcons.star,
      tone: PartnerTone.success,
      title: 'Đổi người liên hệ chính?',
      lines: [
        '$from hiện đang là người liên hệ chính. Nếu tiếp tục, $to sẽ trở thành người liên hệ chính mới.',
      ],
      extra: _ChangePrimarySwapRow(from: from, to: to),
      actions: (dialogContext) => [
        VButton(
          label: 'Quay lại',
          variant: VButtonVariant.secondary,
          onPressed: () => Navigator.of(dialogContext).pop(false),
        ),
        VButton(
          label: 'Xác nhận đổi',
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
      ],
    );
  }

  return showVAdaptiveSheet<bool>(
    context: context,
    child: PartnerContactChangePrimaryDialog(
      currentPrimaryName: from,
      newPrimaryName: to,
    ),
  );
}

Future<bool?> showPartnerContactChangePrimaryDialog(
  BuildContext context, {
  required String currentPrimaryName,
  required String newPrimaryName,
}) =>
    showPartnerChangePrimary(
      context,
      from: currentPrimaryName,
      to: newPrimaryName,
    );

class _ChangePrimarySwapRow extends StatelessWidget {
  const _ChangePrimarySwapRow({required this.from, required this.to});

  final String from;
  final String to;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(VRadius.button),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PartnerInitialsAvatar(name: from, size: 28),
                const SizedBox(width: 8),
                Text(
                  from,
                  style: VTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
            VIcon(icon: VIcons.arrowForward, size: 16, color: colors.primary),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PartnerInitialsAvatar(name: to, size: 28),
                const SizedBox(width: 8),
                Text(
                  to,
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PartnerContactChangePrimaryDialog extends StatelessWidget {
  const PartnerContactChangePrimaryDialog({
    super.key,
    required this.currentPrimaryName,
    required this.newPrimaryName,
  });

  final String currentPrimaryName;
  final String newPrimaryName;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    // Không tự bọc VBottomSheet vì showVAdaptiveSheet đã bọc khung sheet (Q3).
    return Material(
      color: Colors.transparent,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            VSpacing.space4,
            VSpacing.space2,
            VSpacing.space4,
            VSpacing.space4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              VText(
                'Đổi người liên hệ chính?',
                textAlign: TextAlign.center,
                variant: VTextVariant.headingH3,
                color: colors.textPrimary,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: VSpacing.space3),
              VText(
                '$currentPrimaryName hiện đang là người liên hệ chính. Nếu tiếp tục, $newPrimaryName sẽ trở thành người liên hệ chính mới.',
                textAlign: TextAlign.center,
                color: colors.textSecondary,
              ),
              const SizedBox(height: VSpacing.space4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  VAvatar(name: currentPrimaryName, size: 48, textSize: 16),
                  const SizedBox(width: VSpacing.space4),
                  VIcon(
                    icon: VIcons.arrowForward,
                    color: colors.textMuted,
                    size: 24,
                  ),
                  const SizedBox(width: VSpacing.space4),
                  VAvatar(name: newPrimaryName, size: 48, textSize: 16),
                ],
              ),
              const SizedBox(height: VSpacing.space5),
              Row(
                children: [
                  Expanded(
                    child: VButton(
                      label: 'Quay lại',
                      variant: VButtonVariant.secondary,
                      foregroundColor: colors.success,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ),
                  const SizedBox(width: VSpacing.space3),
                  Expanded(
                    child: VButton(
                      label: 'Xác nhận đổi',
                      variant: VButtonVariant.primary,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
