import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Hàng nút đáy iPhone (`.mdd-foot`): "✎ Chỉnh sửa" (viền) | "Thao tác ˄" (chính).
class PartnerDetailFooter extends StatelessWidget {
  const PartnerDetailFooter({
    super.key,
    required this.canEdit,
    required this.showActions,
    required this.onEdit,
    required this.onActions,
  });

  final bool canEdit;
  final bool showActions;
  final VoidCallback onEdit;
  final VoidCallback onActions;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            VSpacing.space4,
            VSpacing.space3,
            VSpacing.space4,
            VSpacing.space4,
          ),
          child: Row(
            children: [
              Expanded(
                child: VButton(
                  label: 'Chỉnh sửa',
                  variant: VButtonVariant.secondary,
                  leading: VIcons.edit,
                  foregroundColor: colors.success,
                  onPressed: canEdit ? onEdit : null,
                ),
              ),
              if (showActions) ...[
                const SizedBox(width: VSpacing.space3),
                Expanded(
                  child: VButton(
                    label: 'Thao tác',
                    variant: VButtonVariant.primary,
                    trailing: VIcons.chevronUp,
                    onPressed: onActions,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
