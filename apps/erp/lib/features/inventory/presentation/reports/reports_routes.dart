import 'package:erp/features/inventory/data/reports/reports_repository.dart';
import 'package:erp/features/inventory/logic/reports/gross_profit_state.dart';
import 'package:erp/features/inventory/logic/reports/report_period.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_tab_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/reports/gross_profit_page.dart';
import 'package:erp/features/inventory/presentation/reports/movement_detail_page.dart';
import 'package:erp/features/inventory/presentation/reports/stock_card_page.dart';
import 'package:erp/features/inventory/presentation/reports/stock_report_page.dart';
import 'package:erp/features/inventory/presentation/reports/supplier_purchase_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

Widget _withRepository(ReportsRepository? repository, Widget child) {
  if (repository == null) return child;
  return RepositoryProvider<ReportsRepository>.value(
    value: repository,
    child: child,
  );
}

ReportPeriod _periodOf(GoRouterState state) {
  final q = state.uri.queryParameters;
  return ReportPeriod.fromQuery(q['from'], q['to'], DateTime.now());
}

void _backOr(BuildContext context, String fallback) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}

/// Báo cáo kho (BJ-15): 055 báo cáo + thẻ kho, 056, lãi gộp, nhập theo NCC.
/// Mọi màn nằm ngoài `StatefulShellRoute`, như `costingRoutes()`.
List<RouteBase> reportsRoutes({ReportsRepository? repository}) {
  return [
    GoRoute(
      path: '/warehouse/reports/stock',
      name: 'warehouse.reports',
      pageBuilder: (context, state) => WarehouseTabPage(
        key: state.pageKey,
        name: state.name,
        child: _withRepository(
          repository,
          StockReportPage(
            initialPeriod: _periodOf(state),
            onBack: () => _backOr(context, '/warehouse'),
          ),
        ),
      ),
      routes: [
        GoRoute(
          path: ':productId',
          builder: (context, state) {
            final fromStock = state.uri.queryParameters['back'] == 'stock';
            return _withRepository(
              repository,
              StockCardPage(
                productId: state.pathParameters['productId']!,
                initialPeriod: _periodOf(state),
                fromStock: fromStock,
                initialName: state.extra is String ? state.extra as String : null,
              ),
            );
          },
        ),
      ],
    ),
    GoRoute(
      path: '/warehouse/movements/:movementId',
      name: 'warehouse.movements.detail',
      pageBuilder: (context, state) => InventorySubroutePage<void>(
        key: state.pageKey,
        name: state.name,
        maxWidth: 640, // movement-web.js:15
        topInset: 72, // shell.css:112 (16) + .t7cs-d 56 (t7.css:1428)
        centerWithinBounds: true,
        child: _withRepository(
          repository,
          MovementDetailPage(
            movementId: state.pathParameters['movementId']!,
            onBack: () => _backOr(context, '/warehouse/reports/stock'),
          ),
        ),
      ),
    ),
    GoRoute(
      path: '/warehouse/reports/gross-profit',
      name: 'warehouse.reports.grossProfit',
      pageBuilder: (context, state) {
        final mode = state.uri.queryParameters['mode'] == 'ORDER'
            ? GrossProfitMode.order
            : GrossProfitMode.product;
        return WarehouseTabPage(
          key: state.pageKey,
          name: state.name,
          child: _withRepository(
            repository,
            GrossProfitPage(
              initialPeriod: _periodOf(state),
              initialMode: mode,
              onBack: () => _backOr(context, '/warehouse'),
            ),
          ),
        );
      },
    ),
    GoRoute(
      path: '/warehouse/reports/supplier-purchases',
      name: 'warehouse.reports.supplierPurchases',
      pageBuilder: (context, state) => WarehouseTabPage(
        key: state.pageKey,
        name: state.name,
        child: _withRepository(
          repository,
          SupplierPurchasePage(
            initialPeriod: _periodOf(state),
            onBack: () => _backOr(context, '/warehouse'),
          ),
        ),
      ),
    ),
  ];
}
