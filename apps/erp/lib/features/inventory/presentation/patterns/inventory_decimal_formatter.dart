import 'package:flutter/services.dart';

/// Bộ lọc nhập số thập phân dương (một dấu `,` hoặc `.`).
class InventoryDecimalInputFormatter extends TextInputFormatter {
  const InventoryDecimalInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;
    final filtered = StringBuffer();
    var hasSeparator = false;
    for (var i = 0; i < text.length; i++) {
      final ch = text[i];
      if (ch.codeUnitAt(0) >= 48 && ch.codeUnitAt(0) <= 57) {
        filtered.write(ch);
      } else if ((ch == ',' || ch == '.') && !hasSeparator) {
        hasSeparator = true;
        filtered.write(ch);
      } else if (ch == ',' || ch == '.') {
        return oldValue;
      }
    }
    final result = filtered.toString();
    if (result == text) return newValue;
    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(offset: result.length),
    );
  }
}
