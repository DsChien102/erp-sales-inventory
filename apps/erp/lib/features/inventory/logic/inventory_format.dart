/// 106 · 1,5 · 0,25 — không làm tròn số lẻ.
String formatQuantity(double q) {
  if (q == q.roundToDouble()) return q.toInt().toString();
  return q
      .toStringAsFixed(3)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceAll('.', ',');
}

/// Định dạng số lượng kèm đơn vị tính: "41 hộp", "1,5 chai".
String formatStockQuantity(num q, String uom) =>
    '${formatQuantity(q.toDouble())} $uom';

/// Định dạng mốc dữ liệu kiểu "09:41, 01/12/2026" (giờ máy).
String formatStockContextAsOf(DateTime asOf) {
  final l = asOf.toLocal();
  final hh = l.hour.toString().padLeft(2, '0');
  final mm = l.minute.toString().padLeft(2, '0');
  final dd = l.day.toString().padLeft(2, '0');
  final mo = l.month.toString().padLeft(2, '0');
  return '$hh:$mm, $dd/$mo/${l.year}';
}

