import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

class PartnerSaveCheck {
  const PartnerSaveCheck(this.label, this.ok);

  final String label;
  final bool ok;
}

/// Thẻ tóm tắt bên phải khổ web (`.wfm-sum`), dùng cho PT-05 và 10-8o.
class PartnerSaveSummary extends StatelessWidget {
  const PartnerSaveSummary({
    super.key,
    this.who,
    this.title = 'Cần có để lưu',
    required this.checks,
    this.note,
    required this.primary,
    this.secondary,
  });

  final Widget? who;
  final String title;
  final List<PartnerSaveCheck> checks;
  final String? note;
  final Widget primary;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderStrong),
      ),
      child: Padding(
        padding: const EdgeInsets.all(VSpacing.space5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (who != null) ...[
              who!,
              const SizedBox(height: VSpacing.space4),
              Divider(height: 1, color: colors.borderDefault),
              const SizedBox(height: VSpacing.space4),
            ],
            Text(
              title,
              style: VTypography.caption.copyWith(
                fontSize: 12,
                height: 18 / 12,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: VSpacing.space2),
            for (var i = 0; i < checks.length; i++) ...[
              if (i > 0) const SizedBox(height: VSpacing.space2),
              _CheckRow(item: checks[i]),
            ],
            const SizedBox(height: VSpacing.space5),
            if (note != null && note!.isNotEmpty) ...[
              Text(
                note!,
                style: VTypography.caption.copyWith(
                  fontSize: 12,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: VSpacing.space4),
            ],
            primary,
            if (secondary case final secondary?) ...[
              const SizedBox(height: VSpacing.space2),
              secondary,
            ],
          ],
        ),
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.item});

  final PartnerSaveCheck item;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: item.ok ? colors.primary : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(
              color: item.ok ? colors.primary : colors.borderInput,
              width: 1.5,
            ),
          ),
          alignment: Alignment.center,
          child: item.ok
              ? VIcon(
                  icon: VIcons.check,
                  size: 10,
                  color: colors.textInverse,
                )
              : null,
        ),
        const SizedBox(width: VSpacing.space2),
        Expanded(
          child: Text(
            item.label,
            style: VTypography.bodySmall.copyWith(
              color: item.ok ? colors.textSecondary : colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
