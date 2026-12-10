import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/logic/product_list_filter.dart';
import 'package:erp/features/catalog/logic/product_list_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/paged_product_repository.dart';

CustomFieldListValueDto _cf(String name, String value, {String type = 'text'}) =>
    CustomFieldListValueDto(
      fieldId: name,
      groupId: 'g',
      groupName: 'Nhóm',
      fieldName: name,
      fieldType: type,
      displayValue: value,
      sortOrder: 0,
    );

void main() {
  test('filterOf round-trips every filter', () {
    for (final f in ProductListFilter.values) {
      expect(productListFilterOf(productListCriteria(f)), f, reason: f.name);
    }
  });

  test('criteria keeps keyword, default sort', () {
    final c = productListCriteria(ProductListFilter.incomplete, keyword: 'amox');
    expect(c.keyword, 'amox');
    expect(c.sortOrder, ProductSortOrder.updatedAtDesc);
    expect(c.businessStatuses, {ProductBusinessStatus.active, ProductBusinessStatus.inactive});
  });

  test('stock criteria uses server filter', () {
    final c = productListCriteria(ProductListFilter.inStock);
    expect(c.stockFilter, ProductStockFilter.inStock);
    expect(c.readinessFilter, isNull);
    expect(c.businessStatuses, {ProductBusinessStatus.active, ProductBusinessStatus.inactive});
  });

  test('copyWith can clear nullable fields and keeps the rest', () {
    final c = productListCriteria(ProductListFilter.outOfStock, keyword: 'amox');
    final cleared = c.copyWith(keyword: () => null);
    expect(cleared.keyword, isNull);
    expect(cleared.stockFilter, ProductStockFilter.outOfStock);
    expect(c.copyWith(stockFilter: () => null).stockFilter, isNull);
  });

  test('empty copy', () {
    expect(productListEmptyCopy(filter: ProductListFilter.all, hasProducts: false), (
      title: 'Chưa có sản phẩm nào được tạo',
      description: null,
      showCreate: true,
    ));
    expect(productListEmptyCopy(filter: ProductListFilter.incomplete, hasProducts: true), (
      title: 'Không có sản phẩm "Thiếu dữ liệu"',
      description: null,
      showCreate: false,
    ));
    expect(productListEmptyCopy(filter: ProductListFilter.all, hasProducts: true), (
      title: 'Không tìm thấy sản phẩm',
      description: 'Hãy thử tìm kiếm với từ khóa khác hoặc tạo sản phẩm mới.',
      showCreate: false,
    ));
  });

  test('stock text web / narrow', () {
    final unknown = listItem(1, stock: null);
    expect(productStockText(unknown), (text: 'Chưa TL tồn', tone: ProductStockTone.muted));
    expect(productStockTextNarrow(unknown), (text: 'Chưa TL tồn', tone: ProductStockTone.muted));

    final out = listItem(1, stock: 0);
    expect(productStockText(out), (text: 'Hết', tone: ProductStockTone.out));
    expect(productStockTextNarrow(out), (text: 'Hết hàng', tone: ProductStockTone.out));

    final some = listItem(1, stock: 24, unit: 'Hộp');
    expect(productStockText(some), (text: '24', tone: ProductStockTone.normal));
    expect(productStockTextNarrow(some), (text: '24 hộp', tone: ProductStockTone.normal));

    expect(productStockTextNarrow(listItem(1, stock: 24, unit: null)), (
      text: '24',
      tone: ProductStockTone.normal,
    ));
  });

  test('custom field number text', () {
    expect(productCustomFieldValueText(_cf('a', '1500', type: 'number')), '1,500');
    expect(productCustomFieldValueText(_cf('a', '2.5', type: 'number')), '2.5');
    expect(productCustomFieldValueText(_cf('a', 'Viên nén')), 'Viên nén');
  });

  test('subtitle joins trade name and fields', () {
    final item = listItem(
      1,
      tradeName: 'Amoxi-Vet 500',
      customFields: [_cf('Dạng bào chế', 'Viên nén'), _cf('Hàm lượng (mg)', '500', type: 'number')],
    );
    expect(
      productListSubtitle(item),
      'Amoxi-Vet 500 · Dạng bào chế: Viên nén · Hàm lượng (mg): 500',
    );
    expect(productListSubtitle(listItem(1)), '');
  });
}
