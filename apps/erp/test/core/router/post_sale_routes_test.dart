import 'package:erp/core/router/app_router.dart';
import 'package:erp/core/router/root_navigator_key.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/plain_routes.dart';

void main() {
  const order = '/orders/1';
  const base = '/sales/orders/1';
  const paths = <String, List<String>>{
    'đổi trả tới kết quả': [
      '$base/returns/new',
      '$base/returns/2/settle',
      '$base/returns/2/result',
    ],
    'phiếu đổi trả tới bản in': ['$base/returns/2/detail', '$base/returns/2/preview'],
    'xem trước bản in đơn': ['$base/preview'],
  };

  for (final start in ['/orders', '/ask']) {
    for (final MapEntry(key: name, value: pushes) in paths.entries) {
      testWidgets('$start → chi tiết đơn → $name', (tester) async {
        final router = GoRouter(
          navigatorKey: rootNavigatorKey,
          initialLocation: '/',
          routes: appRouter.configuration.routes.map(plainRoute).toList(),
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(MaterialApp.router(routerConfig: router));
        await tester.pumpAndSettle();
        if (start == '/ask') {
          router.push(start);
        } else {
          router.go(start);
        }
        await tester.pumpAndSettle();

        final stack = [order, ...pushes];
        for (final location in stack) {
          router.push(location);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'push $location');
          expect(find.text('P:$location'), findsOneWidget);
        }
        for (final previous in [...stack.reversed.skip(1), start]) {
          router.pop();
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'pop về $previous');
          expect(find.text('P:$previous'), findsOneWidget);
        }
      });
    }
  }
}
