import 'package:flutter/material.dart';
import 'package:c45_design_system/design_system.dart';

/// Thin wrappers domain — UI thật dùng [VBanner] từ design system.

/// D-06 SG-03 — Cảnh báo giá riêng thấp hơn giá sàn.
class PriceRuleBelowFloorBanner extends StatelessWidget {
  const PriceRuleBelowFloorBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return const VBanner(
      tone: VComponentTone.warning,
      title: 'Giá riêng thấp hơn giá sàn',
      description: 'Bạn vẫn có thể lưu nếu có quyền ghi đè giá sàn.',
    );
  }
}
