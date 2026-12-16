import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_list_view.dart';

/// Đánh dấu route kết quả vừa đi từ thao tác nộp / ghi nhận / huỷ của người dùng.
class StocktakeFinished {
  const StocktakeFinished();
}

enum StocktakeOutcome { adjusted, matched, cancelled }

StocktakeOutcome stocktakeOutcome(StocktakeSession s) {
  if (s.status == StocktakeStatus.cancelled) return StocktakeOutcome.cancelled;
  if (stocktakeAdjustedLines(s).isNotEmpty) return StocktakeOutcome.adjusted;
  return StocktakeOutcome.matched;
}

List<StocktakeLine> stocktakeAdjustedLines(StocktakeSession s) => s.lines
    .where((l) => (l.adjustQty ?? 0) != 0)
    .toList(growable: false);

int stocktakeCountedAtCancel(StocktakeSession s) => s.firstSubmittedAt == null
    ? s.lines.where((l) => l.draftQty != null).length
    : s.lines.length;

({String text, VToastType type}) stocktakeResultToast(StocktakeSession s) {
  return switch (stocktakeOutcome(s)) {
    StocktakeOutcome.adjusted => (
      text: 'Đã ghi nhận kiểm kê ${s.code} · tồn kho đã điều chỉnh',
      type: VToastType.success,
    ),
    StocktakeOutcome.matched => (
      text: 'Đã hoàn tất kiểm kê ${s.code} · khớp sổ, không điều chỉnh',
      type: VToastType.success,
    ),
    StocktakeOutcome.cancelled => (
      text: 'Đã hủy phiên ${s.code} · không tạo điều chỉnh',
      type: VToastType.warning,
    ),
  };
}

String _two(int v) => v.toString().padLeft(2, '0');

String _formatFullDateTime(DateTime d) {
  final l = d.toLocal();
  return '${_two(l.day)}/${_two(l.month)}/${l.year} ${_two(l.hour)}:${_two(l.minute)}';
}

String stocktakeDialogSubtitle(StocktakeSession s) {
  return switch (stocktakeOutcome(s)) {
    StocktakeOutcome.adjusted =>
      '${s.scopeLabel} · ${s.reason} · ghi nhận ${_formatFullDateTime(s.completedAt ?? s.openedAt)}',
    StocktakeOutcome.matched =>
      '${s.scopeLabel} · hoàn tất ${_formatFullDateTime(s.completedAt ?? s.openedAt)}',
    StocktakeOutcome.cancelled =>
      '${s.scopeLabel} · hủy ${_formatFullDateTime(s.cancelledAt ?? s.openedAt)}',
  };
}

List<(String, String, bool)> stocktakeWebFacts(
  StocktakeSession s, {
  required DateTime now,
}) {
  final opened = stocktakeOpenedLabel(s.openedAt, now: now);
  return switch (stocktakeOutcome(s)) {
    StocktakeOutcome.adjusted => [
      ('Phạm vi', s.scopeLabel, false),
      ('Người đếm', s.counterName, false),
      ('Mở lúc', opened, true),
      ('Ghi nhận', s.completedByName ?? '—', false),
      ('Lý do', s.reason, false),
      (
        'Ghi nhận lúc',
        stocktakeOpenedLabel(s.completedAt ?? s.openedAt, now: now),
        true,
      ),
    ],
    StocktakeOutcome.matched => [
      ('Phạm vi', s.scopeLabel, false),
      ('Người đếm', s.counterName, false),
      ('Mở lúc', opened, true),
      (
        'Hoàn tất lúc',
        stocktakeOpenedLabel(s.completedAt ?? s.openedAt, now: now),
        true,
      ),
    ],
    StocktakeOutcome.cancelled => [
      ('Phạm vi', s.scopeLabel, false),
      ('Người đếm', s.counterName, false),
      ('Mở lúc', opened, true),
      (
        'Đã đếm',
        '${stocktakeCountedAtCancel(s)}/${s.lines.length} mặt hàng',
        false,
      ),
      (
        'Lý do hủy',
        (s.cancelReason ?? '').trim().isEmpty ? '—' : s.cancelReason!.trim(),
        false,
      ),
      (
        'Hủy lúc',
        stocktakeOpenedLabel(s.cancelledAt ?? s.openedAt, now: now),
        true,
      ),
    ],
  };
}

