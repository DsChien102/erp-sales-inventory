import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_repository.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_result_view.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_rules.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_tab_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_count_page.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_create_page.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_list_page.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_recount_page.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_result_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

Widget _withRepository(StocktakeRepository? repository, Widget child) {
  if (repository == null) return child;
  return RepositoryProvider<StocktakeRepository>.value(
    value: repository,
    child: child,
  );
}

List<RouteBase> stocktakeRoutes({StocktakeRepository? repository}) {
  void backToList(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/warehouse/stocktakes');
    }
  }

  return [
    GoRoute(
      path: '/warehouse/stocktakes',
      name: 'warehouse.stocktakes',
      pageBuilder: (context, state) => WarehouseTabPage<void>(
        key: state.pageKey,
        name: state.name,
        child: _withRepository(
          repository,
          StocktakeListPage(
            onOpen: (row) => context.push(stocktakeRouteFor(row.id, row.status)),
            onCreate: () => context.push('/warehouse/stocktakes/new'),
            onBack: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                context.go('/warehouse');
              }
            },
          ),
        ),
      ),
      routes: [
        GoRoute(
          path: 'new',
          builder: (context, state) {
            final productId = state.uri.queryParameters['productId'];
            final lotId = state.uri.queryParameters['lotId'];
            return _withRepository(
              repository,
              StocktakeCreatePage(
                initialProductId: productId,
                initialLotId: lotId,
                onOpened: (id) => context.go('/warehouse/stocktakes/$id/count'),
                onOpenConflict: (id, status) =>
                    context.go(stocktakeRouteFor(id, status)),
                onBack: () => backToList(context),
              ),
            );
          },
        ),
        GoRoute(
          path: ':sessionId/count',
          builder: (context, state) {
            final sessionId = state.pathParameters['sessionId']!;
            return _withRepository(
              repository,
              StocktakeCountPage(
                sessionId: sessionId,
                onNavigate: (id, status, {bool finished = false}) {
                  if (status == StocktakeStatus.completed ||
                      status == StocktakeStatus.cancelled) {
                    context.go(
                      '/warehouse/stocktakes/$id/result',
                      extra: finished ? const StocktakeFinished() : null,
                    );
                  } else {
                    context.go(stocktakeRouteFor(id, status));
                  }
                },
                onBackToList: () => backToList(context),
              ),
            );
          },
        ),
        GoRoute(
          path: ':sessionId/recount',
          builder: (context, state) {
            final sessionId = state.pathParameters['sessionId']!;
            return _withRepository(
              repository,
              StocktakeRecountPage(
                sessionId: sessionId,
                onNavigate: (id, status, {bool finished = false}) {
                  if (status == StocktakeStatus.completed ||
                      status == StocktakeStatus.cancelled) {
                    context.go(
                      '/warehouse/stocktakes/$id/result',
                      extra: finished ? const StocktakeFinished() : null,
                    );
                  } else {
                    context.go(stocktakeRouteFor(id, status));
                  }
                },
                onBackToList: () => backToList(context),
              ),
            );
          },
        ),
        GoRoute(
          path: ':sessionId/result',
          pageBuilder: (context, state) {
            final sessionId = state.pathParameters['sessionId']!;
            return InventorySubroutePage<void>(
              key: state.pageKey,
              name: 'warehouse.stocktakes.result',
              maxWidth: 960,
              topInset: 72, // shared/shell.css:112 (16) + t7.css:1305 (56)
              centerWithinBounds: true,
              background: context.vColors.background,
              child: _withRepository(
                repository,
                StocktakeResultPage(
                  sessionId: sessionId,
                  finished: state.extra is StocktakeFinished,
                  onBackToList: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/warehouse/stocktakes');
                    }
                  },
                  onViewStock: () => context.go('/warehouse/stock'),
                ),
              ),
            );
          },
        ),
      ],
    ),
  ];
}

