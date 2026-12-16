import 'package:erp/core/formatting/money_formatter.dart';
import 'package:flutter/services.dart';

/// Định dạng số nguyên dương nhóm nghìn bằng dấu chấm (`.`), vd `300000` → `300.000`.
class DotMoneyInputFormatter extends TextInputFormatter {
  const DotMoneyInputFormatter();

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

    final parsed = int.tryParse(digits) ?? 0;
    final formatted = MoneyFormatter.formatMinorPlain(parsed);

    final selectionEnd = newValue.selection.extentOffset;
    if (selectionEnd < 0 || selectionEnd > raw.length) {
      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }

    final digitsBeforeCursor =
        raw.substring(0, selectionEnd).replaceAll(RegExp(r'[^0-9]'), '').length;

    // Nếu số 0 ở đầu bị rút gọn (vd "05" -> "5"), giữ đúng số chữ số sau rút gọn.
    final leadingZerosDropped = digits.length - parsed.toString().length;
    final targetDigits =
        (digitsBeforeCursor - leadingZerosDropped).clamp(0, formatted.length);

    var seenDigits = 0;
    var cursor = 0;
    while (cursor < formatted.length && seenDigits < targetDigits) {
      if (formatted.codeUnitAt(cursor) >= 48 &&
          formatted.codeUnitAt(cursor) <= 57) {
        seenDigits++;
      }
      cursor++;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}

/// Chuyển chuỗi tiền đã format dấu chấm (vd `"300.000"`) thành số nguyên.
int parseDotMoney(String text) {
  final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return 0;
  return int.tryParse(digits) ?? 0;
}
