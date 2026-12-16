import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('version_reads_run_fields', () {
    final full = CostVersion.fromJson(const {
      'version_id': 'v1',
      'unit_cost': 338500,
      'method': 'MOVING',
      'run_id': 'run-2',
      'run_kind': 'MID_PERIOD',
      'period_month': '2026-10-01',
      'run_code': 'GV-2610-G',
      'published_at': '2026-10-16T02:00:00Z',
    });
    expect(full.runId, 'run-2');
    expect(full.runKind, CostRunKind.midPeriod);
    expect(full.periodMonth, DateTime(2026, 10, 1));

    final missing = CostVersion.fromJson(const {
      'version_id': 'v2',
      'unit_cost': 335000,
      'method': 'MOVING',
      'run_code': 'GV-2609-C',
      'published_at': '2026-10-02T02:00:00Z',
    });
    expect(missing.runId, isNull);
    expect(missing.runKind, isNull);
    expect(missing.periodMonth, isNull);
  });

  test('row_parses_blockers', () {
    final row = CostRunRow.fromJson({
      'run_id': 'run-blk',
      'code': 'GV-2611-01',
      'kind': 'PERIOD_CLOSE',
      'period_month': '2026-11-01',
      'status': 'BLOCKED',
      'product_count': 8,
      'blocker_count': 2,
      'blockers': const [
        {'code': 'STOCKTAKE_OPEN'},
        {'code': 'LEDGER_MISMATCH', 'product_count': 1},
      ],
      'created_at': '2026-12-01T02:00:00Z',
    });
    expect(row.blockers, hasLength(2));
    expect(row.blockers[0].code, 'STOCKTAKE_OPEN');
    expect(row.blockers[1].code, 'LEDGER_MISMATCH');
    expect(row.blockers[1].productCount, 1);

    final legacy = CostRunRow.fromJson({
      'run_id': 'run-old',
      'code': 'GV-2610-01',
      'kind': 'PERIOD_CLOSE',
      'period_month': '2026-10-01',
      'status': 'READY_FOR_REVIEW',
      'product_count': 8,
      'blocker_count': 0,
      'created_at': '2026-11-01T02:00:00Z',
    });
    expect(legacy.blockers, isEmpty);
  });
}
