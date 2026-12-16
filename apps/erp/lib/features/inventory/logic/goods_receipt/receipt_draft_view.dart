import 'package:c45_design_system/design_system.dart';
import 'package:equatable/equatable.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_cost_rules.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_line_rules.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_view.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';

/// Lọc / cắt danh sách NCC cho bước 1 (Q2, D2).
///
/// Server đã xếp `last_receipt_date desc nulls last, display_name`.
/// Ô tìm rỗng: tối đa [limit] NCC đầu; NCC đang chọn ([selectedId]) và NCC hệ thống
/// ("Mua lẻ / khác") luôn có mặt (ngoài [limit] thì thêm cuối).
List<ReceiptSupplierOption> recentSuppliers(
  List<ReceiptSupplierOption> all, {
  required String query,
  String? selectedId,
  int limit = 8,
}) {
  final q = VTextNormalizer.normalizeForSearch(query.trim());
  if (q.isNotEmpty) {
    return all
        .where((s) => VTextNormalizer.normalizeForSearch(s.name).contains(q))
        .toList();
  }

  final picked = all.take(limit).toList();
  final pickedIds = picked.map((e) => e.id).toSet();

  for (final s in all) {
    final mustInclude = (selectedId != null && s.id == selectedId) || s.isSystem;
    if (mustInclude && !pickedIds.contains(s.id)) {
      picked.add(s);
      pickedIds.add(s.id);
    }
  }
  return picked;
}

/// Dòng phụ của NCC ở bước 1 (Q2, D1).
String supplierSubtitle(ReceiptSupplierOption s, {required bool narrow}) {
  if (narrow && s.isSystem) {
    return 'Không gắn nhà cung cấp';
  }
  final last = s.lastReceiptDate;
  if (last != null && last.isNotEmpty) {
    return 'Nhập ${receiptDateLabel(last)}';
  }
  return 'Chưa nhập';
}

/// Nhãn trạng thái chương trình trên thẻ NCC bước 1 web (Q2).
({String label, VComponentTone tone})? supplierProgramBadge(
  ReceiptSupplierOption s,
) {
  switch (s.programStatus) {
    case 'REACHED':
      return (label: 'Chương trình đạt mốc', tone: VComponentTone.warning);
    case 'ACTIVE':
      return (label: 'Chương trình đang chạy', tone: VComponentTone.info);
    default:
      return null;
  }
}

/// Câu ưu đãi trên dòng nháp (Q3, B3 — thứ tự `offerText` `receipt.js:60`).
String? draftOfferText(ReceiptLineDraft l) {
  final parts = <String>[];
  if (l.tierPercent != null && l.tierPercent! > 0) {
    parts.add('Giảm ${formatQuantity(l.tierPercent!)}%');
  }
  if (l.freeQty > 0) {
    parts.add('tặng ${formatQuantity(l.freeQty.toDouble())} ${l.unit.name}');
  }
  if (l.hint?.kind == ProgramKind.volumeRebate &&
      l.hint!.programName.isNotEmpty) {
    parts.add('Tính vào ${l.hint!.programName}');
  }
  return parts.isEmpty ? null : parts.join(' · ');
}

/// Dòng mô tả phụ ở iPhone bước 2 (Q3 — `receipt-mobile.js:59`).
String draftLotsMeta(ReceiptLineDraft l) {
  final parts = <String>[
    l.product.isLotTracked ? '${l.lots.length} lô' : 'Không theo lô',
    '${formatQuantity(l.totalQuantity.toDouble())} ${l.unit.name}',
    ?draftOfferText(l),
  ];
  return parts.join(' · ');
}

/// Tiền hàng trước giảm bậc của dòng nháp (Q3).
int draftGross(ReceiptLineDraft l) =>
    (l.paidQuantity * l.unitPriceVnd).round();

/// Thành tiền mua (sau giảm bậc) của dòng nháp (Q3).
int draftPurchase(ReceiptLineDraft l) {
  final gross = draftGross(l);
  final tier = l.tierPercent != null
      ? (gross * l.tierPercent! / 100.0).round()
      : 0;
  return gross - tier;
}

/// Phụ đề `<NCC> · <Số chứng từ>` (bỏ phần rỗng, không hiện "(Chưa có số HĐ)" — B5).
String draftSubtitle(ReceiptDraft d) {
  final parts = <String>[
    if (d.supplier != null && d.supplier!.name.isNotEmpty) d.supplier!.name,
    if (d.docNo.trim().isNotEmpty) d.docNo.trim(),
  ];
  return parts.join(' · ');
}

/// Số dòng còn lỗi ở bước 2 (Q3).
int linesTodoCount(List<ReceiptLineDraft> lines, List<KnownLot> knownLots) {
  var count = 0;
  for (final l in lines) {
    if (lineInvalidReason(l, knownLots: knownLots) != null) count++;
  }
  return count;
}

