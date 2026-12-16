import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_view.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_icon_box.dart';
import 'package:flutter/material.dart';

/// Hộp xác nhận "Ghi nhận chiết khấu x đ?" trên web 520px (Q5 — `rebate-web.js:41-43`).
Future<bool> showRebateConfirmDialog(
  BuildContext context, {
  required int amountVnd,
  required int affectedProductCount,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierColor: VColors.neutral900.withValues(alpha: 0.48), // .sh-scrim
    builder: (dialogContext) => Center(
      child: Material(
        color: Colors.transparent,
        child: RebateConfirmDialogContent(
          amountVnd: amountVnd,
          affectedProductCount: affectedProductCount,
          onCancel: () => Navigator.of(dialogContext).pop(false),
          onConfirm: () => Navigator.of(dialogContext).pop(true),
        ),
      ),
    ),
  );
  return confirmed ?? false;
}

class RebateConfirmDialogContent extends StatelessWidget {
  const RebateConfirmDialogContent({
    super.key,
    required this.amountVnd,
    required this.affectedProductCount,
    required this.onCancel,
    required this.onConfirm,
  });

  final int amountVnd;
  final int affectedProductCount;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return InventoryDialogFrame(
      width: 520, // rebate-web.js:41
      showClose: false,
      leading: const InventoryIconBox(
        icon: VIcons.warning,
        tone: InventoryIconTone.warn,
      ),
      title: 'Ghi nhận chiết khấu ${formatVnd(amountVnd)}?',
      subtitle:
          'Giá trị tồn và bình quân của $affectedProductCount sản phẩm sẽ giảm. Không hoàn tác được.',
      body: const SizedBox(height: 20), // .t7pf-endd .t7cp-h padding-bottom: 20
      bodyPadding: EdgeInsets.zero,
      onClose: onCancel,
      footer: [
        const Spacer(),
        VButton(
          label: 'Huỷ',
          variant: VButtonVariant.secondary,
          onPressed: onCancel,
        ),
        VButton(
          label: 'Ghi nhận',
          variant: VButtonVariant.primary,
          onPressed: onConfirm,
        ),
      ],
    );
  }
}
