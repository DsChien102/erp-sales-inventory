import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_tab_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:go_router/go_router.dart';

import 'stock_policy_page.dart';
import 'stock_threshold_single_page.dart';

List<RouteBase> stockPolicyRoutes() => [
      GoRoute(
        path: '/warehouse/stock-policy',
        name: 'warehouse.stock_policy',
        pageBuilder: (context, state) => WarehouseTabPage(
          key: state.pageKey,
          name: state.name,
          child: StockPolicyPage(
            initialTab: state.uri.queryParameters['tab'],
          ),
        ),
        routes: [
          GoRoute(
            path: 'product/:productId',
            name: 'warehouse.stock_policy.product',
            pageBuilder: (context, state) {
              final productId = state.pathParameters['productId']!;
              return InventorySubroutePage<bool>(
                key: state.pageKey,
                name: state.name,
                maxWidth: 560,
                background: context.vColors.surface,
                child: StockThresholdSinglePage(
                  productId: productId,
                  initialName: state.extra is String ? state.extra as String : null,
                ),
              );
            },
          ),
        ],
      ),
    ];
