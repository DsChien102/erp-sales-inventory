import 'package:flutter/material.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/data/models.dart';

/// Badge trạng thái giá riêng — dùng [VBadge] Polaris.
class PriceRuleStatusBadge extends StatelessWidget {
  const PriceRuleStatusBadge({super.key, required this.status});

  final CustomerPriceRuleDerivedStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, tone) = switch (status) {
      CustomerPriceRuleDerivedStatus.applying => (
        'Đang áp dụng',
        VComponentTone.success,
      ),
      CustomerPriceRuleDerivedStatus.notYetEffective => (
        'Chưa hiệu lực',
        VComponentTone.info,
      ),
      CustomerPriceRuleDerivedStatus.disabled => (
        'Đã tắt',
        VComponentTone.neutral,
      ),
      CustomerPriceRuleDerivedStatus.expired => (
        'Hết hiệu lực',
        VComponentTone.neutral,
      ),
      CustomerPriceRuleDerivedStatus.needsReview => (
        'Cần kiểm tra',
        VComponentTone.warning,
      ),
      CustomerPriceRuleDerivedStatus.deleted => (
        'Đã xóa',
        VComponentTone.neutral,
      ),
    };

    return VBadge(
      label: label,
      tone: tone,
      isSmall: true,
    );
  }
}
