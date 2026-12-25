import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../logic/price_rule_form_view.dart';

/// Trần giá tối đa 32-bit int (2.147.483.647đ).
const int kPriceRuleMaxAmount = 2147483647;

/// Formatter định dạng tiền nhóm 3 chữ số bằng dấu chấm (`105.000`), giữ con trỏ
/// theo số chữ số bên phải (T4-F3 Q9).
class PriceRuleDottedMoneyFormatter extends TextInputFormatter {
  const PriceRuleDottedMoneyFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text;
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    // Đếm số chữ số bên phải con trỏ trong newValue để đặt lại vị trí con trỏ.
    final selEnd = newValue.selection.extentOffset.clamp(0, raw.length);
    var digitsRight = 0;
    for (var i = selEnd; i < raw.length; i++) {
      final code = raw.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        digitsRight++;
      }
    }

    final parsed = int.tryParse(digits);
    final formatted = parsed != null ? dottedAmount(parsed) : digits;

    // Quét từ phải sang trái để tìm offset sao cho bên phải có đúng `digitsRight` chữ số,
    // đặt con trỏ ngay sau chữ số bên trái (trước dấu chấm phân cách nếu có).
    var targetOffset = formatted.length;
    if (digitsRight > 0) {
      var seenDigits = 0;
      for (var i = formatted.length - 1; i >= 0; i--) {
        final code = formatted.codeUnitAt(i);
        if (code >= 48 && code <= 57) {
          seenDigits++;
          if (seenDigits == digitsRight) {
            targetOffset = i;
            if (targetOffset > 0 && formatted.codeUnitAt(targetOffset - 1) == 46) {
              targetOffset -= 1;
            }
            break;
          }
        }
      }
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: targetOffset.clamp(0, formatted.length),
      ),
    );
  }
}

/// Formatter ngăn nhập số tiền lớn hơn [max] (đọc chữ số, bỏ dấu chấm — T4-F3 Q9).
class PriceRuleMoneyMaxFormatter extends TextInputFormatter {
  const PriceRuleMoneyMaxFormatter([this.max = kPriceRuleMaxAmount]);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) {
      return newValue;
    }
    final parsed = int.tryParse(digitsOnly);
    if (parsed == null || parsed > max) {
      return oldValue;
    }
    return newValue;
  }
}

/// Clamp selection trong phạm vi text — giữ cho test cũ và an toàn khi xoá nhanh.
class PriceRuleMoneySelectionClampFormatter extends TextInputFormatter {
  const PriceRuleMoneySelectionClampFormatter();

  static TextEditingValue clamp(TextEditingValue value) {
    final length = value.text.length;
    final base = value.selection.baseOffset.clamp(0, length);
    final extent = value.selection.extentOffset.clamp(0, length);
    if (base == value.selection.baseOffset &&
        extent == value.selection.extentOffset) {
      return value;
    }
    return value.copyWith(
      selection: TextSelection(baseOffset: base, extentOffset: extent),
      composing: TextRange.empty,
    );
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return clamp(newValue);
  }
}

/// Ô giá nổi bật cho iPhone (`t4mfm-price input` — T4-F3 Q9 / Q12).
class PriceRuleHeroPriceField extends StatelessWidget {
  const PriceRuleHeroPriceField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.isBelowFloor = false,
    this.enabled = true,
    this.max = kPriceRuleMaxAmount,
  });

  final TextEditingController controller;
  final ValueChanged<int?> onChanged;
  final bool isBelowFloor;
  final bool enabled;
  final int max;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Semantics(
            label: 'Giá riêng cho khách',
            child: TextField(
              key: const Key('input_price_rule_price'),
              controller: controller,
              enabled: enabled,
              keyboardType: TextInputType.number,
              inputFormatters: [
                PriceRuleMoneyMaxFormatter(max),
                const PriceRuleDottedMoneyFormatter(),
                const PriceRuleMoneySelectionClampFormatter(),
              ],
              style: VTypography.monoNumeric.copyWith(
                fontSize: 28, // t4.css:905
                height: 40 / 28, // t4.css:905
                fontWeight: FontWeight.w700,
                color: isBelowFloor ? colors.danger : colors.textPrimary,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                hintText: '0',
                hintStyle: VTypography.monoNumeric.copyWith(
                  fontSize: 28, // t4.css:905
                  height: 40 / 28, // t4.css:905
                  fontWeight: FontWeight.w700,
                  color: VColors.neutral300, // t4.css:907
                ),
              ),
              onChanged: (text) => onChanged(parseDottedAmount(text)),
            ),
          ),
        ),
        const SizedBox(width: 6), // t4.css:904
        Text(
          'đ',
          style: VTypography.bodyDefault.copyWith(
            fontSize: 18, // t4.css:908
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Ô giá web cao 40px, dấu chấm, mono 14/20 w600 (`t4-input--mono` — T4-F3 Q9 / Q14).
class PriceRuleWebPriceField extends StatelessWidget {
  const PriceRuleWebPriceField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.focusNode,
    this.label = 'Giá riêng cho khách',
    this.isRequired = true,
    this.enabled = true,
    this.max = kPriceRuleMaxAmount,
  });

  final TextEditingController controller;
  final ValueChanged<int?> onChanged;
  final FocusNode? focusNode;
  final String label;
  final bool isRequired;
  final bool enabled;
  final int max;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return VField(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VFieldLabel(label, isRequired: isRequired),
          Container(
            height: 40, // t4.css:555
            padding: const EdgeInsets.symmetric(horizontal: 12), // t4.css:393
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(VRadius.input),
              border: Border.all(color: colors.borderInput),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('input_price_rule_price'),
                    controller: controller,
                    focusNode: focusNode,
                    enabled: enabled,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      PriceRuleMoneyMaxFormatter(max),
                      const PriceRuleDottedMoneyFormatter(),
                      const PriceRuleMoneySelectionClampFormatter(),
                    ],
                    style: VTypography.monoNumeric.copyWith(
                      fontSize: 14, // t4.css:323
                      height: 20 / 14, // t4.css:323
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                    ),
                    onChanged: (text) => onChanged(parseDottedAmount(text)),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'đ',
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
