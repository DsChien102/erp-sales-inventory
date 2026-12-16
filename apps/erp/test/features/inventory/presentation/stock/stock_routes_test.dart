import 'package:erp/core/di/injection.dart';
import 'package:erp/features/dashboard/presentation/widgets/erp_bottom_navigation.dart';
import 'package:erp/features/inventory/data/core/inventory_rpc.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/presentation/stock/stock_detail_page.dart';
import 'package:erp/features/inventory/presentation/stock/stock_list_page.dart';
import 'package:erp/features/inventory/presentation/supplier_rebate/supplier_compare_page.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_router_harness.dart';

class _HubRpcWithProblems extends Fake implements InventoryRpc {
  @override
  Future<Map<String, dynamic>> query(
    String fn, [
    Map<String, dynamic> params = const {},
  ]) async =>
      {
        'activated': true,
        'problems': {
          'out': 1,
          'low': 1,
          'expired': 0,
          'near_expiry': 0,
          'products': 2,
        },
      };
}

void main() {
  setUp(() async {
    await setUpInventoryRouterTest();
  });

  tearDown(() async {
    await tearDownInventoryRouterTest();
  });

  group('StockRoutes & Hub integration', () {
    // T7-F1 (Q23): Home iPhone bỏ "Tồn kho cần chú ý" + nút nhanh; vào Tồn kho
    // bằng thẻ lưới hoặc ô tìm.
    testWidgets('hub_tile_stock_opens_stock', (tester) async {
      if (getIt.isRegistered<WarehouseHubRepository>()) {
        getIt.unregister<WarehouseHubRepository>();
      }
      getIt.registerSingleton<WarehouseHubRepository>(
        WarehouseHubRepository(rpc: _HubRpcWithProblems()),
      );

      await pumpInventoryApp(
        tester,
        location: '/warehouse',
      );
      await tester.pumpAndSettle();

      final tile = find.byKey(const Key('hub_tile_stock'));
      expect(tile, findsOneWidget);
      expect(
        find.descendant(of: tile, matching: find.text('2')),
        findsOneWidget,
      );

      await tester.tap(tile);
      await tester.pumpAndSettle();

      expect(find.byType(StockListPage), findsOneWidget);
      expect(find.byType(ErpBottomNavigation), findsNothing);
    });

    testWidgets('hub_search_opens_stock', (tester) async {
      await pumpInventoryApp(
        tester,
        location: '/warehouse',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('hub_search')));
      await tester.pumpAndSettle();

      expect(find.byType(StockListPage), findsOneWidget);
    });

    testWidgets('route_detail_opens_product', (tester) async {
      await pumpInventoryApp(
        tester,
        location: '/warehouse/stock/INV-NOB',
      );
      await tester.pumpAndSettle();

      expect(find.byType(StockDetailPage), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(StockDetailPage),
          matching: find.text('Nobivac DHPPi'),
        ),
        findsOneWidget,
      );
      expect(find.byType(ErpBottomNavigation), findsNothing);
    });

    testWidgets('suppliers_redirects_wide', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock/nob/suppliers',
      );
      await tester.pumpAndSettle();

      expect(
        appRouter.routeInformationProvider.value.uri.toString(),
        '/warehouse/stock/nob?view=suppliers',
      );
      expect(find.byType(StockDetailPage), findsOneWidget);
      expect(find.byKey(const Key('inventory_subroute_scrim')), findsOneWidget);
    });

    testWidgets('suppliers_full_page_narrow', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse/stock/nob/suppliers',
      );
      await tester.pumpAndSettle();

      expect(find.byType(SupplierComparePage), findsOneWidget);
      expect(find.byKey(const Key('inventory_subroute_scrim')), findsNothing);
    });

    testWidgets('push_from_receipt_editor_wide', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts',
      );
      await tester.pumpAndSettle();

      appRouter.push('/warehouse/stock/nob/suppliers');
      await tester.pumpAndSettle();

      expect(find.byType(StockDetailPage), findsOneWidget);
      expect(find.byKey(const Key('inventory_subroute_scrim')), findsOneWidget);

      appRouter.pop();
      await tester.pumpAndSettle();

      expect(find.byType(StockDetailPage), findsNothing);
      expect(
        appRouter.routerDelegate.currentConfiguration.uri.path,
        '/warehouse/receipts',
      );
    });
  });
}
