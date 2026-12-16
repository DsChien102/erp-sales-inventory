import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models.dart';
import '../../../logic/default_issuance_configuration_copy.dart';
import '../../../logic/default_issuance_configuration_cubit.dart';
import '../../../logic/default_issuance_configuration_state.dart';
import '../../../logic/einvoice_configuration_display.dart';
import '../../../logic/einvoice_configuration_overview_cubit.dart';
import '../../../logic/einvoice_settings_view.dart';
import '../../routing/einvoice_leave_guard.dart';
import '../../support/einvoice_datetime_copy.dart';
import '../../support/einvoice_settings_toast.dart';
import '../configuration_query_failure_view.dart';
import '../settings/einvoice_confirm.dart';

/// Nội dung cột phải HD-04 bản web (`overview-web.js:75-91`, `overview-web.css:57-72`, Q22).
class DefaultIssuancePane extends StatefulWidget {
  const DefaultIssuancePane({super.key});

  @override
  State<DefaultIssuancePane> createState() => _DefaultIssuancePaneState();
}

class _DefaultIssuancePaneState extends State<DefaultIssuancePane> {
  bool _guardRegistered = false;

  Future<bool> _confirmLeave() async {
    final state = context.read<DefaultIssuanceConfigurationCubit>().state;
    if (state is! DefaultIssuanceConfigurationLoaded || !state.isDirty) {
      return true;
    }
    return showEInvoiceLeaveConfirm(context);
  }

  void _syncGuard(bool isDirty) {
    if (isDirty && !_guardRegistered) {
      EInvoiceLeaveGuard.register(_confirmLeave);
      _guardRegistered = true;
    } else if (!isDirty && _guardRegistered) {
      EInvoiceLeaveGuard.unregister(_confirmLeave);
      _guardRegistered = false;
    }
  }

  @override
  void dispose() {
    if (_guardRegistered) {
      EInvoiceLeaveGuard.unregister(_confirmLeave);
    }
    super.dispose();
  }

  Future<void> _save() async {
    final cubit = context.read<DefaultIssuanceConfigurationCubit>();
    final overview = context.read<EInvoiceConfigurationOverviewCubit?>();
    final result = await cubit.save();
    if (!mounted) return;

    switch (result) {
      case DefaultIssuanceSaveResult.saved:
        overview?.refresh();
        showEInvoiceSettingsToast(
          context,
          message: DefaultIssuanceConfigurationCopy.saveSuccessMessage,
          type: VToastType.success,
        );
      case DefaultIssuanceSaveResult.incompatible:
        showEInvoiceSettingsToast(
          context,
          message: DefaultIssuanceConfigurationCopy.incompatibleMessage,
          type: VToastType.danger,
        );
      case DefaultIssuanceSaveResult.notConnected:
        overview?.refresh();
        showEInvoiceSettingsToast(
          context,
          message: DefaultIssuanceConfigurationCopy.notConnectedMessage,
          type: VToastType.danger,
        );
      case DefaultIssuanceSaveResult.failed:
        showEInvoiceSettingsToast(
          context,
          message: DefaultIssuanceConfigurationCopy.saveErrorMessage,
          type: VToastType.danger,
        );
      case DefaultIssuanceSaveResult.validationFailed:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DefaultIssuanceConfigurationCubit,
        DefaultIssuanceConfigurationState>(
      listener: (context, state) {
        _syncGuard(state is DefaultIssuanceConfigurationLoaded && state.isDirty);
      },
      builder: (context, state) {
        final isDirty =
            state is DefaultIssuanceConfigurationLoaded && state.isDirty;
        _syncGuard(isDirty);

        return switch (state) {
          DefaultIssuanceConfigurationInitial() ||
          DefaultIssuanceConfigurationLoading() =>
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: VLoading()),
            ),
          DefaultIssuanceConfigurationError(:final failure) =>
            ConfigurationQueryFailureView(
              failure: failure,
              onRetry: () =>
                  context.read<DefaultIssuanceConfigurationCubit>().load(),
            ),
          DefaultIssuanceConfigurationLoaded() => _buildLoaded(context, state),
        };
      },
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    DefaultIssuanceConfigurationLoaded state,
  ) {
    final colors = context.vColors;
    final cubit = context.read<DefaultIssuanceConfigurationCubit>();

    final actions = Container(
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
          VButton(
            key: const Key('btn_issuance_cancel'),
            label: DefaultIssuanceConfigurationCopy.cancelLabel,
            variant: VButtonVariant.secondary,
            size: VButtonSize.medium,
            onPressed: state.isSubmitting || !state.isDirty
                ? null
                : cubit.revert,
          ),
          const SizedBox(width: 12), // overview-web.css:37
          VButton(
            key: const Key('default_issuance_save'),
            label: DefaultIssuanceConfigurationCopy.saveLabel,
            variant: VButtonVariant.primary,
            size: VButtonSize.medium,
            isLoading: state.isSubmitting,
            onPressed: state.isSubmitting || !state.canSave ? null : _save,
          ),
        ],
      ),
    );

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          DefaultIssuanceConfigurationCopy.pageTitle,
          style: VTypography.headingH3.copyWith(
            fontSize: 18, // overview-web.css:26
            height: 26 / 18,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 8), // margin-bottom 16 - margin-top 8 (overview-web.css:26,35)
        Text(
          DefaultIssuanceConfigurationCopy.introText,
          style: VTypography.bodyDefault.copyWith(
            fontSize: 14, // overview-web.css:35
            height: 22 / 14,
            fontWeight: FontWeight.w500,
            color: colors.textSecondary,
          ),
        ),
      ],
    );

    if (state.templates.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          header,
          const SizedBox(height: 16), // overview-web.css:36
          const VBanner(
            status: VBannerStatus.warning,
            title: DefaultIssuanceConfigurationCopy.noTemplatesTitle,
            description: DefaultIssuanceConfigurationCopy.noTemplatesDescription,
          ),
          actions,
        ],
      );
    }

    final hasError = state.templateError != null;
    final list = Semantics(
      label: DefaultIssuanceConfigurationCopy.templateLabel,
      child: Column(
        key: const Key('wgt_e01_u02_fr04_01'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < state.templates.length; i++) ...[
            if (i > 0) const SizedBox(height: 8), // overview-web.css:62
            _TemplateRadioRow(
              key: Key('template_option_${state.templates[i].templateId}'),
              template: state.templates[i],
              selected: state.templates[i].templateId == state.selectedTemplateId,
              invalid: hasError,
              enabled: !state.isSubmitting,
              onTap: () => cubit.selectTemplate(state.templates[i].templateId),
            ),
          ],
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        header,
        const SizedBox(height: 20), // overview-web.css:57
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14, // overview-web.css:58
                    height: 20 / 14,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                  children: [
                    const TextSpan(
                      text: DefaultIssuanceConfigurationCopy.templateLabel,
                    ),
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: colors.danger), // overview-web.css:59
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12), // overview-web.css:57
            if (hasError)
              Text(
                state.templateError!,
                style: VTypography.caption.copyWith(
                  fontSize: 12, // overview-web.css:61
                  height: 18 / 12,
                  fontWeight: FontWeight.w600,
                  color: colors.danger,
                ),
              )
            else if (state.lastSyncedAt case final syncedAt?)
              Text(
                EInvoiceDateTimeCopy.syncedAt(syncedAt),
                style: VTypography.caption.copyWith(
                  fontSize: 12, // overview-web.css:60
                  height: 18 / 12,
                  fontWeight: FontWeight.w500,
                  color: colors.textSecondary,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8), // overview-web.css:62
        if (state.isSubmitting)
          IgnorePointer(child: Opacity(opacity: 0.4, child: list)) // overview-web.css:64
        else
          list,
        actions,
      ],
    );
  }
}

