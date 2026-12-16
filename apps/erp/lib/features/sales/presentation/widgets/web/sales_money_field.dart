import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_checkout_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Ô nhập tiền gõ thẳng cho web (T5-F4 Q9, ← `.t5k-in.is-big`).
/// Chỉ nhận chữ số, nhóm nghìn bằng dấu chấm, tối đa 12 chữ số, rỗng = 0.
/// Không ghi đè nội dung khi giá trị parse được trùng `amountMinor` để tránh nhảy con trỏ.
class SalesWebMoneyField extends StatefulWidget {
  const SalesWebMoneyField({
    super.key,
    required this.amountMinor,
    required this.onChanged,
    this.readOnly = false,
    this.invalid = false,
  });

  final int amountMinor;
  final ValueChanged<int> onChanged;
  final bool readOnly;
  final bool invalid;

  @override
  State<SalesWebMoneyField> createState() => _SalesWebMoneyFieldState();
}

class _SalesWebMoneyFieldState extends State<SalesWebMoneyField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: formatCheckoutDigitsDot(widget.amountMinor),
    );
    _focusNode = FocusNode()
      ..addListener(() {
        if (mounted && _focused != _focusNode.hasFocus) {
          setState(() => _focused = _focusNode.hasFocus);
        }
      });
  }

  @override
  void didUpdateWidget(covariant SalesWebMoneyField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final currentParsed = _parseDigits(_controller.text);
    if (currentParsed != widget.amountMinor) {
      final formatted = formatCheckoutDigitsDot(widget.amountMinor);
      _controller.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  int _parseDigits(String text) {
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 0;
    final clipped = digits.length > 12 ? digits.substring(0, 12) : digits;
    return int.tryParse(clipped) ?? 0;
  }

  void _handleChanged(String raw) {
    final parsed = _parseDigits(raw);
    // Xoá hết → để ô rỗng (= 0), không chèn lại "0" với con trỏ ở đầu:
    // nếu chèn, gõ tiếp "200000" sẽ thành "2.000.000" (review T5-F4).
    if (raw.replaceAll(RegExp(r'[^0-9]'), '').isEmpty) {
      if (_controller.text.isNotEmpty) _controller.clear();
      widget.onChanged(0);
      return;
    }
    final formatted = formatCheckoutDigitsDot(parsed);
    if (_controller.text != formatted) {
      final oldOffset = _controller.selection.extentOffset.clamp(0, raw.length);
      final digitsBeforeCursor = raw
          .substring(0, oldOffset)
          .replaceAll(RegExp(r'[^0-9]'), '')
          .length;
      final newOffset = _offsetAfterDigits(formatted, digitsBeforeCursor);
      _controller.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: newOffset),
      );
    }
    widget.onChanged(parsed);
  }

  int _offsetAfterDigits(String formatted, int digitCount) {
    if (digitCount <= 0) return 0;
    var seen = 0;
    for (var i = 0; i < formatted.length; i++) {
      final code = formatted.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        seen++;
        if (seen >= digitCount) return i + 1;
      }
    }
    return formatted.length;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final borderColor = widget.invalid
        ? colors.danger
        : (_focused && !widget.readOnly ? colors.focusRing : colors.borderInput);
    final bgColor = widget.readOnly ? VColors.neutral50 : colors.surface; // t5.css:1162
    final textColor = widget.invalid ? colors.danger : colors.textPrimary; // t5.css:2334

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320), // t5.css:1138
      child: Container(
        height: 52, // t5.css:1141
        padding: const EdgeInsets.symmetric(horizontal: 14), // t5.css:1138
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(VRadius.input),
          border: Border.all(color: borderColor),
          boxShadow: _focused && !widget.readOnly && !widget.invalid
              ? [
                  BoxShadow(
                    color: colors.focusRing.withValues(alpha: 0.12), // t5.css:1139
                    spreadRadius: 3,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                readOnly: widget.readOnly,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                onChanged: widget.readOnly ? null : _handleChanged,
                style: VTypography.headingH3Mono.copyWith(
                  fontSize: 22, // t5.css:1142
                  fontWeight: FontWeight.w600,
                  color: textColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                decoration: const InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'đ',
              style: VTypography.bodyDefault.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
