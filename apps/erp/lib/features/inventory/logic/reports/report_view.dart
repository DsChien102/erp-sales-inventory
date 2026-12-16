import 'dart:math' as math;

import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/logic/reports/reports_rules.dart';

String _pad2(int n) => n.toString().padLeft(2, '0');

/// Dòng NXT không có biến động (nhập = 0 và xuất = 0).
bool stockReportRowIdle(StockReportRow r) => r.inQty == 0 && r.outQty == 0;

/// Số sản phẩm có biến động trong kỳ.
int stockReportMovedCount(List<StockReportRow> rows) =>
    rows.where((r) => !stockReportRowIdle(r)).length;

/// Chênh lệch cuối kỳ so với đầu kỳ (`+35`, `−2`); bằng 0 ⇒ `null`.
String? closingDeltaText(StockReportRow r) {
  final d = r.closingQty - r.openingQty;
  if (d == 0) return null;
  return signedQty(d);
}

/// D3: kỳ chứa hôm nay ⇒ `HH:mm`; kỳ đã qua ⇒ `dd/MM` (giờ máy).
String reportAsOfShort(ReportPeriod p, DateTime asOf, DateTime today) {
  final l = asOf.toLocal();
  if (p.includesToday(today)) {
    return '${_pad2(l.hour)}:${_pad2(l.minute)}';
  }
  return '${_pad2(l.day)}/${_pad2(l.month)}';
}

/// D2 + B8: hiện ô/dòng Giá trị cuối kỳ khi không lọc theo lô và có dòng biến động.
/// Không dựa vào `closingValue == null` để vẫn giữ ô hiện `—` khi server che số.
bool stockCardShowsValue(StockCard c, {String? lotId}) =>
    lotId == null && c.rows.isNotEmpty;

/// Tổng tồn cuối kỳ của các lô (dùng cho viên / chip "Tất cả lô").
num stockCardAllLotsQty(List<StockCardLot> lots) =>
    lots.fold<num>(0, (sum, l) => sum + l.closingQty);

/// Nhãn dòng đầu / cuối kỳ trên thẻ kho web: `Tồn đầu kỳ · 01/11/2026`.
String stockCardEdgeLabel(String head, DateTime d) =>
    '$head · ${_pad2(d.day)}/${_pad2(d.month)}/${d.year}';

/// Tiêu đề hộp / trang chi tiết biến động: `Hết hạn KK-261201-02`.
String movementTitle(MovementDetail m) =>
    '${movementLabel(m.movementKind, m.intentType, m.reason)} ${m.source.docCode}';

/// Dòng phụ sản phẩm + lô (nếu theo lô và có mã lô).
String movementProductLine(MovementDetail m) {
  final lot = m.lotCode;
  if (m.product.isLotTracked && lot != null && lot.isNotEmpty) {
    return '${m.product.name} · Lô $lot';
  }
  return m.product.name;
}

/// Mốc cuối trên timeline nguồn: `Tồn giảm 13 hộp` / `Tồn tăng 30 hộp` / `Tồn không đổi`.
String movementChangeText(MovementDetail m) {
  if (m.quantityDelta == 0) return 'Tồn không đổi';
  final abs = formatQuantity(m.quantityDelta.abs().toDouble());
  return m.quantityDelta < 0
      ? 'Tồn giảm $abs ${m.product.uom}'
      : 'Tồn tăng $abs ${m.product.uom}';
}

/// Mô tả mốc cuối: `Số dư sau biến động: 55 hộp`.
String movementBalanceText(MovementDetail m) =>
    'Số dư sau biến động: ${formatQuantity(m.afterQty.toDouble())} ${m.product.uom}';

/// Tỷ lệ phần giữ và phần đổi trên thanh tồn iPhone.
({double keep, double change}) movementMeter(num before, num after) {
  final maxVal = math.max(before, after);
  if (maxVal == 0) return (keep: 1.0, change: 0.0);
  final minVal = math.min(before, after);
  final keep = (minVal / maxVal * 100).round() / 100;
  return (keep: keep, change: 1.0 - keep);
}

/// `−13 hộp` · `+30 hộp` · `0 hộp`.
String movementSignedWithUom(MovementDetail m) =>
    '${signedQty(m.quantityDelta)} ${m.product.uom}';

/// Tiền iPhone không khoảng trắng trước `đ`: `39.856.100đ`, âm `−1.000đ` (U+2212).
String moneyNoSpace(num v) {
  final n = v.round();
  return '${n < 0 ? '−' : ''}${MoneyFormatter.formatMinorPlain(n.abs())}đ';
}

/// Tỷ lệ 3 đoạn trên thanh cầu nối Lãi gộp web (theo doanh thu thuần).
typedef GrossProfitBarShares = ({double cogs, double loss, double after});

/// B1: trả `null` khi `net <= 0` hoặc một phần `< 0` ⇒ ẩn thanh chia đoạn.
GrossProfitBarShares? grossProfitBarShares({
  required int net,
  required int cogs,
  required int loss,
  required int after,
}) {
  if (net <= 0 || cogs < 0 || loss < 0 || after < 0) return null;
  return (cogs: cogs / net, loss: loss / net, after: after / net);
}

/// B1: tỷ lệ độ rộng thanh tỷ trọng giá gốc NCC so với dòng lớn nhất.
double supplierShareOfMax(int landed, int max) {
  if (max <= 0 || landed <= 0) return 0;
  return (landed / max).clamp(0.0, 1.0);
}

/// B1: phần trăm tỷ trọng giá gốc NCC trên tổng (làm tròn nguyên).
int supplierSharePct(int landed, int total) {
  if (total <= 0) return 0;
  return (landed / total * 100).round();
}

/// D3: tiền có dấu iPhone không khoảng trắng trước `đ`: `+4.569.500đ`, `−368.000đ`, `0đ`.
String signedMoneyNoSpace(int v) {
  if (v == 0) return '0đ';
  final sign = v < 0 ? '−' : '+';
  return '$sign${MoneyFormatter.formatMinorPlain(v.abs())}đ';
}

/// D2: lãi âm tô màu `danger`.
bool profitIsNegative(int v) => v < 0;
