import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';

enum CostStatusTone { success, warning }

class CostRunStatusMeta {
  const CostRunStatusMeta({
    required this.label,
    required this.tone,
    required this.subtitle,
  });

  final String label;
  final CostStatusTone tone;
  final String subtitle;
}

enum CostBlockerAction {
  closePeriod,
  midPeriod,
  stocktakes,
  openPendingRun,
  none,
}

class BlockerView {
  const BlockerView({
    required this.title,
    this.detail,
    this.actionLabel,
    required this.action,
  });

  final String title;
  final String? detail;
  final String? actionLabel;
  final CostBlockerAction action;
}

String _pad2(int n) => n.toString().padLeft(2, '0');

String periodLabel(DateTime month) {
  return '${_pad2(month.month)}/${month.year}';
}

String formatDateDdMmYyyy(DateTime dt) {
  return '${_pad2(dt.day)}/${_pad2(dt.month)}/${dt.year}';
}

String formatDateTimeDdMmYyyyHm(DateTime dt) {
  return '${formatDateDdMmYyyy(dt)} · ${_pad2(dt.hour)}:${_pad2(dt.minute)}';
}

String runTitle(CostRunKind kind, DateTime month) {
  final p = periodLabel(month);
  return kind == CostRunKind.periodClose
      ? 'Chốt kỳ $p'
      : 'Cập nhật giá vốn $p';
}

String runSubtitle(CostRunView run) {
  final cutoff = formatDateTimeDdMmYyyyHm(run.cutOffAt);
  if (run.productCount <= 0) {
    return 'Thời điểm chốt $cutoff';
  }
  return '${run.productCount} sản phẩm · Thời điểm chốt $cutoff';
}

String signedMoney(int v) {
  if (v == 0) return '0 đ';
  final grouped = MoneyFormatter.formatMinorPlain(v.abs());
  return v > 0 ? '+$grouped đ' : '\u2212$grouped đ';
}

String moneyWithSpace(int v) {
  final grouped = MoneyFormatter.formatMinorPlain(v.abs());
  return v < 0 ? '\u2212$grouped đ' : '$grouped đ';
}

/// Đơn giá: tròn đồng thì như [moneyWithSpace], có phần lẻ thì thêm 2 chữ số
/// ("10.151,26 đ") để nhân với số lượng vẫn ra đúng tổng.
String unitMoneyWithSpace(num v, {bool signed = false}) {
  final cents = (v * 100).round();
  final fraction = cents.abs() % 100;
  final whole = MoneyFormatter.formatMinorPlain(cents.abs() ~/ 100);
  final sign = cents < 0 ? '\u2212' : (signed && cents > 0 ? '+' : '');
  final decimals =
      fraction == 0 ? '' : ',${fraction.toString().padLeft(2, '0')}';
  return '$sign$whole$decimals đ';
}

String formatUnitCostOrTemp(num? unitCost, String uom) {
  if (unitCost == null) return 'Giá tạm';
  return '${moneyWithSpace(unitCost.round())}/$uom';
}

CostRunStatusMeta runStatus(CostRunRow r) {
  return switch (r.status) {
    CostRunStatus.readyForReview => CostRunStatusMeta(
        label: 'Sẵn sàng công bố',
        tone: CostStatusTone.success,
        subtitle: '${r.productCount} sản phẩm · đã tính, chờ công bố',
      ),
    CostRunStatus.published => CostRunStatusMeta(
        label: 'Đã công bố',
        tone: CostStatusTone.success,
        subtitle: r.publishedAt != null
            ? 'Công bố ${(r.publishedAt!.hour != 0 || r.publishedAt!.minute != 0) ? formatDateTimeDdMmYyyyHm(r.publishedAt!) : formatDateDdMmYyyy(r.publishedAt!)}'
            : 'Đã công bố',
      ),
    CostRunStatus.stale => CostRunStatusMeta(
        label: 'Cần tính lại',
        tone: CostStatusTone.warning,
        subtitle: '${r.productCount} sản phẩm · dữ liệu đã đổi',
      ),
    CostRunStatus.blocked || CostRunStatus.superseded => CostRunStatusMeta(
        label: 'Cần xử lý',
        tone: CostStatusTone.warning,
        subtitle: '${r.blockerCount} việc cần xử lý',
      ),
  };
}

