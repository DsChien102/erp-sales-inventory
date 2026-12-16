import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/einvoice_configuration_overview_cubit.dart';
import '../../logic/provider_connection_copy.dart';
import '../../logic/provider_connection_cubit.dart';
import '../../logic/provider_connection_state.dart';
import '../support/einvoice_settings_toast.dart';
import 'configuration_editor_bottom_bar.dart';
import 'configuration_query_failure_view.dart';
import 'settings/einvoice_confirm.dart';
import 'settings/provider_connection_narrow.dart';

/// Thanh dưới cho HD-02 iPhone (Q15, Q19).
class ProviderConnectionBottomBar extends StatelessWidget {
  const ProviderConnectionBottomBar({
    super.key,
    required this.state,
    required this.onSubmit,
    required this.onCancel,
    required this.onDisconnect,
    required this.onReconnect,
  });

  final ProviderConnectionLoaded state;
  final VoidCallback onSubmit;
  final VoidCallback? onCancel;
  final VoidCallback onDisconnect;
  final VoidCallback onReconnect;

  @override
  Widget build(BuildContext context) {
    if (state.showsForm) {
      final submitLabel = state.reconnectMode
          ? ProviderConnectionCopy.reconnectSubmitLabel
          : ProviderConnectionCopy.connectLabel;
      return ConfigurationEditorBottomBar(
        cancelKey: const Key('btn_provider_connection_cancel'),
        submitKey: const Key('provider_connection_submit'),
        cancelLabel: ProviderConnectionCopy.cancelLabel,
        submitLabel: submitLabel,
        isLoading: state.isSubmitting,
        cancelEnabled: !state.isSubmitting,
        onCancel: onCancel,
        onSubmit: onSubmit,
      );
    }

    final showReconnect = state.infoKind == ProviderConnectionInfoKind.error;
    return Padding(
      padding: const EdgeInsets.all(VSpacing.space4), // t8.css:284
      child: showReconnect
          ? Row(
              children: [
                Expanded(
                  child: VButton(
                    key: const Key('provider_connection_disconnect'),
                    label: ProviderConnectionCopy.disconnectLabel,
                    variant: VButtonVariant.secondary,
                    tone: VComponentTone.danger,
                    size: VButtonSize.medium,
                    onPressed: state.isSubmitting ? null : onDisconnect,
                  ),
                ),
                const SizedBox(width: 16), // t8.css:278
                Expanded(
                  child: VButton(
                    key: const Key('provider_connection_reconnect'),
                    label: ProviderConnectionCopy.reconnectSubmitLabel,
                    size: VButtonSize.medium,
                    onPressed: state.isSubmitting ? null : onReconnect,
                  ),
                ),
              ],
            )
          : SizedBox(
              width: double.infinity,
              child: VButton(
                key: const Key('provider_connection_disconnect'),
                label: ProviderConnectionCopy.disconnectLabel,
                variant: VButtonVariant.secondary,
                tone: VComponentTone.danger,
                size: VButtonSize.medium,
                fullWidth: true,
                onPressed: state.isSubmitting ? null : onDisconnect,
              ),
            ),
    );
  }
}

/// View HD-02 (hẹp). Khi dùng trong [ProviderConnectionPage], page gắn
/// `bottomBar` vào `VPageScaffold.bottomBar` để toast nổi trên thanh nút (Q14).
class ProviderConnectionView extends StatefulWidget {
  const ProviderConnectionView({
    super.key,
    this.onCancel,
    this.onBack,
    this.accountController,
    this.passwordController,
    this.includeBottomBar = true,
  });

  final VoidCallback? onCancel;
  final VoidCallback? onBack;
  final TextEditingController? accountController;
  final TextEditingController? passwordController;
  final bool includeBottomBar;

  @override
  State<ProviderConnectionView> createState() => _ProviderConnectionViewState();
}

class _ProviderConnectionViewState extends State<ProviderConnectionView> {
  TextEditingController? _ownedAccount;
  TextEditingController? _ownedPassword;

  TextEditingController get _account =>
      widget.accountController ?? (_ownedAccount ??= TextEditingController());
  TextEditingController get _password =>
      widget.passwordController ?? (_ownedPassword ??= TextEditingController());

