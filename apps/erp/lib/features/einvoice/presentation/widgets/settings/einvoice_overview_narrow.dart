import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/einvoice_configuration_overview_state.dart';
import '../../../logic/einvoice_settings_view.dart';
import '../../support/einvoice_configuration_overview_copy.dart';

/// HD-01 iPhone — PA1 "Nhóm iOS" (`t8.css:322-342, 408-409`, Q16).
class EInvoiceOverviewNarrow extends StatelessWidget {
  const EInvoiceOverviewNarrow({
    super.key,
    required this.state,
    this.onConnectionTap,
    this.onIssuanceTap,
    this.onAutomationTap,
  });

  final EInvoiceConfigurationOverviewLoaded state;
  final VoidCallback? onConnectionTap;
  final VoidCallback? onIssuanceTap;
  final VoidCallback? onAutomationTap;

  VoidCallback? get _completeTap => switch (state.completeTarget) {
    null => null,
    EInvoiceSettingsSection.connection => onConnectionTap,
    EInvoiceSettingsSection.issuance => onIssuanceTap,
    EInvoiceSettingsSection.automation => onAutomationTap,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final connected = state.connection.status == ProviderConnectionStatus.connected;
    final missing = state.templateMissing;
    final issuanceWarn = connected && (state.issuanceIncomplete || missing);

    return ListView(
      padding: const EdgeInsets.all(16), // t8.css:282
      children: [
        _ReadinessSummaryCard(
          key: Key(
            state.isReady ? 'wgt_e01_u04_fr09_02' : 'wgt_e01_u04_fr09_01',
          ),
          isReady: state.isReady,
          blockerCount: state.blockerCount,
          onTap: _completeTap,
        ),
        const SizedBox(height: 20), // t8.css:297
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.borderDefault),
            borderRadius: BorderRadius.circular(12), // t8.css:307
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _OverviewNavRow(
                key: const Key('einvoice_nav_connection'),
                icon: VIcons.key,
                title: EInvoiceConfigurationOverviewCopy.connectionTitle,
                subtitle: connectionSubtitle(state.connection.status),
                warnIcon: !connected,
                subtitleTone: connectionTone(state.connection.status),
                onTap: onConnectionTap,
              ),
              Divider(
                height: 1,
                thickness: 1,
                indent: 60, // t8.css:309
                color: colors.borderDefault,
              ),
              _OverviewNavRow(
                key: const Key('einvoice_nav_issuance'),
                icon: VIcons.fileCheck,
                title: EInvoiceConfigurationOverviewCopy.issuanceTitle,
                subtitle: issuanceSubtitle(
                  templateId: state.profile.templateId,
                  templates: state.templates,
                  connection: state.connection.status,
                ),
                enabled: connected,
                warnIcon: issuanceWarn,
                subtitleTone: missing ? EInvoiceSubtitleTone.warn : EInvoiceSubtitleTone.normal,
                onTap: onIssuanceTap,
              ),
              Divider(
                height: 1,
                thickness: 1,
                indent: 60, // t8.css:309
                color: colors.borderDefault,
              ),
              _OverviewNavRow(
                key: const Key('einvoice_nav_automation'),
                icon: VIcons.tune,
                title: EInvoiceConfigurationOverviewCopy.automationTitle,
                subtitle: automationSubtitle(state.policy),
                onTap: onAutomationTap,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReadinessSummaryCard extends StatelessWidget {
  const _ReadinessSummaryCard({
    super.key,
    required this.isReady,
    required this.blockerCount,
    this.onTap,
  });

  final bool isReady;
  final int blockerCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final borderColor = isReady ? colors.primary : colors.warning;
    final bgColor = isReady ? colors.successBg : colors.warningBg;
    final iconColor = isReady ? colors.primary : colors.warning;

    final content = Padding(
      padding: isReady
          ? const EdgeInsets.fromLTRB(14, 12, 14, 12) // t8.css:300
          : const EdgeInsets.fromLTRB(14, 12, 8, 12), // t8.css:298
      // Ô icon canh đỉnh, chevron canh giữa dọc khối (proto-overview__not-ready-390).
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: 28, // t8.css:301
                height: 28,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(8), // t8.css:301
                ),
                alignment: Alignment.center,
                child: VIcon(
                  icon: isReady ? VIcons.success : VIcons.warning,
                  size: 16, // t8.css:301
                  color: iconColor,
                ),
              ),
            ),
            const SizedBox(width: 12), // t8.css:298
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isReady
                        ? EInvoiceConfigurationOverviewCopy.readyTitle
                        : EInvoiceConfigurationOverviewCopy.notReadyTitle,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 15, // t8.css:304
                      height: 20 / 15,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2), // t8.css:303
                  Text(
                    isReady
                        ? EInvoiceConfigurationOverviewCopy.readyDescription
                        : notReadyDescription(blockerCount),
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13, // t8.css:305
                      height: 18 / 13,
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                    ),
                  ),
                  if (!isReady) ...[
                    const SizedBox(height: 6), // gap 2 + margin-top 4 (t8.css:306)
                    Text(
                      EInvoiceConfigurationOverviewCopy.completeActionLabel,
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13, // t8.css:306
                        height: 18 / 13,
                        fontWeight: FontWeight.w600,
                        color: colors.textBrand,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!isReady) ...[
              const SizedBox(width: 12), // t8.css:298
              Center(
                child: VIcon(
                  icon: VIcons.chevronRight,
                  size: 18, // t8.css:317
                  color: colors.textMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    final decoration = BoxDecoration(
      color: bgColor,
      border: Border.all(color: borderColor),
      borderRadius: BorderRadius.circular(12), // t8.css:298
    );

    if (isReady) {
      return Container(
        decoration: decoration,
        child: content,
      );
    }

    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('btn_einvoice_complete'),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

class _OverviewNavRow extends StatelessWidget {
  const _OverviewNavRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.enabled = true,
    this.warnIcon = false,
    this.subtitleTone = EInvoiceSubtitleTone.normal,
    this.onTap,
  });

  final VIcons icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final bool warnIcon;
  final EInvoiceSubtitleTone subtitleTone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final iconBg = warnIcon ? colors.warningBg : colors.surfaceBrand;
    final iconFg = warnIcon ? colors.warning : colors.primary;
    final (Color subColor, FontWeight subWeight) = switch (subtitleTone) {
      EInvoiceSubtitleTone.warn => (colors.warning, FontWeight.w600), // t8.css:383
      EInvoiceSubtitleTone.danger => (colors.danger, FontWeight.w600), // t8.css:384
      EInvoiceSubtitleTone.normal => (colors.textSecondary, FontWeight.w500), // t8.css:316
    };

    Widget dimIfDisabled(Widget child) =>
        enabled ? child : Opacity(opacity: 0.4, child: child); // t8.css:311

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64), // t8.css:308
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12), // t8.css:308
            child: Row(
              children: [
                dimIfDisabled(
                  Container(
                    width: 32, // t8.css:312
                    height: 32,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(8), // t8.css:312
                    ),
                    alignment: Alignment.center,
                    child: VIcon(
                      icon: icon,
                      size: 18, // t8.css:312
                      color: iconFg,
                    ),
                  ),
                ),
                const SizedBox(width: 12), // t8.css:308
                Expanded(
                  child: dimIfDisabled(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 15, // t8.css:315
                            height: 20 / 15,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2), // t8.css:314
                        Text(
                          subtitle,
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13, // t8.css:316
                            height: 18 / 13,
                            fontWeight: subWeight,
                            color: subColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12), // t8.css:308
                dimIfDisabled(
                  VIcon(
                    icon: VIcons.chevronRight,
                    size: 18, // t8.css:317
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
