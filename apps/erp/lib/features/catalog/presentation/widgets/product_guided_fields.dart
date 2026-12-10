import 'package:flutter/material.dart';
import 'package:c45_design_system/design_system.dart';

class ProductGuidedFields {
  static Widget buildLabel(BuildContext context, String label) {
    final dynamicColors = context.vColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: VSpacing.space1, left: VSpacing.space1),
      child: VText(
        label,
        variant: VTextVariant.bodySmall,
        color: dynamicColors.textSecondary,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  static InputDecoration buildInputDecoration(
    BuildContext context,
    String hintText, {
    String? errorText,
  }) {
    final dynamicColors = context.vColors;
    return InputDecoration(
      hintText: hintText,
      hintStyle: VTypography.bodyDefault.copyWith(color: dynamicColors.textMuted),
      errorText: errorText,
      errorStyle: VTypography.bodySmall.copyWith(color: dynamicColors.danger),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: VSpacing.space3,
        vertical: VSpacing.space2,
      ),
      filled: true,
      fillColor: dynamicColors.background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(VRadius.button),
        borderSide: BorderSide(color: dynamicColors.borderDefault),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(VRadius.button),
        borderSide: BorderSide(color: dynamicColors.borderDefault),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(VRadius.button),
        borderSide: BorderSide(color: dynamicColors.primary),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(VRadius.button),
        borderSide: BorderSide(color: dynamicColors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(VRadius.button),
        borderSide: BorderSide(color: dynamicColors.danger),
      ),
    );
  }
}
