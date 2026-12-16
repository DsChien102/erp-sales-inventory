import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/einvoice_configuration_repository.dart';
import '../../logic/order_einvoice_view.dart';
import '../../logic/provider_connection_copy.dart';
import '../../logic/provider_connection_cubit.dart';
import '../../logic/provider_connection_state.dart';
import '../support/einvoice_settings_toast.dart';
import '../widgets/provider_connection_view.dart';
import '../widgets/settings/einvoice_confirm.dart';
import '../widgets/settings_web/provider_connection_pane.dart';

class ProviderConnectionPage extends StatefulWidget {
  const ProviderConnectionPage({
    super.key,
    required this.repository,
    this.onCancel,
    this.onBack,
  });

  final EInvoiceConfigurationRepository repository;
  final VoidCallback? onCancel;
  final VoidCallback? onBack;

  @override
  State<ProviderConnectionPage> createState() => _ProviderConnectionPageState();
}

class _ProviderConnectionPageState extends State<ProviderConnectionPage> {
  final _accountController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _accountController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(BuildContext context, ProviderConnectionLoaded state) async {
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
    if (!context.mounted) return;
    if (result == ProviderConnectionSubmitResult.failed) {
      showEInvoiceSettingsToast(
        context,
        message: ProviderConnectionCopy.genericErrorMessage,
        type: VToastType.danger,
      );
    }
  }

  Future<void> _disconnect(
    BuildContext context,
    ProviderConnectionLoaded state,
  ) async {
    final cubit = context.read<ProviderConnectionCubit>();
    final confirmed = await showDisconnectProviderConfirm(
      context,
      state.screen.connection.status,
    );
    if (!confirmed || !context.mounted) return;
    final result = await cubit.disconnect();
    if (!context.mounted) return;
    if (result == ProviderConnectionSubmitResult.failed) {
      showEInvoiceSettingsToast(
        context,
        message: ProviderConnectionCopy.genericErrorMessage,
        type: VToastType.danger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = einvoiceUsesWebLayout(MediaQuery.sizeOf(context));
    return BlocProvider(
      create: (_) => ProviderConnectionCubit(
        repository: widget.repository,
      )..load(),
      child: wide
          ? const ProviderConnectionPane()
          : BlocBuilder<ProviderConnectionCubit, ProviderConnectionState>(
              builder: (context, state) {
                final loaded =
                    state is ProviderConnectionLoaded ? state : null;
                return VPageScaffold(
                  title: ProviderConnectionCopy.pageTitle,
                  showBackButton: true,
                  body: ProviderConnectionView(
                    onCancel: widget.onCancel,
                    onBack: widget.onBack,
                    accountController: _accountController,
                    passwordController: _passwordController,
                    includeBottomBar: false,
                  ),
                  bottomBar: loaded == null
                      ? null
                      : ProviderConnectionBottomBar(
                          state: loaded,
                          onSubmit: () => _submit(context, loaded),
                          onCancel: () {
                            if (loaded.reconnectMode) {
                              context
                                  .read<ProviderConnectionCubit>()
                                  .exitReconnectMode();
                            } else {
                              widget.onCancel?.call();
                            }
                          },
                          onDisconnect: () => _disconnect(context, loaded),
                          onReconnect: () => context
                              .read<ProviderConnectionCubit>()
                              .enterReconnectMode(),
                        ),
                );
              },
            ),
    );
  }
}
