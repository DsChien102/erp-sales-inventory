import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/einvoice/data/einvoice_errors.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/logic/automation_policy_cubit.dart';
import 'package:erp/features/einvoice/logic/einvoice_settings_view.dart';
import 'package:erp/features/einvoice/presentation/pages/automation_policy_page.dart';
import 'package:erp/features/einvoice/presentation/widgets/automation_policy_view.dart';
import 'package:go_router/go_router.dart';

import '../../support/fake_einvoice_configuration_repository.dart';
import '../../support/t8f1_samples.dart';

class _RecordingAutomationPolicyRepository extends FakeEInvoiceConfigurationRepository {
  _RecordingAutomationPolicyRepository()
      : super(scenario: FakeEInvoiceConfigurationScenario.automationPolicyOk);

  bool? lastAutoIssue;
  bool? lastAutoSend;
  int? lastExpectedVersion;

  @override
  Future<AutomationPolicyDto> updateAutomationPolicy({
    required int expectedPolicyVersion,
    bool? autoIssueEnabled,
    bool? autoSendEnabled,
  }) async {
    lastExpectedVersion = expectedPolicyVersion;
    lastAutoIssue = autoIssueEnabled;
    lastAutoSend = autoSendEnabled;
    return super.updateAutomationPolicy(
      expectedPolicyVersion: expectedPolicyVersion,
      autoIssueEnabled: autoIssueEnabled,
      autoSendEnabled: autoSendEnabled,
    );
  }
}

