enum SalesPriceAdjustMode { unitPrice, amountOff, percentOff }

/// Đọc ô nhập điều chỉnh giá:
/// - `unitPrice` / `amountOff`: số nguyên minor (bỏ `.` và khoảng trắng); sai → `null`.
/// - `percentOff`: **basis point** (0…10000), nhận `,` hoặc `.`, tối đa 2 chữ số thập phân; sai → `null`.
int? parsePriceAdjustInput(String raw, SalesPriceAdjustMode mode) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;

  if (mode == SalesPriceAdjustMode.percentOff) {
    final normalized = trimmed.replaceAll(' ', '').replaceAll(',', '.');
    final match = RegExp(r'^(\d{1,3})(?:\.(\d{1,2}))?$').firstMatch(normalized);
    if (match == null) return null;
    final whole = int.tryParse(match.group(1)!);
    if (whole == null) return null;
    final fracStr = (match.group(2) ?? '').padRight(2, '0');
    final frac = int.tryParse(fracStr) ?? 0;
    final bp = whole * 100 + frac;
    if (bp < 0 || bp > 10000) return null;
    return bp;
  }

  final cleaned = trimmed.replaceAll('.', '').replaceAll(' ', '');
  if (!RegExp(r'^\d+$').hasMatch(cleaned)) return null;
  return int.tryParse(cleaned);
}

/// Xem trước đơn giá sau điều chỉnh khớp với `evaluate_sales_manual_price` phía máy chủ.
/// - `input == null` → `null`
/// - `unitPrice`: `input`
/// - `amountOff`: `listMinor - input`; nếu `input > listMinor` → `null` (Q19)
/// - `percentOff`: `listMinor * (10000 - input) ~/ 10000` (chia nguyên như máy chủ, Q18)
int? previewManualUnitPriceMinor({
  required SalesPriceAdjustMode mode,
  required int? input,
  required int listMinor,
}) {
  if (input == null || input < 0) return null;
  switch (mode) {
    case SalesPriceAdjustMode.unitPrice:
      return input;
    case SalesPriceAdjustMode.amountOff:
      if (input > listMinor) return null;
      return listMinor - input;
    case SalesPriceAdjustMode.percentOff:
      if (input > 10000) return null;
      return listMinor * (10000 - input) ~/ 10000;
  }
}

/// Câu thông báo tiếng Việt khi từ chối áp giá thủ công (Q20).
String salesManualPriceBlockedMessage(String? code) => switch (code) {
  'MANUAL_PRICE_INVALID' => 'Giá điều chỉnh không hợp lệ.',
  'CUSTOMER_INVALID' => 'Khách hàng không còn hợp lệ để áp giá.',
  'PRODUCT_PRICE_INVALID' => 'Sản phẩm hoặc đơn vị không còn bán được.',
  _ => 'Không thể áp dụng giá này.',
};
