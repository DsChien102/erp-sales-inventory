import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../data/einvoice_configuration_repository.dart';
import '../../../data/models.dart';
import '../../../logic/einvoice_configuration_overview_cubit.dart';
import '../../../logic/einvoice_configuration_overview_state.dart';
import '../../../logic/einvoice_settings_view.dart';
import '../../support/einvoice_configuration_overview_copy.dart';
import '../configuration_query_failure_view.dart';
import 'einvoice_settings_state_frame.dart';

/// Khung hai cột web (≥ 1024) cho toàn bộ khu thiết lập HĐĐT (`overview-web.css:2-46`, Q20).
class EInvoiceSettingsWide extends StatelessWidget {
  const EInvoiceSettingsWide({
    super.key,
    required this.repository,
    required this.section,
    required this.child,
  });

  final EInvoiceConfigurationRepository repository;
  final EInvoiceSettingsSection? section;
  final Widget child;

  void _goTo(BuildContext context, EInvoiceSettingsSection target) {
    context.go('/more/einvoice/${target.name}');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return BlocBuilder<EInvoiceConfigurationOverviewCubit,
        EInvoiceConfigurationOverviewState>(
      builder: (context, overviewState) {
        if (overviewState is EInvoiceConfigurationOverviewInitial ||
            overviewState is EInvoiceConfigurationOverviewLoading) {
          return const EInvoiceSettingsStateFrame(
            child: VLoading(),
          );
        }
        if (overviewState is EInvoiceConfigurationOverviewError) {
          return EInvoiceSettingsStateFrame(
            child: ConfigurationQueryFailureView(
              failure: overviewState.failure,
              onBack: () => context.go('/more/settings'),
              onRetry: () =>
                  context.read<EInvoiceConfigurationOverviewCubit>().load(),
            ),
          );
        }

        final loaded = overviewState as EInvoiceConfigurationOverviewLoaded;
        final activeSection =
            section ?? loaded.completeTarget ?? EInvoiceSettingsSection.connection;
        final connected =
            loaded.connection.status == ProviderConnectionStatus.connected;
        final issuanceWarn =
            connected && (loaded.issuanceIncomplete || loaded.templateMissing);

        return Scaffold(
          backgroundColor: colors.background, // overview-web.css:2
          body: Align(
            alignment: Alignment.topCenter,
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120), // overview-web.css:4
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 20, 32, 40), // overview-web.css:3
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: _WideCrumb(
                          onTap: () => context.go('/more/settings'),
                        ),
                      ),
                      const SizedBox(height: 12), // 20 - 8 (overview-web.css:11)
                      Text(
                        'Hóa đơn điện tử',
                        style: VTypography.headingH2.copyWith(
                          fontSize: 22, // overview-web.css:12
                          height: 32 / 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2), // overview-web.css:13
                      Text(
                        readinessHeadline(loaded.isReady),
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 14, // overview-web.css:13
                          height: 22 / 14,
                          fontWeight: FontWeight.w500,
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 20), // overview-web.css:3
                      Container(
                        key: const Key('wgt_einvoice_settings_card'),
                        clipBehavior: Clip.antiAlias,
                        constraints: const BoxConstraints(minHeight: 520), // overview-web.css:16
                        decoration: BoxDecoration(
                          color: colors.surface,
                          border: Border.all(color: colors.borderStrong),
                          borderRadius: BorderRadius.circular(12), // overview-web.css:16
                        ),
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                width: 320, // overview-web.css:16
                                padding: const EdgeInsets.all(12), // overview-web.css:17
                                decoration: BoxDecoration(
                                  color: colors.surface,
                                  border: Border(
                                    right: BorderSide(
                                      color: colors.borderDefault, // overview-web.css:17
                                    ),
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    _WideNavItem(
                                      key: const Key('einvoice_nav_connection'),
                                      icon: VIcons.key,
                                      title: EInvoiceConfigurationOverviewCopy
                                          .connectionTitle,
                                      subtitle: connectionSubtitle(
                                        loaded.connection.status,
                                      ),
                                      selected: activeSection ==
                                          EInvoiceSettingsSection.connection,
                                      subtitleTone: connectionTone(
                                        loaded.connection.status,
                                      ),
                                      onTap: () => _goTo(
                                        context,
                                        EInvoiceSettingsSection.connection,
                                      ),
                                    ),
                                    const SizedBox(height: 4), // overview-web.css:17
                                    _WideNavItem(
                                      key: const Key('einvoice_nav_issuance'),
                                      icon: VIcons.fileCheck,
                                      title: EInvoiceConfigurationOverviewCopy
                                          .issuanceTitle,
                                      subtitle: issuanceSubtitle(
                                        templateId: loaded.profile.templateId,
                                        templates: loaded.templates,
                                        connection: loaded.connection.status,
                                      ),
                                      selected: activeSection ==
                                          EInvoiceSettingsSection.issuance,
                                      enabled: connected,
                                      subtitleTone: issuanceWarn
                                          ? EInvoiceSubtitleTone.warn
                                          : EInvoiceSubtitleTone.normal,
                                      onTap: () => _goTo(
                                        context,
                                        EInvoiceSettingsSection.issuance,
                                      ),
                                    ),
                                    const SizedBox(height: 4), // overview-web.css:17
                                    _WideNavItem(
                                      key: const Key('einvoice_nav_automation'),
                                      icon: VIcons.tune,
                                      title: EInvoiceConfigurationOverviewCopy
                                          .automationTitle,
                                      subtitle:
                                          automationSubtitle(loaded.policy),
                                      selected: activeSection ==
                                          EInvoiceSettingsSection.automation,
                                      onTap: () => _goTo(
                                        context,
                                        EInvoiceSettingsSection.automation,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.topLeft,
                                  child: ConstrainedBox(
                                    key: const Key('wgt_einvoice_settings_detail'),
                                    // 560 gồm cả đệm 32 + 32 (`.sh-app *` border-box,
                                    // shell.css:11) ⇒ nội dung tối đa 496.
                                    constraints: const BoxConstraints(maxWidth: 560),
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        32,
                                        24,
                                        32,
                                        28,
                                      ), // overview-web.css:25
                                      child: child,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WideCrumb extends StatefulWidget {
  const _WideCrumb({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_WideCrumb> createState() => _WideCrumbState();
}

class _WideCrumbState extends State<_WideCrumb> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final fg = _hovered ? colors.textPrimary : colors.textSecondary;

    return Transform.translate(
      offset: const Offset(-6, 0), // overview-web.css:8
      child: Material(
        color: _hovered ? colors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(8), // overview-web.css:8
        child: InkWell(
          key: const Key('btn_einvoice_crumb'),
          borderRadius: BorderRadius.circular(8),
          onHover: (v) => setState(() => _hovered = v),
          onTap: widget.onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 32), // overview-web.css:8
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6), // overview-web.css:8
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  VIcon(
                    icon: VIcons.chevronLeft,
                    size: 16, // overview-web.css:10
                    color: fg,
                  ),
                  const SizedBox(width: 4), // overview-web.css:8
                  Text(
                    'Thiết lập',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13, // overview-web.css:8
                      height: 20 / 13,
                      fontWeight: FontWeight.w600,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WideNavItem extends StatefulWidget {
  const _WideNavItem({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.enabled = true,
    this.subtitleTone = EInvoiceSubtitleTone.normal,
  });

  final VIcons icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final bool enabled;
  final EInvoiceSubtitleTone subtitleTone;

  @override
  State<_WideNavItem> createState() => _WideNavItemState();
}

class _WideNavItemState extends State<_WideNavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final bg = widget.selected
        ? colors.surfaceBrand
        : (_hovered && widget.enabled ? colors.background : Colors.transparent);
    final borderColor = widget.selected ? colors.borderBrand : Colors.transparent;
    final iconBg = widget.selected ? colors.surface : colors.background;
    final iconFg = widget.selected ? colors.primary : colors.textSecondary;
    final (Color subColor, FontWeight subWeight) = switch (widget.subtitleTone) {
      EInvoiceSubtitleTone.warn => (colors.warning, FontWeight.w600), // overview-web.css:24
      EInvoiceSubtitleTone.danger => (colors.danger, FontWeight.w600), // overview-web.css:83
      EInvoiceSubtitleTone.normal => (colors.textSecondary, FontWeight.w500), // overview-web.css:43
    };

    final row = Material(
      color: bg,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: borderColor),
        borderRadius: BorderRadius.circular(10), // overview-web.css:18
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onHover: widget.enabled ? (v) => setState(() => _hovered = v) : null,
        onTap: widget.enabled ? widget.onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // overview-web.css:18
          child: Row(
            children: [
              Container(
                width: 36, // overview-web.css:40
                height: 36,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10), // overview-web.css:40
                ),
                alignment: Alignment.center,
                child: VIcon(
                  icon: widget.icon,
                  size: 18, // overview-web.css:40
                  color: iconFg,
                ),
              ),
              const SizedBox(width: 12), // overview-web.css:18
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 14, // overview-web.css:42
                        height: 20 / 14,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2), // overview-web.css:41
                    Text(
                      widget.subtitle,
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13, // overview-web.css:43
                        height: 20 / 13,
                        fontWeight: subWeight,
                        color: subColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!widget.enabled) {
      return Opacity(opacity: 0.4, child: row); // overview-web.css:22
    }
    return row;
  }
}
