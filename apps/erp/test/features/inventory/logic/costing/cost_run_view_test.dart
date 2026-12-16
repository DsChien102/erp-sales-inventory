import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/logic/costing/cost_run_state.dart';
import 'package:erp/features/inventory/logic/costing/cost_run_view.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f8_samples.dart';

void main() {
  test('run_badge_per_status', () {
    expect(
      runBadge(const CostRunState(phase: CostRunPhase.loading)),
      isNull,
    );
    expect(
      runBadge(const CostRunState(phase: CostRunPhase.error)),
      isNull,
    );
    expect(
      runBadge(const CostRunState(phase: CostRunPhase.draft)),
      isNull,
    );
    expect(
      runBadge(const CostRunState(phase: CostRunPhase.calculating))?.label,
      'Đang tính',
    );
    expect(
      runBadge(CostRunState(phase: CostRunPhase.loaded, run: t7f8ReadyRun()))?.label,
      'Sẵn sàng công bố',
    );
    expect(
      runBadge(CostRunState(phase: CostRunPhase.published, run: t7f8PublishedRun()))?.label,
      'Đã công bố',
    );
    expect(
      runBadge(CostRunState(phase: CostRunPhase.loaded, run: t7f8BlockedRun()))?.label,
      'Cần xử lý',
    );
    expect(
      runBadge(
        CostRunState(phase: CostRunPhase.loaded, run: t7f8BlockedRun(cleared: true)),
      )?.label,
      'Chờ tính lại',
    );
    expect(
      runBadge(CostRunState(phase: CostRunPhase.loaded, run: t7f8StaleRun()))?.label,
      'Cần tính lại',
    );
    expect(
      runBadge(CostRunState(phase: CostRunPhase.loaded, run: t7f8SupersededRun()))?.label,
      'Đã được thay',
    );
  });

  test('head_subtitle', () {
    expect(
      runHeadSubtitle(t7f8ReadyRun()),
      '8 sản phẩm · Thời điểm chốt 30/11/2026 · 23:59 · Bình quân liên hoàn',
    );
    expect(
      runHeadSubtitle(t7f8PublishedRun()),
      '8 sản phẩm · Thời điểm chốt 30/11/2026 · 23:59 · Bình quân liên hoàn · Công bố 01/12/2026 · 09:41',
    );
  });

  test('adjusted_lines and products_caption', () {
    final lines = t7f8RunLines();
    final adj = adjustedLines(lines);
    expect(adj, hasLength(3));
    expect(productsCaption(lines), '3 sản phẩm đổi giá vốn · 5 giữ nguyên');
  });

  test('old_to_new and keep_old', () {
    final lines = t7f8RunLines();
    expect(oldToNew(lines[0]), 'Giá tạm → 185.000 đ/hộp');
    expect(oldToNew(lines[6]), '342.000 đ/gói → 340.000 đ/gói');
    expect(keepOld(lines[4]), 'Giữ 48.000 đ/chai');
    expect(formatUnitCostOrTemp(null, 'hộp'), 'Giá tạm');
  });

  test('calc_qty', () {
    expect(fmtCalcQty(12), '12');
    expect(fmtCalcQty(2.5), '2.50');
  });

  test('alt_totals', () {
    final run = t7f8ReadyRun();
    final alt = altTotals(run);
    expect(alt.closing, run.alt.closingValue);
    expect(alt.cogs, run.alt.cogsValue);
  });

  test('draft_sentence', () {
    expect(
      draftSentence(8),
      'Hệ thống tính giá vốn cho 8 sản phẩm đến thời điểm chốt. Bạn rà soát kết quả trước khi công bố.',
    );
    expect(
      draftSentence(null),
      'Hệ thống tính giá vốn đến thời điểm chốt. Bạn rà soát kết quả trước khi công bố.',
    );
  });

  test('draft_cut_off', () {
    expect(
      draftCutOff(CostRunKind.periodClose, DateTime(2026, 11, 1)),
      '30/11/2026 · 23:59',
    );
    expect(
      draftCutOff(CostRunKind.midPeriod, DateTime(2026, 12, 1)),
      isNull,
    );
  });
}
