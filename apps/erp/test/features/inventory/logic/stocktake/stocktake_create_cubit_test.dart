import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_create_cubit.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_create_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f6_samples.dart';

void main() {
  group('StocktakeCreateCubit', () {
    test('create_default_counter_me', () async {
      final repo = FakeStocktakeRepository();
      final cubit = StocktakeCreateCubit(repository: repo);
      await cubit.load();

      expect(cubit.state.status, StocktakeCreateStatus.ready);
      expect(cubit.state.counterUserId, kT7F6UserBao);
      expect(cubit.state.reason, 'Kiểm kê định kỳ');
      await cubit.close();
    });

    test('create_from_lot_link', () async {
      final repo = FakeStocktakeRepository();
      final cubit = StocktakeCreateCubit(
        repository: repo,
        initialLotId: kT7F6LotTY2408,
      );
      await cubit.load();

      expect(cubit.state.scopeKind, StocktakeScopeKind.lot);
      expect(cubit.state.selectedLotId, kT7F6LotTY2408);
      expect(cubit.state.fromStockDetail, isTrue);

      cubit.setScopeKind(StocktakeScopeKind.product);
      expect(cubit.state.fromStockDetail, isFalse);
      await cubit.close();
    });

    test('clear_scope_target_keeps_kind', () async {
      final repo = FakeStocktakeRepository();
      final cubit = StocktakeCreateCubit(repository: repo);
      await cubit.load();
      cubit.selectProduct(kT7F6ProdNobivac);
      expect(cubit.state.selectedProductId, kT7F6ProdNobivac);

      cubit.clearScopeTarget();
      expect(cubit.state.scopeKind, StocktakeScopeKind.product);
      expect(cubit.state.selectedProductId, isNull);
      expect(cubit.state.selectedLotId, isNull);
      await cubit.close();
    });

    test('local_conflict_blocks_submit', () async {
      final repo = FakeStocktakeRepository(
        formOptions: t7f6SampleFormOptions(
          openSessions: const [kT7F6OpenAllSession],
        ),
      );
      final cubit = StocktakeCreateCubit(repository: repo);
      await cubit.load();

      expect(cubit.state.activeConflict?.sessionId, kT7F6Session1Id);
      await cubit.submitOpen();
      expect(repo.openCalls, isEmpty);
      await cubit.close();
    });

    test('server_conflict_overrides_and_clears_on_scope_change', () async {
      final repo = FakeStocktakeRepository(
        openResult: const OpenStocktakeResult(
          conflict: StocktakeConflict(
            sessionId: kT7F6Session2Id,
            code: 'KK-261128-02',
            scopeLabel: 'Tylosin 20%',
            status: StocktakeStatus.recount,
          ),
        ),
      );
      final cubit = StocktakeCreateCubit(repository: repo);
      await cubit.load();
      await cubit.submitOpen();

      expect(cubit.state.activeConflict?.sessionId, kT7F6Session2Id);
      expect(cubit.state.activeConflict?.status, StocktakeStatus.recount);

      cubit.setScopeKind(StocktakeScopeKind.product);
      expect(cubit.state.activeConflict, isNull);
      await cubit.close();
    });

    test('submit_retry_keeps_key', () async {
      var seq = 0;
      final repo = FakeStocktakeRepository();
      repo.openError = const AppException(
        AppErrorCode.network,
        serverMessage: 'offline',
      );
      final cubit = StocktakeCreateCubit(
        repository: repo,
        newKey: () => 'key-${++seq}',
      );
      await cubit.load();
      cubit.prepareOpenKey();
      await cubit.submitOpen();

      expect(cubit.state.submitErrorIsNetwork, isTrue);
      expect(cubit.state.submitError, isNotNull);
      expect(repo.openCalls, hasLength(1));

      repo.openError = null;
      await cubit.submitOpen();
      expect(repo.openCalls, hasLength(2));
      expect(
        repo.openCalls[0].idempotencyKey,
        repo.openCalls[1].idempotencyKey,
      );
      expect(cubit.state.openedSessionId, kT7F6Session1Id);
      await cubit.close();
    });

    test('scope_empty_error_kept', () async {
      final repo = FakeStocktakeRepository();
      repo.openError = const AppException(
        InventoryErrorCode.stocktakeScopeEmpty,
        serverMessage: 'Kho chưa có hàng trong phạm vi này để kiểm kê.',
      );
      final cubit = StocktakeCreateCubit(repository: repo);
      await cubit.load();
      await cubit.submitOpen();

      expect(cubit.state.isScopeEmptyError, isTrue);
      expect(
        cubit.state.submitError,
        'Kho chưa có hàng trong phạm vi này để kiểm kê.',
      );
      await cubit.close();
    });
  });
}
