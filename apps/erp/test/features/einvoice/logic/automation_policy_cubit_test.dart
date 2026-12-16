import 'package:flutter_test/flutter_test.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/einvoice/data/einvoice_errors.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/logic/automation_policy_cubit.dart';
import 'package:erp/features/einvoice/logic/automation_policy_state.dart';
import 'package:erp/features/einvoice/logic/einvoice_settings_view.dart';

import '../support/fake_einvoice_configuration_repository.dart';
import '../support/t8f1_samples.dart';

class _SystemErrorAutomationRepo extends FakeEInvoiceConfigurationRepository {
  @override
  Future<AutomationPolicyDto> updateAutomationPolicy({
    required int expectedPolicyVersion,
    bool? autoIssueEnabled,
    bool? autoSendEnabled,
  }) async {
    calls.add('updateAutomationPolicy');
    throw const AppException(EInvoiceErrorCodes.systemError);
  }
}

void main() {
  group('AutomationPolicyCubit', () {
    test('enableAutoIssueNotReady maps to notReady', () async {
      final repo = FakeEInvoiceConfigurationRepository(
        scenario: FakeEInvoiceConfigurationScenario.enableAutoIssueNotReady,
      );
      final cubit = AutomationPolicyCubit(repository: repo);
      await cubit.load();
      cubit.setAutoIssueEnabled(true);

      final result = await cubit.save();
      expect(result, equals(AutomationPolicySaveResult.notReady));

      await cubit.close();
    });

    test('automationStateChanged maps to stateChanged', () async {
      final repo = FakeEInvoiceConfigurationRepository(
        scenario: FakeEInvoiceConfigurationScenario.automationStateChanged,
      );
      final cubit = AutomationPolicyCubit(repository: repo);
      await cubit.load();
      cubit.setAutoSendEnabled(true);

      final result = await cubit.save();
      expect(result, equals(AutomationPolicySaveResult.stateChanged));

      await cubit.close();
    });

    test('AppException systemError maps to failed', () async {
      final repo = _SystemErrorAutomationRepo();
      final cubit = AutomationPolicyCubit(repository: repo);
      await cubit.load();
      cubit.setAutoSendEnabled(true);

      final result = await cubit.save();
      expect(result, equals(AutomationPolicySaveResult.failed));

      await cubit.close();
    });

    test('load reads readiness', () async {
      final repo = T8F1FakeRepository(
        automationPolicy: t8AutomationPolicy(),
        readiness: t8ReadinessTemplateUnavailable(),
      );
      final cubit = AutomationPolicyCubit(repository: repo);
      await cubit.load();

      final s = cubit.state as AutomationPolicyLoaded;
      expect(s.isReady, isFalse);
      expect(s.completeSection, EInvoiceSettingsSection.issuance);
      expect(s.issueLocked, isTrue);
      await cubit.close();
    });

    test('locked ignores enabling issue', () async {
      final repo = T8F1FakeRepository(
        automationPolicy: t8AutomationPolicy(autoIssueEnabled: false),
        readiness: t8ReadinessProviderNotConnected(),
      );
      final cubit = AutomationPolicyCubit(repository: repo);
      await cubit.load();

      cubit.setAutoIssueEnabled(true);
      final s = cubit.state as AutomationPolicyLoaded;
      expect(s.autoIssueEnabled, isFalse);
      expect(s.isDirty, isFalse);
      await cubit.close();
    });

    test('already on can turn off when not ready', () async {
      final repo = T8F1FakeRepository(
        automationPolicy: t8AutomationPolicy(autoIssueEnabled: true),
        readiness: t8ReadinessProviderNotConnected(),
      );
      final cubit = AutomationPolicyCubit(repository: repo);
      await cubit.load();

      var s = cubit.state as AutomationPolicyLoaded;
      expect(s.issueLocked, isFalse);

      cubit.setAutoIssueEnabled(false);
      s = cubit.state as AutomationPolicyLoaded;
      expect(s.autoIssueEnabled, isFalse);
      expect(s.isDirty, isTrue);
      await cubit.close();
    });

    test('not ready result turns issue off and locks', () async {
      final repo = T8F1FakeRepository(
        automationPolicy: t8AutomationPolicy(autoIssueEnabled: false),
        readiness: t8ReadinessReady(),
        updatePolicyError: const AppException(EInvoiceErrorCodes.configNotReady),
      );
      final cubit = AutomationPolicyCubit(repository: repo);
      await cubit.load();
      cubit.setAutoIssueEnabled(true);

      repo.readiness = t8ReadinessTemplateUnavailable();
      final result = await cubit.save();
      expect(result, AutomationPolicySaveResult.notReady);

      final s = cubit.state as AutomationPolicyLoaded;
      expect(s.autoIssueEnabled, isFalse);
      expect(s.isReady, isFalse);
      expect(s.completeSection, EInvoiceSettingsSection.issuance);
      expect(s.issueLocked, isTrue);
      await cubit.close();
    });

    test('state changed keeps selection', () async {
      final repo = T8F1FakeRepository(
        automationPolicy: t8AutomationPolicy(autoIssueEnabled: false, autoSendEnabled: false),
        readiness: t8ReadinessReady(),
        updatePolicyError: const AppException(EInvoiceErrorCodes.stateChanged),
      );
      final cubit = AutomationPolicyCubit(repository: repo);
      await cubit.load();
      cubit.setAutoIssueEnabled(true);
      cubit.setAutoSendEnabled(true);

      final result = await cubit.save();
      expect(result, AutomationPolicySaveResult.stateChanged);

      final s = cubit.state as AutomationPolicyLoaded;
      expect(s.autoIssueEnabled, isTrue);
      expect(s.autoSendEnabled, isTrue);
      await cubit.close();
    });

    test('revert', () async {
      final repo = T8F1FakeRepository(
        automationPolicy: t8AutomationPolicy(autoIssueEnabled: false, autoSendEnabled: true),
        readiness: t8ReadinessReady(),
      );
      final cubit = AutomationPolicyCubit(repository: repo);
      await cubit.load();
      cubit.setAutoIssueEnabled(true);
      cubit.setAutoSendEnabled(false);
      cubit.revert();

      final s = cubit.state as AutomationPolicyLoaded;
      expect(s.autoIssueEnabled, isFalse);
      expect(s.autoSendEnabled, isTrue);
      expect(s.isDirty, isFalse);
      await cubit.close();
    });

    test('save when clean skips rpc', () async {
      final repo = T8F1FakeRepository(
        automationPolicy: t8AutomationPolicy(),
        readiness: t8ReadinessReady(),
      );
      final cubit = AutomationPolicyCubit(repository: repo);
      await cubit.load();

      final result = await cubit.save();
      expect(result, AutomationPolicySaveResult.failed);
      expect(repo.writes, isEmpty);
      await cubit.close();
    });
  });
}
