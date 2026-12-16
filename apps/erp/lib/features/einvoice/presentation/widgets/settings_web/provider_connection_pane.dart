import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../logic/einvoice_configuration_overview_cubit.dart';
import '../../../logic/provider_connection_copy.dart';
import '../../../logic/provider_connection_cubit.dart';
import '../../../logic/provider_connection_state.dart';
import '../../support/einvoice_datetime_copy.dart';
import '../../support/einvoice_settings_toast.dart';
import '../configuration_query_failure_view.dart';
import '../settings/einvoice_confirm.dart';
import 'einvoice_kv_grid.dart';

/// Nội dung cột phải HD-02 bản web (`overview-web.js:40-65`, Q21).
class ProviderConnectionPane extends StatefulWidget {
  const ProviderConnectionPane({super.key});

  @override
  State<ProviderConnectionPane> createState() => _ProviderConnectionPaneState();
}

class _ProviderConnectionPaneState extends State<ProviderConnectionPane> {
  final _accountController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _accountController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(ProviderConnectionLoaded state) async {
    final cubit = context.read<ProviderConnectionCubit>();
    final result = state.reconnectMode
        ? await cubit.reconnect(
            account: _accountController.text,
            password: _passwordController.text,
          )
        : await cubit.connect(
            account: _accountController.text,
            password: _passwordController.text,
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
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: VLoading()),
            ),
          ProviderConnectionError(:final failure) =>
            ConfigurationQueryFailureView(
              failure: failure,
              onRetry: () => context.read<ProviderConnectionCubit>().load(),
            ),
          ProviderConnectionLoaded() =>
            state.showsForm ? _buildForm(context, state) : _buildInfo(context, state),
        };
      },
    );
  }

  Widget _buildTitle(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16), // overview-web.css:26
      child: Text(
        ProviderConnectionCopy.pageTitle,
        style: VTypography.headingH3.copyWith(
          fontSize: 18, // overview-web.css:26
          height: 26 / 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: colors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildHint(BuildContext context, String text) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.only(top: 8), // overview-web.css:31
      child: Text(
        text,
        style: VTypography.bodySmall.copyWith(
          fontSize: 13, // overview-web.css:31
          height: 20 / 13,
          fontWeight: FontWeight.w500,
          color: colors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context, List<Widget> buttons) {
    final colors = context.vColors;
    return Container(
      margin: const EdgeInsets.only(top: 24), // overview-web.css:33
      padding: const EdgeInsets.only(top: 16), // overview-web.css:33
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: colors.borderDefault), // overview-web.css:33
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          for (var i = 0; i < buttons.length; i++) ...[
            if (i > 0) const SizedBox(width: 12), // overview-web.css:37
            buttons[i],
          ],
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context, ProviderConnectionLoaded state) {
    final currentAccount = state.screen.connection.maskedAccount;
    final submitLabel = state.reconnectMode
        ? ProviderConnectionCopy.reconnectSubmitLabel
        : ProviderConnectionCopy.connectLabel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildTitle(context),
        KeyedSubtree(
          key: const Key('wgt_e01_u01_fr03_01'),
          child: EInvoiceKvGrid(
            entries: [
              const EInvoiceKvEntry(
                label: ProviderConnectionCopy.providerLabel,
                value: ProviderConnectionCopy.providerValue,
              ),
              EInvoiceKvEntry(
                label: ProviderConnectionCopy.taxCodeLabel,
                value: state.screen.legalProfile.taxCode,
                mono: true,
              ),
              if (state.reconnectMode && currentAccount != null)
                EInvoiceKvEntry(
                  label: ProviderConnectionCopy.currentAccountLabel,
                  value: currentAccount,
                ),
            ],
          ),
        ),
        _buildHint(context, ProviderConnectionCopy.taxCodeCaption),
        const SizedBox(height: 20), // overview-web.css:32
        VField(
          invalid: state.accountError != null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const VFieldLabel(
                ProviderConnectionCopy.accountLabel,
                isRequired: true,
              ),
              VTextField(
                controller: _accountController,
                hintText: ProviderConnectionCopy.accountHint,
                enabled: !state.isSubmitting,
              ),
              if (state.accountError != null) VFieldError(state.accountError!),
            ],
          ),
        ),
        const SizedBox(height: 16), // overview-web.css:32
        VField(
          invalid: state.passwordError != null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const VFieldLabel(
                ProviderConnectionCopy.passwordLabel,
                isRequired: true,
              ),
              VPasswordField(
                controller: _passwordController,
                hintText: ProviderConnectionCopy.passwordHint,
                minLength: 1,
                enabled: !state.isSubmitting,
              ),
              if (state.passwordError != null)
                VFieldError(state.passwordError!),
            ],
          ),
        ),
        _buildHint(context, ProviderConnectionCopy.passwordCaption),
        _buildActions(context, [
          if (state.reconnectMode)
            VButton(
              key: const Key('btn_provider_connection_cancel'),
              label: ProviderConnectionCopy.cancelLabel,
              variant: VButtonVariant.secondary,
              size: VButtonSize.medium,
              onPressed: state.isSubmitting
                  ? null
                  : () =>
                      context.read<ProviderConnectionCubit>().exitReconnectMode(),
            ),
          VButton(
            key: const Key('provider_connection_submit'),
            label: submitLabel,
            variant: VButtonVariant.primary,
            size: VButtonSize.medium,
            isLoading: state.isSubmitting,
            onPressed: state.isSubmitting ? null : () => _submit(state),
          ),
        ]),
      ],
    );
  }

  Widget _buildInfo(BuildContext context, ProviderConnectionLoaded state) {
    final colors = context.vColors;
    final connection = state.screen.connection;
    final kind = state.infoKind ?? ProviderConnectionInfoKind.connected;
    final statusColor = switch (kind) {
      ProviderConnectionInfoKind.connected => colors.primary,
      ProviderConnectionInfoKind.pending => colors.info,
      ProviderConnectionInfoKind.error => colors.danger,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildTitle(context),
        KeyedSubtree(
          key: Key(
            kind == ProviderConnectionInfoKind.connected
                ? 'wgt_e01_u01_fr02_01'
                : 'wgt_e01_u01_fr02_${kind.name}',
          ),
          child: EInvoiceKvGrid(
            entries: [
              EInvoiceKvEntry(
                label: ProviderConnectionCopy.statusLabel,
                value: ProviderConnectionCopy.statusValue(connection.status),
                valueColor: statusColor,
                trailing: kind == ProviderConnectionInfoKind.pending
                    ? VLoading(
                        size: 14,
                        strokeWidth: 2,
                        color: statusColor,
                      )
                    : null,
              ),
              const EInvoiceKvEntry(
                label: ProviderConnectionCopy.providerLabel,
                value: ProviderConnectionCopy.providerValue,
              ),
              if (connection.maskedAccount case final account?)
                EInvoiceKvEntry(
                  label: ProviderConnectionCopy.accountInfoLabel,
                  value: account,
                ),
              EInvoiceKvEntry(
                label: ProviderConnectionCopy.taxCodeShortLabel,
                value: state.screen.legalProfile.taxCode,
                mono: true,
              ),
            ],
          ),
        ),
        if (connection.lastCheckedAt case final lastChecked?)
          _buildHint(context, EInvoiceDateTimeCopy.updatedAt(lastChecked)),
        if (kind == ProviderConnectionInfoKind.pending) ...[
          const SizedBox(height: 16), // overview-web.css:36
          const VBanner(
            status: VBannerStatus.info,
            title: ProviderConnectionCopy.pendingBannerTitle,
            description: ProviderConnectionCopy.pendingBannerDescription,
          ),
        ],
        if (kind == ProviderConnectionInfoKind.error) ...[
          const SizedBox(height: 16), // overview-web.css:36
          const VBanner(
            status: VBannerStatus.error,
            title: ProviderConnectionCopy.errorBannerTitle,
            description: ProviderConnectionCopy.errorBannerDescription,
          ),
        ],
        _buildActions(context, [
          VButton(
            key: const Key('provider_connection_disconnect'),
            label: ProviderConnectionCopy.disconnectLabel,
            variant: VButtonVariant.secondary,
            tone: VComponentTone.danger,
            size: VButtonSize.medium,
            onPressed: state.isSubmitting ? null : () => _disconnect(state),
          ),
          if (kind == ProviderConnectionInfoKind.error)
            VButton(
              key: const Key('provider_connection_reconnect'),
              label: ProviderConnectionCopy.reconnectSubmitLabel,
              variant: VButtonVariant.primary,
              size: VButtonSize.medium,
              onPressed: state.isSubmitting
                  ? null
                  : () =>
                      context.read<ProviderConnectionCubit>().enterReconnectMode(),
            ),
        ]),
      ],
    );
  }
}
