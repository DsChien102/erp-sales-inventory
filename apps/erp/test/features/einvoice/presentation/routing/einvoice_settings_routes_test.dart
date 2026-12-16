import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/presentation/routing/einvoice_settings_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/t8f1_samples.dart';

void main() {
  test('four routes keep names and paths and issuance/automation have onExit', () {
    final repo = T8F1FakeRepository();
    final routes = einvoiceSettingsRoutes(
      repository: () => repo,
      hasPermission: (_) => true,
    );
    expect(routes, hasLength(1));
    final shell = routes.first as ShellRoute;
    final goRoutes = shell.routes.whereType<GoRoute>().toList();
    expect(goRoutes, hasLength(4));

    expect(goRoutes.map((r) => r.path).toList(), [
      '/more/einvoice',
      '/more/einvoice/connection',
      '/more/einvoice/issuance',
      '/more/einvoice/automation',
    ]);
    expect(goRoutes.map((r) => r.name).toList(), [
      'more.einvoice.overview',
      'more.einvoice.connection',
      'more.einvoice.issuance',
      'more.einvoice.automation',
    ]);
    expect(goRoutes[0].onExit, isNull);
    expect(goRoutes[1].onExit, isNull);
    expect(goRoutes[2].onExit, isNotNull);
    expect(goRoutes[3].onExit, isNotNull);
  });

  testWidgets('no permission blocks every route', (tester) async {
    for (final path in [
      '/more/einvoice',
      '/more/einvoice/connection',
      '/more/einvoice/issuance',
      '/more/einvoice/automation',
    ]) {
      final repo = T8F1FakeRepository();
      final router = GoRouter(
        initialLocation: path,
        routes: einvoiceSettingsRoutes(
          repository: () => repo,
          hasPermission: (_) => false,
        ),
      );
      await tester.pumpWidget(
        MaterialApp.router(
          theme: VTheme.lightTheme,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wgt_e01_s01_01')), findsOneWidget, reason: path);
      expect(repo.writes, isEmpty, reason: path);
      router.dispose();
    }
  });

  testWidgets('overview cubit shared across subroutes', (tester) async {
    final repo = T8F1FakeRepository();
    final router = GoRouter(
      initialLocation: '/more/einvoice',
      routes: einvoiceSettingsRoutes(
        repository: () => repo,
        hasPermission: (_) => true,
      ),
    );
    await tester.pumpWidget(
      MaterialApp.router(
        theme: VTheme.lightTheme,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    final countAfterOverview =
        repo.calls.where((c) => c == 'getConfigurationReadiness').length;
    expect(countAfterOverview, 1);

    router.go('/more/einvoice/connection');
    await tester.pumpAndSettle();

    final countAfterConnection =
        repo.calls.where((c) => c == 'getConfigurationReadiness').length;
    expect(countAfterConnection, 1);
    router.dispose();
  });
}