  @override
  void dispose() {
    _ownedAccount?.dispose();
    _ownedPassword?.dispose();
    super.dispose();
  }

  Future<void> _submit(ProviderConnectionLoaded state) async {
    final cubit = context.read<ProviderConnectionCubit>();
    final result = state.reconnectMode
        ? await cubit.reconnect(
            account: _account.text,
            password: _password.text,
          )
        : await cubit.connect(
            account: _account.text,
            password: _password.text,
          );
    if (!mounted) return;
    if (result == ProviderConnectionSubmitResult.failed) {
      showEInvoiceSettingsToast(
        context,
        message: ProviderConnectionCopy.genericErrorMessage,
        type: VToastType.danger,
      );
    }
  }

  Future<void> _disconnect(ProviderConnectionLoaded state) async {
    final cubit = context.read<ProviderConnectionCubit>();
    final confirmed = await showDisconnectProviderConfirm(
      context,
      state.screen.connection.status,
    );
    if (!confirmed || !mounted) return;
    final result = await cubit.disconnect();
    if (!mounted) return;
    if (result == ProviderConnectionSubmitResult.failed) {
      showEInvoiceSettingsToast(
        context,
        message: ProviderConnectionCopy.genericErrorMessage,
        type: VToastType.danger,
      );
    }
  }

  void _handleNotice(BuildContext context, ProviderConnectionState state) {
    if (state is! ProviderConnectionLoaded || state.notice == null) return;
    final notice = state.notice!;
    context.read<ProviderConnectionCubit>().clearNotice();
    final (message, type) = switch (notice) {
      ProviderConnectionNotice.becameConnected => (
          ProviderConnectionCopy.becameConnectedMessage,
          VToastType.success,
        ),
      ProviderConnectionNotice.becameError => (
          ProviderConnectionCopy.becameErrorMessage,
          VToastType.danger,
        ),
    };
    showEInvoiceSettingsToast(context, message: message, type: type);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProviderConnectionCubit, ProviderConnectionState>(
      listenWhen: (prev, curr) {
        final noticeChanged = curr is ProviderConnectionLoaded &&
            curr.notice != null &&
            (prev is! ProviderConnectionLoaded || prev.notice != curr.notice);
        final statusChanged = prev is ProviderConnectionLoaded &&
            curr is ProviderConnectionLoaded &&
            prev.screen.connection.status != curr.screen.connection.status;
        return noticeChanged || statusChanged;
      },
      listener: (context, state) {
        if (state is ProviderConnectionLoaded) {
          context.read<EInvoiceConfigurationOverviewCubit?>()?.refresh();
        }
        _handleNotice(context, state);
      },
      builder: (context, state) {
        return switch (state) {
          ProviderConnectionInitial() ||
          ProviderConnectionLoading() =>
            const Center(child: VLoading()),
          ProviderConnectionError(:final failure) =>
            ConfigurationQueryFailureView(
              failure: failure,
              onBack: widget.onBack,
              onRetry: () => context.read<ProviderConnectionCubit>().load(),
            ),
          ProviderConnectionLoaded() => _buildLoaded(context, state),
        };
      },
    );
  }

  Widget _buildLoaded(BuildContext context, ProviderConnectionLoaded state) {
    final body = state.showsForm
        ? ProviderConnectionFormNarrow(
            state: state,
            accountController: _account,
            passwordController: _password,
          )
        : ProviderConnectionInfoNarrow(
            state: state,
            kind: state.infoKind ?? ProviderConnectionInfoKind.connected,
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
            border: Border(
              top: BorderSide(color: colors.borderDefault),
            ),
          ),
          child: SafeArea(
            top: false,
            child: ProviderConnectionBottomBar(
              state: state,
              onSubmit: () => _submit(state),
              onCancel: () {
                if (state.reconnectMode) {
                  context.read<ProviderConnectionCubit>().exitReconnectMode();
                } else {
                  widget.onCancel?.call();
                }
              },
              onDisconnect: () => _disconnect(state),
              onReconnect: () =>
                  context.read<ProviderConnectionCubit>().enterReconnectMode(),
            ),
          ),
        ),
      ],
    );
  }
}
