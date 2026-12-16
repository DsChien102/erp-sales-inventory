import 'package:erp/core/router/app_router.dart';
import 'package:erp/core/router/root_navigator_key.dart';
import 'package:erp/core/router/shell_navigation.dart';
import 'package:erp/features/assistant/data.dart';
import 'package:erp/features/assistant/presentation/assistant_open_target.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/plain_routes.dart';

void main() {
  test('assistantOpenLocation: 3 loại và id có dấu cách', () {
    expect(
      assistantOpenLocation(const OpenTarget(loai: 'san_pham', id: 'p 1')),
      '/products/items/p%201/view',
    );
    expect(
      assistantOpenLocation(const OpenTarget(loai: 'khach_hang', id: 'c 1')),
      '/partner/c%201/view',
    );
    expect(
      assistantOpenLocation(const OpenTarget(loai: 'don_ban', id: ' o 1 ')),
      '/orders/o%201',
    );
    expect(assistantOpenLocation(const OpenTarget(loai: 'don_ban', id: '  ')), isNull);
    expect(assistantOpenLocation(const OpenTarget(loai: 'kho', id: 'k1')), isNull);
  });

  testWidgets('/ask → /partner/1/view → /partner/1/edit', (tester) async {
    final router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/',
      routes: appRouter.configuration.routes.map(plainRoute).toList(),
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    router.push('/ask');
    await tester.pumpAndSettle();
    expect(find.text('P:/ask'), findsOneWidget);

    router.push('/partner/1/view');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('P:/partner/1/view'), findsOneWidget);

    router.push('/partner/1/edit');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('P:/partner/1/edit'), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('P:/partner/1/view'), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('P:/ask'), findsOneWidget);
  });

  testWidgets('/ask → /products/items/1/view → /products/items/1/view/profile-maintenance', (tester) async {
    final router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/',
      routes: appRouter.configuration.routes.map(plainRoute).toList(),
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    router.push('/ask');
    await tester.pumpAndSettle();

    router.push('/products/items/1/view');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('P:/products/items/1/view'), findsOneWidget);

    router.push('/products/items/1/view/profile-maintenance');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('P:/products/items/1/view/profile-maintenance'), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('P:/products/items/1/view'), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('P:/ask'), findsOneWidget);
  });

  testWidgets('openShellLocation: ngoài khung go, trong khung push/pop', (tester) async {
    late BuildContext capturedCtx;
    final router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/root',
      routes: [
        GoRoute(
          path: '/root',
          builder: (context, _) {
            capturedCtx = context;
            return const Scaffold(body: Text('ROOT'));
          },
        ),
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => shell,
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (context, _) {
                    capturedCtx = context;
                    return const Scaffold(body: Text('HOME'));
                  },
                ),
                GoRoute(
                  path: '/warehouse/stock/:id',
                  builder: (_, s) => Scaffold(body: Text('STOCK:${s.pathParameters['id']}')),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    // Ngoài khung: dùng go, không lỗi
    await openShellLocation(capturedCtx, '/warehouse/stock/1');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('STOCK:1'), findsOneWidget);

    // Trong khung: dùng push, pop về /
    router.go('/');
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
    final future = openShellLocation(capturedCtx, '/warehouse/stock/2');
    await tester.pumpAndSettle();
    expect(find.text('STOCK:2'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    await future;
    expect(find.text('HOME'), findsOneWidget);
  });
}
