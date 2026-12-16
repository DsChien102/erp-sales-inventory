import 'dart:math' as math;

import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';

enum ValuationTaskKind { blocked, publish, stale, rebate }

final class ValuationTask {
  const ValuationTask({
    required this.kind,
    required this.title,
    required this.description,
    this.actionLabel,
    this.runId,
    this.programId,
    this.blockers = const [],
  });

  final ValuationTaskKind kind;
  final String title;
  final String description;
  final String? actionLabel;
  final String? runId;
  final String? programId;
  final List<BlockerView> blockers;
}

final class CostCloseAction {
  const CostCloseAction.create(this.label)
      : runId = null,
        isContinue = false;

  const CostCloseAction.continueRun({
    required String this.runId,
    required this.label,
  }) : isContinue = true;

  final String? runId;
  final String label;
  final bool isContinue;
}

/// Dải "Cần bạn xử lý" của tab Giá trị kho web (Q3a, B10, D2).
List<ValuationTask> valuationTasks(
  CostOverview overview,
  List<ProgramRow> programs,
) {
  final tasks = <ValuationTask>[];

  for (final r in overview.runs.where((e) => e.status == CostRunStatus.blocked)) {
    final verb = r.kind == CostRunKind.periodClose ? 'chốt kỳ' : 'tính lại';
    final views = r.blockers.map(blockerView).toList(growable: false);
    final n = views.isNotEmpty ? views.length : r.blockerCount;
    tasks.add(
      ValuationTask(
        kind: ValuationTaskKind.blocked,
        title: '${runTitle(r.kind, r.periodMonth)} đang bị chặn',
        description: 'Xử lý $n việc dưới đây rồi $verb',
        runId: r.runId,
        blockers: views,
      ),
    );
  }

  for (final r
      in overview.runs.where((e) => e.status == CostRunStatus.readyForReview)) {
    tasks.add(
      ValuationTask(
        kind: ValuationTaskKind.publish,
        title: 'Công bố giá vốn kỳ ${periodLabel(r.periodMonth)}',
        description:
            '${r.productCount} sản phẩm · chênh lệch ${signedMoney(r.valueAdjustVnd ?? 0)}',
        actionLabel: 'Xem và công bố',
        runId: r.runId,
      ),
    );
  }

  for (final r in overview.runs.where((e) => e.status == CostRunStatus.stale)) {
    tasks.add(
      ValuationTask(
        kind: ValuationTaskKind.stale,
        title: '${runTitle(r.kind, r.periodMonth)} cần tính lại',
        description: '${r.productCount} sản phẩm · dữ liệu đã đổi sau lần tính',
        actionLabel: 'Mở lần tính',
        runId: r.runId,
      ),
    );
  }

  for (final p in programs.where((e) => e.status == ProgramStatus.reached)) {
    final uom = (p.commonUom != null && p.commonUom!.trim().isNotEmpty)
        ? ' ${p.commonUom!.trim()}'
        : '';
    final pct = p.rebatePercent != null ? ', ${formatPercent(p.rebatePercent!)}%' : '';
    tasks.add(
      ValuationTask(
        kind: ValuationTaskKind.rebate,
        title: 'Ghi nhận chiết khấu đạt mốc',
        description:
            '${p.name} · ${formatProgramQuantity(p.progressQty)} / ${formatProgramQuantity(p.targetQty ?? 0)}$uom$pct',
        actionLabel: 'Ghi nhận',
        programId: p.id,
      ),
    );
  }

  return tasks;
}

/// Nút chốt kỳ (Q3b, B2).
CostCloseAction? closePeriodAction(CostOverview overview) {
  final period = overview.periodToClose;
  if (period == null) return null;
  final label = periodLabel(period);

  for (final r in overview.runs) {
    if (r.kind == CostRunKind.periodClose &&
        r.periodMonth.year == period.year &&
        r.periodMonth.month == period.month) {
      if (r.status == CostRunStatus.published) return null;
      if (r.status == CostRunStatus.readyForReview ||
          r.status == CostRunStatus.blocked ||
          r.status == CostRunStatus.stale) {
        return CostCloseAction.continueRun(
          runId: r.runId,
          label: 'Tiếp tục chốt kỳ $label',
        );
      }
    }
  }

  return CostCloseAction.create('Chốt kỳ $label');
}

bool showMidPeriodAction(CostOverview overview) => !overview.hasPendingRun;

bool showChangeMethodAction(CostOverview overview) => !overview.methodLocked;

/// Đạt mốc trước rồi đang chạy (giữ thứ tự server) (Q3c).
List<ProgramRow> liveProgramRows(List<ProgramRow> programs) {
  return [
    ...programs.where((p) => p.status == ProgramStatus.reached),
    ...programs.where((p) => p.status == ProgramStatus.active),
  ];
}

/// Tiến độ loại chiết khấu đạt mốc (Q3c).
({double fraction, String label}) programProgress(ProgramRow p) {
  final target = p.targetQty;
  final uom = (p.commonUom != null && p.commonUom!.trim().isNotEmpty)
      ? ' ${p.commonUom!.trim()}'
      : '';
  final fraction = (target == null || target <= 0)
      ? 0.0
      : math.min(1.0, p.progressQty / target);
  final label =
      '${formatProgramQuantity(p.progressQty)} / ${formatProgramQuantity(target ?? 0)}$uom';
  return (fraction: fraction, label: label);
}

/// Tách lần tính cho phân đoạn iPhone Cần làm | Đã công bố (Q3d).
({List<CostRunRow> todo, List<CostRunRow> done}) splitOverviewRuns(
  List<CostRunRow> runs,
) {
  final todo = runs
      .where(
        (r) =>
            r.status != CostRunStatus.published &&
            r.status != CostRunStatus.superseded,
      )
      .toList(growable: false);
  final done = runs
      .where((r) => r.status == CostRunStatus.published)
      .toList(growable: false);
  return (todo: todo, done: done);
}
