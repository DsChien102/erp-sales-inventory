import 'package:flutter/material.dart';
import 'package:c45_design_system/design_system.dart';

class ConfigurationEditorBottomBar extends StatelessWidget {
  const ConfigurationEditorBottomBar({
    super.key,
    required this.onCancel,
    required this.onSubmit,
    this.cancelLabel = 'Hủy',
    this.submitLabel = 'Lưu',
    this.isLoading = false,
    this.cancelEnabled = true,
    this.submitEnabled = true,
    this.cancelKey,
    this.submitKey,
  });

  final VoidCallback? onCancel;
  final VoidCallback? onSubmit;
  final String cancelLabel;
  final String submitLabel;
  final bool isLoading;
  final bool cancelEnabled;
  final bool submitEnabled;
  final Key? cancelKey;
  final Key? submitKey;

  @override
  Widget build(BuildContext context) {
    // VPageScaffold.bottomBar đã vẽ nền surface, vạch trên và SafeArea (Q15).
    return Padding(
      padding: const EdgeInsets.all(VSpacing.space4),
      child: Row(
        children: [
          Expanded(
            child: VButton(
              key: cancelKey,
              label: cancelLabel,
              variant: VButtonVariant.secondary,
              size: VButtonSize.medium,
              onPressed: cancelEnabled && !isLoading ? onCancel : null,
            ),
          ),
          const VGap.horizontalMd(),
          Expanded(
            child: VButton(
              key: submitKey,
              label: submitLabel,
              variant: VButtonVariant.primary,
              size: VButtonSize.medium,
              isLoading: isLoading,
              onPressed: submitEnabled && !isLoading ? onSubmit : null,
            ),
          ),
        ],
      ),
    );
  }
}
