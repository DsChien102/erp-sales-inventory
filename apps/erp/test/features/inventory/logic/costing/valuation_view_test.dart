import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/costing/valuation_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f8_samples.dart';

void main() {
  test('tasks_todo', () {
    final tasks = valuationTasks(t7f8Overview('todo'), t7f8Programs());
    expect(tasks, hasLength(2));
    expect(tasks[0].kind, ValuationTaskKind.publish);
    expect(tasks[0].title, 'Công bố giá vốn kỳ 11/2026');
    expect(tasks[0].description, '8 sản phẩm · chênh lệch \u221230.000 đ');
    expect(tasks[0].actionLabel, 'Xem và công bố');
    expect(tasks[0].runId, kT7F8RunReadyId);

    expect(tasks[1].kind, ValuationTaskKind.rebate);
    expect(tasks[1].title, 'Ghi nhận chiết khấu đạt mốc');
    expect(
      tasks[1].description,
      'Chiết khấu đạt mốc · An Việt 2026 · 312 / 300 hộp, 3%',
    );
    expect(tasks[1].actionLabel, 'Ghi nhận');
    expect(tasks[1].programId, kT7F8ProgAvRebate);
  });

  test('tasks_attention', () {
    final tasks = valuationTasks(t7f8Overview('attention'), t7f8Programs());
    expect(tasks, hasLength(3));
    expect(tasks[0].kind, ValuationTaskKind.blocked);
    expect(tasks[0].title, 'Chốt kỳ 11/2026 đang bị chặn');
    expect(tasks[0].description, 'Xử lý 2 việc dưới đây rồi chốt kỳ');
    expect(tasks[0].blockers, hasLength(2));

    expect(tasks[1].kind, ValuationTaskKind.stale);
    expect(tasks[1].title, 'Cập nhật giá vốn 12/2026 cần tính lại');
    expect(tasks[1].description, '3 sản phẩm · dữ liệu đã đổi sau lần tính');
    expect(tasks[1].actionLabel, 'Mở lần tính');

    expect(tasks[2].kind, ValuationTaskKind.rebate);
  });

  test('tasks_publish_mid_period_title', () {
    final o = CostOverview(
      method: t7f8Overview().method,
      methodLocked: true,
      periodToClose: null,
      hasPendingRun: true,
      runs: [
        CostRunRow(
          runId: 'mid-1',
          code: 'GV-2612-01',
          kind: CostRunKind.midPeriod,
          periodMonth: DateTime(2026, 12, 1),
          status: CostRunStatus.readyForReview,
          productCount: 5,
          blockerCount: 0,
          valueAdjustVnd: 12000,
          createdAt: DateTime(2026, 12, 10, 9, 0),
        ),
      ],
    );
    final tasks = valuationTasks(o, const []);
    expect(tasks.single.title, 'Công bố giá vốn kỳ 12/2026');
  });

  test('tasks_two_reached', () {
    final tasks = valuationTasks(
      t7f8Overview('todo-empty'),
      t7f8Programs(twoReached: true),
    );
    expect(tasks, hasLength(2));
    expect(tasks.every((t) => t.kind == ValuationTaskKind.rebate), isTrue);
  });

  test('close_period_action_create', () {
    final action = closePeriodAction(t7f8Overview('first'));
    expect(action, isNotNull);
    expect(action!.isContinue, isFalse);
    expect(action.runId, isNull);
    expect(action.label, 'Chốt kỳ 11/2026');
  });

  test('close_period_action_continue', () {
    for (final c in ['todo', 'attention']) {
      final action = closePeriodAction(t7f8Overview(c));
      expect(action, isNotNull);
      expect(action!.isContinue, isTrue);
      expect(action.runId, isNotNull);
      expect(action.label, 'Tiếp tục chốt kỳ 11/2026');
    }
  });

  test('close_period_action_hidden', () {
    expect(closePeriodAction(t7f8Overview('todo-empty')), isNull);
    expect(closePeriodAction(t7f8Overview('published')), isNull);
  });

  test('mid_period_visible', () {
    expect(t7f8Overview('todo').hasPendingRun, isTrue);
    expect(t7f8Overview('attention').hasPendingRun, isFalse);
  });

  test('live_programs_order', () {
    final live = liveProgramRows(t7f8Programs());
    expect(live, hasLength(4));
    expect(live[0].id, kT7F8ProgAvRebate);
    expect(live.skip(1).every((p) => p.status == ProgramStatus.active), isTrue);
  });

  test('program_progress', () {
    final progs = t7f8Programs();
    final rcv = progs.firstWhere((p) => p.id == kT7F8ProgRcvRebate);
    final pRcv = programProgress(rcv);
    expect(pRcv.fraction, closeTo(0.7, 0.001));
    expect(pRcv.label, '140 / 200 gói');

    final av = progs.firstWhere((p) => p.id == kT7F8ProgAvRebate);
    final pAv = programProgress(av);
    expect(pAv.fraction, 1.0);
    expect(pAv.label, '312 / 300 hộp');
  });
}
