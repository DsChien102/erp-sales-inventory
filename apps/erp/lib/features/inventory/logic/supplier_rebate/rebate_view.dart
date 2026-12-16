import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_models.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';

/// Cờ truyền qua `GoRouterState.extra` khi vừa ghi nhận chiết khấu xong (Q1c, Q2).
class RebateRecorded {
  const RebateRecorded({this.previewInventoryTotal});

  final int? previewInventoryTotal;
}

/// Định dạng số nguyên kiểu nhóm nghìn có dấu chấm; `null` → `'—'` (Q3).
String groupPlain(num? value) {
  if (value == null) return '—';
  return MoneyFormatter.formatMinorPlain(value.round());
}

/// Định dạng số tiền `'1.543.500 đ'`; `null` → `'—'` (server che số) (Q3).
String formatVnd(num? value) {
  if (value == null) return '—';
  return '${groupPlain(value)} đ';
}

/// Chuỗi chênh so với đề xuất: `'Bằng đề xuất'` hoặc `'−143.500 đ'` / `'+50.000 đ'` (Q3a, D1).
String rebateAmountDiffText(int amount, int proposed) {
  final diff = amount - proposed;
  if (diff == 0) return 'Bằng đề xuất';
  return '${diff < 0 ? '\u2212' : '+'}${formatVnd(diff.abs())}';
}

/// Dòng căn cứ dưới thẻ số tiền iPhone (Q3b — `supplier.js:383`).
String rebateBasisLine(RebatePreview p) {
  final uom = p.uom ?? '';
  final uomSuffix = uom.isEmpty ? '' : ' $uom';
  return '${formatPercent(p.rebatePercent)}% × ${formatVnd(p.baseAmountVnd)} tiền mua'
      ' · đã mua ${formatProgramQuantity(p.progressQty)} / ${formatProgramQuantity(p.targetQty)}$uomSuffix'
      ' · ${p.supplierName}';
}

/// Số dòng sản phẩm có giá vốn bình quân thay đổi (Q3c).
int rebateAvgChangedCount(List<RebateAllocation> allocations) {
  return allocations
      .where(
        (a) =>
            a.avgCostBefore != null &&
            a.avgCostAfter != null &&
            a.avgCostAfter != a.avgCostBefore,
      )
      .length;
}

/// Nội dung toast sau khi ghi nhận chiết khấu thành công trên web (Q3c, B10).
String rebateRecordedToast(RecordedRebate r) {
  final base = 'Đã ghi nhận chiết khấu ${formatVnd(r.rebateAmountVnd)}';
  final n = rebateAvgChangedCount(r.allocations);
  if (n == 0) return base;
  return '$base · bình quân $n sản phẩm đã giảm';
}

/// Câu mô tả dưới tiêu đề hộp kết quả web (Q3d — `rebate-result-web.js:26`).
String rebateResultSentence(String supplier, String program, int? amount) {
  return '${formatVnd(amount)} từ $supplier cho chương trình "$program".';
}

/// Giá vốn bình quân cũ → mới trên bảng web (Q3e).
String rebateAvgText(num? before, num? after) {
  return '${groupPlain(before)} → ${groupPlain(after)}';
}

/// Dòng giá vốn bình quân cũ → mới trên thẻ phân bổ iPhone (Q3e).
String rebateAvgLine(num? before, num? after, String uom) {
  return 'Bình quân ${groupPlain(before)} → ${groupPlain(after)} đ/$uom';
}

/// Số sản phẩm có phần giảm giá trị tồn > 0 trong hộp / sheet xác nhận (Q3f).
int rebateConfirmProductCount(RebatePreview p) {
  return p.allocations.where((a) => (a.inventoryPartVnd ?? 0) > 0).length;
}
