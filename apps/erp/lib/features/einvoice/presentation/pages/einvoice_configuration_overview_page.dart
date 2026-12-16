import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/einvoice_configuration_repository.dart';
import '../../logic/einvoice_configuration_overview_cubit.dart';
import '../../logic/einvoice_configuration_overview_state.dart';
import '../../logic/einvoice_settings_view.dart';
import '../../logic/order_einvoice_view.dart';
import '../support/einvoice_settings_toast.dart';
import '../widgets/einvoice_configuration_overview_view.dart';
import 'default_issuance_configuration_page.dart';
import 'provider_connection_page.dart';

class EInvoiceConfigurationOverviewPage extends StatefulWidget {
  const EInvoiceConfigurationOverviewPage({
    super.key,
    required this.repository,
    this.onConnectionTap,
    this.onIssuanceTap,
    this.onAutomationTap,
    this.onBack,
  });

  final EInvoiceConfigurationRepository repository;
  final Future<Object?> Function()? onConnectionTap;
  final Future<Object?> Function()? onIssuanceTap;
  final Future<Object?> Function()? onAutomationTap;
  final VoidCallback? onBack;

  @override
  State<EInvoiceConfigurationOverviewPage> createState() =>
      _EInvoiceConfigurationOverviewPageState();
}

class _EInvoiceConfigurationOverviewPageState
    extends State<EInvoiceConfigurationOverviewPage> {
  EInvoiceConfigurationOverviewCubit? _ownedCubit;

  EInvoiceConfigurationOverviewCubit _cubitOf(BuildContext context) {
    final existing = context.read<EInvoiceConfigurationOverviewCubit?>();
    if (existing != null) {
      return existing;
    }
    return _ownedCubit ??= EInvoiceConfigurationOverviewCubit(
      repository: widget.repository,
    )..load();
  }

  @override
  void dispose() {
    _ownedCubit?.close();
    super.dispose();
  }

  Future<void> _open(
    BuildContext context,
    Future<Object?> Function()? handler,
  ) async {
    final cubit = _cubitOf(context);
    final result = await handler?.call();
    if (!mounted || !context.mounted) {
      return;
    }
    await cubit.refresh();
    if (!mounted || !context.mounted) {
      return;
    }
    if (result is String && result.isNotEmpty) {
      showEInvoiceSettingsToast(
        context,
        message: result,
        type: VToastType.success,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = einvoiceUsesWebLayout(MediaQuery.sizeOf(context));
    final existing = context.read<EInvoiceConfigurationOverviewCubit?>();

    if (wide) {
      final indexBody = BlocBuilder<EInvoiceConfigurationOverviewCubit,
          EInvoiceConfigurationOverviewState>(
        builder: (context, state) {
          if (state is! EInvoiceConfigurationOverviewLoaded) {
            return const SizedBox.shrink();
          }
          final target =
              state.completeTarget ?? EInvoiceSettingsSection.connection;
          return target == EInvoiceSettingsSection.issuance
              ? DefaultIssuanceConfigurationPage(
                  key: const ValueKey('overview-index-issuance'),
                  repository: widget.repository,
                )
              : ProviderConnectionPage(
                  key: const ValueKey('overview-index-connection'),
                  repository: widget.repository,
                );
        },
      );
      if (existing != null) {
        return indexBody;
      }
      final cubit = _ownedCubit ??= EInvoiceConfigurationOverviewCubit(
        repository: widget.repository,
      )..load();
      return BlocProvider.value(value: cubit, child: indexBody);
    }

    final scaffold = VPageScaffold(
      title: 'Hóa đơn điện tử',
      showBackButton: true,
      body: Builder(
        builder: (innerContext) => EInvoiceConfigurationOverviewView(
          onConnectionTap: () => _open(innerContext, widget.onConnectionTap),
          onIssuanceTap: () => _open(innerContext, widget.onIssuanceTap),
          onAutomationTap: () => _open(innerContext, widget.onAutomationTap),
          onBack: widget.onBack,
        ),
      ),
    );

    if (existing != null) {
      return scaffold;
    }
    final cubit = _ownedCubit ??= EInvoiceConfigurationOverviewCubit(
      repository: widget.repository,
    )..load();
    return BlocProvider.value(
      value: cubit,
      child: scaffold,
    );
  }
}
