import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_router_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _TestHost extends StatefulWidget {
  const _TestHost({required this.onChanged});

  final VoidCallback onChanged;

  @override
  State<_TestHost> createState() => _TestHostState();
}

class _TestHostState extends State<_TestHost>
    with InventoryRouterRefresh<_TestHost> {
  @override
  void onRouteStackChanged() => widget.onChanged();

  @override
  Widget build(BuildContext context) => const Text('Tab');
}

void main() {
  testWidgets('router_refresh_calls_on_uri_change', (tester) async {
    var calls = 0;
    final router = GoRouter(
      initialLocation: '/tab',
      routes: [
        GoRoute(
          path: '/tab',
          builder: (_, _) => Scaffold(
            body: _TestHost(onChanged: () => calls++),
          ),
          routes: [
            GoRoute(
              path: 'child',
              pageBuilder: (_, s) => MaterialPage<void>(
                key: s.pageKey,
                child: const Scaffold(body: Text('Child')),
              ),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        theme: VTheme.lightTheme,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
    expect(calls, 0);

    router.go('/tab/child');
    await tester.pumpAndSettle();
    expect(calls, 1);

    // Same URI again -> should not trigger
    router.go('/tab/child');
    await tester.pumpAndSettle();
    expect(calls, 1);

    router.go('/tab');
    await tester.pumpAndSettle();
    expect(calls, 2);
  });
}
