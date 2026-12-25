import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/logic/costing/cost_run_state.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';

final class CostRunBadge {
  const CostRunBadge({required this.label, required this.tone});

  final String label;
  final VComponentTone tone;
}

/// Badge trạng thái ở đầu trang Chốt kỳ (Q11).
CostRunBadge? runBadge(CostRunState state) {
  return switch (state.phase) {
    CostRunPhase.loading ||
    CostRunPhase.error ||
    CostRunPhase.draft ||
    CostRunPhase.denied =>
      null,
    CostRunPhase.calculating =>
      const CostRunBadge(label: 'Đang tính', tone: VComponentTone.info),
    CostRunPhase.published =>
      const CostRunBadge(label: 'Đã công bố', tone: VComponentTone.success),
    CostRunPhase.discarded =>
      const CostRunBadge(label: 'Đã được thay', tone: VComponentTone.neutral),
    CostRunPhase.loaded || CostRunPhase.publishing => switch (state.run?.status) {
        CostRunStatus.readyForReview => const CostRunBadge(
            label: 'Sẵn sàng công bố',
            tone: VComponentTone.success,
          ),
        CostRunStatus.published => const CostRunBadge(
            label: 'Đã công bố',
            tone: VComponentTone.success,
          ),
        CostRunStatus.blocked => (state.run?.blockers.isNotEmpty ?? false)
            ? const CostRunBadge(
                label: 'Cần xử lý',
                tone: VComponentTone.warning,
              )
            : const CostRunBadge(
                label: 'Chờ tính lại',
                tone: VComponentTone.info,
              ),
        CostRunStatus.stale => const CostRunBadge(
            label: 'Cần tính lại',
            tone: VComponentTone.warning,
          ),
        CostRunStatus.superseded => const CostRunBadge(
            label: 'Đã được thay',
            tone: VComponentTone.neutral,
          ),
        null => null,
      },
  };
}

/// Dòng phụ đầu trang Chốt kỳ web (Q8, Q11).
String runHeadSubtitle(CostRunView run) {
  final base = '${runSubtitle(run)} · ${methodCopy(run.method).$1}';
  if (run.status == CostRunStatus.published && run.publishedAt != null) {
    return '$base · Công bố ${formatDateTimeDdMmYyyyHm(run.publishedAt!)}';
  }
  return base;
}

List<CostRunLineView> adjustedLines(List<CostRunLineView> lines) {
  return lines.where((l) => l.lineAdjust != 0).toList(growable: false);
}

String productsCaption(List<CostRunLineView> lines) {
  final adj = adjustedLines(lines).length;
  final rest = lines.length - adj;
  return '$adj sản phẩm đổi giá vốn · $rest giữ nguyên';
}

String oldToNew(CostRunLineView l) {
  final oldText = formatUnitCostOrTemp(l.oldOfficialUnitCost, l.uom);
  final newText = l.newUnitCost != null
      ? '${moneyWithSpace(l.newUnitCost!.round())}/${l.uom}'
      : '—';
  return '$oldText → $newText';
}

String keepOld(CostRunLineView l) {
  return 'Giữ ${formatUnitCostOrTemp(l.oldOfficialUnitCost, l.uom)}';
}

/// Số nguyên giữ nguyên, lẻ 2 chữ số dấu chấm (Q11, costing.js:52).
String fmtCalcQty(num q) {
  final d = q.toDouble();
  if (d == d.roundToDouble()) return d.round().toString();
  return d.toStringAsFixed(2);
}

({int closing, int cogs}) altTotals(CostRunView run) {
  return (closing: run.alt.closingValue, cogs: run.alt.cogsValue);
}

/// Đơn giá cuối kỳ của hàng còn tồn, đã trừ chiết khấu NCC như bình quân liên
/// hoàn; `periodicAvg` là số chưa trừ nên không so trực tiếp được.
num? periodicUnitCostAfterRebate(CostRunLineView l) {
  final avg = l.periodicAvg;
  if (avg == null || l.closingQty <= 0) return avg;
  return avg + l.rebateValue / l.closingQty;
}

int balanceDiffSum(List<CostRunLineView> lines) {
  return lines.fold<int>(0, (s, l) => s + l.balanceDiff);
}

/// Câu mô tả thẻ Lần tính mới (D3, Q11).
String draftSentence(int? productCount) {
  if (productCount != null) {
    return 'Hệ thống tính giá vốn cho $productCount sản phẩm đến thời điểm chốt. Bạn rà soát kết quả trước khi công bố.';
  }
  return 'Hệ thống tính giá vốn đến thời điểm chốt. Bạn rà soát kết quả trước khi công bố.';
}

/// Thời điểm chốt dự kiến ở Lần tính mới (Q8b, Q11).
String? draftCutOff(CostRunKind kind, DateTime periodMonth) {
  if (kind != CostRunKind.periodClose) return null;
  final lastDay = DateTime(periodMonth.year, periodMonth.month + 1, 0);
  return '${formatDateDdMmYyyy(lastDay)} · 23:59';
}
