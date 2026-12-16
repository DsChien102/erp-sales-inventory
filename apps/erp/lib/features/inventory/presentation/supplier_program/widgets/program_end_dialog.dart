import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_icon_box.dart';
import 'package:flutter/material.dart';

/// Hộp xác nhận "Kết thúc chương trình?" web 520px (Q10d, B16 — `t7.css:1399-1400, 1429, 1468`).
Future<bool> showProgramEndDialog(
  BuildContext context, {
  required String programName,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierColor: VColors.neutral900.withValues(alpha: 0.48), // .sh-scrim
    builder: (dialogContext) => Center(
      child: Material(
        color: Colors.transparent,
        child: ProgramEndDialogContent(
          programName: programName,
          onCancel: () => Navigator.of(dialogContext).pop(false),
          onConfirm: () => Navigator.of(dialogContext).pop(true),
        ),
      ),
    ),
  );
  return result ?? false;
}

class ProgramEndDialogContent extends StatelessWidget {
  const ProgramEndDialogContent({
    super.key,
    required this.programName,
    required this.onCancel,
    required this.onConfirm,
  });

  final String programName;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return InventoryDialogFrame(
      width: 520, // B16, program-form-web.js:33, program-detail-web.js:60
      leading: const InventoryIconBox(
        icon: VIcons.warning,
        tone: InventoryIconTone.danger,
      ),
      title: 'Kết thúc chương trình "$programName"?',
      subtitle: 'Phiếu nhận sau sẽ không áp ưu đãi này nữa. Không mở lại được.',
      body: const SizedBox(height: 20), // .t7pf-endd .t7cp-h padding-bottom: 20
      bodyPadding: EdgeInsets.zero,
      onClose: onCancel,
      showClose: false, // program-detail-web.js:61 không có nút ×
      footer: [
        const Spacer(),
        VButton(
          label: 'Huỷ',
          variant: VButtonVariant.secondary,
          onPressed: onCancel,
        ),
        const SizedBox(width: 8),
        VButton(
          label: 'Kết thúc',
          variant: VButtonVariant.primary,
          tone: VComponentTone.danger,
          onPressed: onConfirm,
        ),
      ],
    );
  }
}
