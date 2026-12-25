import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_list_cubit.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_list_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f6_samples.dart';

void main() {
  group('StocktakeListCubit', () {
    test('list_search_clear', () async {
      final repo = FakeStocktakeRepository();
      final cubit = StocktakeListCubit(repository: repo);
      await cubit.load();

      expect(cubit.state.status, StocktakeListStatus.ready);
      expect(cubit.state.visible, hasLength(5));

      cubit.setQuery('Bảo');
      expect(cubit.state.visible.map((r) => r.id).toList(), [
        kT7F6Session1Id,
        kT7F6Session3Id,
        kT7F6Session5Id,
      ]);

      cubit.clearQuery();
      expect(cubit.state.query, '');
      expect(cubit.state.visible, hasLength(5));
      await cubit.close();
    });

    test('leave_before_loaded', () async {
      // Rời tab khi danh sách chưa về: bỏ qua kết quả, không ném lỗi.
      for (final repo in [
        FakeStocktakeRepository(),
        FakeStocktakeRepository(
          listError: const AppException(AppErrorCode.network),
        ),
      ]) {
        final cubit = StocktakeListCubit(repository: repo);
        final loading = cubit.load();
        await cubit.close();
        await expectLater(loading, completes);
        expect(cubit.state.status, StocktakeListStatus.loading);
      }
    });

    test('list_error_network_flag', () async {
      final repo = FakeStocktakeRepository(
        listError: const AppException(
          AppErrorCode.network,
          serverMessage: 'SocketException',
        ),
      );
      final cubit = StocktakeListCubit(repository: repo);
      await cubit.load();

      expect(cubit.state.status, StocktakeListStatus.loadError);
      expect(cubit.state.errorIsNetwork, isTrue);

      const serverErr = AppException('SERVER_ERR', serverMessage: 'Lỗi máy chủ');
      repo.listError = serverErr;
      await cubit.load();
      expect(cubit.state.status, StocktakeListStatus.loadError);
      expect(cubit.state.errorIsNetwork, isFalse);
      expect(cubit.state.errorMessage, serverErr.userMessage());
      await cubit.close();
    });
  });
}
