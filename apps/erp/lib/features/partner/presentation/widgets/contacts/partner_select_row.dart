import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:flutter/material.dart';

import '../../shared/partner_avatar.dart';

/// Ô tick vuông dùng chung cho PT-10 (22 px bo 6 ở iPhone, 18 px bo 4 ở web).
class PartnerSelectCheckbox extends StatelessWidget {
  const PartnerSelectCheckbox({
    super.key,
    required this.checked,
    this.size = 22,
    this.radius = 6,
  });

  final bool checked;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: checked ? colors.primary : colors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: checked ? colors.primary : colors.borderInput,
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: checked
          ? VIcon(
              icon: VIcons.check,
              size: size <= 18 ? 12 : 14,
              color: colors.textInverse,
            )
          : null,
    );
  }
}

/// Một dòng cá nhân trong danh sách chọn (PT-10).
class PartnerSelectRow extends StatelessWidget {
  const PartnerSelectRow({
    super.key,
    required this.item,
    required this.selected,
    required this.onTap,
    required this.checkboxOnRight,
    this.avatarSize = 36,
    this.rounded = false,
  });

  final PartnerListItemDto item;
  final bool selected;
  final VoidCallback onTap;
  final bool checkboxOnRight;
  final double avatarSize;
  final bool rounded;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final sub = [
      if (item.phone != null && item.phone!.isNotEmpty) item.phone!,
      if (item.email != null && item.email!.isNotEmpty) item.email!,
    ].join(' · ');

    final checkbox = PartnerSelectCheckbox(
      checked: selected,
      size: checkboxOnRight ? 22 : 18,
      radius: checkboxOnRight ? 6 : 4,
    );

    return Semantics(
      checked: selected,
      button: true,
      label: item.displayName,
      child: Material(
        color: selected ? colors.surfaceBrand : Colors.transparent,
        borderRadius: rounded ? BorderRadius.circular(VRadius.button) : null,
        clipBehavior: rounded ? Clip.antiAlias : Clip.none,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: checkboxOnRight ? 60 : 56),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: checkboxOnRight ? 14 : 12,
                vertical: 10,
              ),
              child: Row(
                children: [
                  if (!checkboxOnRight) ...[
                    checkbox,
                    const SizedBox(width: 12),
                  ],
                  PartnerInitialsAvatar(name: item.displayName, size: avatarSize),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.bodyDefault.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        if (sub.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            sub,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VTypography.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (checkboxOnRight) ...[
                    const SizedBox(width: 12),
                    checkbox,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
