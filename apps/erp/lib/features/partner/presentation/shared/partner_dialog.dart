import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Hộp thoại web chuẩn Theme 3 (`.t3-dialog`): nền trắng, bo 16, bóng e4, cao tối đa 85%.
Future<T?> showPartnerDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double maxWidth = 480,
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (dialogContext) {
      final colors = dialogContext.vColors;
      final maxHeight = MediaQuery.sizeOf(dialogContext).height * 0.85;
      return Dialog(
        backgroundColor: colors.surface,
        elevation: 0,
        insetPadding: const EdgeInsets.all(VSpacing.space4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VRadius.sheet),
        ),
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(
            maxWidth: maxWidth,
            maxHeight: maxHeight,
          ),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(VRadius.sheet),
            boxShadow: VShadows.e4,
          ),
          clipBehavior: Clip.antiAlias,
          child: Builder(builder: builder),
        ),
      );
    },
  );
}

/// Nút đóng "×" cho hộp thoại web.
class PartnerDialogCloseButton extends StatelessWidget {
  const PartnerDialogCloseButton({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return SizedBox(
      width: size,
      height: size,
      child: IconButton(
        padding: EdgeInsets.zero,
        tooltip: 'Đóng',
        onPressed: () => Navigator.of(context).pop(null),
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VRadius.button),
          ),
          foregroundColor: colors.textSecondary,
        ),
        icon: VIcon(
          icon: VIcons.close,
          size: 20,
          color: colors.textSecondary,
        ),
      ),
    );
  }
}
