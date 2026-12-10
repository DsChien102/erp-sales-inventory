import 'package:erp/features/catalog/presentation/routing/product_pcc_base.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('base', () {
    expect(productPccBase('/products/items/p1/checklist'), '/products/items/p1');
    expect(productPccBase('/products/items/p1/view/checklist'), '/products/items/p1/view');
    expect(productPccBase('/products/items/p1?x=1'), '/products/items/p1');
    expect(productPccBase('/products/items/p1/view'), '/products/items/p1/view');
  });
}
