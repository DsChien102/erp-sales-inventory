import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/logic/product_settings_view.dart';
import 'package:flutter_test/flutter_test.dart';

CustomFieldDefinitionDto _field({
  required CustomFieldType type,
  bool required = false,
  bool search = false,
  bool filter = false,
  bool list = false,
  int sortOrder = 0,
  CustomFieldConfigStatus status = CustomFieldConfigStatus.active,
}) {
  return CustomFieldDefinitionDto(
    fieldId: 'f-$sortOrder',
    groupId: 'g1',
    name: 'Field $sortOrder',
    fieldType: type,
    options: const [],
    isRequired: required,
    isSearchable: search,
    isFilterable: filter,
    displayOnList: list,
    sortOrder: sortOrder,
    status: status,
    hasProductValues: false,
  );
}

CustomFieldGroupConfigDto _group({
  String id = 'g1',
  int fields = 4,
  int required = 1,
  int sortOrder = 0,
  CustomFieldConfigStatus status = CustomFieldConfigStatus.active,
}) {
  return CustomFieldGroupConfigDto(
    groupId: id,
    name: 'Group $id',
    iconKey: '💊',
    sortOrder: sortOrder,
    status: status,
    fieldCount: fields,
    requiredFieldCount: required,
    fields: const [],
  );
}

void main() {
  test('customFieldTypeLabel một bộ tên', () {
    expect(
      CustomFieldType.values.map(customFieldTypeLabel).toList(),
      ['Văn bản', 'Số', 'Ngày', 'Có / không', 'Tuỳ chọn'],
    );
  });

  test('flags / meta / count', () {
    final f = _field(
      type: CustomFieldType.singleSelect,
      required: true,
      search: true,
      filter: true,
      list: true,
    );
    expect(customFieldFlags(f), ['Bắt buộc', 'Tìm kiếm', 'Lọc', 'Hiển thị']);
    expect(
      customFieldMetaShort(f),
      'Tuỳ chọn · Tìm kiếm · Lọc · Hiện ở danh sách',
    );
    expect(
      groupCountText(_group(fields: 4, required: 1), sep: ' • '),
      '4 trường • 1 bắt buộc',
    );
  });

  test('BR-48', () {
    expect(fieldSupportsSearch(CustomFieldType.number), isFalse);
    expect(fieldSupportsSearch(CustomFieldType.singleSelect), isTrue);
    expect(fieldSupportsFilter(CustomFieldType.boolean), isTrue);
    expect(fieldSupportsFilter(CustomFieldType.text), isFalse);
  });

  test('tỷ lệ, chênh, giá ví dụ', () {
    expect(storeRulePercent(0.28, plus: true), '+28.0%');
    expect(storeRulePercent(0.14), '14.0%');
    expect(storeRuleDelta(0.25, 0.28, plus: true), '+25.0% → +28.0%');
    expect(storeRuleDelta(null, 0.2), isNull);
    expect(storeRuleExample(80000, 0.28), 102400);
    expect(storeRuleExample(100000, 0.14), 114000);
  });

  test('nhóm tháng giờ ICT', () {
    expect(
      storeRuleHistoryMonth(DateTime.utc(2026, 10, 31, 18)),
      'Tháng 11/2026',
    );
  });

  test('orderedForDisplay + mergeActiveOrder', () {
    final a = _group(id: 'a', sortOrder: 0, status: CustomFieldConfigStatus.active);
    final b = _group(id: 'b', sortOrder: 1, status: CustomFieldConfigStatus.inactive);
    final c = _group(id: 'c', sortOrder: 2, status: CustomFieldConfigStatus.active);
    final all = [a, b, c];

    final display = orderedForDisplay(
      all,
      isActive: (g) => g.status == CustomFieldConfigStatus.active,
      sortOrder: (g) => g.sortOrder,
    );
    expect(display.map((g) => g.groupId).toList(), ['a', 'c', 'b']);

    expect(
      mergeActiveOrder(
        all,
        ['c', 'a'],
        idOf: (g) => g.groupId,
        isActive: (g) => g.status == CustomFieldConfigStatus.active,
        sortOrder: (g) => g.sortOrder,
      ),
      ['c', 'a', 'b'],
    );
  });

  test('settingsNavIndexOf', () {
    expect(settingsNavIndexOf('/more/product-settings'), 0);
    expect(
      settingsNavIndexOf('/more/product-settings/store-price-rule/history'),
      0,
    );
    expect(
      settingsNavIndexOf('/more/product-settings/custom-fields/g1/upsert-field'),
      1,
    );
  });
}
