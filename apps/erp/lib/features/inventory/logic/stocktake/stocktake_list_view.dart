import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';

enum StocktakeResultTone { success, secondary, warning, muted }

bool stocktakeIsOpen(StocktakeListRow r) =>
    r.status == StocktakeStatus.counting || r.status == StocktakeStatus.recount;

({List<StocktakeListRow> open, List<StocktakeListRow> closed}) stocktakeGroups(
  List<StocktakeListRow> rows,
) {
  final open = <StocktakeListRow>[];
  final closed = <StocktakeListRow>[];
  for (final r in rows) {
    if (stocktakeIsOpen(r)) {
      open.add(r);
    } else {
      closed.add(r);
    }
  }
  return (open: open, closed: closed);
}

String _two(int v) => v.toString().padLeft(2, '0');

String stocktakeOpenedLabel(DateTime openedAt, {required DateTime now}) {
  final local = openedAt.toLocal();
  final base = '${_two(local.day)}/${_two(local.month)}';
  final time = '${_two(local.hour)}:${_two(local.minute)}';
  if (local.year == now.year) {
    return '$base $time';
  }
  return '$base/${local.year} $time';
}

({String day, String month}) stocktakeDateBlock(DateTime openedAt) {
  final local = openedAt.toLocal();
  return (day: _two(local.day), month: 'Th${local.month}');
}

String stocktakeListHeadline(List<StocktakeListRow> all) {
  final openCount = all.where(stocktakeIsOpen).length;
  final closedCount = all.length - openCount;
  return '$openCount phiên đang làm · $closedCount đã đóng';
}

({String text, StocktakeResultTone tone})? stocktakeWebResult(
  StocktakeListRow r,
) {
  if (r.status == StocktakeStatus.counting) return null;
  if (r.status == StocktakeStatus.cancelled) {
    return (
      text: 'Dừng ở ${r.countedCount}/${r.lineCount}',
      tone: StocktakeResultTone.secondary,
    );
  }
  if (r.varianceCount > 0) {
    return (
      text: '${r.varianceCount} mặt hàng lệch',
      tone: StocktakeResultTone.warning,
    );
  }
  return (text: 'Khớp sổ', tone: StocktakeResultTone.secondary);
}

({String text, StocktakeResultTone tone}) stocktakeMobileResult(
  StocktakeListRow r,
) => switch (r.status) {
  StocktakeStatus.counting => (
    text: 'Đã đếm ${r.countedCount}/${r.lineCount}',
    tone: StocktakeResultTone.secondary,
  ),
  StocktakeStatus.recount => (
    text: '${r.varianceCount} mặt hàng lệch · cần đếm lại',
    tone: StocktakeResultTone.warning,
  ),
  StocktakeStatus.completed =>
    r.varianceCount > 0
        ? (
            text: '${r.varianceCount} mặt hàng lệch · đã điều chỉnh',
            tone: StocktakeResultTone.secondary,
          )
        : (text: 'Khớp sổ', tone: StocktakeResultTone.success),
  StocktakeStatus.cancelled => (
    text: 'Dừng ở ${r.countedCount}/${r.lineCount}, không điều chỉnh tồn',
    tone: StocktakeResultTone.muted,
  ),
};

({String label, bool primaryLike}) stocktakeRowAction(
  StocktakeStatus status,
) => switch (status) {
  StocktakeStatus.counting => (label: 'Tiếp tục đếm', primaryLike: true),
  StocktakeStatus.recount => (label: 'Đếm lại', primaryLike: true),
  StocktakeStatus.completed => (label: 'Xem kết quả', primaryLike: false),
  StocktakeStatus.cancelled => (label: 'Xem', primaryLike: false),
};

double stocktakeProgress(StocktakeListRow r) {
  if (r.lineCount <= 0) return 0;
  return (r.countedCount / r.lineCount).clamp(0, 1).toDouble();
}
