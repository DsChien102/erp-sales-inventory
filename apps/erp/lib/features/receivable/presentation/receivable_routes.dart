import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:c45_design_system/design_system.dart';

import '../logic/receivable_list_cubit.dart';
import '../logic/receivable_permissions.dart';
import 'pages/customer_receivable_page.dart';
import 'pages/receivable_list_page.dart';
import 'receivable_area_shell.dart';
import 'widgets/receivable_parts.dart';

Widget _noPermission() => const Scaffold(
  appBar: VAppBar(title: 'Công nợ phải thu'),
  body: ReceivableEmpty(title: 'Bạn không có quyền thực hiện thao tác này.'),
);

/// `/more/receivables/:customerId/view` — CN-02 ở cấp gốc, ngoài `StoreShell`: iPhone mở từ
/// chi tiết đơn, phiếu đổi/trả, hồ sơ khách rồi ← về đúng màn cũ. Web dùng route hai cột bên dưới.
GoRoute receivableCustomerViewRoute({required bool Function(String code) hasPermission}) => GoRoute(
  path: '/more/receivables/:customerId/view',
  name: 'receivable.customer.view',
  builder: (context, state) {
    if (!hasPermission(receivableViewPermission)) return _noPermission();
    final customerId = state.pathParameters['customerId']!;
    return CustomerReceivableDetailPage(key: ValueKey(customerId), customerId: customerId);
  },
);

/// `/more/receivables[/:customerId]` — web hai cột, iPhone danh sách rồi push chi tiết.
List<RouteBase> receivableRoutes({required bool Function(String code) hasPermission}) => [
  ShellRoute(
    builder: (context, state, child) {
      if (!hasPermission(receivableViewPermission)) {
        return _noPermission();
      }
      return ReceivableAreaShell(
        selectedId: state.pathParameters['customerId'],
        child: child,
      );
    },
    routes: [
      GoRoute(
        path: '/more/receivables',
        name: 'receivable.list',
        builder: (context, state) {
          if (VListDetailLayout.isSplitOf(context)) return const ReceivablePickPlaceholder();
          return ReceivableListPage(cubit: context.read<ReceivableListCubit>());
        },
        routes: [
          GoRoute(
            path: ':customerId',
            name: 'receivable.customer',
            builder: (context, state) {
              final customerId = state.pathParameters['customerId']!;
              return CustomerReceivableDetailPage(key: ValueKey(customerId), customerId: customerId);
            },
          ),
        ],
      ),
    ],
  ),
];