({String title, String desc}) stocktakeMobileHead(StocktakeOutcome o) =>
    switch (o) {
      StocktakeOutcome.adjusted => (
        title: 'Đã hoàn tất kiểm kê',
        desc: 'Điều chỉnh chênh lệch đã được ghi vào tồn kho.',
      ),
      StocktakeOutcome.matched => (
        title: 'Đã hoàn tất kiểm kê',
        desc: 'Kết quả thực tế khớp số sổ. Không cần tạo điều chỉnh.',
      ),
      StocktakeOutcome.cancelled => (
        title: 'Đã hủy phiên',
        desc: 'Không tạo điều chỉnh. Lịch sử đếm được giữ.',
      ),
    };

List<(String, String, bool)> stocktakeMobileMeta(StocktakeSession s) =>
    switch (stocktakeOutcome(s)) {
      StocktakeOutcome.adjusted => [
        ('Phiên', s.code, true),
        ('Phạm vi', s.scopeLabel, false),
        ('Người ghi nhận', s.completedByName ?? '—', false),
        (
          'Ghi nhận lúc',
          _formatFullDateTime(s.completedAt ?? s.openedAt),
          false,
        ),
      ],
      StocktakeOutcome.matched => [
        ('Phiên', s.code, true),
        ('Phạm vi', s.scopeLabel, false),
        (
          'Hoàn tất lúc',
          _formatFullDateTime(s.completedAt ?? s.openedAt),
          false,
        ),
      ],
      StocktakeOutcome.cancelled => [
        ('Phiên', s.code, true),
        ('Phạm vi', s.scopeLabel, false),
        (
          'Lý do',
          (s.cancelReason ?? '').trim().isEmpty ? '—' : s.cancelReason!.trim(),
          false,
        ),
        (
          'Thời điểm',
          _formatFullDateTime(s.cancelledAt ?? s.openedAt),
          false,
        ),
      ],
    };

String stocktakeMobileAdjSummary(StocktakeSession s) {
  final adj = stocktakeAdjustedLines(s);
  final loss = adj.where((l) => (l.adjustQty ?? 0) < 0).length;
  final gain = adj.where((l) => (l.adjustQty ?? 0) > 0).length;
  return '${adj.length} dòng · Thiếu $loss · thừa $gain mặt hàng';
}

List<({StocktakeLine line, num before, num after})> stocktakeStockChanges(
  StocktakeSession s,
) => stocktakeAdjustedLines(s)
    .map((line) {
      final before = line.bookQty ?? 0;
      final after = before + (line.adjustQty ?? 0);
      return (line: line, before: before, after: after);
    })
    .toList(growable: false);

String stocktakeLossReasonLabel(StocktakeLossReason? reason) => switch (reason) {
  StocktakeLossReason.loss => 'Thất thoát',
  StocktakeLossReason.damaged => 'Hỏng',
  StocktakeLossReason.expired => 'Hết hạn',
  null => '—',
};

String _groupDigits(int absValue) {
  final s = absValue.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) {
      buf.write('.');
    }
    buf.write(s[i]);
  }
  return buf.toString();
}

String stocktakeWebMoney(int? v, {bool unit = false}) {
  if (v == null) return '—';
  final sign = v < 0 ? '−' : (v > 0 ? '+' : '');
  final body = '$sign${_groupDigits(v.abs())}';
  return unit ? '$body đ' : body;
}

String stocktakeMobileMoney(int? v) {
  if (v == null) return '—';
  final sign = v < 0 ? '-' : (v > 0 ? '+' : '');
  return '$sign${_groupDigits(v.abs())}đ';
}
