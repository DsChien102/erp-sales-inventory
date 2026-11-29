import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Công tắc "Người liên hệ chính" dùng chung cho form iPhone (không viền) và web (viền mảnh `.wcf-prim`).
class PartnerPrimarySwitchTile extends StatelessWidget {
  const PartnerPrimarySwitchTile({
    super.key,
    required this.value,
    required this.enabled,
    required this.onChanged,
    this.bordered = false,
  });

  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    final content = Row(
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Người liên hệ chính',
                style: VTypography.bodyDefault.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Là người liên hệ chính cho tổ chức',
                style: VTypography.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: VSpacing.space3),
        VSwitch(
          key: const Key('input_contact_is_primary'),
          value: value,
          onChanged: enabled ? onChanged : null,
        ),
      ],
    );

    final ink = InkWell(
      borderRadius: BorderRadius.circular(VRadius.button),
      onTap: enabled ? () => onChanged(!value) : null,
      child: bordered
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: content,
            )
          : ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: content,
            ),
    );

    if (!bordered) return ink;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(VRadius.button),
        border: Border.all(color: colors.borderDefault),
      ),
      child: ink,
    );
  }
}
