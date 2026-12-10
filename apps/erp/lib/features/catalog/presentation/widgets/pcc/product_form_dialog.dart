import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'product_route_dialog.dart';

/// Hộp thoại biểu mẫu web (← `formDialog` + `.t2fd*`): đầu "`tiêu đề`" + tên sản phẩm + ×,
/// thân cuộn (các nhóm cách nhau bằng đường kẻ), chân cố định.
/// Bề ngang do `ProductSubroutePage` đặt.
class ProductFormDialog extends StatelessWidget {
  const ProductFormDialog({
    super.key,
    required this.title,
    this.subtitle,
    required this.groups,
    this.footer,
  });

  final String title;
  final String? subtitle;
  final List<Widget> groups;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final children = <Widget>[];
    for (var i = 0; i < groups.length; i++) {
      if (i > 0) {
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: VSpacing.space4), // t2fd-hr
            child: Divider(height: 1, thickness: 1, color: colors.borderDefault),
          ),
        );
      }
      children.add(groups[i]);
    }
    return ProductRouteDialog(
      title: title,
      subtitle: subtitle,
      footer: footer,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 8), // t2.css:858 t2fd-body
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      ),
    );
  }
}

/// Chân hộp thoại biểu mẫu (← `.t2fd-foot`): "Huỷ | Lưu thay đổi" canh phải.
class ProductFormDialogFooter extends StatelessWidget {
  const ProductFormDialogFooter({
    super.key,
    required this.onCancel,
    required this.onSave,
    required this.saveEnabled,
    this.isLoading = false,
    this.saveLabel = 'Lưu thay đổi',
    this.saveKey,
  });

  final VoidCallback? onCancel;
  final VoidCallback? onSave;
  final bool saveEnabled;
  final bool isLoading;
  final String saveLabel;
  final Key? saveKey;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24), // t2.css:863
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ConstrainedBox(
            // Cao 40, rộng tối thiểu 88 (`.t2fd-foot .t2-btn`).
            constraints: const BoxConstraints.tightFor(height: 40).copyWith(minWidth: 88),
            child: VButton(
              label: 'Huỷ',
              variant: VButtonVariant.secondary,
              onPressed: onCancel,
            ),
          ),
          const SizedBox(width: VSpacing.space3),
          ConstrainedBox(
            // Cao 40, rộng tối thiểu 88 (`.t2fd-foot .t2-btn`).
            constraints: const BoxConstraints.tightFor(height: 40).copyWith(minWidth: 88),
            child: VButton(
              key: saveKey,
              label: saveLabel,
              variant: VButtonVariant.primary,
              isLoading: isLoading,
              onPressed: saveEnabled && !isLoading ? onSave : null,
            ),
          ),
        ],
      ),
    );
  }
}
