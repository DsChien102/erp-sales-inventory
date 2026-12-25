import 'package:erp/features/pricing/data/models/price_rule_product_option.dart';

/// Parse payload từ `pricing.search_products_for_price_rule` (T4-F4 Q5).
List<PriceRuleProductOption> priceRuleProductOptionsFromJson(Object? payload) {
  if (payload is! Map) {
    return const [];
  }
  final rawItems = payload['items'];
  if (rawItems is! List) {
    return const [];
  }

  final products = <PriceRuleProductOption>[];
  for (final item in rawItems) {
    if (item is! Map) {
      continue;
    }
    final productId = _nonEmptyString(item['product_id']);
    final productName = _nonEmptyString(item['product_name']);
    if (productId == null || productName == null) {
      continue;
    }
    final currencyCode = _nonEmptyString(item['currency_code']) ?? 'VND';
    final rawUnits = item['units'];
    final units = <PriceRuleUnitOption>[];
    if (rawUnits is List) {
      for (final rawUnit in rawUnits) {
        if (rawUnit is! Map) {
          continue;
        }
        final unitId = _nonEmptyString(rawUnit['product_unit_id']);
        final unitName = _nonEmptyString(rawUnit['unit_name']);
        if (unitId == null || unitName == null) {
          continue;
        }
        // BR-05: khung giá chờ lưu giá 0 (TH-02 2.4.3) → coi như chưa có khung giá.
        final listPriceMinor = _asInt(rawUnit['list_price_minor']);
        final hasPriceBand = listPriceMinor != null && listPriceMinor > 0;
        units.add(
          PriceRuleUnitOption(
            productUnitId: unitId,
            unitName: unitName,
            isBase: rawUnit['is_base_unit'] == true,
            listPriceMinor: hasPriceBand ? listPriceMinor : null,
            floorPriceMinor: hasPriceBand
                ? _asInt(rawUnit['floor_price_minor'])
                : null,
            floorPriceHidden:
                hasPriceBand && rawUnit['floor_price_hidden'] == true,
          ),
        );
      }
    }
    products.add(
      PriceRuleProductOption(
        productId: productId,
        productName: productName,
        currencyCode: currencyCode,
        units: List<PriceRuleUnitOption>.unmodifiable(units),
      ),
    );
  }
  return List<PriceRuleProductOption>.unmodifiable(products);
}

String? _nonEmptyString(Object? value) {
  if (value is! String) {
    return null;
  }
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

int? _asInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return null;
}
