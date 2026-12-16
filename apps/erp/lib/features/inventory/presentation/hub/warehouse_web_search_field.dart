import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Ô tìm kiếm web dùng chung trong khung Kho (t7.css:536-539, 629, 1065, 1598).
class WarehouseWebSearchField extends StatelessWidget {
  const WarehouseWebSearchField({
    super.key,
    this.fieldKey,
    required this.controller,
    required this.focusNode,
    required this.hint,
    this.width = 320,
    this.onChanged,
    this.onClear,
    this.showShortcut = true,
  });

  final Key? fieldKey;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final double width;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final bool showShortcut;

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: Container(
        height: 40, // t7.css:1065, 1598
        padding: const EdgeInsets.symmetric(horizontal: 12), // t7.css:536
        decoration: BoxDecoration(
          color: vColors.surface, // t7.css:536
          border: Border.all(color: vColors.borderInput), // t7.css:536
          borderRadius: BorderRadius.circular(8), // t7.css:536
        ),
        child: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            final hasText = value.text.isNotEmpty;
            return Row(
              children: [
                VIcon(
                  icon: VIcons.search,
                  size: 20, // t7.css:536
                  color: vColors.textSecondary,
                ),
                const SizedBox(width: 8), // t7.css:536
                Expanded(
                  child: TextField(
                    key: fieldKey,
                    controller: controller,
                    focusNode: focusNode,
                    onChanged: onChanged,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 14, // t7.css:537 --sh-fs-md
                      height: 22 / 14, // t7.css:537
                      fontWeight: FontWeight.w400, // t7.css:537
                      color: vColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      hintText: hint,
                      hintStyle: VTypography.bodyDefault.copyWith(
                        fontSize: 14,
                        height: 22 / 14,
                        fontWeight: FontWeight.w400,
                        color: vColors.textMuted, // t7.css:538
                      ),
                    ),
                  ),
                ),
                if (hasText)
                  IconButton(
                    constraints: const BoxConstraints.tightFor(
                      width: 28,
                      height: 28,
                    ), // t7.css:629
                    padding: EdgeInsets.zero,
                    tooltip: 'Xóa tìm kiếm',
                    icon: VIcon(
                      icon: VIcons.close,
                      size: 18, // t7.css:629
                      color: vColors.textSecondary,
                    ),
                    onPressed: onClear ?? () {
                      controller.clear();
                      onChanged?.call('');
                    },
                  )
                else if (showShortcut)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6), // t7.css:539
                    decoration: BoxDecoration(
                      border: Border.all(color: vColors.borderDefault), // t7.css:539
                      borderRadius: BorderRadius.circular(4), // t7.css:539
                    ),
                    child: Text(
                      '/',
                      style: TextStyle(
                        fontFamily: VTypography.monoFontFamily,
                        fontSize: 12, // t7.css:539
                        height: 18 / 12, // t7.css:539
                        fontWeight: FontWeight.w600, // t7.css:539
                        color: vColors.textMuted, // t7.css:539
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
