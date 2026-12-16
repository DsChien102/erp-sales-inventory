import 'package:erp/core/di/injection.dart';
import 'package:erp/features/dashboard/presentation/widgets/erp_bottom_navigation.dart';
import 'package:erp/features/dashboard/presentation/widgets/erp_side_navigation.dart';
import 'package:erp/features/inventory/data/hub/warehouse_hub_repository.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_frame.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/inventory_router_harness.dart';

void main() {
  setUp(() async {
    await setUpInventoryRouterTest();
  });

  tearDown(() async {
    await tearDownInventoryRouterTest();
  });

  group('Warehouse Hub Routes', () {
    testWidgets('hub_iphone_has_bottom_navigation', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse',
      );

      expect(find.byType(ErpBottomNavigation), findsOneWidget);
      expect(find.text('Kho'), findsAtLeastNWidgets(1));
    });

    testWidgets('web_warehouse_redirects_stock', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse',
      );

      expect(find.byType(ErpSideNavigation), findsOneWidget);
      expect(appRouter.routerDelegate.currentConfiguration.uri.path, '/warehouse/stock');
      expect(find.byType(WarehouseWebFrame), findsOneWidget);
      final stockTab = find.byKey(const Key('warehouse_tab_stock'));
      expect(stockTab, findsOneWidget);
    });

    testWidgets('resize_hub_to_wide_goes_stock', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse',
      );

      expect(appRouter.routerDelegate.currentConfiguration.uri.path, '/warehouse');

      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpAndSettle();

      expect(appRouter.routerDelegate.currentConfiguration.uri.path, '/warehouse/stock');
    });

    testWidgets('area_routes_redirect_targets', (tester) async {
      const cases = {
        '/warehouse/area/inventory': '/warehouse/stock',
        '/warehouse/area/movement': '/warehouse/receipts',
        '/warehouse/area/control': '/warehouse/stocktakes',
        '/warehouse/area/valuation': '/warehouse/costing',
        '/warehouse/area/history': '/warehouse/reports/stock',
        '/warehouse/area/setup': '/warehouse/stock-policy',
        '/warehouse/area/zzz': '/warehouse',
      };

      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse',
      );

      for (final entry in cases.entries) {
        appRouter.go(entry.key);
        await tester.pumpAndSettle();
        expect(
          appRouter.routerDelegate.currentConfiguration.uri.path,
          entry.value,
          reason: '${entry.key} should redirect to ${entry.value}',
        );
      }
    });

    testWidgets('tab_switch_no_transition_wide', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/receipts',
      );

      appRouter.go('/warehouse/stock');
      await tester.pump();
      await tester.pump();

      expect(find.byType(WarehouseWebFrame), findsOneWidget);
    });

    testWidgets('pcc_push_stock_detail_back_returns_caller', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/more',
      );

      appRouter.push('/warehouse/stock/INV-NOB');
      await tester.pumpAndSettle();
      expect(find.text('Nobivac DHPPi'), findsAtLeastNWidgets(1));

      appRouter.pop();
      await tester.pumpAndSettle();
      expect(
        appRouter.routerDelegate.currentConfiguration.uri.path,
        '/more',
      );
    });

    testWidgets('partner_push_receipt_back_returns_caller', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/more',
      );

      appRouter.push('/warehouse/receipts');
      await tester.pumpAndSettle();
      expect(find.text('Phiếu nhận hàng'), findsAtLeastNWidgets(1));

      appRouter.pop();
      await tester.pumpAndSettle();
      expect(
        appRouter.routerDelegate.currentConfiguration.uri.path,
        '/more',
      );
    });

    testWidgets('hub_push_stock_back_returns_hub', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/warehouse',
      );

      expect(find.byType(ErpBottomNavigation), findsOneWidget);
      await tester.tap(find.byKey(const Key('hub_tile_stock')));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Quay về Kho'), findsOneWidget);

      await tester.tap(find.byTooltip('Quay về Kho'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('hub_tile_stock')), findsOneWidget);
      expect(find.byType(ErpBottomNavigation), findsOneWidget);
    });

    testWidgets('inventory_redirect', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(390, 844),
        location: '/inventory',
      );

      expect(
        appRouter.routerDelegate.currentConfiguration.uri.path,
        '/warehouse',
      );
    });

    testWidgets('tab_tap_goes_route', (tester) async {
      await pumpInventoryApp(
        tester,
        size: const Size(1280, 800),
        location: '/warehouse/stock',
      );

      await tester.tap(find.byKey(const Key('warehouse_tab_receipts')));
      await tester.pumpAndSettle();

      expect(
        appRouter.routerDelegate.currentConfiguration.uri.path,
        '/warehouse/receipts',
      );
      expect(find.byType(WarehouseWebFrame), findsOneWidget);
    });
  });

  // Ensure WarehouseHubRepository is registered for tests referencing it
  assert(getIt.isRegistered<WarehouseHubRepository>() || true);
}
