import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/product_control_center_view.dart';

/// SP-21: mục chặn đánh số, ảnh nằm ở khối "Nên bổ sung".
/// [compact] = iPhone (`checklistPage`), ngược lại là thân hộp thoại web (`checklistDialog`).
class ProductReadinessChecklistView extends StatelessWidget {
  const ProductReadinessChecklistView({
    super.key,
    required this.view,
    required this.onAction,
    required this.compact,
  });

  final ProductReadinessViewDto view;
  final ValueChanged<String> onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final summary = view.readinessSummary;
    final required = productRequiredBlockers(summary);
    final recommended = [
      for (final b in summary.blockers)
        if (b.code == 'missing_image') b,
    ];

    if (summary.blockers.isEmpty) {
      return Center(
        heightFactor: compact ? null : 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: VSpacing.space6,
            vertical: VSpacing.space8,
          ),
          child: Text(
            'Sản phẩm đã sẵn sàng vận hành.',
            textAlign: TextAlign.center,
            style: VTypography.bodyDefault.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    Widget heading(String text, Color color) => Padding(
      padding: EdgeInsets.fromLTRB(compact ? 4 : 16, 0, 4, 10),
      child: Text(
        text,
        style: VTypography.bodyDefault.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );

    Widget block(List<Widget> rows) {
      final children = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: colors.borderDefault),
            rows[i],
          ],
        ],
      );
      if (!compact) return Material(type: MaterialType.transparency, child: children);
      return Material(
        color: colors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VRadius.r12),
          side: BorderSide(color: colors.borderDefault),
        ),
        child: children,
      );
    }

    return ListView(
      shrinkWrap: !compact,
      padding: compact
          ? const EdgeInsets.fromLTRB(
              VSpacing.space4,
              VSpacing.space4,
              VSpacing.space4,
              VSpacing.space8,
            )
          : const EdgeInsets.fromLTRB(VSpacing.space2, 4, VSpacing.space2, VSpacing.space3),
      children: [
        if (required.isNotEmpty) ...[
          if (compact) heading('Cần bổ sung (${required.length})', colors.warning),
          block([for (var i = 0; i < required.length; i++) _row(context, required[i], i + 1)]),
        ],
        if (recommended.isNotEmpty) ...[
          const SizedBox(height: VSpacing.space4),
          heading('Nên bổ sung', colors.textSecondary),
          block([for (final blocker in recommended) _row(context, blocker, null)]),
        ],
      ],
    );
  }

  /// [number] = thứ tự mục bắt buộc; `null` → mục nên bổ sung (icon ảnh).
  Widget _row(BuildContext context, ReadinessBlockerDto blocker, int? number) {
    final colors = context.vColors;
    final cta = productChecklistCta(blocker.code);
    final icon = VIcon(
      icon: number == null ? VIcons.image : VIcons.error,
      size: compact ? 14 : 18,
      color: colors.warning,
    );

    return InkWell(
      onTap: () => onAction(blocker.code),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: compact ? 56 : 64),
        child: Padding(
          padding: compact
              ? const EdgeInsets.fromLTRB(14, 8, 6, 8)
              : const EdgeInsets.symmetric(horizontal: VSpacing.space4, vertical: 10),
          child: Row(
            spacing: VSpacing.space3,
            children: [
              Container(
                width: compact ? 24 : 32,
                height: compact ? 24 : 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.warningBg,
                  borderRadius: BorderRadius.circular(compact ? 12 : VRadius.r8),
                ),
                child: compact && number != null
                    ? Text(
                        '$number',
                        style: VTypography.caption.copyWith(
                          color: colors.warning,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : icon,
              ),
              Expanded(
                child: Text(
                  blocker.message,
                  style: VTypography.bodyDefault.copyWith(
                    color: colors.textPrimary,
                    fontWeight: compact ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              if (cta != null) _cta(context, cta, () => onAction(blocker.code)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cta(BuildContext context, String label, VoidCallback onPressed) {
    final colors = context.vColors;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: compact ? 2 : VSpacing.space1,
      children: [
        Text(label),
        VIcon(
          icon: VIcons.chevronRight,
          size: 16,
          color: compact ? colors.textBrand : colors.textSecondary,
        ),
      ],
    );
    final textStyle = VTypography.bodySmall.copyWith(fontWeight: FontWeight.w600);

    if (compact) {
      return TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: colors.textBrand,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          textStyle: textStyle,
        ),
        child: child,
      );
    }
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.textPrimary,
        backgroundColor: colors.surface,
        side: BorderSide(color: colors.borderStrong),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(VRadius.button)),
        minimumSize: const Size(0, 36),
        padding: const EdgeInsets.only(left: VSpacing.space3, right: VSpacing.space2),
        textStyle: textStyle,
      ),
      child: child,
    );
  }
}
