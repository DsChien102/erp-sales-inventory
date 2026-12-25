import 'package:c45_design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:erp/features/sales/data/models.dart';

import '../models/sales_order/sales_checkout_draft_args.dart';
import '../models/sales_order/sales_checkout_result_args.dart';
import '../orchestration/sales_draft_list_scope.dart';
import '../pages/sales_checkout_invalid_entry_page.dart';
import '../pages/sales_checkout_page.dart';
import '../pages/sales_draft_list_page.dart';
import '../pages/sales_order_compose_page.dart';
import '../pages/sales_order_slip_preview_page.dart';
import '../pages/sales_result_invalid_entry_page.dart';
import '../pages/sales_return_exchange_create_page.dart';
import '../pages/sales_return_exchange_detail_page.dart';
import '../pages/sales_return_exchange_result_page.dart';
import '../pages/sales_return_exchange_settlement_page.dart';
import '../pages/sales_return_exchange_slip_preview_page.dart';
import '../pages/sales_transaction_result_page.dart';
import '../routing/sales_subroute_page.dart';
import '../support/sales_checkout_exit_guard.dart';
import '../support/sales_compose_leave_guard.dart';

part 'sales_typed_routes.g.dart';

/// Dashboard tab orders list — not part of typed sales `$appRoutes`.
abstract final class SalesNav {
  static const ordersList = '/orders';
  static const ordersListName = 'orders.list';

  /// Match order-detail on the stack for `Navigator.popUntil`.
  static bool isOrderDetailRoute(Route<dynamic> route, String orderId) {
    final name = route.settings.name;
    return name == 'sales.orders.detail' ||
        name == SalesOrderDetailRoute(orderId: orderId).location;
  }

  /// Checks whether GoRouter's active configuration contains the order detail
  /// route for [orderId] (including nested imperative matches).
  static bool hasOrderDetailInStack(BuildContext context, String orderId) {
    final router = GoRouter.maybeOf(context);
    if (router == null) return false;
    final targetLocation = SalesOrderDetailRoute(orderId: orderId).location;
    bool containsMatch(RouteMatchBase match) {
      final route = match.route;
      if (route is GoRoute) {
        if (route.name == 'sales.orders.detail' &&
            match.matchedLocation == targetLocation) {
          return true;
        }
        if (match.matchedLocation == targetLocation) return true;
      }
      if (match is ShellRouteMatch) {
        return match.matches.any(containsMatch);
      }
      if (match is ImperativeRouteMatch) {
        return match.matches.matches.any(containsMatch);
      }
      return false;
    }

    return router.routerDelegate.currentConfiguration.matches.any(containsMatch);
  }
}

// ---------------------------------------------------------------------------
// Shell: shared SalesDraftListCubit for drafts + compose
// ---------------------------------------------------------------------------

@TypedShellRoute<SalesDraftShellRoute>(
  routes: <TypedRoute<RouteData>>[
    TypedGoRoute<SalesDraftsRoute>(
      path: '/sales/drafts',
      name: 'sales.drafts',
    ),
    TypedGoRoute<SalesComposeRoute>(
      path: '/sales/compose',
      name: 'sales.compose',
    ),
  ],
)
class SalesDraftShellRoute extends ShellRouteData {
  const SalesDraftShellRoute();

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) {
    return SalesDraftListScope(child: navigator);
  }
}

class SalesDraftsRoute extends GoRouteData with $SalesDraftsRoute {
  const SalesDraftsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const SalesDraftListPage();
  }
}

class SalesComposeRoute extends GoRouteData with $SalesComposeRoute {
  const SalesComposeRoute({
    @TypedQueryParameter(name: 'draftId') this.draftId,
  });

  final String? draftId;

  @override
  Future<bool> onExit(BuildContext context, GoRouterState state) =>
      SalesComposeLeaveGuard.confirmExit();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return SalesOrderComposePage(draftId: draftId);
  }
}

// ---------------------------------------------------------------------------
// Top-level sales routes
// ---------------------------------------------------------------------------

@TypedGoRoute<SalesCheckoutRoute>(
  path: '/sales/checkout',
  name: 'sales.checkout',
)
class SalesCheckoutRoute extends GoRouteData with $SalesCheckoutRoute {
  const SalesCheckoutRoute({this.$extra});

  final SalesCheckoutDraftArgs? $extra;

  @override
  Future<bool> onExit(BuildContext context, GoRouterState state) async {
    return !SalesCheckoutExitGuard.locked;
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final args = $extra;
    if (args == null) {
      return const SalesCheckoutInvalidEntryPage();
    }
    return SalesCheckoutPage(args: args);
  }
}

@TypedGoRoute<SalesResultRoute>(
  path: '/sales/result/:orderId',
  name: 'sales.result',
)
class SalesResultRoute extends GoRouteData with $SalesResultRoute {
  const SalesResultRoute({required this.orderId, this.$extra});

