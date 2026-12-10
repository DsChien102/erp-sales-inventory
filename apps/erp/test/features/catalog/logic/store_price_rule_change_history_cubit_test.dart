import 'dart:async';

import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/data/product_price_repository.dart';
import 'package:erp/features/catalog/logic/store_price_rule_change_history_cubit.dart';
import 'package:erp/features/catalog/logic/store_price_rule_change_history_state.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakePriceRepo extends Fake implements ProductPriceRepository {
  _FakePriceRepo(this.onGetHistory);

  final Future<StorePriceRuleChangeHistoryResultDto> Function(int limit, int offset)
      onGetHistory;

  @override
  Future<StorePriceRuleChangeHistoryResultDto> getStorePriceRuleHistory({
    int limit = 50,
    int offset = 0,
  }) {
    return onGetHistory(limit, offset);
  }
}

StorePriceRuleChangeHistoryEntryDto _entry(String id) {
  return StorePriceRuleChangeHistoryEntryDto(
    id: id,
    occurredAt: DateTime.utc(2026, 11, 1),
    actorDisplayName: 'Lan Anh',
    summary: 'Cập nhật khung giá',
    listMarkupAfter: 0.28,
    floorMarkupAfter: 0.14,
    isCurrent: id == 'e1',
  );
}

void main() {
  test('history: loadMore lỗi giữ danh sách + loadMoreError; gọi 2 lần liền chỉ 1 lời gọi (Q28)', () async {
    var calls = 0;
    Completer<StorePriceRuleChangeHistoryResultDto>? pendingLoadMore;
    var failNext = false;

    final repo = _FakePriceRepo((limit, offset) async {
      calls++;
      if (offset == 0) {
        return StorePriceRuleChangeHistoryResultDto(
          items: [_entry('e1')],
          totalCount: 3,
        );
      }
      if (failNext) {
        throw const AppException(AppErrorCode.network);
      }
      pendingLoadMore = Completer<StorePriceRuleChangeHistoryResultDto>();
      return pendingLoadMore!.future;
    });

    final cubit = StorePriceRuleChangeHistoryCubit(
      productPriceRepository: repo,
      pageSize: 1,
    );
    await cubit.load();
    expect(calls, 1);

    // Gọi 2 lần liền khi chưa xong -> chỉ 1 lời gọi
    final f1 = cubit.loadMore();
    final f2 = cubit.loadMore();
    expect(calls, 2);
    pendingLoadMore!.complete(
      StorePriceRuleChangeHistoryResultDto(
        items: [_entry('e2')],
        totalCount: 3,
      ),
    );
    await Future.wait([f1, f2]);

    final loaded = cubit.state as StorePriceRuleChangeHistoryLoaded;
    expect(loaded.items.length, 2);

    // Lỗi loadMore -> giữ danh sách + loadMoreError
    failNext = true;
    await cubit.loadMore();

    final afterErr = cubit.state as StorePriceRuleChangeHistoryLoaded;
    expect(afterErr.items.length, 2);
    expect(afterErr.isLoadingMore, isFalse);
    expect(afterErr.loadMoreError, isNotNull);

    cubit.clearLoadMoreError();
    expect((cubit.state as StorePriceRuleChangeHistoryLoaded).loadMoreError, isNull);
  });

  test('history: đóng cubit khi đang tải thêm không ném lỗi emit (review T2-F6 #4)', () async {
    final pending = Completer<StorePriceRuleChangeHistoryResultDto>();
    final repo = _FakePriceRepo((limit, offset) async {
      if (offset == 0) {
        return StorePriceRuleChangeHistoryResultDto(
          items: [_entry('e1')],
          totalCount: 3,
        );
      }
      return pending.future;
    });
    final cubit = StorePriceRuleChangeHistoryCubit(
      productPriceRepository: repo,
      pageSize: 1,
    );
    await cubit.load();
    final f = cubit.loadMore();
    await cubit.close();
    pending.complete(
      StorePriceRuleChangeHistoryResultDto(items: [_entry('e2')], totalCount: 3),
    );
    await expectLater(f, completes);
  });
}
