import 'dart:async';

import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_hub_cubit.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_hub_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockHubRepo extends Mock implements WarehouseHubRepository {}

void main() {
  late _MockHubRepo repo;

  const summary = WarehouseHubSummary(
    activated: true,
    warehouseName: 'Kho chính',
    productCount: 8,
    problems: WarehouseAttention(count: 4, text: '1 hết hàng'),
  );

  setUp(() {
    repo = _MockHubRepo();
    when(() => repo.lastSummary).thenReturn(null);
  });

  test('hub_state_has_no_owner_flag', () {
    const state = WarehouseHubLoaded(summary: summary);
    expect(state.summary, summary);
  });

  test('cubit_starts_from_last_summary', () {
    when(() => repo.lastSummary).thenReturn(summary);
    final cubit = WarehouseHubCubit(repository: repo);
    addTearDown(cubit.close);

    expect(cubit.state, const WarehouseHubLoaded(summary: summary));
  });

  test('refresh_keeps_loaded_while_fetching', () async {
    final second = Completer<WarehouseHubSummary>();
    when(() => repo.lastSummary).thenReturn(summary);
    when(() => repo.getSummary()).thenAnswer((_) => second.future);

    final cubit = WarehouseHubCubit(repository: repo);
    addTearDown(cubit.close);
    final states = <WarehouseHubState>[];
    final sub = cubit.stream.listen(states.add);
    addTearDown(sub.cancel);

    final fut = cubit.refresh();
    expect(cubit.state, const WarehouseHubLoaded(summary: summary));
    expect(states, isEmpty);

    second.completeError(Exception('boom'));
    await fut;

    expect(cubit.state, const WarehouseHubLoaded(summary: summary));
    expect(states.whereType<WarehouseHubLoading>(), isEmpty);
  });
}
