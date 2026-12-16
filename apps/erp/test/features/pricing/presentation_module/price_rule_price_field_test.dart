// T4-F3 Q9: tiền dấu chấm (PriceRuleDottedMoneyFormatter + PriceRuleMoneyMaxFormatter).
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/presentation/widgets/price_rule_price_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PriceRuleMoneySelectionClampFormatter keeps selection in text bounds', () {
    const formatter = PriceRuleMoneySelectionClampFormatter();

    const value = TextEditingValue(
      text: '',
      selection: TextSelection(baseOffset: 0, extentOffset: 17),
    );

    final result = formatter.formatEditUpdate(value, value);

    expect(result.text, isEmpty);
    expect(result.selection.baseOffset, 0);
    expect(result.selection.extentOffset, 0);
  });

  test('PriceRuleMoneyMaxFormatter rejects numbers exceeding 32-bit int max', () {
    const formatter = PriceRuleMoneyMaxFormatter(2147483647);

    const oldVal = TextEditingValue(text: '2.147.483.647');
    const newVal = TextEditingValue(text: '2.147.483.648');

    final result = formatter.formatEditUpdate(oldVal, newVal);
    expect(result.text, '2.147.483.647');
  });

  testWidgets('dotted grouping and caret', (tester) async {
    final controller = TextEditingController();
    int? lastValue;

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: PriceRuleHeroPriceField(
            controller: controller,
            onChanged: (v) => lastValue = v,
          ),
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('input_price_rule_price')), '105000');
    await tester.pump();

    expect(controller.text, '105.000');
    expect(controller.selection, const TextSelection.collapsed(offset: 7));
    expect(lastValue, 105000);

    // Chèn '9' giữa '105' và '.000' -> '1.059.000', con trỏ ngay sau '9' (offset 5)
    const formatter = PriceRuleDottedMoneyFormatter();
    final inserted = formatter.formatEditUpdate(
      const TextEditingValue(
        text: '105.000',
        selection: TextSelection.collapsed(offset: 3),
      ),
      const TextEditingValue(
        text: '1059.000',
        selection: TextSelection.collapsed(offset: 4),
      ),
    );
    expect(inserted.text, '1.059.000');
    expect(inserted.selection, const TextSelection.collapsed(offset: 5));
  });

  testWidgets('max clamps', (tester) async {
    final controller = TextEditingController(text: '2.147.483.647');
    int? lastValue;

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: PriceRuleHeroPriceField(
            controller: controller,
            onChanged: (v) => lastValue = v,
          ),
        ),
      ),
    );

    await tester.enterText(
      find.byKey(const Key('input_price_rule_price')),
      '2147483648',
    );
    await tester.pump();

    expect(controller.text, '2.147.483.647');
    expect(lastValue, isNull);
  });
}
