import '../data/models.dart';
import 'edit_product_unit_price_band_state.dart';

/// "+28% so với giá cơ sở". `base <= 0` hoặc thiếu giá → null (ẩn dòng phụ).
String? percentOverBase(int? price, double base) {
  if (base <= 0 || price == null) return null;
  final n = ((price / base - 1) * 100).round();
  final sign = n < 0 ? '−' : '+';
  return '$sign${n.abs()}% so với giá cơ sở';
}

/// Tỷ lệ hiện trong ô: null → "", số nguyên → "25", lẻ → "12,5" (tối đa 2 chữ số).
/// Không kiểm "là số nguyên" trước: `0.07 * 100 = 7.000000000000001` phải ra "7".
String formatMarginInput(double? v) {
  if (v == null) return '';
  var s = v.toStringAsFixed(2);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  }
  return s.replaceAll('.', ',');
}

/// Nhận "12,5" và "12.5"; rỗng / không phải số → null.
double? parseMarginInput(String s) {
  final t = s.trim().replaceAll(',', '.');
  if (t.isEmpty) return null;
  return double.tryParse(t);
}

/// Lý do không áp được khung cửa hàng (null khi áp được). Hiện như câu ghi chú, không phải lỗi.
String? storeRuleUnavailableMessage(EditProductUnitPriceBandLoaded s) {
  final sg = s.suggestion;
  if (sg.canSuggest) return null;
  if (s.suggestionFailed) return 'Không thể tải gợi ý giá.';
  if (sg.basePrice <= 0) {
    return 'Chưa có Giá cơ sở. Khung sẽ được lưu và tự tính giá khi có Giá cơ sở.';
  }
  if (sg.storePriceRuleId == null) {
    return 'Cửa hàng chưa cấu hình khung giá. Khung sẽ được lưu và tự tính giá khi cửa hàng có khung giá.';
  }
  return 'Khung giá cửa hàng đang không hoạt động. Khung sẽ được lưu và tự tính giá khi khung giá cửa hàng hoạt động lại.';
}

/// Đơn vị cơ sở, rồi đang hoạt động, rồi đã tắt; trong nhóm giữ thứ tự máy chủ.
List<ProductUnitPriceBandRowDto> sortedPriceBandRows(List<ProductUnitPriceBandRowDto> rows) {
  int rank(ProductUnitPriceBandRowDto r) => r.isBaseUnit && r.isActive ? 0 : (r.isActive ? 1 : 2);
  final indexed = [for (var i = 0; i < rows.length; i++) (i, rows[i])];
  indexed.sort((a, b) {
    final c = rank(a.$2).compareTo(rank(b.$2));
    return c != 0 ? c : a.$1.compareTo(b.$1);
  });
  return [for (final e in indexed) e.$2];
}

/// Cột "Giá cơ sở" của SP-12 (Q18): giá của dòng; thiếu thì chỉ đơn vị cơ sở lấy giá cơ sở
/// của sản phẩm (đơn vị quy đổi không mượn giá của đơn vị cơ sở).
double? bandRowBasePrice(ProductUnitPriceBandRowDto row, double? productBasePrice) =>
    row.basePrice ?? (row.isBaseUnit ? productBasePrice : null);

/// Nhãn khung chờ (Q17); null khi khung không chờ. `ruleBased` khi sản phẩm đã có giá cơ sở
/// là chờ khung cửa hàng, còn lại là chờ giá cơ sở. [short]: chữ ngắn của iPhone.
String? pendingBandLabel(
  ProductUnitPriceBandRowDto row,
  double? productBasePrice, {
  required bool short,
}) {
  if (!row.isPending) return null;
  final hasBasePrice = (productBasePrice ?? 0) > 0;
  if (row.sourceType == PriceBandSourceType.ruleBased && hasBasePrice) {
    return short ? 'Chờ khung cửa hàng' : 'Chờ khung giá cửa hàng';
  }
  return short ? 'Chờ giá cơ sở' : 'Đã cấu hình – chờ Giá cơ sở';
}
