import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../data/einvoice_configuration_repository.dart';
import '../../logic/default_issuance_configuration_copy.dart';
import '../../logic/default_issuance_configuration_cubit.dart';
import '../../logic/default_issuance_configuration_state.dart';
import '../../logic/einvoice_configuration_overview_cubit.dart';
import '../../logic/order_einvoice_view.dart';
import '../support/einvoice_settings_toast.dart';
import '../widgets/configuration_editor_bottom_bar.dart';
import '../widgets/default_issuance_configuration_view.dart';
import '../widgets/settings/einvoice_confirm.dart';
import '../widgets/settings_web/default_issuance_pane.dart';

class DefaultIssuanceConfigurationPage extends StatelessWidget {
  const DefaultIssuanceConfigurationPage({
    super.key,
    required this.repository,
    this.onCancel,
    this.onBack,
  });

  final EInvoiceConfigurationRepository repository;
  final VoidCallback? onCancel;
  final VoidCallback? onBack;

  void _popWithResult(BuildContext context, [String? message]) {
    if (context.canPop()) {
      context.pop(message);
    } else if (message == null) {
      onBack?.call();
    } else {
      Navigator.of(context).maybePop(message);
    }
  }

  Future<void> _save(
    BuildContext context,
    DefaultIssuanceConfigurationLoaded state,
  ) async {
    final cubit = context.read<DefaultIssuanceConfigurationCubit>();
    final overview = context.read<EInvoiceConfigurationOverviewCubit?>();
    final result = await cubit.save();
    if (!context.mounted) return;

    switch (result) {
      case DefaultIssuanceSaveResult.saved:
        overview?.refresh();
        _popWithResult(
          context,
          DefaultIssuanceConfigurationCopy.saveSuccessMessage,
        );
      case DefaultIssuanceSaveResult.incompatible:
        showEInvoiceSettingsToast(
          context,
          message: DefaultIssuanceConfigurationCopy.incompatibleMessage,
          type: VToastType.danger,
        );
      case DefaultIssuanceSaveResult.notConnected:
        overview?.refresh();
        showEInvoiceSettingsToast(
          context,
          message: DefaultIssuanceConfigurationCopy.notConnectedMessage,
          type: VToastType.danger,
        );
      case DefaultIssuanceSaveResult.failed:
        showEInvoiceSettingsToast(
          context,
          message: DefaultIssuanceConfigurationCopy.saveErrorMessage,
          type: VToastType.danger,
        );
      case DefaultIssuanceSaveResult.validationFailed:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = einvoiceUsesWebLayout(MediaQuery.sizeOf(context));
    return BlocProvider(
      create: (_) => DefaultIssuanceConfigurationCubit(
        repository: repository,
      )..load(),
      child: wide
          ? const DefaultIssuancePane()
          : BlocBuilder<DefaultIssuanceConfigurationCubit,
              DefaultIssuanceConfigurationState>(
              builder: (context, state) {
                final loaded =
                    state is DefaultIssuanceConfigurationLoaded ? state : null;
                return VPageScaffold(
                  title: DefaultIssuanceConfigurationCopy.pageTitle,
                  showBackButton: true,
                  body: DefaultIssuanceConfigurationView(
                    onCancel: onCancel,
                    onBack: onBack,
                    onSaved: (msg) => _popWithResult(context, msg),
                    includeBottomBar: false,
                  ),
                  bottomBar: loaded == null
                      ? null
                      : ConfigurationEditorBottomBar(
                          cancelKey: const Key('btn_issuance_cancel'),
                          submitKey: const Key('default_issuance_save'),
                          cancelLabel:
                              DefaultIssuanceConfigurationCopy.cancelLabel,
                          submitLabel:
                              DefaultIssuanceConfigurationCopy.saveLabel,
                          isLoading: loaded.isSubmitting,
                          submitEnabled: loaded.canSave,
                          onCancel: () async {
                            if (loaded.isDirty) {
                              final discard =
                                  await showEInvoiceLeaveConfirm(context);
                              if (!discard || !context.mounted) return;
                            }
                            if (onCancel != null) {
                              onCancel!();
                            } else {
                              _popWithResult(context);
                            }
                          },
                          onSubmit: () => _save(context, loaded),
                        ),
                );
              },
            ),
    );
  }
}
