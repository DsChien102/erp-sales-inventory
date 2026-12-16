import 'package:erp/core/router/app_router.dart';
import 'package:erp/core/router/root_navigator_key.dart';
import 'package:erp/features/receivable/presentation/receivable_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/plain_routes.dart';

void main() {
  Future<GoRouter> pumpApp(WidgetTester tester) async {
    final router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/',
      routes: appRouter.configuration.routes.map(plainRoute).toList(),
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> expectAt(WidgetTester tester, String path) async {
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: path);
    expect(find.text('P:$path'), findsOneWidget);
  }

  const view = '/more/receivables/c1/view';

  for (final origin in [
    '/orders/o1',
    '/partner/p1/view',
    '/partner/p1',
    '/sales/orders/o1/returns/r1/detail',
    '/sales/orders/o1/returns/r1/result',
  ]) {
    testWidgets('$origin → công nợ khách → ←', (tester) async {
      final router = await pumpApp(tester);
      router.push(origin);
      await expectAt(tester, origin);
      router.push(view);
      await expectAt(tester, view);
      router.pop();
      await expectAt(tester, origin);
    });
  }

  testWidgets('đơn → công nợ khách → cùng đơn đó, ← từng bước', (tester) async {
    final router = await pumpApp(tester);
    router.push('/orders/o1');
    await expectAt(tester, '/orders/o1');
    router.push(view);
    await expectAt(tester, view);
    router.push('/orders/o1');
    await expectAt(tester, '/orders/o1');
    router.pop();
    await expectAt(tester, view);
    router.pop();
    await expectAt(tester, '/orders/o1');
  });

  testWidgets('CN-02 trong khung → đơn → ←; go route hai cột vẫn như cũ', (tester) async {
    final router = await pumpApp(tester);
    router.go('/more/receivables/c1');
    await expectAt(tester, '/more/receivables/c1');
    router.push('/orders/o1');
    await expectAt(tester, '/orders/o1');
    router.pop();
    await expectAt(tester, '/more/receivables/c1');
  });

  testWidgets('thiếu quyền receivable.view: báo lỗi, không dựng CN-02', (tester) async {
    final router = GoRouter(
      initialLocation: view,
      routes: [receivableCustomerViewRoute(hasPermission: (_) => false)],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text('Bạn không có quyền thực hiện thao tác này.'), findsOneWidget);
  });
}
