import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_hub_page.dart';

List<RouteBase> warehouseHubRoutes() => [
      GoRoute(
        path: '/warehouse',
        name: 'warehouse',
        redirect: (context, state) {
          if (state.uri.path == '/warehouse' &&
              warehouseUsesWebLayout(MediaQuery.sizeOf(context))) {
            return '/warehouse/stock';
          }
          return null;
        },
        builder: (context, state) => const WarehouseHubPage(),
        routes: [
          GoRoute(
            path: 'area/:areaId',
            name: 'warehouse.area',
            redirect: (context, state) {
              return switch (state.pathParameters['areaId']) {
                'inventory' => '/warehouse/stock',
                'movement' => '/warehouse/receipts',
                'control' => '/warehouse/stocktakes',
                'valuation' => '/warehouse/costing',
                'history' => '/warehouse/reports/stock',
                'setup' => '/warehouse/stock-policy',
                _ => '/warehouse',
              };
            },
          ),
        ],
      ),
    ];

GoRoute inventoryRedirectRoute() => GoRoute(
      path: '/inventory',
      redirect: (_, _) => '/warehouse',
    );
