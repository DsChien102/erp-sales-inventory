import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Ô chọn khu vực hành chính (`.t3-unit`), cùng kiểu nhãn và viền `borderInput` như ô nhập khác (Q8).
class PartnerUnitField extends StatelessWidget {
  const PartnerUnitField({
    super.key,
    this.fieldKey,
    this.clearKey,
    required this.label,
    required this.value,
    required this.hint,
    required this.icon,
    this.enabled = true,
    required this.onTap,
    this.onClear,
  });

  final Key? fieldKey;
  final Key? clearKey;
  final String label;
  final String? value;
  final String hint;
  final VIcons icon;
  final bool enabled;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasValue = value != null && value!.isNotEmpty;

    return VField(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VFieldLabel(label),
          Opacity(
            opacity: enabled ? 1.0 : VOpacity.disabled,
            child: Material(
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(VRadius.input),
                side: BorderSide(color: colors.borderInput),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: fieldKey,
                onTap: enabled ? onTap : null,
                child: Container(
                  height: VCombobox.controlHeight,
                  padding: const EdgeInsets.symmetric(horizontal: VSpacing.space3),
                  child: Row(
                    children: [
                      VIcon(
                        icon: icon,
                        size: 18,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: VSpacing.space2),
                      Expanded(
                        child: Text(
                          hasValue ? value! : hint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.bodyDefault.copyWith(
                            fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
                            color: hasValue ? colors.textPrimary : colors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: VSpacing.space2),
                      if (hasValue && onClear != null)
                        SizedBox(
                          width: 28,
                          height: 28,
                          child: IconButton(
                            key: clearKey,
                            padding: EdgeInsets.zero,
                            tooltip: 'Xóa lựa chọn',
                            onPressed: enabled ? onClear : null,
                            icon: VIcon(
                              icon: VIcons.close,
                              size: 16,
                              color: colors.textSecondary,
                            ),
                          ),
                        )
                      else
                        VIcon(
                          icon: VIcons.chevronDown,
                          size: 20,
                          color: colors.textSecondary,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
