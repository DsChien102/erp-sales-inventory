import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../pages/sales_order_detail_page.dart';
import 'sales_subroute_page.dart';

/// Q1, Q4: Dựng route `/orders/:orderId` bằng `SalesSubroutePage`.
/// - Web (>= 1024): hộp 900, maxHeight 0.92 chồng lên bảng Đơn hàng.
/// - Hẹp (< 1024): toàn màn.
Page<void> buildSalesOrderDetailRoutePage(
  GoRouterState state, {
  Widget? child,
}) {
  final orderId = state.pathParameters['orderId'] ?? '';
  return SalesSubroutePage<void>(
    key: state.pageKey,
    name: 'sales.orders.detail',
    arguments: state.pathParameters,
    maxWidth: 900, // t5.css:1187 / 1300
    maxHeightFactor: 0.92,
    child: child ?? SalesOrderDetailPage(orderId: orderId),
  );
}
