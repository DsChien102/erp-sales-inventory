import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_recount_cubit.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_recount_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f6_samples.dart';
import '../../support/t7f7_samples.dart';

void main() {
  test('submit_sends_reason_by_recount', () async {
    const surplusLine = StocktakeLine(
      lineId: 'l-surplus',
      productId: kT7F6ProdEnro,
      productName: 'Enrofloxacin 10%',
      productCode: 'SP-000091',
      isExpired: false,
      uom: 'chai',
      isUnexpected: false,
      needsRecount: true,
      bookQty: 10,
      firstQty: 11,
      variance: 1,
    );
    const lossLine = StocktakeLine(
      lineId: 'l-loss',
      productId: kT7F6ProdAmox,
      productName: 'Amox 500',
      productCode: 'SP-000066',
      isExpired: false,
      uom: 'hộp',
      isUnexpected: false,
      needsRecount: true,
      bookQty: 41,
      firstQty: 39,
      variance: -2,
    );
    final repo = T7F7StocktakeRepository(
      session: StocktakeSession(
        id: kT7F6Session1Id,
        code: 'KK-261201-01',
        scopeKind: StocktakeScopeKind.all,
        scopeLabel: 'Toàn kho',
        counterName: 'Lê Quốc Bảo',
        reason: 'Kiểm kê định kỳ',
        status: StocktakeStatus.recount,
        openedAt: DateTime(2026, 12, 1, 8, 30),
        lines: const [surplusLine, lossLine],
      ),
    );
    final cubit = StocktakeRecountCubit(
      repository: repo,
      sessionId: kT7F6Session1Id,
    );
    await cubit.load();

    // Dòng đếm đầu +1, đếm lại < sổ (9 < 10) → gửi lossReason mặc định
    cubit.setCount('l-surplus', '9');
    // Dòng đếm đầu -2, đếm lại = sổ (41 == 41) → lossReason null
    cubit.setCount('l-loss', '41');

    await cubit.submitRecount();

    expect(repo.submitRecountCalls, hasLength(1));
    final counts = repo.submitRecountCalls.single.counts;
    final sentSurplus = counts.firstWhere((c) => c.lineId == 'l-surplus');
    final sentLoss = counts.firstWhere((c) => c.lineId == 'l-loss');
    expect(sentSurplus.lossReason, StocktakeLossReason.loss);
    expect(sentLoss.lossReason, isNull);
    expect(cubit.state.navigatedStatus, StocktakeStatus.completed);
    expect(cubit.state.navigatedFinished, isTrue);

    await cubit.close();
  });

  test('reason_default_on_cross', () async {
    const surplusLine = StocktakeLine(
      lineId: 'l-surplus',
      productId: kT7F6ProdTylosin,
      productName: 'Tylosin 20%',
      productCode: 'SP-000122',
      lotId: kT7F6LotTY2408,
      lotCode: 'TY2408',
      isExpired: true,
      uom: 'lọ',
      isUnexpected: false,
      needsRecount: true,
      bookQty: 11,
      firstQty: 12,
      variance: 1,
    );
    final repo = T7F7StocktakeRepository(
      session: StocktakeSession(
        id: kT7F6Session1Id,
        code: 'KK-261201-01',
        scopeKind: StocktakeScopeKind.all,
        scopeLabel: 'Toàn kho',
        counterName: 'Lê Quốc Bảo',
        reason: 'Kiểm kê định kỳ',
        status: StocktakeStatus.recount,
        openedAt: DateTime(2026, 12, 1, 8, 30),
        lines: const [surplusLine],
      ),
    );
    final cubit = StocktakeRecountCubit(
      repository: repo,
      sessionId: kT7F6Session1Id,
    );
    await cubit.load();
    expect(cubit.state.reasons['l-surplus'], isNull);

    cubit.setCount('l-surplus', '10');
    expect(cubit.state.reasons['l-surplus'], StocktakeLossReason.expired);

    await cubit.close();
  });

  test('filter_matched_all', () async {
    final repo = T7F7StocktakeRepository(session: t7f7RecountSession());
    final cubit = StocktakeRecountCubit(
      repository: repo,
      sessionId: kT7F6Session1Id,
    );
    await cubit.load();

    expect(cubit.state.filter, StocktakeRecountFilter.varianceOnly);
    expect(cubit.state.visibleLines, hasLength(2));

    cubit.setFilter(StocktakeRecountFilter.matched);
    expect(cubit.state.visibleLines, hasLength(8));

    cubit.setFilter(StocktakeRecountFilter.all);
    expect(cubit.state.visibleLines, hasLength(10));
    expect(cubit.state.visibleLines.take(2).every((l) => l.needsRecount), isTrue);

    await cubit.close();
  });

  test('submit_retry_keeps_key', () async {
    var seq = 0;
    final repo = T7F7StocktakeRepository(session: t7f7RecountSession())
      ..submitRecountError = const AppException(AppErrorCode.network);
    final cubit = StocktakeRecountCubit(
      repository: repo,
      sessionId: kT7F6Session1Id,
      newKey: () => 'key-${++seq}',
    );
    await cubit.load();
    cubit.setCount(kT7F7LineB, '10');
    cubit.setCount(kT7F7LineD, '39');

    await cubit.submitRecount();
    expect(cubit.state.submitErrorIsNetwork, isTrue);

    repo.submitRecountError = null;
    await cubit.submitRecount();
    expect(repo.submitRecountCalls, hasLength(2));
    expect(
      repo.submitRecountCalls[0].idempotencyKey,
      repo.submitRecountCalls[1].idempotencyKey,
    );

    await cubit.close();
  });
}
