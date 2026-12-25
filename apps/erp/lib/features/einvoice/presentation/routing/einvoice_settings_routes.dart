import 'package:go_router/go_router.dart';

import '../../data/einvoice_configuration_repository.dart';
import '../../logic/einvoice_permissions.dart';
import '../pages/automation_policy_page.dart';
import '../pages/default_issuance_configuration_page.dart';
import '../pages/einvoice_configuration_overview_page.dart';
import '../pages/provider_connection_page.dart';
import 'einvoice_leave_guard.dart';
import 'einvoice_settings_area_shell.dart';
import 'einvoice_settings_subpage.dart';

/// Cây route của khu thiết lập HĐĐT (`/more/einvoice*`) — đặt trong `ShellRoute(StoreShell)` (Q3).
List<RouteBase> einvoiceSettingsRoutes({
  required EInvoiceConfigurationRepository Function() repository,
  required bool Function(String permission) hasPermission,
}) {
  return [
    ShellRoute(
      builder: (context, state, child) => EInvoiceSettingsAreaShell(
        repository: repository(),
        canManage: hasPermission(EInvoicePermissions.manageConfiguration),
        child: child,
      ),
      routes: [
        GoRoute(
          path: '/more/einvoice',
          name: 'more.einvoice.overview',
          pageBuilder: (context, state) {
            void goBack() {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/');
              }
            }

            return EInvoiceSettingsSubpage(
              key: state.pageKey,
              name: state.name,
              child: EInvoiceConfigurationOverviewPage(
                repository: repository(),
                onBack: goBack,
                onConnectionTap: () =>
                    context.push<String?>('/more/einvoice/connection'),
                onIssuanceTap: () =>
                    context.push<String?>('/more/einvoice/issuance'),
                onAutomationTap: () =>
                    context.push<String?>('/more/einvoice/automation'),
              ),
            );
          },
        ),
        GoRoute(
          path: '/more/einvoice/connection',
          name: 'more.einvoice.connection',
          pageBuilder: (context, state) => EInvoiceSettingsSubpage(
            key: state.pageKey,
            name: state.name,
            child: ProviderConnectionPage(
              repository: repository(),
              onCancel: () => context.pop(),
              onBack: () => context.pop(),
            ),
          ),
        ),
        GoRoute(
          path: '/more/einvoice/issuance',
          name: 'more.einvoice.issuance',
          onExit: EInvoiceLeaveGuard.onExit,
          pageBuilder: (context, state) => EInvoiceSettingsSubpage(
            key: state.pageKey,
            name: state.name,
            child: DefaultIssuanceConfigurationPage(
              repository: repository(),
              onCancel: () => context.pop(),
              onBack: () => context.pop(),
            ),
          ),
        ),
        GoRoute(
          path: '/more/einvoice/automation',
          name: 'more.einvoice.automation',
          onExit: EInvoiceLeaveGuard.onExit,
          pageBuilder: (context, state) => EInvoiceSettingsSubpage(
            key: state.pageKey,
            name: state.name,
            child: AutomationPolicyPage(
              repository: repository(),
              onCancel: () => context.pop(),
              onBack: () => context.pop(),
            ),
          ),
        ),
      ],
    ),
  ];
}