  final String orderId;
  final SalesCheckoutResultArgs? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final args = $extra;
    if (args == null || args.result.salesOrderId != orderId) {
      return const SalesResultInvalidEntryPage();
    }
    return SalesTransactionResultPage(args: args);
  }
}

/// Route helper cho `/orders/:orderId` (đã lồng trong `app_router.dart`, T5-F6 Q1).
class SalesOrderDetailRoute {
  const SalesOrderDetailRoute({required this.orderId});

  final String orderId;

  String get location => '/orders/${Uri.encodeComponent(orderId)}';

  void go(BuildContext context) => context.go(location);

  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  void replace(BuildContext context) => context.replace(location);
}

@TypedGoRoute<SalesReturnNewRoute>(
  path: '/sales/orders/:orderId/returns/new',
  name: 'sales.orders.returns.new',
)
class SalesReturnNewRoute extends GoRouteData with $SalesReturnNewRoute {
  const SalesReturnNewRoute({required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return SalesReturnExchangeCreatePage(orderId: orderId);
  }
}

@TypedGoRoute<SalesReturnSettleRoute>(
  path: '/sales/orders/:orderId/returns/:returnExchangeId/settle',
  name: 'sales.orders.returns.settle',
)
class SalesReturnSettleRoute extends GoRouteData with $SalesReturnSettleRoute {
  const SalesReturnSettleRoute({
    required this.orderId,
    required this.returnExchangeId,
  });

  final String orderId;
  final String returnExchangeId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return SalesReturnExchangeSettlementPage(
      orderId: orderId,
      returnExchangeId: returnExchangeId,
    );
  }
}

@TypedGoRoute<SalesReturnResultRoute>(
  path: '/sales/orders/:orderId/returns/:returnExchangeId/result',
  name: 'sales.orders.returns.result',
)
class SalesReturnResultRoute extends GoRouteData with $SalesReturnResultRoute {
  const SalesReturnResultRoute({
    required this.orderId,
    required this.returnExchangeId,
  });

  final String orderId;
  final String returnExchangeId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return SalesReturnExchangeResultPage(
      orderId: orderId,
      returnExchangeId: returnExchangeId,
    );
  }
}

@TypedGoRoute<SalesReturnDetailRoute>(
  path: '/sales/orders/:orderId/returns/:returnExchangeId/detail',
  name: 'sales.orders.returns.detail',
)
class SalesReturnDetailRoute extends GoRouteData with $SalesReturnDetailRoute {
  const SalesReturnDetailRoute({
    required this.orderId,
    required this.returnExchangeId,
  });

  final String orderId;
  final String returnExchangeId;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return SalesSubroutePage<void>(
      key: state.pageKey,
      name: 'sales.orders.returns.detail',
      maxWidth: 640, // t5.css:1540
      maxHeightFactor: 0.9, // t5.css:1540
      radius: VRadius.sheet, // t5.css:1540
      shadow: const [
        BoxShadow(
          offset: Offset(0, 16),
          blurRadius: 32,
          color: Color(0x330E1116), // t5.css:1540 rgba(14,17,22,.2)
        ),
      ],
      onDismiss: () {
        final nav = Navigator.of(context);
        if (nav.canPop()) {
          nav.maybePop();
        } else {
          SalesOrderDetailRoute(orderId: orderId).go(context);
        }
      },
      child: SalesReturnExchangeDetailPage(
        orderId: orderId,
        returnExchangeId: returnExchangeId,
      ),
    );
  }

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return SalesReturnExchangeDetailPage(
      orderId: orderId,
      returnExchangeId: returnExchangeId,
    );
  }
}

@TypedGoRoute<SalesOrderPreviewRoute>(
  path: '/sales/orders/:orderId/preview',
  name: 'sales.orders.preview',
)
class SalesOrderPreviewRoute extends GoRouteData with $SalesOrderPreviewRoute {
  const SalesOrderPreviewRoute({required this.orderId, this.$extra});

  final String orderId;
  final SalesReceiptDto? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final receipt = $extra;
    if (receipt == null) {
      return SalesOrderSlipPreviewPage(orderId: orderId);
    }
    return SalesOrderSlipPreviewPage(orderId: orderId, receipt: receipt);
  }
}

@TypedGoRoute<SalesReturnPreviewRoute>(
  path: '/sales/orders/:orderId/returns/:returnExchangeId/preview',
  name: 'sales.orders.returns.preview',
)
class SalesReturnPreviewRoute extends GoRouteData with $SalesReturnPreviewRoute {
  const SalesReturnPreviewRoute({
    required this.orderId,
    required this.returnExchangeId,
  });

  final String orderId;
  final String returnExchangeId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return SalesReturnExchangeSlipPreviewPage(
      orderId: orderId,
      returnExchangeId: returnExchangeId,
    );
  }
}
