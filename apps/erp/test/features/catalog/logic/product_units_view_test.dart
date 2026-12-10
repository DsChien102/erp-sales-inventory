import 'package:erp/features/catalog/logic/product_units_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rate', () {
    expect(formatConversionRate(20), '20');
    expect(formatConversionRate(2.5), '2.5');
  });

  test('footer_enabled', () {
    bool f({bool persisted = false, bool editingBase = false, String baseInput = '', String base = '', bool adding = false, String conv = ''}) =>
        unitsFooterSaveEnabled(persisted: persisted, editingBase: editingBase, baseInput: baseInput, baseName: base, adding: adding, convName: conv);
    expect(f(), isFalse);
    expect(f(persisted: true), isTrue);
    expect(f(adding: true, conv: ' '), isFalse);
    expect(f(adding: true, conv: 'Thùng'), isTrue);
    expect(f(editingBase: true, baseInput: 'HỘP', base: 'hộp'), isFalse);
    expect(f(editingBase: true, baseInput: 'Hộp', base: ''), isTrue);
  });
}
