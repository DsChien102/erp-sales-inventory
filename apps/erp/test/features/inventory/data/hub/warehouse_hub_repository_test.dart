import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:erp/features/inventory/data/core/inventory_rpc.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';

class MockInventoryRpc extends Mock implements InventoryRpc {}

void main() {
  group('WarehouseHubRepository', () {
    late MockInventoryRpc mockRpc;
    late WarehouseHubRepository repository;

    setUp(() {
      mockRpc = MockInventoryRpc();
      repository = WarehouseHubRepository(rpc: mockRpc);
    });

    test('getSummary_calls_rpc_and_parses_activated', () async {
      when(() => mockRpc.query('get_warehouse_hub_summary'))
          .thenAnswer((_) async => {'activated': true, 'problems': null});

      final summary = await repository.getSummary();

      expect(summary.activated, isTrue);
      expect(summary.problems, isNull);
      verify(() => mockRpc.query('get_warehouse_hub_summary')).called(1);
    });

    test('getSummary_handles_activated_false', () async {
      when(() => mockRpc.query('get_warehouse_hub_summary'))
          .thenAnswer((_) async => {'activated': false, 'problems': null});

      final summary = await repository.getSummary();

      expect(summary.activated, isFalse);
      expect(summary.problems, isNull);
    });

    test('hub_summary_text_joins_nonzero', () async {
      when(() => mockRpc.query('get_warehouse_hub_summary')).thenAnswer(
        (_) async => {
          'activated': true,
          'problems': {
            'out': 2,
            'low': 1,
            'expired': 1,
            'near_expiry': 0,
            'products': 3,
          },
        },
      );

      final summary = await repository.getSummary();

      expect(summary.activated, isTrue);
      expect(summary.problems, isNotNull);
      expect(summary.problems!.count, 3);
      expect(
        summary.problems!.text,
        '2 hết hàng · 1 tồn thấp · 1 có lô hết hạn',
      );
    });

    test('hub_problems_zero_is_null', () async {
      when(() => mockRpc.query('get_warehouse_hub_summary')).thenAnswer(
        (_) async => {
          'activated': true,
          'problems': {
            'out': 0,
            'low': 0,
            'expired': 0,
            'near_expiry': 0,
            'products': 0,
          },
        },
      );

      final summary = await repository.getSummary();

      expect(summary.activated, isTrue);
      expect(summary.problems, isNull);
      expect(summary.openStocktakes, 0);
    });

    test('hub_attention_stocktakes parses stocktakes_open when activated only',
        () async {
      when(() => mockRpc.query('get_warehouse_hub_summary')).thenAnswer(
        (_) async => {
          'activated': true,
          'problems': {
            'out': 0,
            'low': 0,
            'expired': 0,
            'near_expiry': 0,
            'products': 0,
            'stocktakes_open': 2,
          },
        },
      );

      final active = await repository.getSummary();
      expect(active.openStocktakes, 2);

      when(() => mockRpc.query('get_warehouse_hub_summary')).thenAnswer(
        (_) async => {
          'activated': false,
          'problems': {
            'stocktakes_open': 2,
          },
        },
      );

      final inactive = await repository.getSummary();
      expect(inactive.openStocktakes, 0);
    });

    test('hub_attention_programs_reached parses programs_reached when activated only',
        () async {
      when(() => mockRpc.query('get_warehouse_hub_summary')).thenAnswer(
        (_) async => {
          'activated': true,
          'problems': {
            'out': 0,
            'low': 0,
            'expired': 0,
            'near_expiry': 0,
            'products': 0,
            'programs_reached': 2,
            'cost_runs_todo': 3,
          },
        },
      );

      final active = await repository.getSummary();
      expect(active.programsReached, 2);
      expect(active.costRunsTodo, 3);

      when(() => mockRpc.query('get_warehouse_hub_summary')).thenAnswer(
        (_) async => {
          'activated': false,
          'problems': {
            'programs_reached': 2,
            'cost_runs_todo': 3,
          },
        },
      );

      final inactive = await repository.getSummary();
      expect(inactive.programsReached, 0);
      expect(inactive.costRunsTodo, 0);
    });

    test('hub_parses_cost_runs_todo defaults to zero when missing', () async {
      when(() => mockRpc.query('get_warehouse_hub_summary')).thenAnswer(
        (_) async => {
          'activated': true,
          'problems': {
            'out': 0,
            'low': 0,
            'expired': 0,
            'near_expiry': 0,
            'products': 0,
            'programs_reached': 1,
            'cost_runs_pending': 1,
          },
        },
      );

      final active = await repository.getSummary();
      expect(active.costRunsTodo, 0);
    });

    test('repository_maps_head_fields', () async {
      when(() => mockRpc.query('get_warehouse_hub_summary')).thenAnswer(
        (_) async => {
          'activated': true,
          'warehouse_name': 'Kho chính',
          'as_of': '2026-12-01T02:41:00Z',
          'product_count': 8,
          'problems': {
            'out': 1,
            'low': 2,
            'expired': 1,
            'near_expiry': 1,
            'products': 4,
          },
        },
      );

      final summary = await repository.getSummary();

      expect(summary.warehouseName, 'Kho chính');
      expect(summary.productCount, 8);
      expect(summary.asOf, DateTime.parse('2026-12-01T02:41:00Z').toLocal());
      expect(repository.lastSummary, summary);
    });

    test('missing_new_keys_are_null', () async {
      when(() => mockRpc.query('get_warehouse_hub_summary')).thenAnswer(
        (_) async => {'activated': true, 'problems': null},
      );

      final summary = await repository.getSummary();

      expect(summary.warehouseName, '');
      expect(summary.productCount, isNull);
      expect(summary.asOf, isNull);
    });
  });
}
