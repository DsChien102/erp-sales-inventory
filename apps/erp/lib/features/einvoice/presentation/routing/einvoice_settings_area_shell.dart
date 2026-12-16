import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../data/einvoice_configuration_repository.dart';
import '../../logic/einvoice_configuration_overview_cubit.dart';
import '../../logic/default_issuance_configuration_copy.dart';
import '../../logic/einvoice_settings_view.dart';
import '../../logic/provider_connection_copy.dart';
import '../../logic/order_einvoice_view.dart';
import '../support/automation_policy_copy.dart';
import '../support/einvoice_configuration_overview_copy.dart';
import '../widgets/configuration_permission_denied_state.dart';
import '../widgets/settings_web/einvoice_settings_state_frame.dart';
import '../widgets/settings_web/einvoice_settings_wide.dart';

/// Shell chung cho 4 route `/more/einvoice*` (Q4).
///
/// - Kiểm quyền `manageConfiguration` cho cả 4 route.
/// - Giữ một [EInvoiceConfigurationOverviewCubit] duy nhất dùng chung giữa các route con.
/// - Khổ rộng (≥ 1024): bọc [EInvoiceSettingsWide] (Task 6).
class EInvoiceSettingsAreaShell extends StatefulWidget {
  const EInvoiceSettingsAreaShell({
    super.key,
    required this.repository,
    required this.canManage,
    required this.child,
  });

  final EInvoiceConfigurationRepository repository;
  final bool canManage;
  final Widget child;

  @override
  State<EInvoiceSettingsAreaShell> createState() => _EInvoiceSettingsAreaShellState();
}

class _EInvoiceSettingsAreaShellState extends State<EInvoiceSettingsAreaShell> {
  EInvoiceConfigurationOverviewCubit? _overviewCubit;

  @override
  void initState() {
    super.initState();
    if (widget.canManage) {
      _overviewCubit = EInvoiceConfigurationOverviewCubit(
        repository: widget.repository,
      )..load();
    }
  }

  @override
  void dispose() {
    _overviewCubit?.close();
    super.dispose();
  }

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = einvoiceUsesWebLayout(MediaQuery.sizeOf(context));
    if (!widget.canManage) {
      final denied = ConfigurationPermissionDeniedState(
        onBack: () => _goBack(context),
      );
      if (wide) {
        return EInvoiceSettingsStateFrame(child: denied);
      }
      // Tiêu đề theo màn đang mở (proto `*__no-permission-390`).
      final title = switch (einvoiceSectionOfPath(
        GoRouterState.of(context).uri.path,
      )) {
        EInvoiceSettingsSection.connection => ProviderConnectionCopy.pageTitle,
        EInvoiceSettingsSection.issuance => DefaultIssuanceConfigurationCopy.pageTitle,
        EInvoiceSettingsSection.automation => AutomationPolicyCopy.pageTitle,
        null => EInvoiceConfigurationOverviewCopy.pageTitle,
      };
      return VPageScaffold(
        title: title,
        showBackButton: true,
        body: denied,
      );
    }

    final cubit = _overviewCubit!;
    return BlocProvider.value(
      value: cubit,
      child: wide
          ? EInvoiceSettingsWide(
              repository: widget.repository,
              section: einvoiceSectionOfPath(GoRouterState.of(context).uri.path),
              child: widget.child,
            )
          : widget.child,
    );
  }
}