class _TemplateRadioRow extends StatefulWidget {
  const _TemplateRadioRow({
    super.key,
    required this.template,
    required this.selected,
    required this.invalid,
    required this.enabled,
    required this.onTap,
  });

  final ProviderTemplateDto template;
  final bool selected;
  final bool invalid;
  final bool enabled;
  final VoidCallback onTap;

  @override
  State<_TemplateRadioRow> createState() => _TemplateRadioRowState();
}

class _TemplateRadioRowState extends State<_TemplateRadioRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final borderColor = widget.invalid
        ? colors.danger // overview-web.css:63
        : widget.selected
            ? colors.primary // overview-web.css:67
            : colors.borderStrong; // overview-web.css:65
    final bgColor = widget.selected
        ? colors.surfaceBrand // overview-web.css:67
        : (_hovered ? colors.background : colors.surface); // overview-web.css:66

    return Semantics(
      checked: widget.selected,
      inMutuallyExclusiveGroup: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(10), // overview-web.css:65
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onHover: widget.enabled ? (v) => setState(() => _hovered = v) : null,
            onTap: widget.enabled ? widget.onTap : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44), // overview-web.css:65
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), // overview-web.css:65
                child: Row(
                  children: [
                    Container(
                      width: 18, // overview-web.css:68
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.surface,
                        border: Border.all(
                          color: widget.selected
                              ? colors.primary
                              : colors.borderInput,
                          width: widget.selected ? 5 : 1.5, // overview-web.css:68-69
                        ),
                      ),
                    ),
                    const SizedBox(width: 12), // overview-web.css:65
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            templateSymbol(widget.template),
                            style: VTypography.bodyDefault.copyWith(
                              fontSize: 14, // overview-web.css:71
                              height: 20 / 14,
                              fontWeight: FontWeight.w600,
                              fontFamily: VTypography.bodySmallMono.fontFamily,
                              color: colors.textPrimary,
                            ),
                          ),
                          Text(
                            '${widget.template.name} · ${EInvoiceConfigurationDisplay.authorityWithTaxCode}',
                            style: VTypography.bodySmall.copyWith(
                              fontSize: 13, // overview-web.css:72
                              height: 20 / 13,
                              fontWeight: FontWeight.w500,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
