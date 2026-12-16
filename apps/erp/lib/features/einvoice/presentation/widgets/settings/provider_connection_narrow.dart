import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../logic/provider_connection_copy.dart';
import '../../../logic/provider_connection_state.dart';
import '../../support/einvoice_datetime_copy.dart';
import '../settings_info_row.dart';
import 'settings_info_group.dart';

/// Thân HD-02 iPhone — form kết nối / kết nối lại (`t8.css:341-349`, Q19).
class ProviderConnectionFormNarrow extends StatelessWidget {
  const ProviderConnectionFormNarrow({
    super.key,
    required this.state,
    required this.accountController,
    required this.passwordController,
  });

  final ProviderConnectionLoaded state;
  final TextEditingController accountController;
  final TextEditingController passwordController;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final taxCode = state.screen.legalProfile.taxCode;
    final currentAccount = state.screen.connection.maskedAccount;

    return ListView(
      padding: const EdgeInsets.all(16), // t8.css:282
      children: [
        const SettingsSectionLabel(ProviderConnectionCopy.sectionTitle),
        KeyedSubtree(
          key: const Key('wgt_e01_u01_fr03_01'),
          child: SettingsInfoGroup(
            children: [
              const SettingsInfoRow(
                label: ProviderConnectionCopy.providerLabel,
                value: ProviderConnectionCopy.providerValue,
                labelSize: 14, // t8.css:347
                minHeight: 48, // t8.css:345
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              SettingsInfoRow(
                label: ProviderConnectionCopy.taxCodeLabel,
                value: taxCode,
                labelSize: 14, // t8.css:347
                minHeight: 48, // t8.css:345
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              if (state.reconnectMode && currentAccount != null)
                SettingsInfoRow(
                  label: ProviderConnectionCopy.currentAccountLabel,
                  value: currentAccount,
                  labelSize: 14, // t8.css:347
                  minHeight: 48, // t8.css:345
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
            ],
          ),
        ),
        const _ConnectionNote(ProviderConnectionCopy.taxCodeCaption),
        const SizedBox(height: 20), // t8.css:344
        Container(
          padding: const EdgeInsets.all(16), // t8.css:344
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.borderDefault),
            borderRadius: BorderRadius.circular(12), // t8.css:343
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                      controller: accountController,
                      hintText: ProviderConnectionCopy.accountHint,
                      enabled: !state.isSubmitting,
                    ),
                    if (state.accountError != null)
                      VFieldError(state.accountError!),
                  ],
                ),
              ),
              const SizedBox(height: 16), // t8.css:344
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
                      controller: passwordController,
                      hintText: ProviderConnectionCopy.passwordHint,
                      minLength: 1,
                      enabled: !state.isSubmitting,
                    ),
                    if (state.passwordError != null)
                      VFieldError(state.passwordError!),
                  ],
                ),
              ),
            ],
          ),
        ),
        const _ConnectionNote(
          ProviderConnectionCopy.passwordCaption,
          icon: VIcons.lock,
        ),
      ],
    );
  }
}

/// Thân HD-02 iPhone — thông tin đã kết nối / chờ / lỗi (`t8.css:341-349`, Q19).
class ProviderConnectionInfoNarrow extends StatelessWidget {
  const ProviderConnectionInfoNarrow({
    super.key,
    required this.state,
    required this.kind,
  });

  final ProviderConnectionLoaded state;
  final ProviderConnectionInfoKind kind;

  Color _statusColor(BuildContext context) {
    final colors = context.vColors;
    return switch (kind) {
      ProviderConnectionInfoKind.connected => colors.primary,
      ProviderConnectionInfoKind.pending => colors.info,
      ProviderConnectionInfoKind.error => colors.danger,
    };
  }

  @override
  Widget build(BuildContext context) {
    final connection = state.screen.connection;
    final lastChecked = connection.lastCheckedAt;
    final statusColor = _statusColor(context);

    return ListView(
      padding: const EdgeInsets.all(16), // t8.css:282
      children: [
        const SettingsSectionLabel(ProviderConnectionCopy.sectionTitle),
        KeyedSubtree(
          key: Key(
            kind == ProviderConnectionInfoKind.connected
                ? 'wgt_e01_u01_fr02_01'
                : 'wgt_e01_u01_fr02_${kind.name}',
          ),
          child: SettingsInfoGroup(
            children: [
              SettingsInfoRow(
                label: ProviderConnectionCopy.statusLabel,
                value: ProviderConnectionCopy.statusValue(connection.status),
                valueColor: statusColor,
                labelSize: 14, // t8.css:347
                minHeight: 48, // t8.css:345
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                trailing: kind == ProviderConnectionInfoKind.pending
                    ? VLoading(
                        size: 14,
                        strokeWidth: 2,
                        color: statusColor,
                      )
                    : null,
              ),
              const SettingsInfoRow(
                label: ProviderConnectionCopy.providerLabel,
                value: ProviderConnectionCopy.providerValue,
                labelSize: 14, // t8.css:347
                minHeight: 48, // t8.css:345
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              if (connection.maskedAccount case final account?)
                SettingsInfoRow(
                  label: ProviderConnectionCopy.accountInfoLabel,
                  value: account,
                  labelSize: 14, // t8.css:347
                  minHeight: 48, // t8.css:345
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              SettingsInfoRow(
                label: ProviderConnectionCopy.taxCodeShortLabel,
                value: state.screen.legalProfile.taxCode,
                labelSize: 14, // t8.css:347
                minHeight: 48, // t8.css:345
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ],
          ),
        ),
        if (lastChecked != null)
          _ConnectionNote(EInvoiceDateTimeCopy.updatedAt(lastChecked)),
        if (kind == ProviderConnectionInfoKind.pending) ...[
          const SizedBox(height: 16), // t8.css:277
          const VBanner(
            status: VBannerStatus.info,
            title: ProviderConnectionCopy.pendingBannerTitle,
            description: ProviderConnectionCopy.pendingBannerDescription,
          ),
        ],
        if (kind == ProviderConnectionInfoKind.error) ...[
          const SizedBox(height: 16), // t8.css:277
          const VBanner(
            status: VBannerStatus.error,
            title: ProviderConnectionCopy.errorBannerTitle,
            description: ProviderConnectionCopy.errorBannerDescription,
          ),
        ],
      ],
    );
  }
}

class _ConnectionNote extends StatelessWidget {
  const _ConnectionNote(this.text, {this.icon});

  final String text;
  final VIcons? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0), // t8.css:348
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 2), // t8.css:349
              child: VIcon(
                icon: icon!,
                size: 13, // t8.css:349
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(width: 6), // t8.css:348
          ],
          Expanded(
            child: Text(
              text,
              style: VTypography.caption.copyWith(
                fontSize: 12, // t8.css:348
                height: 18 / 12,
                fontWeight: FontWeight.w500,
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