void main() {
  testWidgets(
    'wgt_e01_u03_fr02_01: D06 shows auto-issue and auto-send switches',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: BlocProvider(
            create: (_) => AutomationPolicyCubit(
              repository: FakeEInvoiceConfigurationRepository(
                scenario: FakeEInvoiceConfigurationScenario.automationPolicyOk,
              ),
            )..load(),
            child: const Scaffold(body: AutomationPolicyView()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wgt_e01_u03_fr02_01')), findsOneWidget);
      expect(find.text('Quy tắc tự động'), findsOneWidget);
      expect(find.text('Tự động phát hành'), findsOneWidget);
      expect(
        find.text(
          'Khi bật, hệ thống phát hành hóa đơn điện tử khi đơn hàng Hoàn tất và đủ điều kiện.',
        ),
        findsOneWidget,
      );
      expect(find.text('Tự động gửi email'), findsOneWidget);
      expect(
        find.text(
          'Khi bật, hệ thống gửi hóa đơn điện tử đến email khách hàng sau khi phát hành thành công (chỉ áp dụng với khách hàng có email hợp lệ trong hồ sơ khách hàng).',
        ),
        findsOneWidget,
      );
      expect(find.text('Hủy'), findsOneWidget);
      expect(find.text('Lưu'), findsOneWidget);
      expect(find.byType(VSwitch), findsNWidgets(2));
    },
  );

  testWidgets(
    'toggling switches and tapping save dispatches UpdateAutomationPolicyCommand with expected payload and version',
    (tester) async {
      final repo = _RecordingAutomationPolicyRepository();

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: BlocProvider(
            create: (_) => AutomationPolicyCubit(repository: repo)..load(),
            child: const Scaffold(body: AutomationPolicyView()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initially enabled in automationPolicyOk
      // Toggle both switches
      await tester.tap(find.byType(VSwitch).first);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(VSwitch).last);
      await tester.pumpAndSettle();

      // Tap Save
      await tester.tap(find.byKey(const Key('automation_policy_save')));
      await tester.pumpAndSettle();

      expect(
        repo.calls.where((c) => c == 'updateAutomationPolicy'),
        hasLength(1),
      );
      expect(repo.lastAutoIssue, isFalse);
      expect(repo.lastAutoSend, isFalse);
      expect(repo.lastExpectedVersion, 1);
    },
  );

  testWidgets(
    'displays permission denied state when loading policy without manageConfiguration permission',
    (tester) async {
      final repo = FakeEInvoiceConfigurationRepository(
        scenario: FakeEInvoiceConfigurationScenario.connectPermissionDenied,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: VTheme.lightTheme,
          home: BlocProvider(
            create: (_) => AutomationPolicyCubit(repository: repo)..load(),
            child: const Scaffold(body: AutomationPolicyView()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wgt_e01_s01_01')), findsOneWidget);
    },
  );

  testWidgets('locked switch with note and complete link', (tester) async {
    EInvoiceSettingsSection? tappedSection;
    final repo = T8F1FakeRepository(
      automationPolicy: t8AutomationPolicy(autoIssueEnabled: false),
      readiness: t8ReadinessTemplateUnavailable(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: BlocProvider(
          create: (_) => AutomationPolicyCubit(repository: repo)..load(),
          child: Scaffold(
            body: AutomationPolicyView(
              onCompleteTap: (s) => tappedSection = s,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final issueSwitch = tester.widget<VSwitch>(find.byKey(const Key('switch_auto_issue')));
    expect(issueSwitch.onChanged, isNull);
    expect(find.textContaining('Cần kết nối MISA và chọn mẫu hóa đơn trước.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_automation_complete')));
    await tester.pumpAndSettle();
    expect(tappedSection, EInvoiceSettingsSection.issuance);
  });

  testWidgets('already on not locked when not ready', (tester) async {
    final repo = T8F1FakeRepository(
      automationPolicy: t8AutomationPolicy(autoIssueEnabled: true),
      readiness: t8ReadinessProviderNotConnected(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: BlocProvider(
          create: (_) => AutomationPolicyCubit(repository: repo)..load(),
          child: const Scaffold(body: AutomationPolicyView()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final issueSwitch = tester.widget<VSwitch>(find.byKey(const Key('switch_auto_issue')));
    expect(issueSwitch.onChanged, isNotNull);
    expect(find.byKey(const Key('btn_automation_complete')), findsNothing);
  });

  testWidgets('not ready result toasts and locks switch', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = T8F1FakeRepository(
      automationPolicy: t8AutomationPolicy(autoIssueEnabled: false),
      readiness: t8ReadinessReady(),
      updatePolicyError: const AppException(EInvoiceErrorCodes.configNotReady),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: AutomationPolicyPage(repository: repo),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('switch_auto_issue')));
    await tester.pumpAndSettle();

    repo.readiness = t8ReadinessTemplateUnavailable();
    await tester.tap(find.byKey(const Key('automation_policy_save')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Cần hoàn tất thiết lập hóa đơn điện tử'), findsOneWidget);
    final issueSwitch = tester.widget<VSwitch>(find.byKey(const Key('switch_auto_issue')));
    expect(issueSwitch.value, isFalse);
    expect(issueSwitch.onChanged, isNull);
  });

  testWidgets('state changed toast has reload action', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = T8F1FakeRepository(
      automationPolicy: t8AutomationPolicy(autoIssueEnabled: false),
      readiness: t8ReadinessReady(),
      updatePolicyError: const AppException(EInvoiceErrorCodes.stateChanged),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: AutomationPolicyPage(repository: repo),
      ),
    );
    await tester.pumpAndSettle();

    final loadsBefore = repo.calls.where((c) => c == 'getAutomationPolicy').length;
    await tester.tap(find.byKey(const Key('switch_auto_send')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('automation_policy_save')));
    await tester.pumpAndSettle();

    expect(find.text('Chính sách tự động đã được cập nhật ở nơi khác.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_toast_action')));
    await tester.pumpAndSettle();

    final loadsAfter = repo.calls.where((c) => c == 'getAutomationPolicy').length;
    expect(loadsAfter, loadsBefore + 1);
  });

  testWidgets('saved pops with message and dirty back asks once', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = T8F1FakeRepository(
      automationPolicy: t8AutomationPolicy(autoIssueEnabled: false),
      readiness: t8ReadinessReady(),
    );
    Object? poppedResult;
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                poppedResult = await context.push('/automation');
              },
              child: const Text('Go'),
            ),
          ),
        ),
        GoRoute(
          path: '/automation',
          builder: (_, _) => AutomationPolicyPage(repository: repo),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: VTheme.lightTheme, routerConfig: router),
    );
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('switch_auto_send')));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pumpAndSettle();
    expect(find.text('Bỏ thay đổi?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_leave_keep')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('automation_policy_save')));
    await tester.pumpAndSettle();
    expect(poppedResult, 'Quy tắc phát hành và gửi email đã được cập nhật.');
  });
}
