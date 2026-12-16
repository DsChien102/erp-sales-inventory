import 'package:flutter/material.dart';
import 'package:c45_design_system/design_system.dart';

/// D-09 SG-03 — Không có quyền sửa/tạo giá riêng (full-screen state).
class PriceRuleFormNoPermissionState extends StatelessWidget {
  const PriceRuleFormNoPermissionState({
    super.key,
    required this.isEdit,
    required this.onClose,
  });

  final bool isEdit;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: VEmptyState(
        tone: VComponentTone.primary,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            VEmptyHeader(
              children: [
                const VEmptyMedia(icon: VIcons.lock),
                VEmptyTitle(
                  isEdit
                      ? 'Bạn không có quyền sửa giá riêng'
                      : 'Bạn không có quyền tạo giá riêng',
                ),
                VEmptyDescription(
                  isEdit
                      ? 'Liên hệ quản trị viên nếu bạn cần quyền chỉnh sửa giá riêng.'
                      : 'Liên hệ quản trị viên nếu bạn cần quyền tạo giá riêng.',
                ),
              ],
            ),
            VEmptyContent(
              child: VButton(label: 'Đóng', onPressed: onClose),
            ),
          ],
        ),
      ),
    );
  }
}
