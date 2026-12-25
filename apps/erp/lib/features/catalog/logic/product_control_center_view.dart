import 'package:c45_design_system/design_system.dart';

import '../data/models.dart';
import 'product_change_history_labels.dart';

/// Chữ hiển thị của PCC (hàm thuần, theo prototype `app/pcc.js` / `app/pcc-web.js`).

typedef ProductStatusBadge = ({String label, VComponentTone tone});

/// [loaded] = đã có dữ liệu; chưa có thì không có nhãn.
ProductStatusBadge? productStatusBadge({
  required bool loaded,
  required ProductBusinessStatus status,
  required bool ready,
}) {
  if (!loaded) return null;
  if (status == ProductBusinessStatus.inactive) {
    return (label: 'Ngừng KD', tone: VComponentTone.neutral);
  }
  return ready
      ? (label: 'Sẵn sàng bán', tone: VComponentTone.success)
      : (label: 'Thiếu dữ liệu', tone: VComponentTone.danger);
}

/// Mục chặn bắt buộc: thiếu ảnh chỉ là mục nên bổ sung.
List<ReadinessBlockerDto> productRequiredBlockers(ReadinessSummaryDto summary) => [
  for (final b in summary.blockers)
    if (b.code != 'missing_image') b,
];

int productRequiredBlockerCount(ReadinessSummaryDto summary) =>
    productRequiredBlockers(summary).length;

String? productChecklistCta(String code) => switch (code) {
  'missing_base_unit' => 'Thiết lập đơn vị',
  'missing_image' => 'Quản lý ảnh',
  'missing_price' => 'Thiết lập giá cơ sở',
  'missing_price_band' => 'Thiết lập giá',
  'missing_required_custom_fields' => 'Cập nhật trường',
  _ => null,
};

String productDangerSubtitle(ProductBusinessStatus status) =>
    status == ProductBusinessStatus.inactive
    ? 'Kinh doanh lại · Xoá sản phẩm'
    : 'Ngừng kinh doanh · Xoá sản phẩm';

String _money(num? value) => value == null ? '--' : '${VMoneyValidator.format(value.round())} đ';

String productProfileStockText(ProductStockCardDto stock) {
  final unit = stock.unitName ?? 'cơ sở';
  if (stock.isMissing) return 'Tồn ($unit): Chưa thiết lập';
  return 'Tồn ($unit): ${stock.quantity ?? 0}${stock.isOutOfStock ? ' (Hết hàng)' : ''}';
}

String productListPriceText(ProductPriceBandCardDto band) {
  if (band.isMissing || band.isPendingCalculation || band.listAfterVat == null) {
    return 'Giá niêm yết: --';
  }
  return 'Giá niêm yết: ${_money(band.listAfterVat)}';
}

/// "Giá riêng" hoặc tên khung giá cửa hàng đang áp.
String? _priceBandMeta(ProductPriceBandCardDto band) {
  if (band.isCustomOverride) return 'Giá riêng';
  final rule = band.storePriceRuleName;
  if (band.sourceType == PriceBandSourceType.ruleBased && rule != null && rule.trim().isNotEmpty) {
    return rule;
  }
  return null;
}

String productPriceBandSubtitle(ProductPriceBandCardDto band) {
  if (band.isPendingCalculation) {
    return band.isWaitingStoreRule ? 'Chờ khung giá cửa hàng' : 'Đã cấu hình – chờ Giá cơ sở';
  }
  if (band.isMissing) return band.missingMessage ?? 'Chưa thiết lập khung giá bán';

  final list = 'Niêm yết: ${_money(band.listAfterVat)}';
  final floor = 'Sàn: ${_money(band.floorAfterVat)}';
  final unit = band.unitName?.trim();
  final unitSuffix = unit != null && unit.isNotEmpty ? ' · Đơn vị: $unit' : '';
  final meta = _priceBandMeta(band);
  return '$list · $floor$unitSuffix${meta == null ? '' : ' · $meta'}';
}

String _stockQuantityText(ProductStockCardDto stock) =>
    '${stock.quantity ?? 0}${stock.unitName != null ? ' ${stock.unitName}' : ''}';

enum ProductPccRow { profile, images, units, note, basePrice, priceBand, stock, history }

/// Giá trị bên phải của một dòng iPhone.
typedef ProductRowValue = ({String value, String? sub, bool missing});

ProductRowValue _value(String value, {String? sub, bool missing = false}) =>
    (value: value, sub: sub, missing: missing);

