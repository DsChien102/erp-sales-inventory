import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';

/// "2026-12-01" → "01/12/2026" (sai dạng → trả nguyên chuỗi).
String receiptDateLabel(String iso) {
  final parts = iso.split('-');
  if (parts.length != 3) return iso;
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null) return iso;
  return '${d.toString().padLeft(2, '0')}/${m.toString().padLeft(2, '0')}/${y.toString().padLeft(4, '0')}';
}

/// "2026-12-01" → (day: "01", month: "Th12") (Tháng không đệm 0 — receipt.js:154).
({String day, String month}) receiptDateBox(String iso) {
  final parts = iso.split('-');
  if (parts.length != 3) return (day: iso, month: '');
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (m == null || d == null) return (day: iso, month: '');
  return (day: d.toString().padLeft(2, '0'), month: 'Th$m');
}

/// Rút gọn tên NCC cho sổ iPhone (receipt.js:138).
String shortSupplierName(String name) => name
    .replaceFirst(RegExp(r'^Công ty (TNHH|CP) '), '')
    .replaceFirst(RegExp(r'^Đại lý '), '');

/// "3 dòng · 2 lô" / "1 dòng · không theo lô" (lots == 0).
String receiptLotsLabel(int lines, int lots) =>
    lots > 0 ? '$lines dòng · $lots lô' : '$lines dòng · không theo lô';

/// Câu ưu đãi trên dòng phiếu (receipt.js:60).
String? receiptOfferText(ReceiptDetailLine l) {
  final parts = <String>[];
  final pct = l.tierDiscountPercent;
  if (pct != null && pct > 0) {
    parts.add('Giảm ${formatQuantity(pct)}%');
  }
  if (l.freeQty > 0) {
    parts.add('tặng ${formatQuantity(l.freeQty)} ${l.unitName}');
  }
  if (l.programKind == ProgramKind.volumeRebate &&
      (l.programName?.isNotEmpty ?? false)) {
    parts.add('Tính vào ${l.programName}');
  }
  return parts.isEmpty ? null : parts.join(' · ');
}

/// `0` → `"0"`, khác `0` → `"<sign><116.984>"`.
String signedAmount(int v, String sign) =>
    v == 0 ? '0' : '$sign${MoneyFormatter.formatMinorPlain(v)}';
