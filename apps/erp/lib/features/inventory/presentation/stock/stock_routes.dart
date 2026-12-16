import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../logic/hub/warehouse_layout.dart';
import '../../logic/stock/stock_detail_view.dart';
import '../hub/warehouse_tab_page.dart';
import '../patterns/inventory_subroute_page.dart';
import '../supplier_rebate/supplier_compare_page.dart';
import 'stock_detail_page.dart';
import 'stock_list_page.dart';

List<RouteBase> stockRoutes() => [
      GoRoute(
        path: '/warehouse/stock',
        name: 'warehouse.stock',
        pageBuilder: (context, state) {
          final q = state.uri.queryParameters['q'];
          final autofocus = state.uri.queryParameters['focus'] == '1';
          return WarehouseTabPage(
            key: state.pageKey,
            name: state.name,
            child: StockListPage(
              initialQuery: q,
              autofocusSearch: autofocus,
            ),
          );
        },
        routes: [
          GoRoute(
            path: ':productId',
            name: 'warehouse.stock.detail',
            pageBuilder: (context, state) {
              final productId = state.pathParameters['productId']!;
              final initialName =
                  state.extra is String ? state.extra as String : null;
              final initialView =
                  state.uri.queryParameters['view'] == 'suppliers'
                      ? StockDetailView.suppliers
                      : StockDetailView.detail;
              return InventorySubroutePage(
                key: state.pageKey,
                name: 'warehouse.stock.detail',
                maxWidth: 900,
                child: StockDetailPage(
                  productId: productId,
                  initialName: initialName,
                  initialView: initialView,
                ),
              );
            },
            routes: [
              GoRoute(
                path: 'suppliers',
                name: 'warehouse.stock.suppliers',
                redirect: (context, state) {
                  if (warehouseUsesWebLayout(MediaQuery.sizeOf(context))) {
                    final id =
                        Uri.encodeComponent(state.pathParameters['productId']!);
                    return '/warehouse/stock/$id?view=suppliers';
                  }
                  return null;
                },
                builder: (context, state) {
                  final productId = state.pathParameters['productId']!;
                  return SupplierComparePage(productId: productId);
                },
              ),
            ],
          ),
        ],
      ),
    ];
