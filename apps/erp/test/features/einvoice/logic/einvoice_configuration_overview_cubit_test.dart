import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/einvoice/data/einvoice_errors.dart';
import 'package:erp/features/einvoice/logic/einvoice_configuration_overview_cubit.dart';
import 'package:erp/features/einvoice/logic/einvoice_configuration_overview_state.dart';
import 'package:erp/features/einvoice/logic/einvoice_settings_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/t8f1_samples.dart';

void main() {
  test('refresh keeps loaded while reloading', () async {
    final repo = T8F1FakeRepository(
      issuanceProfile: t8IssuanceProfile(templateId: t8Templates[0].templateId),
      readiness: t8ReadinessReady(),
    );
    final cubit = EInvoiceConfigurationOverviewCubit(repository: repo);
    final states = <EInvoiceConfigurationOverviewState>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.load();
    await Future<void>.delayed(Duration.zero);
    states.clear();

    repo.issuanceProfile = t8IssuanceProfile(templateId: t8Templates[2].templateId);
    await cubit.refresh();
    await Future<void>.delayed(Duration.zero);

    expect(states.any((s) => s is EInvoiceConfigurationOverviewLoading), isFalse);
    final loaded = cubit.state as EInvoiceConfigurationOverviewLoaded;
    expect(loaded.profile.templateId, t8Templates[2].templateId);
    expect(loaded.templateMissing, isFalse);
    expect(loaded.completeTarget, isNull);

    await sub.cancel();
    await cubit.close();
  });

  test('refresh failure keeps old', () async {
    final repo = T8F1FakeRepository(
      issuanceProfile: t8IssuanceProfile(templateId: t8Templates[0].templateId),
      readiness: t8ReadinessReady(),
    );
    final cubit = EInvoiceConfigurationOverviewCubit(repository: repo);
    await cubit.load();
    final before = cubit.state;

    repo.queryError = const AppException(EInvoiceErrorCodes.systemError);
    await cubit.refresh();

    expect(cubit.state, before);
    await cubit.close();
  });

  test('refresh when not loaded behaves like load', () async {
    final repo = T8F1FakeRepository(
      issuanceProfile: t8IssuanceProfile(templateId: t8UnknownTemplateId),
      readiness: t8ReadinessReady(),
    );
    final cubit = EInvoiceConfigurationOverviewCubit(repository: repo);
    await cubit.refresh();

    expect(cubit.state, isA<EInvoiceConfigurationOverviewLoaded>());
    final loaded = cubit.state as EInvoiceConfigurationOverviewLoaded;
    expect(loaded.templateMissing, isTrue);
    await cubit.close();
  });

  test('completeTarget returns expected section', () async {
    final repo = T8F1FakeRepository(
      issuanceProfile: t8IssuanceProfile(templateId: null),
      readiness: t8ReadinessTemplateUnavailable(),
    );
    final cubit = EInvoiceConfigurationOverviewCubit(repository: repo);
    await cubit.load();

    final loaded = cubit.state as EInvoiceConfigurationOverviewLoaded;
    expect(loaded.completeTarget, EInvoiceSettingsSection.issuance);
    await cubit.close();
  });
}
