import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../shared/partner_avatar.dart';

/// Thẻ cá nhân / tổ chức trong bước xem trước PT-11 (`.mtf-pcard` / `.w2-pc`).
class PartnerTransformPersonCard extends StatelessWidget {
  const PartnerTransformPersonCard({
    super.key,
    required this.name,
    required this.subtitle,
    required this.phone,
    this.after = false,
  });

  final String name;
  final String subtitle;
  final String phone;
  final bool after;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: after ? colors.surfaceBrand : colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(
          color: after ? colors.borderBrand : colors.borderStrong,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            if (after)
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.borderBrand),
                ),
                alignment: Alignment.center,
                child: VIcon(
                  icon: VIcons.apartment,
                  size: 22,
                  color: colors.primary,
                ),
              )
            else
              PartnerInitialsAvatar(name: name, size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  if (phone.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      phone,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
