import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/einvoice/data/einvoice_errors.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/presentation/routing/einvoice_settings_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont;
import '../../support/t8f1_samples.dart';

void main() {
  setUpAll(loadInterFont);

  Future<GoRouter> pumpWide(
    WidgetTester tester, {
    required T8F1FakeRepository repo,
    String initialLocation = '/more/einvoice',
  }) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/more/settings',
          builder: (_, _) => const Scaffold(body: Text('SETTINGS_PAGE')),
        ),
        ...einvoiceSettingsRoutes(
          repository: () => repo,
          hasPermission: (_) => true,
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('index opens complete target', (tester) async {
    // Disconnected -> connection pane
    final disconnectedRepo = T8F1FakeRepository(
      connectionScreen: t8ConnectionScreen(
        status: ProviderConnectionStatus.disconnected,
        maskedAccount: null,
      ),
      issuanceProfile: t8IssuanceProfile(templateId: null),
      readiness: t8ReadinessProviderNotConnected(),
    );
    await pumpWide(tester, repo: disconnectedRepo);
    expect(find.byKey(const ValueKey('overview-index-connection')), findsOneWidget);
    expect(find.text('MISA meInvoice · Chưa sẵn sàng phát hành'), findsOneWidget);

    // Connected, no template -> issuance pane
    final noTemplateRepo = T8F1FakeRepository(
      connectionScreen: t8ConnectionScreen(
        status: ProviderConnectionStatus.connected,
      ),
      issuanceProfile: t8IssuanceProfile(templateId: null),
      readiness: t8ReadinessTemplateUnavailable(),
    );
    await pumpWide(tester, repo: noTemplateRepo);
    expect(find.byKey(const ValueKey('overview-index-issuance')), findsOneWidget);

    // Ready -> connection pane
    final readyRepo = T8F1FakeRepository(
      connectionScreen: t8ConnectionScreen(
        status: ProviderConnectionStatus.connected,
      ),
      issuanceProfile: t8IssuanceProfile(templateId: t8Templates[0].templateId),
      readiness: t8ReadinessReady(),
    );
    await pumpWide(tester, repo: readyRepo);
    expect(find.byKey(const ValueKey('overview-index-connection')), findsOneWidget);
    expect(find.text('MISA meInvoice · Sẵn sàng phát hành'), findsOneWidget);
  });

  testWidgets('crumb goes to settings and nav goes to section', (tester) async {
    final repo = T8F1FakeRepository();
    await pumpWide(tester, repo: repo);

    await tester.tap(find.byKey(const Key('einvoice_nav_issuance')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_einvoice_settings_card')), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_einvoice_crumb')));
    await tester.pumpAndSettle();
    expect(find.text('SETTINGS_PAGE'), findsOneWidget);
  });

  testWidgets('issuance nav disabled when not connected', (tester) async {
    final repo = T8F1FakeRepository(
      connectionScreen: t8ConnectionScreen(
        status: ProviderConnectionStatus.disconnected,
        maskedAccount: null,
      ),
      issuanceProfile: t8IssuanceProfile(templateId: null),
      readiness: t8ReadinessProviderNotConnected(),
    );
    await pumpWide(tester, repo: repo);

    await tester.tap(find.byKey(const Key('einvoice_nav_issuance')));
    await tester.pumpAndSettle();
    // Still on connection pane
    expect(find.byKey(const Key('wgt_e01_u01_fr03_01')), findsOneWidget);
  });

  testWidgets('connection pane form has no cancel unless reconnect', (tester) async {
    final repo = T8F1FakeRepository(
      connectionScreen: t8ConnectionScreen(
        status: ProviderConnectionStatus.disconnected,
        maskedAccount: null,
      ),
      issuanceProfile: t8IssuanceProfile(templateId: null),
      readiness: t8ReadinessProviderNotConnected(),
    );
    await pumpWide(tester, repo: repo, initialLocation: '/more/einvoice/connection');

    expect(find.byKey(const Key('btn_provider_connection_cancel')), findsNothing);
    expect(find.byKey(const Key('provider_connection_submit')), findsOneWidget);
  });

  testWidgets('connected pane disconnect dialog 440 refreshes overview', (tester) async {
    late T8F1FakeRepository repo;
    repo = T8F1FakeRepository(
      connectionScreen: t8ConnectionScreen(
        status: ProviderConnectionStatus.connected,
      ),
      issuanceProfile: t8IssuanceProfile(templateId: t8Templates[0].templateId),
      readiness: t8ReadinessReady(),
      onAfterDisconnect: () {
        repo.connectionScreen = t8ConnectionScreen(
          status: ProviderConnectionStatus.disconnected,
          maskedAccount: null,
        );
        repo.readiness = t8ReadinessProviderNotConnected();
      },
    );
    await pumpWide(tester, repo: repo, initialLocation: '/more/einvoice/connection');

    await tester.tap(find.byKey(const Key('provider_connection_disconnect')));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(const Key('wgt_e01_u01_fr08_01'))).width, 440);

    await tester.tap(find.byKey(const Key('btn_disconnect_confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Chưa kết nối MISA meInvoice'), findsOneWidget);
    expect(find.text('MISA meInvoice · Chưa sẵn sàng phát hành'), findsOneWidget);
  });

  testWidgets('loading and error frame whole page', (tester) async {
    final errRepo = T8F1FakeRepository(
      queryError: const AppException(EInvoiceErrorCodes.systemError),
    );
    await pumpWide(tester, repo: errRepo);

    expect(find.byKey(const Key('wgt_e01_s02_01')), findsOneWidget);
    expect(find.byKey(const Key('wgt_einvoice_settings_card')), findsNothing);
  });

  testWidgets('issuance select other keeps left column saved value and cancel reverts',
      (tester) async {
    final repo = T8F1FakeRepository(
      issuanceProfile: t8IssuanceProfile(templateId: t8Templates[0].templateId),
      templates: t8Templates,
      readiness: t8ReadinessReady(),
    );
    await pumpWide(tester, repo: repo, initialLocation: '/more/einvoice/issuance');

    expect(find.text('1C26TAA · Có mã của cơ quan thuế'), findsOneWidget);

    await tester.tap(find.byKey(Key('template_option_${t8Templates[2].templateId}')));
    await tester.pumpAndSettle();

    // Left column still shows saved template
    expect(find.text('1C26TAA · Có mã của cơ quan thuế'), findsOneWidget);
    expect(find.text('1C26TVE · Có mã của cơ quan thuế'), findsNothing);

    // Cancel reverts without leaving
    await tester.tap(find.byKey(const Key('btn_issuance_cancel')));
    await tester.pumpAndSettle();
    final saveBtn = tester.widget<VButton>(find.byKey(const Key('default_issuance_save')));
    expect(saveBtn.onPressed, isNull);
  });

  testWidgets('issuance save stays and refreshes left column', (tester) async {
    final repo = T8F1FakeRepository(
      issuanceProfile: t8IssuanceProfile(templateId: t8Templates[0].templateId),
      templates: t8Templates,
      readiness: t8ReadinessReady(),
    );
    await pumpWide(tester, repo: repo, initialLocation: '/more/einvoice/issuance');

    await tester.tap(find.byKey(Key('template_option_${t8Templates[2].templateId}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('default_issuance_save')));
    await tester.pumpAndSettle();

    expect(find.text('1C26TVE · Có mã của cơ quan thuế'), findsOneWidget);
    expect(find.text('Mẫu hóa đơn mặc định đã được cập nhật.'), findsOneWidget);
  });

  testWidgets('issuance not connected save refreshes left column to error', (tester) async {
    late T8F1FakeRepository repo;
    repo = T8F1FakeRepository(
      issuanceProfile: t8IssuanceProfile(templateId: t8Templates[0].templateId),
      templates: t8Templates,
      readiness: t8ReadinessReady(),
      setDefaultError: const AppException(EInvoiceErrorCodes.providerNotConnected),
    );
    await pumpWide(tester, repo: repo, initialLocation: '/more/einvoice/issuance');

    await tester.tap(find.byKey(Key('template_option_${t8Templates[2].templateId}')));
    await tester.pumpAndSettle();

    repo.connectionScreen = t8ConnectionScreen(
      status: ProviderConnectionStatus.reconnectRequired,
    );
    repo.readiness = t8ReadinessProviderNotConnected();

    await tester.tap(find.byKey(const Key('default_issuance_save')));
    await tester.pumpAndSettle();

    expect(find.text('MISA meInvoice · Lỗi kết nối'), findsOneWidget);
    expect(find.text('MISA meInvoice · Chưa sẵn sàng phát hành'), findsOneWidget);
  });

  testWidgets('issuance no templates banner disables save', (tester) async {
    final repo = T8F1FakeRepository(
      issuanceProfile: t8IssuanceProfile(templateId: null),
      templates: const [],
      readiness: t8ReadinessTemplateUnavailable(),
    );
    await pumpWide(tester, repo: repo, initialLocation: '/more/einvoice/issuance');

    expect(find.text('Chưa có mẫu hóa đơn'), findsOneWidget);
    final saveBtn = tester.widget<VButton>(find.byKey(const Key('default_issuance_save')));
    expect(saveBtn.onPressed, isNull);
  });

  testWidgets('issuance switch section and crumb when dirty asks once', (tester) async {
    final repo = T8F1FakeRepository(
      issuanceProfile: t8IssuanceProfile(templateId: t8Templates[0].templateId),
      templates: t8Templates,
      readiness: t8ReadinessReady(),
    );
    await pumpWide(tester, repo: repo, initialLocation: '/more/einvoice/issuance');

    await tester.tap(find.byKey(Key('template_option_${t8Templates[2].templateId}')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('einvoice_nav_automation')));
    await tester.pumpAndSettle();
    expect(find.text('Bỏ thay đổi?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_leave_keep')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_e01_u02_fr04_01')), findsOneWidget);

    await tester.tap(find.byKey(const Key('einvoice_nav_automation')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_leave_discard')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_e01_u03_fr02_01')), findsOneWidget);
  });

  testWidgets('automation locked note link goes to missing section and saved refreshes',
      (tester) async {
    final repo = T8F1FakeRepository(
      connectionScreen: t8ConnectionScreen(
        status: ProviderConnectionStatus.connected,
      ),
      issuanceProfile: t8IssuanceProfile(templateId: null),
      automationPolicy: t8AutomationPolicy(autoIssueEnabled: false),
      readiness: t8ReadinessTemplateUnavailable(),
    );
    await pumpWide(tester, repo: repo, initialLocation: '/more/einvoice/automation');

    expect(find.byKey(const Key('btn_automation_complete')), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_automation_complete')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wgt_e01_u02_fr04_01')), findsOneWidget);

    // Go back to automation and toggle auto-send (allowed even when not ready)
    await tester.tap(find.byKey(const Key('einvoice_nav_automation')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('switch_auto_send')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('automation_policy_save')));
    await tester.pumpAndSettle();

    expect(find.text('Quy tắc phát hành và gửi email đã được cập nhật.'), findsOneWidget);
    expect(find.text('Phát hành thủ công · Gửi email tự động'), findsOneWidget);
  });
}