BlockerView blockerView(CostBlocker b) {
  final p = b.periodMonth != null ? periodLabel(b.periodMonth!) : '';
  return switch (b.code) {
    'PREVIOUS_PERIOD_OPEN' => BlockerView(
        title: 'Kỳ $p chưa chốt',
        actionLabel: 'Chốt kỳ $p',
        action: CostBlockerAction.closePeriod,
      ),
    'PERIOD_NOT_ENDED' => BlockerView(
        title: 'Tháng $p chưa kết thúc',
        actionLabel: 'Cập nhật giữa kỳ',
        action: CostBlockerAction.midPeriod,
      ),
    'STOCKTAKE_OPEN' => const BlockerView(
        title: 'Có phiên kiểm kê chưa ghi nhận',
        actionLabel: 'Mở kiểm kê',
        action: CostBlockerAction.stocktakes,
      ),
    'RUN_PENDING_REVIEW' => const BlockerView(
        title: 'Đã có lần tính chờ công bố',
        actionLabel: 'Mở lần tính',
        action: CostBlockerAction.openPendingRun,
      ),
    'LEDGER_MISMATCH' => BlockerView(
        title:
            'Sổ số lượng và sổ giá trị không khớp (${b.productCount ?? 0} sản phẩm)',
        detail: 'Liên hệ hỗ trợ; không tự sửa.',
        action: CostBlockerAction.none,
      ),
    'NOTHING_TO_COST' || _ => const BlockerView(
        title: 'Không có biến động mới từ lần công bố trước',
        action: CostBlockerAction.none,
      ),
  };
}

List<CostRunLineView> topChanged(List<CostRunLineView> lines, int n) {
  return lines.where((l) => l.lineAdjust != 0).take(n).toList(growable: false);
}

(String label, String sentence) methodCopy(CostMethod m) {
  return m == CostMethod.periodic
      ? (
          'Bình quân cuối kỳ',
          'giá vốn mỗi sản phẩm là giá trung bình của tồn đầu kỳ và hàng nhập cả kỳ.',
        )
      : (
          'Bình quân liên hoàn',
          'giá vốn tính lại sau mỗi lần nhập.',
        );
}

final class CostVersionRowView {
  const CostVersionRowView({
    required this.runId,
    required this.date,
    required this.runTitleWeb,
    required this.runTitleMobile,
    required this.code,
    required this.price,
    required this.isCurrent,
    required this.deltaText,
    required this.pctText,
  });

  final String? runId;
  final String date;
  final String runTitleWeb;
  final String runTitleMobile;
  final String code;
  final String price;
  final bool isCurrent;
  final String? deltaText;
  final String? pctText;
}

/// Dựng dữ liệu hiển thị cho bảng / sheet Lịch sử giá vốn (Q17).
List<CostVersionRowView> costVersionRows(CostVersionList list) {
  final versions = list.versions;
  return [
    for (var i = 0; i < versions.length; i++)
      _buildCostVersionRow(versions[i], i == 0, i + 1 < versions.length ? versions[i + 1] : null),
  ];
}

CostVersionRowView _buildCostVersionRow(
  CostVersion v,
  bool isCurrent,
  CostVersion? prev,
) {
  final curPrice = v.unitCost.round();
  final hasRunMeta = v.runKind != null && v.periodMonth != null;
  final period = hasRunMeta ? periodLabel(v.periodMonth!) : '';
  final runTitleWeb = !hasRunMeta
      ? v.runCode
      : (v.runKind == CostRunKind.periodClose
          ? 'Chốt kỳ $period'
          : 'Cập nhật giữa kỳ $period');
  final runTitleMobile = !hasRunMeta
      ? v.runCode
      : (v.runKind == CostRunKind.periodClose
          ? 'Chốt kỳ $period'
          : 'Giữa kỳ $period');

  String? deltaText;
  String? pctText;
  if (prev != null) {
    final prevPrice = prev.unitCost.round();
    final diff = curPrice - prevPrice;
    deltaText = signedMoney(diff);
    if (prevPrice != 0) {
      final pct = (diff.abs() / prevPrice * 100).toStringAsFixed(1).replaceAll('.', ',');
      pctText = '${diff >= 0 ? '+' : '\u2212'}$pct%';
    }
  }

  return CostVersionRowView(
    runId: v.runId,
    date: formatDateDdMmYyyy(v.publishedAt),
    runTitleWeb: runTitleWeb,
    runTitleMobile: runTitleMobile,
    code: v.runCode,
    price: moneyWithSpace(curPrice),
    isCurrent: isCurrent,
    deltaText: deltaText,
    pctText: pctText,
  );
}

