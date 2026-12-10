import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../dashed_border_container.dart';

enum BaseUnitRequiredKind { basePrice, priceBands }

/// Khung viền đứt "Cần thiết lập đơn vị cơ sở…" (← `.t2-dashed`), dùng chung SP-11, SP-12.
class BaseUnitRequiredBox extends StatelessWidget {
  const BaseUnitRequiredBox({super.key, required this.kind});

  final BaseUnitRequiredKind kind;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final (tail, note) = switch (kind) {
      BaseUnitRequiredKind.basePrice => (
        ' cho sản phẩm trước khi nhập giá cơ sở.',
        'Giá cơ sở luôn gắn với đơn vị cơ sở của sản phẩm.',
      ),
      BaseUnitRequiredKind.priceBands => (
        ' cho sản phẩm trước khi thiết lập khung giá bán.',
        'Khung giá bán được tính theo đơn vị cơ sở của sản phẩm.',
      ),
    };
    return DashedBorderContainer(
      padding: const EdgeInsets.all(VSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RichText(
            text: TextSpan(
              style: VTypography.bodyDefault.copyWith(color: colors.textPrimary),
              children: [
                const TextSpan(text: 'Cần thiết lập '),
                TextSpan(
                  text: 'đơn vị cơ sở',
                  style: VTypography.bodyDefault.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(text: tail),
              ],
            ),
          ),
          const SizedBox(height: VSpacing.space2),
          VText(note, variant: VTextVariant.bodySmall, color: colors.textSecondary),
        ],
      ),
    );
  }
}
