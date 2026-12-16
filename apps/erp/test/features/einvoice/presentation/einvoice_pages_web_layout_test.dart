import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/presentation/pages/invoice_delivery_history_page.dart';
import 'package:erp/features/einvoice/presentation/routing/einvoice_settings_routes.dart';
import 'package:erp/features/einvoice/presentation/widgets/invoice_delivery_history_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont;
import '../support/fake_einvoice_repository.dart';
import '../support/t8f1_samples.dart';

void main() {
  setUpAll(loadInterFont);
  Future<GoRouter> pumpInShell(
    WidgetTester tester, {
    required String path,
    required Size size,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = T8F1FakeRepository(
      connectionScreen: t8ConnectionScreen(
        status: ProviderConnectionStatus.connected,
      ),
      issuanceProfile: t8IssuanceProfile(templateId: t8Templates[0].templateId),
      readiness: t8ReadinessReady(),
    );
    final router = GoRouter(
      initialLocation: path,
      routes: einvoiceSettingsRoutes(
        repository: () => repo,
        hasPermission: (_) => true,
      ),
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();
    return router;
  }

  for (final entry in {
    'HD-01 overview': '/more/einvoice',
    'HD-02 provider connection': '/more/einvoice/connection',
    'HD-04 default issuance': '/more/einvoice/issuance',
    'HD-05 automation policy': '/more/einvoice/automation',
  }.entries) {
    testWidgets('${entry.key}: 1280 renders settings card with right column <= 560 incl. padding',
        (tester) async {
      await pumpInShell(tester, path: entry.value, size: const Size(1280, 800));

      final cardFinder = find.byKey(const Key('wgt_einvoice_settings_card'));
      expect(cardFinder, findsOneWidget);
      final cardRect = tester.getRect(cardFinder);
      expect(cardRect.width, lessThanOrEqualTo(1120));
      expect(cardRect.height, greaterThanOrEqualTo(520));
      // overview-web.css:25 max-width 560 + `.sh-app *` border-box ⇒ gồm đệm 32 + 32.
      final detail = tester.getRect(
        find.byKey(const Key('wgt_einvoice_settings_detail')),
      );
      expect(detail.width, lessThanOrEqualTo(560));
      expect(detail.width, greaterThan(400));
    });

    testWidgets('${entry.key}: 390 renders full width without settings card',
        (tester) async {
      await pumpInShell(tester, path: entry.value, size: const Size(390, 844));
      expect(find.byKey(const Key('wgt_einvoice_settings_card')), findsNothing);
      expect(tester.getSize(find.byType(VPageScaffold).first).width, 390);
    });
  }

  // HD-13 kept from previous layout contract.
  testWidgets('HD-13 delivery history: desktop body is 720 column', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: InvoiceDeliveryHistoryPage(
          salesOrderId: 'order-101',
          repository: FakeEInvoiceRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(InvoiceDeliveryHistoryView).first).width, 720);
  });

  testWidgets('HD-13 delivery history: phone body is full width', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: InvoiceDeliveryHistoryPage(
          salesOrderId: 'order-101',
          repository: FakeEInvoiceRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(InvoiceDeliveryHistoryView).first).width, 390);
  });
}
