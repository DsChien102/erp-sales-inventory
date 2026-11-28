import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/widgets/profile_block/profile_block.dart';
import 'package:flutter/material.dart';

/// Banner thiếu thông tin trên iPhone (`.mdd-warn`) có nút "Bổ sung".
class PartnerMissingBanner extends StatelessWidget {
  const PartnerMissingBanner({
    super.key,
    required this.description,
    this.onFix,
  });

  final String description;
  final VoidCallback? onFix;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.warningBg,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.warning.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: VIcon(icon: VIcons.warning, size: 18, color: colors.warning),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Hồ sơ còn thiếu thông tin',
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: VTypography.bodySmall.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
          ),
          if (onFix != null) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: onFix,
              style: TextButton.styleFrom(
                foregroundColor: colors.textBrand,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Bổ sung',
                style: VTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.textBrand,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class PartnerEmptySectionItem {
  const PartnerEmptySectionItem({
    required this.title,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
}

/// Khối "Chưa có thông tin" trên iPhone (`.mdd-erow`): gom các mục trống hẳn.
class PartnerEmptyGroup extends StatelessWidget {
  const PartnerEmptyGroup({
    super.key,
    required this.items,
    required this.canEdit,
    this.onAdd,
  });

  final List<PartnerEmptySectionItem> items;
  final bool canEdit;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final colors = context.vColors;

    return ProfileBlock(
      layout: ProfileBlockLayout.narrow,
      title: 'Chưa có thông tin',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: colors.borderDefault),
            InkWell(
              onTap: canEdit ? onAdd : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: VSpacing.minTouchTarget),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              items[i].title,
                              style: VTypography.bodyDefault.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                            if (items[i].subtitle != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                items[i].subtitle!,
                                style: VTypography.caption.copyWith(
                                  color: colors.danger,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (canEdit)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            VIcon(icon: VIcons.add, size: 16, color: colors.textBrand),
                            const SizedBox(width: 4),
                            Text(
                              'Thêm',
                              style: VTypography.bodySmall.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colors.textBrand,
                              ),
                            ),
                          ],
                        )
                      else
                        Text(
                          'Chưa có',
                          style: VTypography.bodySmall.copyWith(
                            color: colors.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
