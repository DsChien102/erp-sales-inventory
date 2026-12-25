import 'package:erp/features/catalog/logic/product_units_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rate', () {
    expect(formatConversionRate(20), '20');
    expect(formatConversionRate(2.5), '2.5');
  });
}
