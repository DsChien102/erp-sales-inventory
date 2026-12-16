import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../logic/automation_policy_cubit.dart';
import '../../logic/automation_policy_state.dart';
import '../../logic/einvoice_configuration_overview_cubit.dart';
import '../../logic/einvoice_settings_view.dart';
import '../routing/einvoice_leave_guard.dart';
import '../support/automation_policy_copy.dart';
import '../support/einvoice_settings_toast.dart';
import 'configuration_editor_bottom_bar.dart';
import 'configuration_query_failure_view.dart';
import 'settings/automation_policy_narrow.dart';
import 'settings/einvoice_confirm.dart';

class AutomationPolicyView extends StatefulWidget {
  const AutomationPolicyView({
    super.key,
    this.onCancel,
    this.onBack,
    this.onSaved,
    this.onCompleteTap,
    this.includeBottomBar = true,
  });

  final VoidCallback? onCancel;
  final VoidCallback? onBack;
  final ValueChanged<String>? onSaved;
  final ValueChanged<EInvoiceSettingsSection>? onCompleteTap;
  final bool includeBottomBar;

  @override
  State<AutomationPolicyView> createState() => _AutomationPolicyViewState();
}

class _AutomationPolicyViewState extends State<AutomationPolicyView> {
  bool _leaving = false;
  bool _guardRegistered = false;

  Future<bool> _confirmLeave() async {
    if (_leaving) return true;
    final state = context.read<AutomationPolicyCubit>().state;
    if (state is! AutomationPolicyLoaded || !state.isDirty) {
      return true;
    }
    final discard = await showEInvoiceLeaveConfirm(context);
    if (discard) {
      _leaving = true;
    }
    return discard;
  }

  void _syncGuard(bool isDirty) {
    if (isDirty && !_guardRegistered) {
      EInvoiceLeaveGuard.register(_confirmLeave);
      _guardRegistered = true;
    } else if (!isDirty && _guardRegistered) {
      EInvoiceLeaveGuard.unregister(_confirmLeave);
      _guardRegistered = false;
    }
  }

  @override
  void dispose() {
    if (_guardRegistered) {
      EInvoiceLeaveGuard.unregister(_confirmLeave);
    }
    super.dispose();
  }

  Future<void> _save() async {
    final cubit = context.read<AutomationPolicyCubit>();
    final overview = context.read<EInvoiceConfigurationOverviewCubit?>();
    final result = await cubit.save();
    if (!mounted) return;

    switch (result) {
      case AutomationPolicySaveResult.saved:
        _leaving = true;
        overview?.refresh();
        if (widget.onSaved != null) {
          widget.onSaved!(AutomationPolicyCopy.saveSuccessMessage);
        } else {
          showEInvoiceSettingsToast(
            context,
            message: AutomationPolicyCopy.saveSuccessMessage,
            type: VToastType.success,
          );
        }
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
    return BlocConsumer<AutomationPolicyCubit, AutomationPolicyState>(
      listener: (context, state) {
        _syncGuard(state is AutomationPolicyLoaded && state.isDirty);
      },
      builder: (context, state) {
        final isDirty = state is AutomationPolicyLoaded && state.isDirty;
        _syncGuard(isDirty);

        final Widget content = switch (state) {
          AutomationPolicyInitial() ||
          AutomationPolicyLoading() =>
            const Center(child: VLoading()),
          AutomationPolicyError(:final failure) => ConfigurationQueryFailureView(
              failure: failure,
              onBack: widget.onBack,
              onRetry: () => context.read<AutomationPolicyCubit>().load(),
            ),
          AutomationPolicyLoaded() => _buildLoaded(context, state),
        };

        return PopScope(
          canPop: !isDirty || _leaving,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            final leave = await _confirmLeave();
            if (!leave || !mounted || !context.mounted) return;
            if (widget.onBack != null) {
              widget.onBack!();
            } else {
              Navigator.of(context).pop();
            }
          },
          child: content,
        );
      },
    );
  }

  Widget _buildLoaded(BuildContext context, AutomationPolicyLoaded state) {
    final cubit = context.read<AutomationPolicyCubit>();
    final body = AutomationPolicyNarrow(
      state: state,
      onAutoIssueChanged: cubit.setAutoIssueEnabled,
      onAutoSendChanged: cubit.setAutoSendEnabled,
      onCompleteTap: () {
        if (widget.onCompleteTap != null) {
          widget.onCompleteTap!(state.completeSection);
        } else {
          final section = state.completeSection.name;
          context.push('/more/einvoice/$section');
        }
      },
    );

    if (!widget.includeBottomBar) {
      return body;
    }

    final colors = context.vColors;
    return Column(
      children: [
        Expanded(child: body),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(top: BorderSide(color: colors.borderDefault)),
          ),
          child: SafeArea(
            top: false,
            child: ConfigurationEditorBottomBar(
              cancelKey: const Key('btn_automation_cancel'),
              submitKey: const Key('automation_policy_save'),
              cancelLabel: AutomationPolicyCopy.cancelLabel,
              submitLabel: AutomationPolicyCopy.saveLabel,
              isLoading: state.isSubmitting,
              submitEnabled: state.isDirty,
              onCancel: () async {
                if (state.isDirty) {
                  final leave = await _confirmLeave();
                  if (!leave || !mounted) return;
                }
                widget.onCancel?.call();
              },
              onSubmit: _save,
            ),
          ),
        ),
      ],
    );
  }
}
