import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Câu trạng thái rỗng dùng chung giữa SG-02 iPhone và web (T5-F2 Q6).
const String composeEmptyTitle = 'Chưa có sản phẩm trong đơn';
const String composeEmptyDescription =
    'Tìm theo tên, SKU hoặc quét barcode bằng máy quét.';

/// Nhãn nút mở danh sách đơn nháp (T5-F2 Q3).
String composeDraftsLabel(int draftCount) => 'Đơn nháp ($draftCount)';

/// Dòng key–value trong khối "Tóm tắt thanh toán" (iPhone dùng chữ mono cả hai vế).
class ComposeSummaryKvRow extends StatelessWidget {
  const ComposeSummaryKvRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: VTypography.bodySmallMono.copyWith(
              height: 20 / 13, // t5.css:786
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8), // t5.css:785
        Text(
          value,
          style: VTypography.bodyDefaultMono.copyWith(
            height: 22 / 14, // t5.css:787
            fontWeight: FontWeight.w600,
            color: valueColor ?? colors.textPrimary,
          ),
        ),
      ],
    );
  }
}

/// Ánh xạ mức cảnh báo tồn kho sang tone hiển thị.
VComponentTone composeStockWarningTone(String warningLevelName) {
  return switch (warningLevelName) {
    'critical' || 'out' => VComponentTone.danger,
    'low' => VComponentTone.warning,
    _ => VComponentTone.neutral,
  };
}
