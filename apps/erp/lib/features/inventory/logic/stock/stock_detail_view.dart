import 'package:erp/features/inventory/data/models/lot_date.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';

enum StockDetailView { detail, suppliers }

String _two(int v) => v.toString().padLeft(2, '0');

String formatStockAsOfDot(DateTime asOf) {
  final hh = _two(asOf.hour);
  final mm = _two(asOf.minute);
  final dd = _two(asOf.day);
  final mo = _two(asOf.month);
  final yyyy = asOf.year.toString();
  return '$hh:$mm · $dd/$mo/$yyyy';
}

int _lotSortKey(LotDate? d) {
  if (d == null) return 99999999;
  final m = d.month ?? 12;
  final day = d.day ?? 31;
  return d.year * 10000 + m * 100 + day;
}

/// Sắp xếp lô theo HSD tăng dần, trùng HSD xếp theo mã lô (iPhone Q13).
List<StockLot> sortStockLots(List<StockLot> lots) {
  final copy = List<StockLot>.from(lots);
  copy.sort((a, b) {
    final cmp = _lotSortKey(a.expiry).compareTo(_lotSortKey(b.expiry));
    if (cmp != 0) return cmp;
    return a.code.compareTo(b.code);
  });
  return copy;
}

/// Sắp xếp bảng lô web (Q8): hết hạn trước, cận hạn tiếp, giữ nguyên thứ tự gốc trong cùng nhóm.
List<StockLot> webSortLots(List<StockLot> lots) {
  int rank(StockLot l) => l.isExpired ? 0 : (l.isNearExpiry ? 1 : 2);
  final indexed = <(int, StockLot)>[
    for (var i = 0; i < lots.length; i++) (i, lots[i]),
  ];
  indexed.sort((a, b) {
    final cmp = rank(a.$2).compareTo(rank(b.$2));
    if (cmp != 0) return cmp;
    return a.$1.compareTo(b.$1);
  });
  return [for (final item in indexed) item.$2];
}

enum LotTimelineTone { ok, warning, danger }

final class LotTimelineView {
  final String headline;
  final LotTimelineTone tone;
  final double pos;
  final bool expired;
  final String nearStartLabel;
  final String expiryLabel;
  final String todayLabel;
  final String note;
  final num sellable;

  const LotTimelineView({
    required this.headline,
    required this.tone,
    required this.pos,
    required this.expired,
    required this.nearStartLabel,
    required this.expiryLabel,
    required this.todayLabel,
    required this.note,
    required this.sellable,
  });
}

DateTime _lotExpiryEndDate(LotDate d) {
  if (d.day != null && d.month != null) {
    return DateTime.utc(d.year, d.month!, d.day!);
  }
  if (d.month != null) {
    // Ngày 0 của tháng kế = ngày cuối của tháng hiện tại.
    return DateTime.utc(d.year, d.month! + 1, 0);
  }
  return DateTime.utc(d.year, 12, 31);
}

String _ddmm(DateTime d) => '${_two(d.day)}/${_two(d.month)}';

String _ddmmyyyy(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';

/// Thước thời gian tới hạn cho sheet Lô iPhone (Q15).
LotTimelineView? lotTimelineView(
  StockLot lot, {
  required int? nearDays,
  required DateTime today,
}) {
  final expiry = lot.expiry;
  if (expiry == null) return null;

  final n = nearDays ?? 30;
  final todayUtc = DateTime.utc(today.year, today.month, today.day);
  final end = _lotExpiryEndDate(expiry);
  final nearStart = end.subtract(Duration(days: n));
  final left = end.difference(todayUtc).inDays;
  final expired = lot.isExpired;
  final tone = expired
      ? LotTimelineTone.danger
      : lot.isNearExpiry
          ? LotTimelineTone.warning
          : LotTimelineTone.ok;

  final total = (expired ? 4 : 3) * n;
  final double pos;
  if (total <= 0) {
    pos = expired ? 1.0 : (left <= 0 ? 1.0 : 0.0);
  } else {
    final daysSinceNearStart = todayUtc.difference(nearStart).inDays;
    final raw = (daysSinceNearStart + 2 * n) / total;
    pos = raw.clamp(0.0, 1.0);
  }

  final headline = expired ? 'Đã hết hạn ${-left} ngày' : 'Còn $left ngày';
  final note = expired
      ? 'lượng của lô này không đủ điều kiện bán.'
      : lot.isNearExpiry
          ? 'vẫn đủ điều kiện bán theo chính sách hiện tại.'
          : 'đủ điều kiện bán.';
  final sellable = expired ? 0 : lot.physical;

  return LotTimelineView(
    headline: headline,
    tone: tone,
    pos: pos,
    expired: expired,
    nearStartLabel: _ddmm(nearStart),
    expiryLabel: _ddmm(end),
    todayLabel: _ddmmyyyy(todayUtc),
    note: note,
    sellable: sellable,
  );
}