ProductRowValue productNarrowRowValue(ProductControlCenterDto pcc, ProductPccRow row) {
  switch (row) {
    case ProductPccRow.profile:
      final sku = pcc.profile.sku;
      return sku == null || sku.isEmpty ? _value('Chưa có mã SKU', missing: true) : _value(sku);
    case ProductPccRow.images:
      return _value('${pcc.profile.images.length} ảnh');
    case ProductPccRow.units:
      final unit = pcc.units.baseUnitName;
      return pcc.units.isMissing || unit == null ? _value('Thiếu', missing: true) : _value(unit);
    case ProductPccRow.note:
      return _value(pcc.profile.note?.isNotEmpty == true ? 'Đã điền' : 'Chưa có');
    case ProductPccRow.basePrice:
      final amount = pcc.basePrice.amount;
      return pcc.basePrice.isMissing || amount == null
          ? _value('Thiếu', missing: true)
          : _value(_money(amount));
    case ProductPccRow.priceBand:
      final band = pcc.priceBand;
      if (band.isPendingCalculation) {
        return _value(
          band.isWaitingStoreRule ? 'Chờ khung cửa hàng' : 'Chờ giá cơ sở',
          sub: 'Đã cấu hình',
        );
      }
      if (band.isMissing || band.listAfterVat == null) return _value('Thiếu', missing: true);
      final meta = _priceBandMeta(band);
      return _value(
        _money(band.listAfterVat),
        sub: 'Sàn ${_money(band.floorAfterVat)}${meta == null ? '' : ' · $meta'}',
      );
    case ProductPccRow.stock:
      return _value(_stockQuantityText(pcc.stock));
    case ProductPccRow.history:
      if (pcc.changeHistoryPreview.isEmpty) return _value('Chưa có');
      final latest = pcc.changeHistoryPreview.first;
      final at = VDateTime.toIct(latest.occurredAt);
      return _value(
        '${_two(at.day)}/${_two(at.month)}',
        sub: formatProductChangeHistorySummary(
          summary: latest.summary,
          changeType: latest.changeType,
        ),
      );
  }
}

String _two(int value) => value.toString().padLeft(2, '0');

int _filledCount(CustomFieldGroupCardDto group) =>
    group.fields.where((f) => f.displayValue != null && f.displayValue!.isNotEmpty).length;

ProductRowValue productNarrowGroupValue(CustomFieldGroupCardDto group) => _value(
  '${_filledCount(group)}/${group.fields.length}',
  sub: group.hasRequiredMissing ? 'Thiếu thông tin bắt buộc' : null,
  missing: group.hasRequiredMissing,
);

String productGroupFilledText(CustomFieldGroupCardDto group) =>
    '${_filledCount(group)}/${group.fields.length} trường đã điền';

/// Dòng phụ của một dòng trong ngăn web.
String productWebRowSubtitle(ProductControlCenterDto pcc, ProductPccRow row) {
  switch (row) {
    case ProductPccRow.profile:
      return '${pcc.profile.sku ?? 'Chưa có mã SKU'} · ${pcc.profile.barcode ?? 'Chưa có mã vạch'}';
    case ProductPccRow.images:
      return '${pcc.profile.images.length} ảnh';
    case ProductPccRow.units:
      return pcc.units.isMissing
          ? (pcc.units.missingMessage ?? 'Chưa thiết lập')
          : pcc.units.baseUnitName ?? 'Chưa thiết lập';
    case ProductPccRow.note:
      return pcc.profile.note?.isNotEmpty == true ? 'Đã điền ghi chú' : 'Chưa có ghi chú';
    case ProductPccRow.basePrice:
      return pcc.basePrice.isMissing
          ? (pcc.basePrice.missingMessage ?? 'Chưa thiết lập')
          : _money(pcc.basePrice.amount);
    case ProductPccRow.priceBand:
      return productPriceBandSubtitle(pcc.priceBand);
    case ProductPccRow.stock:
      return '${_stockQuantityText(pcc.stock)}${pcc.stock.isOutOfStock ? ' (Hết hàng)' : ''}';
    case ProductPccRow.history:
      if (pcc.changeHistoryPreview.isEmpty) return 'Chưa có lịch sử';
      final latest = pcc.changeHistoryPreview.first;
      final summary = formatProductChangeHistorySummary(
        summary: latest.summary,
        changeType: latest.changeType,
      );
      final at = VDateTime.toIct(latest.occurredAt);
      return '$summary · ${at.year}-${_two(at.month)}-${_two(at.day)}';
  }
}
