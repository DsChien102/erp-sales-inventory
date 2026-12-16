import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_summary.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_hub_cubit.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_hub_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockHubRepo extends Mock implements WarehouseHubRepository {}

void main() {
  testWidgets('receipts_tile_opens_receipts_route', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final repo = _MockHubRepo();
    when(() => repo.lastSummary).thenReturn(null);
    when(() => repo.getSummary()).thenAnswer(
      (_) async => const WarehouseHubSummary(
        activated: true,
        warehouseName: 'Kho chính',
        productCount: 8,
      ),
    );

    String? visited;
    final router = GoRouter(
      initialLocation: '/warehouse',
      routes: [
        GoRoute(
          path: '/warehouse',
          builder: (_, _) => WarehouseHubPage(
            cubit: WarehouseHubCubit(repository: repo),
          ),
        ),
        GoRoute(
          path: '/warehouse/receipts',
          builder: (_, _) {
            visited = '/warehouse/receipts';
            return const Scaffold(body: Text('receipts'));
          },
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        theme: VTheme.lightTheme,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('hub_tile_receipts')));
    await tester.pumpAndSettle();

    expect(visited, '/warehouse/receipts');
  });
}
