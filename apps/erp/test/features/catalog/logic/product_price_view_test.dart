import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/logic/edit_product_unit_price_band_state.dart';
import 'package:erp/features/catalog/logic/product_price_view.dart';
import 'package:flutter_test/flutter_test.dart';

EditProductUnitPriceBandLoaded _loaded({
  bool canSuggest = false,
  double base = 0,
  String? ruleId,
  bool failed = false,
}) =>
    EditProductUnitPriceBandLoaded(
      suggestion: ProductUnitPriceSuggestionDto(
        productId: 'p',
        basePrice: base,
        currency: 'VND',
        canSuggest: canSuggest,
        storePriceRuleId: ruleId,
      ),
      selectedType: PriceBandCalculationType.storeRule,
      suggestionFailed: failed,
    );

ProductUnitPriceBandRowDto _row(String name, {bool base = false, bool active = true}) =>
    ProductUnitPriceBandRowDto(
      productUnitId: name,
      unitName: name,
      isBaseUnit: base,
      isActive: active,
      isMissing: false,
    );

ProductUnitPriceBandRowDto _band({PriceBandSourceType? type, int? list, int? floor, bool active = true}) =>
    ProductUnitPriceBandRowDto(
      productUnitId: 'u',
      unitName: 'u',
      isBaseUnit: false,
      isActive: active,
      isMissing: false,
      sourceType: type,
      listAfterVat: list,
      floorAfterVat: floor,
    );

void main() {
  test('percent_over_base', () {
    expect(percentOverBase(102400, 80000), '+28% so với giá cơ sở');
    expect(percentOverBase(72000, 80000), '−10% so với giá cơ sở');
    expect(percentOverBase(100, 0), isNull);
    expect(percentOverBase(null, 80000), isNull);
  });

  test('margin_format_parse', () {
    expect(formatMarginInput(null), '');
    expect(formatMarginInput(0), '0');
    expect(formatMarginInput(25), '25');
    expect(formatMarginInput(12.5), '12,5');
    expect(formatMarginInput(12.345), '12,35');
    expect(formatMarginInput(0.07 * 100), '7');
    expect(formatMarginInput(0.125 * 100), '12,5');
    expect(parseMarginInput('12,5'), 12.5);
    expect(parseMarginInput('12.5'), 12.5);
    expect(parseMarginInput(''), isNull);
    expect(parseMarginInput('a'), isNull);
  });

  test('store_unavailable', () {
    expect(storeRuleUnavailableMessage(_loaded(canSuggest: true)), isNull);
    expect(storeRuleUnavailableMessage(_loaded(failed: true)), 'Không thể tải gợi ý giá.');
    expect(
      storeRuleUnavailableMessage(_loaded()),
      'Chưa có Giá cơ sở. Khung sẽ được lưu và tự tính giá khi có Giá cơ sở.',
    );
    expect(storeRuleUnavailableMessage(_loaded(base: 100)), startsWith('Cửa hàng chưa cấu hình khung giá. Khung sẽ được lưu'));
    expect(
      storeRuleUnavailableMessage(_loaded(base: 100, ruleId: 'r')),
      startsWith('Khung giá cửa hàng đang không hoạt động. Khung sẽ được lưu'),
    );
  });

  test('sorted_rows', () {
    final out = sortedPriceBandRows([_row('thùng'), _row('két', active: false), _row('hộp', base: true)]);
    expect(out.map((r) => r.unitName), ['hộp', 'thùng', 'két']);
  });

  test('is_pending', () {
    expect(_band(type: PriceBandSourceType.customConfig, list: 0, floor: 0).isPending, isTrue);
    expect(_band(type: PriceBandSourceType.ruleBased, list: 0).isPending, isTrue);
    expect(_band(type: PriceBandSourceType.manual, list: 0).isPending, isFalse);
    expect(_band(type: PriceBandSourceType.customConfig, list: 102400).isPending, isFalse);
    expect(_band(list: 0).isPending, isFalse);
    expect(_band(type: PriceBandSourceType.customConfig, list: 0, active: false).isPending, isFalse);
  });

  test('auto_floor_zero_is_none', () {
    expect(_band(type: PriceBandSourceType.customConfig, list: 100, floor: 0).displayFloorAfterVat, isNull);
    expect(_band(type: PriceBandSourceType.manual, list: 100, floor: 0).displayFloorAfterVat, 0);
    expect(_band(type: PriceBandSourceType.customConfig, list: 100, floor: 80).displayFloorAfterVat, 80);
  });
}
