import 'package:erp/features/inventory/presentation/goods_receipt/widgets/dot_money_input_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const formatter = DotMoneyInputFormatter();

  TextEditingValue format(String oldText, String newText, {int? cursor}) {
    return formatter.formatEditUpdate(
      TextEditingValue(
        text: oldText,
        selection: TextSelection.collapsed(offset: oldText.length),
      ),
      TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: cursor ?? newText.length),
      ),
    );
  }

  group('DotMoneyInputFormatter', () {
    test('formats 300000 as 300.000', () {
      final result = format('', '300000');
      expect(result.text, '300.000');
      expect(result.selection.baseOffset, 7);
      expect(parseDotMoney(result.text), 300000);
    });

    test('formats incremental typing', () {
      var v = const TextEditingValue();
      for (final ch in ['1', '8', '0', '0', '0', '0']) {
        final next = v.text + ch;
        v = formatter.formatEditUpdate(
          v,
          TextEditingValue(
            text: next,
            selection: TextSelection.collapsed(offset: next.length),
          ),
        );
      }
      expect(v.text, '180.000');
      expect(parseDotMoney(v.text), 180000);
    });

    test('deletes digits and preserves cursor position', () {
      // "300.000" -> user deletes a '0' in the middle -> "30.0000"
      final result = format('300.000', '30.0000', cursor: 2);
      expect(result.text, '300.000');
      expect(result.selection.baseOffset, 2);

      // Delete last digit -> "30.000"
      final shorter = format('300.000', '300.00', cursor: 6);
      expect(shorter.text, '30.000');
      expect(parseDotMoney(shorter.text), 30000);

      // Clear all
      final empty = format('3', '');
      expect(empty.text, '');
      expect(parseDotMoney(empty.text), 0);
    });

    test('handles pasted formatted or non-digit values', () {
      final pasted = format('', '1.250.000 đ');
      expect(pasted.text, '1.250.000');
      expect(parseDotMoney(pasted.text), 1250000);
    });
  });
}