/// Lý do khoá nút Tiếp tục ở chân bước 2 (Q3).
String? linesFooterReason(
  List<ReceiptLineDraft> lines,
  List<KnownLot> knownLots,
) {
  if (lines.isEmpty) return 'Thêm ít nhất một mặt hàng';
  final todo = linesTodoCount(lines, knownLots);
  if (todo > 0) return 'Còn $todo mặt hàng chưa xử lý';
  return null;
}

/// Tổng số lô của các dòng theo lô (hàng không theo lô không tính — Q3).
int draftLotCount(List<ReceiptLineDraft> lines) {
  var count = 0;
  for (final l in lines) {
    if (l.product.isLotTracked) {
      count += l.lots.length;
    }
  }
  return count;
}

/// Một dòng trong bảng 7 cột `ReceiptCostTable` dùng chung F4 + F5 (Q12).
class ReceiptCostRowView extends Equatable {
  const ReceiptCostRowView({
    required this.name,
    required this.code,
    this.offer,
    required this.lotLines,
    required this.qtyLabel,
    this.freeNote,
    required this.purchase,
    this.tierNote,
    required this.freight,
    required this.discount,
    required this.landed,
    required this.unitCost,
    required this.baseUom,
  });

  final String name;
  final String code;
  final String? offer;
  final List<String> lotLines;
  final String qtyLabel;
  final String? freeNote;
  final int purchase;
  final String? tierNote;
  final int freight;
  final int discount;
  final int? landed;
  final int? unitCost;
  final String baseUom;

  @override
  List<Object?> get props => [
    name,
    code,
    offer,
    lotLines,
    qtyLabel,
    freeNote,
    purchase,
    tierNote,
    freight,
    discount,
    landed,
    unitCost,
    baseUom,
  ];
}

/// Dựng dữ liệu bảng từ phiếu đã ghi (F4 — giữ nguyên chữ / số hiện tại).
List<ReceiptCostRowView> rowsFromDetail(ReceiptDetail detail) {
  return [
    for (final line in detail.lines)
      ReceiptCostRowView(
        name: line.productName,
        code: line.productCode,
        offer: receiptOfferText(line),
        lotLines: line.isLotTracked
            ? [
                for (final lot in line.lots)
                  [
                    lot.lotCode ?? '',
                    if (lot.expiryLabel != null) 'HSD ${lot.expiryLabel}',
                    '${formatQuantity(lot.quantity)} ${line.unitName}',
                  ].join(' · '),
              ]
            : const [],
        qtyLabel: '${formatQuantity(line.receivedQty)} ${line.unitName}',
        freeNote: line.freeQty > 0
            ? 'gồm ${formatQuantity(line.freeQty)} tặng'
            : null,
        purchase: line.purchaseAmountVnd,
        tierNote: null,
        freight: line.allocatedFreightVnd,
        discount: line.allocatedDiscountVnd,
        landed: line.landedAmountVnd,
        unitCost: line.landedUnitCost.round(),
        baseUom: line.baseUom,
      ),
  ];
}

/// Dựng dữ liệu bảng từ nháp + kết quả phân bổ xem trước (F5, Q12).
List<ReceiptCostRowView> rowsFromDraft(
  List<ReceiptLineDraft> lines,
  ReceiptCostBreakdown cost,
) {
  final rows = <ReceiptCostRowView>[];
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    final c = i < cost.lines.length ? cost.lines[i] : null;
    rows.add(
      ReceiptCostRowView(
        name: line.product.name,
        code: line.product.code,
        offer: draftOfferText(line),
        lotLines: line.product.isLotTracked
            ? [
                for (final lot in line.lots)
                  [
                    lot.code.trim(),
                    if (lot.expiryText.trim().isNotEmpty)
                      'HSD ${lot.expiryText.trim()}',
                    '${formatQuantity(lot.quantity.toDouble())} ${line.unit.name}',
                  ].join(' · '),
              ]
            : const [],
        qtyLabel: '${formatQuantity(line.totalQuantity.toDouble())} ${line.unit.name}',
        freeNote: line.freeQty > 0
            ? 'gồm ${formatQuantity(line.freeQty.toDouble())} tặng'
            : null,
        purchase: c?.purchase ?? draftPurchase(line),
        tierNote: (c != null && c.tierDiscount > 0)
            ? 'đã giảm ${MoneyFormatter.formatMinorPlain(c.tierDiscount)}'
            : null,
        freight: c?.freight ?? 0,
        discount: c?.discount ?? 0,
        landed: cost.discountTooLarge ? null : c?.landed,
        unitCost: cost.discountTooLarge ? null : c?.landedUnitCost.round(),
        baseUom: line.product.baseUom,
      ),
    );
  }
  return rows;
}
