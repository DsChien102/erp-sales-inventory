import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:erp/features/sales/presentation.dart';

void main() {
  test('uses required customer search', () async {
    final cubit = SalesCustomerPickerCubit(
      searchCustomers: (query) async => [
        const SalesCustomerListItemVm(
          partnerId: 'partner-1',
          displayName: 'Nguyen Van A',
        ),
      ],
    );

    await cubit.search('Nguyen');

    final state = cubit.state as SalesCustomerPickerLoaded;
    expect(state.items.single.partnerId, 'partner-1');

    await cubit.close();
  });

  test('emits error state on backend failure', () async {
    final cubit = SalesCustomerPickerCubit(
      searchCustomers: (_) => Future.error(Exception('offline')),
    );

    await cubit.search('Nguyen');

    final state = cubit.state as SalesCustomerPickerError;
    expect(state.title, 'Không thể tìm kiếm');
    expect(state.description, 'Kiểm tra kết nối và thử lại.');
    expect(state.query, 'Nguyen');
    expect(state.items, isEmpty);

    await cubit.close();
  });

  test('emits load error when initial search fails', () async {
    final cubit = SalesCustomerPickerCubit(
      searchCustomers: (_) => Future.error(Exception('offline')),
    );

    await cubit.loadInitial();

    final state = cubit.state as SalesCustomerPickerError;
    expect(state.title, 'Không thể tải khách hàng');

    await cubit.close();
  });

  test('stale search result is ignored', () async {
    final first = Completer<List<SalesCustomerListItemVm>>();
    final second = Completer<List<SalesCustomerListItemVm>>();
    final cubit = SalesCustomerPickerCubit(
      searchCustomers: (query) => query == 'a' ? first.future : second.future,
    );

    final f1 = cubit.search('a');
    final f2 = cubit.search('ab');

    second.complete(const [
      SalesCustomerListItemVm(partnerId: 'p-ab', displayName: 'Khách AB'),
    ]);
    await f2;

    first.complete(const [
      SalesCustomerListItemVm(partnerId: 'p-a', displayName: 'Khách A'),
    ]);
    await f1;

    final state = cubit.state as SalesCustomerPickerLoaded;
    expect(state.query, 'ab');
    expect(state.items.single.partnerId, 'p-ab');

    await cubit.close();
  });

  test('search completing after close does not throw', () async {
    final pending = Completer<List<SalesCustomerListItemVm>>();
    final cubit = SalesCustomerPickerCubit(
      searchCustomers: (_) => pending.future,
    );

    final f = cubit.search('a');
    await cubit.close();

    pending.complete(const [
      SalesCustomerListItemVm(partnerId: 'p-a', displayName: 'Khách A'),
    ]);
    await expectLater(f, completes);
  });
}
