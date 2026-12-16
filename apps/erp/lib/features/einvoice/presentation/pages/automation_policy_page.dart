import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../data/einvoice_configuration_repository.dart';
import '../../logic/automation_policy_cubit.dart';
import '../../logic/automation_policy_state.dart';
import '../../logic/einvoice_configuration_overview_cubit.dart';
import '../../logic/order_einvoice_view.dart';
import '../support/automation_policy_copy.dart';
import '../support/einvoice_settings_toast.dart';
import '../widgets/automation_policy_view.dart';
import '../widgets/configuration_editor_bottom_bar.dart';
import '../widgets/settings/einvoice_confirm.dart';
import '../widgets/settings_web/automation_policy_pane.dart';

class AutomationPolicyPage extends StatelessWidget {
  const AutomationPolicyPage({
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

  Future<void> _save(BuildContext context) async {
    final cubit = context.read<AutomationPolicyCubit>();
    final overview = context.read<EInvoiceConfigurationOverviewCubit?>();
    final result = await cubit.save();
    if (!context.mounted) return;

    switch (result) {
      case AutomationPolicySaveResult.saved:
        overview?.refresh();
        _popWithResult(context, AutomationPolicyCopy.saveSuccessMessage);
      case AutomationPolicySaveResult.notReady:
        overview?.refresh();
        showEInvoiceSettingsToast(
          context,
          message: AutomationPolicyCopy.notReadyMessage,
          type: VToastType.danger,
        );
      case AutomationPolicySaveResult.stateChanged:
        showEInvoiceSettingsToast(
          context,
          message: AutomationPolicyCopy.stateChangedMessage,
          type: VToastType.warning,
          actionLabel: AutomationPolicyCopy.reloadLabel,
          onAction: cubit.load,
        );
      case AutomationPolicySaveResult.failed:
        showEInvoiceSettingsToast(
          context,
          message: AutomationPolicyCopy.saveErrorMessage,
          type: VToastType.danger,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = einvoiceUsesWebLayout(MediaQuery.sizeOf(context));
    return BlocProvider(
      create: (_) => AutomationPolicyCubit(
        repository: repository,
      )..load(),
      child: wide
          ? const AutomationPolicyPane()
          : BlocBuilder<AutomationPolicyCubit, AutomationPolicyState>(
              builder: (context, state) {
                final loaded = state is AutomationPolicyLoaded ? state : null;
                return VPageScaffold(
                  title: AutomationPolicyCopy.pageTitle,
                  showBackButton: true,
                  body: AutomationPolicyView(
                    onCancel: onCancel,
                    onBack: onBack,
                    onSaved: (msg) => _popWithResult(context, msg),
                    includeBottomBar: false,
                  ),
                  bottomBar: loaded == null
                      ? null
                      : ConfigurationEditorBottomBar(
                          cancelKey: const Key('btn_automation_cancel'),
                          submitKey: const Key('automation_policy_save'),
                          cancelLabel: AutomationPolicyCopy.cancelLabel,
                          submitLabel: AutomationPolicyCopy.saveLabel,
                          isLoading: loaded.isSubmitting,
                          submitEnabled: loaded.isDirty,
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
                          onSubmit: () => _save(context),
                        ),
                );
              },
            ),
    );
  }
}
