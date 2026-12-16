import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/inventory_rpc.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_hub_cubit.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_hub_state.dart';

class _MockInventoryRpc extends Mock implements InventoryRpc {}

class _ThrowingHubRepo extends WarehouseHubRepository {
  _ThrowingHubRepo(this.error) : super(rpc: _MockInventoryRpc());
  final Object error;

  @override
  Future<WarehouseHubSummary> getSummary() async {
    throw error;
  }
}

class _SuccessHubRepo extends WarehouseHubRepository {
  _SuccessHubRepo(this._summary) : super(rpc: _MockInventoryRpc());
  final WarehouseHubSummary _summary;

  @override
  Future<WarehouseHubSummary> getSummary() async {
    return _summary;
  }
}

void main() {
  group('WarehouseHubSummary', () {
    test('activated_and_problems_fields', () {
      const summary = WarehouseHubSummary(
        activated: true,
        problems: WarehouseAttention(count: 2, text: '2 hàng hỏng'),
      );

      expect(summary.activated, isTrue);
      expect(summary.problems?.count, 2);
      expect(summary.problems?.text, '2 hàng hỏng');
    });
  });

  group('WarehouseHubCubit', () {
    test('cubit_loads_summary', () async {
      final cubit = WarehouseHubCubit(
        repository: _SuccessHubRepo(const WarehouseHubSummary(activated: true)),
      );

      expect(cubit.state, isA<WarehouseHubLoading>());
      await cubit.load();

      expect(cubit.state, isA<WarehouseHubLoaded>());
      final loaded = cubit.state as WarehouseHubLoaded;
      expect(loaded.summary.activated, isTrue);
    });

    test('cubit_error_message_from_app_exception', () async {
      final cubit = WarehouseHubCubit(
        repository: _ThrowingHubRepo(
          const AppException(AppErrorCode.network),
        ),
      );

      await cubit.load();
      expect(cubit.state, isA<WarehouseHubError>());
      final err = cubit.state as WarehouseHubError;
      expect(err.message, const AppException(AppErrorCode.network).userMessage());
    });
  });
}
