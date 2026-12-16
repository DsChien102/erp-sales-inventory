import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/einvoice_configuration_overview_cubit.dart';
import '../../logic/einvoice_configuration_overview_state.dart';
import 'configuration_query_failure_view.dart';
import 'settings/einvoice_overview_narrow.dart';

class EInvoiceConfigurationOverviewView extends StatelessWidget {
  const EInvoiceConfigurationOverviewView({
    super.key,
    this.onConnectionTap,
    this.onIssuanceTap,
    this.onAutomationTap,
    this.onBack,
  });

  final VoidCallback? onConnectionTap;
  final VoidCallback? onIssuanceTap;
  final VoidCallback? onAutomationTap;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EInvoiceConfigurationOverviewCubit,
        EInvoiceConfigurationOverviewState>(
      builder: (context, state) {
        return switch (state) {
          EInvoiceConfigurationOverviewInitial() ||
          EInvoiceConfigurationOverviewLoading() =>
            const Center(child: VLoading()),
          EInvoiceConfigurationOverviewError(:final failure) =>
            ConfigurationQueryFailureView(
              failure: failure,
              onBack: onBack,
              onRetry: () =>
                  context.read<EInvoiceConfigurationOverviewCubit>().load(),
            ),
          EInvoiceConfigurationOverviewLoaded() => EInvoiceOverviewNarrow(
              state: state,
              onConnectionTap: onConnectionTap,
              onIssuanceTap: onIssuanceTap,
              onAutomationTap: onAutomationTap,
            ),
        };
      },
    );
  }
}
