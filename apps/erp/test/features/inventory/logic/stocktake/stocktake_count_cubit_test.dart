import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_cubit.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f6_samples.dart';
import '../../support/t7f7_samples.dart';

class _FakeCountRepository extends Fake implements StocktakeRepository {
  StocktakeSession session = StocktakeSession(
    id: 's1',
    code: 'KK-261112-01',
    scopeKind: StocktakeScopeKind.all,
    scopeLabel: 'Toàn kho',
    counterName: 'Nguyễn Văn An',
    reason: 'Kiểm kê định kỳ',
    status: StocktakeStatus.counting,
    openedAt: DateTime(2026, 11, 12, 18, 30),
    lines: const [
      StocktakeLine(
        lineId: 'l1',
        productId: 'p1',
        productName: 'Oxytetracycline LA',
        productCode: 'SP-000147',
        isExpired: false,
        uom: 'chai',
        isUnexpected: false,
        needsRecount: false,
        draftQty: 4.5,
      ),
      StocktakeLine(
        lineId: 'l2',
        productId: 'p2',
        productName: 'Tylosin 20%',
        productCode: 'SP-000122',
        lotId: 'lot1',
        lotCode: 'TY2511',
        isExpired: false,
        uom: 'lọ',
        isUnexpected: false,
        needsRecount: false,
      ),
    ],
  );

  final List<({String sessionId, String lineId, num? quantity})> draftCalls = [];

  @override
  Future<StocktakeSession> get(String sessionId) async => session;

  @override
  Future<void> saveDraft({
    required String sessionId,
    required String lineId,
    num? quantity,
  }) async {
    draftCalls.add((sessionId: sessionId, lineId: lineId, quantity: quantity));
  }
}

void main() {
  test(
    'count_draft_debounced calls saveDraft once with last value after 400ms',
    () async {
      final repo = _FakeCountRepository();
      final cubit = StocktakeCountCubit(repository: repo, sessionId: 's1');
      await cubit.load();

      expect(cubit.state.inputs['l1'], '4,5');
      expect(cubit.state.countedCount, 1);

      cubit.setCount('l2', '3');
      await Future<void>.delayed(const Duration(milliseconds: 150));
      cubit.setCount('l2', '3,5');
      await Future<void>.delayed(const Duration(milliseconds: 150));

      expect(repo.draftCalls, isEmpty);

      await Future<void>.delayed(const Duration(milliseconds: 450));

      expect(repo.draftCalls, hasLength(1));
      expect(repo.draftCalls.single.sessionId, 's1');
      expect(repo.draftCalls.single.lineId, 'l2');
      expect(repo.draftCalls.single.quantity, 3.5);

      await cubit.close();
    },
  );

  test('unexpected_first', () async {
    final repo = T7F7StocktakeRepository(session: t7f7CountingSession());
    final cubit = StocktakeCountCubit(
      repository: repo,
      sessionId: kT7F6Session1Id,
    );
    await cubit.load();

    await cubit.addUnexpected(
      productId: kT7F7ProdBravecto,
      lotId: kT7F7LotBV2701,
    );
    expect(cubit.state.visibleLineIds.first, kT7F7LineX);
    expect(cubit.state.visibleLines.first.lineId, kT7F7LineX);

    cubit.setFilter(StocktakeCountFilter.done);
    expect(cubit.state.visibleLineIds, isNot(contains(kT7F7LineX)));

    // Nếu thêm khi đang ở bộ lọc "Đã đếm", dòng mới vẫn được đưa lên đầu visibleLineIds
    final added2 = const StocktakeLine(
      lineId: 'extra-2',
      productId: kT7F7ProdNexGard,
      productName: 'NexGard Spectra M',
      productCode: 'SP-000215',
      isExpired: false,
      uom: 'viên',
      isUnexpected: true,
      needsRecount: false,
    );
    repo.addUnexpectedResult = added2;
    await cubit.addUnexpected(productId: kT7F7ProdNexGard);
    expect(cubit.state.visibleLineIds.first, 'extra-2');

    await cubit.close();
  });

  test('typing_keeps_filter_rows', () async {
    final repo = T7F7StocktakeRepository(session: t7f7CountingSession());
    final cubit = StocktakeCountCubit(
      repository: repo,
      sessionId: kT7F6Session1Id,
    );
    await cubit.load();
    expect(cubit.state.filter, StocktakeCountFilter.todo);
    expect(cubit.state.visibleLineIds, hasLength(7));

    cubit.setCount(kT7F7LineC, '3');
    expect(cubit.state.visibleLineIds, hasLength(7));
    expect(cubit.state.visibleLineIds, contains(kT7F7LineC));

    cubit.setFilter(StocktakeCountFilter.todo);
    expect(cubit.state.visibleLineIds, hasLength(6));
    expect(cubit.state.visibleLineIds, isNot(contains(kT7F7LineC)));

    await cubit.close();
  });

  test('submit_network_flag', () async {
    final repo = T7F7StocktakeRepository(session: t7f7CountingSession())
      ..submitFirstError = const AppException(AppErrorCode.network);
    final cubit = StocktakeCountCubit(
      repository: repo,
      sessionId: kT7F6Session1Id,
    );
    await cubit.load();
    for (final line in cubit.state.lines) {
      cubit.setCount(line.lineId, '1');
    }
    await cubit.submitFirst();
    expect(cubit.state.submitErrorIsNetwork, isTrue);

    repo.submitFirstError = const AppException('SERVER_ERR');
    await cubit.submitFirst();
    expect(cubit.state.submitErrorIsNetwork, isFalse);

    await cubit.close();
  });

  test('navigated_finished', () async {
    final repo = T7F7StocktakeRepository(session: t7f7RecountSession());
    final cubit = StocktakeCountCubit(
      repository: repo,
      sessionId: kT7F6Session1Id,
    );
    await cubit.load();
    expect(cubit.state.navigatedStatus, StocktakeStatus.recount);
    expect(cubit.state.navigatedFinished, isFalse);

    repo.session = t7f7CountingSession();
    await cubit.load();
    for (final line in cubit.state.lines) {
      cubit.setCount(line.lineId, '1');
    }
    await cubit.submitFirst();
    expect(cubit.state.navigatedStatus, StocktakeStatus.recount);
    expect(cubit.state.navigatedFinished, isTrue);

    await cubit.close();
  });

  test('cancel_finished_true', () async {
    final repo = T7F7StocktakeRepository(session: t7f7CountingSession());
    final cubit = StocktakeCountCubit(
      repository: repo,
      sessionId: kT7F6Session1Id,
    );
    await cubit.load();
    await cubit.cancel('Mở nhầm');
    expect(cubit.state.navigatedStatus, StocktakeStatus.cancelled);
    expect(cubit.state.navigatedFinished, isTrue);

    await cubit.close();
  });
}

