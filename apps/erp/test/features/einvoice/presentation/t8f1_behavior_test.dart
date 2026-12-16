import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/einvoice/data/einvoice_errors.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/presentation/pages/automation_policy_page.dart';
import 'package:erp/features/einvoice/presentation/pages/default_issuance_configuration_page.dart';
import 'package:erp/features/einvoice/presentation/pages/einvoice_configuration_overview_page.dart';
import 'package:erp/features/einvoice/presentation/pages/provider_connection_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/t8f1_samples.dart';

void main() {
  Widget app(Widget home) => MaterialApp(
        theme: VTheme.lightTheme,
        home: home,
      );

  testWidgets('connect empty fields does not call rpc', (tester) async {
    final repo = T8F1FakeRepository(
      connectionScreen: t8ConnectionScreen(
        status: ProviderConnectionStatus.disconnected,
        maskedAccount: null,
        omitLastCheckedAt: true,
      ),
    );

    await tester.pumpWidget(app(ProviderConnectionPage(repository: repo)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('provider_connection_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Vui lòng nhập tài khoản MISA'), findsOneWidget);
    expect(find.text('Vui lòng nhập mật khẩu MISA'), findsOneWidget);
    expect(repo.writes, isEmpty);
  });

  testWidgets('disconnect confirm calls rpc once', (tester) async {
    final repo = T8F1FakeRepository(
      connectionScreen: t8ConnectionScreen(
        status: ProviderConnectionStatus.connected,
      ),
    );

    await tester.pumpWidget(app(ProviderConnectionPage(repository: repo)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('provider_connection_disconnect')));
    await tester.pumpAndSettle();

    // Xác nhận trong sheet / hộp thoại HD-03.
    final confirmButton = find.descendant(
      of: find.byKey(const Key('wgt_e01_u01_fr08_01')),
      matching: find.text('Ngắt kết nối'),
    );
    await tester.tap(confirmButton);
    await tester.pumpAndSettle();

    expect(repo.writes, ['disconnect']);
  });

  testWidgets('issuance save without template shows required error', (tester) async {
    final repo = T8F1FakeRepository(
      issuanceProfile: t8IssuanceProfile(templateId: null),
      templates: t8Templates,
    );

    await tester.pumpWidget(app(DefaultIssuanceConfigurationPage(repository: repo)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('default_issuance_save')));
    await tester.pumpAndSettle();

    expect(find.text('Vui lòng chọn mẫu hóa đơn'), findsOneWidget);
    expect(repo.writes, isEmpty);
  });

  testWidgets('automation save not ready toasts', (tester) async {
    final repo = T8F1FakeRepository(
      automationPolicy: t8AutomationPolicy(
        autoIssueEnabled: false,
        autoSendEnabled: false,
      ),
      readiness: t8ReadinessReady(),
      updatePolicyError: const AppException(EInvoiceErrorCodes.configNotReady),
    );

    await tester.pumpWidget(app(AutomationPolicyPage(repository: repo)));
    await tester.pumpAndSettle();

    // Bật công tắc "Tự động phát hành" để có thay đổi rồi lưu.
    await tester.tap(find.byType(VSwitch).first);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('automation_policy_save')));
    await tester.pumpAndSettle();

    expect(repo.writes, ['updateAutomationPolicy']);
    expect(
      find.textContaining('Cần hoàn tất thiết lập hóa đơn điện tử'),
      findsOneWidget,
    );
  });

  testWidgets('overview complete tap opens connection when disconnected', (
    tester,
  ) async {
    final repo = T8F1FakeRepository(
      connectionScreen: t8ConnectionScreen(
        status: ProviderConnectionStatus.disconnected,
        maskedAccount: null,
        omitLastCheckedAt: true,
      ),
      issuanceProfile: t8IssuanceProfile(templateId: null),
      readiness: t8ReadinessProviderNotConnected(),
    );
    var openedConnection = false;

    await tester.pumpWidget(
      app(
        EInvoiceConfigurationOverviewPage(
          repository: repo,
          onConnectionTap: () async {
            openedConnection = true;
            return null;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Xem và hoàn tất'));
    await tester.pumpAndSettle();

    expect(openedConnection, isTrue);
  });
}
