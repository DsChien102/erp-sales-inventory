import 'package:erp/features/inventory/data/models/lot_date.dart';
import 'package:erp/features/inventory/presentation/patterns/lot_date_input_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const formatter = LotDateInputFormatter();

  TextEditingValue value(String text, [int? cursor]) => TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: cursor ?? text.length),
      );

  /// Gõ từng phím vào cuối ô.
  String type(String keys, {String from = ''}) {
    var v = value(from);
    for (final k in keys.split('')) {
      v = formatter.formatEditUpdate(v, value(v.text + k));
      expect(v.selection.baseOffset, v.text.length);
    }
    return v.text;
  }

  String backspace(String text) => formatter
      .formatEditUpdate(value(text), value(text.substring(0, text.length - 1)))
      .text;

  test('adds_slash_after_day_and_month', () {
    expect(type('30'), '30/');
    expect(type('3006'), '30/06/');
    expect(type('30062027'), '30/06/2027');
    expect(type('300620279'), '30/06/2027'); // đủ rồi thì thôi
  });

  test('month_or_year_only', () {
    expect(type('062027'), '06/2027');
    expect(type('122027'), '12/2027');
    expect(type('2027'), '2027');
    expect(type('20279'), '2027');
  });

  test('day_20_is_not_mistaken_for_year', () {
    expect(type('20'), '20');
    expect(type('20062027'), '20/06/2027');
    expect(type('20112027'), '20/11/2027');
  });

  test('slash_typed_by_hand', () {
    expect(type('30/06/2027'), '30/06/2027');
    expect(type('06/2027'), '06/2027');
    expect(type('6/2027'), '06/2027');
    expect(type('1/2/2027'), '01/02/2027');
    expect(type('20/6/2027'), '20/06/2027');
  });

  test('single_digit_that_cannot_grow', () {
    expect(type('6'), '06/');
    expect(type('306'), '30/06/');
    expect(type('152'), '15/02/');
  });

  test('letters_ignored', () {
    expect(type('abc'), '');
    expect(type('3a0b/06x2027'), '30/06/2027');
  });

  test('backspace_does_not_get_stuck_on_slash', () {
    expect(backspace('30/06/2'), '30/06/');
    expect(backspace('30/06/'), '30/0');
    expect(backspace('30/'), '3');
    expect(type('1', from: '3'), '31/');
  });

  test('edit_in_the_middle_keeps_cursor', () {
    final v = formatter.formatEditUpdate(
      value('30/06/2027', 1),
      value('3x0/06/2027', 2),
    );
    expect(v.text, '30/06/2027');
    expect(v.selection.baseOffset, 1);
  });

  test('paste', () {
    String paste(String s) =>
        formatter.formatEditUpdate(value(''), value(s)).text;
    expect(paste('30/06/2027'), '30/06/2027');
    expect(paste('30-06-2027'), '30/06/2027');
    expect(paste('2027-06-30'), '30/06/2027');
    expect(paste('2027'), '2027');
  });

  test('every_real_date_can_be_typed_with_digits_only', () {
    String two(int n) => n.toString().padLeft(2, '0');
    for (var year = 2020; year < 2040; year++) {
      expect(type('$year'), '$year');
      for (var month = 1; month <= 12; month++) {
        expect(type('${two(month)}$year'), '${two(month)}/$year');
        final days = DateTime(year, month + 1, 0).day;
        for (var day = 1; day <= days; day++) {
          final text = type('${two(day)}${two(month)}$year');
          expect(text, '${two(day)}/${two(month)}/$year');
          expect(LotDate.tryParseAuto(text)?.precision, DatePrecision.day);
        }
      }
    }
  });
}
