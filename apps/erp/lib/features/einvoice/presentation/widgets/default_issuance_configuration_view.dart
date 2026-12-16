import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/default_issuance_configuration_copy.dart';
import '../../logic/default_issuance_configuration_cubit.dart';
import '../../logic/default_issuance_configuration_state.dart';
import '../../logic/einvoice_configuration_overview_cubit.dart';
import '../routing/einvoice_leave_guard.dart';
import '../support/einvoice_settings_toast.dart';
import 'configuration_editor_bottom_bar.dart';
import 'configuration_query_failure_view.dart';
import 'settings/default_issuance_narrow.dart';
import 'settings/einvoice_confirm.dart';

class DefaultIssuanceConfigurationView extends StatefulWidget {
  const DefaultIssuanceConfigurationView({
    super.key,
    this.onCancel,
    this.onBack,
    this.onSaved,
    this.includeBottomBar = true,
  });

  final VoidCallback? onCancel;
  final VoidCallback? onBack;
  final ValueChanged<String>? onSaved;
  final bool includeBottomBar;

  @override
  State<DefaultIssuanceConfigurationView> createState() =>
      _DefaultIssuanceConfigurationViewState();
}

class _DefaultIssuanceConfigurationViewState
    extends State<DefaultIssuanceConfigurationView> {
  bool _leaving = false;
  bool _guardRegistered = false;

  Future<bool> _confirmLeave() async {
    if (_leaving) return true;
    final state = context.read<DefaultIssuanceConfigurationCubit>().state;
    if (state is! DefaultIssuanceConfigurationLoaded || !state.isDirty) {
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

  Future<void> _save(DefaultIssuanceConfigurationLoaded state) async {
    final cubit = context.read<DefaultIssuanceConfigurationCubit>();
    final overview = context.read<EInvoiceConfigurationOverviewCubit?>();
    final result = await cubit.save();
    if (!mounted) return;

    switch (result) {
      case DefaultIssuanceSaveResult.saved:
        _leaving = true;
        overview?.refresh();
        if (widget.onSaved != null) {
          widget.onSaved!(DefaultIssuanceConfigurationCopy.saveSuccessMessage);
        } else {
          showEInvoiceSettingsToast(
            context,
            message: DefaultIssuanceConfigurationCopy.saveSuccessMessage,
            type: VToastType.success,
          );
        }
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
    return BlocConsumer<DefaultIssuanceConfigurationCubit,
        DefaultIssuanceConfigurationState>(
      listener: (context, state) {
        _syncGuard(state is DefaultIssuanceConfigurationLoaded && state.isDirty);
      },
      builder: (context, state) {
        final isDirty =
            state is DefaultIssuanceConfigurationLoaded && state.isDirty;
        _syncGuard(isDirty);

        final Widget content = switch (state) {
          DefaultIssuanceConfigurationInitial() ||
          DefaultIssuanceConfigurationLoading() =>
            const Center(child: VLoading()),
          DefaultIssuanceConfigurationError(:final failure) =>
            ConfigurationQueryFailureView(
              failure: failure,
              onBack: widget.onBack,
              onRetry: () =>
                  context.read<DefaultIssuanceConfigurationCubit>().load(),
            ),
          DefaultIssuanceConfigurationLoaded() => _buildLoaded(context, state),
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

  Widget _buildLoaded(
    BuildContext context,
    DefaultIssuanceConfigurationLoaded state,
  ) {
    final body = DefaultIssuanceNarrow(
      state: state,
      onSelectTemplate: (id) =>
          context.read<DefaultIssuanceConfigurationCubit>().selectTemplate(id),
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
              cancelKey: const Key('btn_issuance_cancel'),
              submitKey: const Key('default_issuance_save'),
              cancelLabel: DefaultIssuanceConfigurationCopy.cancelLabel,
              submitLabel: DefaultIssuanceConfigurationCopy.saveLabel,
              isLoading: state.isSubmitting,
              submitEnabled: state.canSave,
              onCancel: () async {
                if (state.isDirty) {
                  final leave = await _confirmLeave();
                  if (!leave || !mounted) return;
                }
                widget.onCancel?.call();
              },
              onSubmit: () => _save(state),
            ),
          ),
        ),
      ],
    );
  }
}
