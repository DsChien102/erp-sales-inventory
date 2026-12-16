import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../logic/automation_policy_cubit.dart';
import '../../../logic/automation_policy_state.dart';
import '../../../logic/einvoice_configuration_overview_cubit.dart';
import '../../routing/einvoice_leave_guard.dart';
import '../../support/automation_policy_copy.dart';
import '../../support/einvoice_settings_toast.dart';
import '../configuration_query_failure_view.dart';
import '../settings/einvoice_confirm.dart';

/// Nội dung cột phải HD-05 bản web (`overview-web.js:99-110`, `overview-web.css:74-80, 84`, Q23).
class AutomationPolicyPane extends StatefulWidget {
  const AutomationPolicyPane({super.key});

  @override
  State<AutomationPolicyPane> createState() => _AutomationPolicyPaneState();
}

class _AutomationPolicyPaneState extends State<AutomationPolicyPane> {
  bool _guardRegistered = false;

  Future<bool> _confirmLeave() async {
    final state = context.read<AutomationPolicyCubit>().state;
    if (state is! AutomationPolicyLoaded || !state.isDirty) {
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
    final cubit = context.read<AutomationPolicyCubit>();
    final overview = context.read<EInvoiceConfigurationOverviewCubit?>();
    final result = await cubit.save();
    if (!mounted) return;

    switch (result) {
      case AutomationPolicySaveResult.saved:
        overview?.refresh();
        showEInvoiceSettingsToast(
          context,
          message: AutomationPolicyCopy.saveSuccessMessage,
          type: VToastType.success,
        );
      case AutomationPolicySaveResult.notReady:
        overview?.refresh();
        showEInvoiceSettingsToast(
          context,
          message: AutomationPolicyCopy.notReadyMessage,
          type: VToastType.danger,
        );
      case AutomationPolicySaveResult.stateChanged:
        showEInvoiceSettingsToast(
          context,
          message: AutomationPolicyCopy.stateChangedMessage,
          type: VToastType.warning,
          actionLabel: AutomationPolicyCopy.reloadLabel,
          onAction: cubit.load,
        );
      case AutomationPolicySaveResult.failed:
        showEInvoiceSettingsToast(
          context,
          message: AutomationPolicyCopy.saveErrorMessage,
          type: VToastType.danger,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AutomationPolicyCubit, AutomationPolicyState>(
      listener: (context, state) {
        _syncGuard(state is AutomationPolicyLoaded && state.isDirty);
      },
      builder: (context, state) {
        final isDirty = state is AutomationPolicyLoaded && state.isDirty;
        _syncGuard(isDirty);

        return switch (state) {
          AutomationPolicyInitial() ||
          AutomationPolicyLoading() =>
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: VLoading()),
            ),
          AutomationPolicyError(:final failure) => ConfigurationQueryFailureView(
              failure: failure,
              onRetry: () => context.read<AutomationPolicyCubit>().load(),
            ),
          AutomationPolicyLoaded() => _buildLoaded(context, state),
        };
      },
    );
  }

  Widget _buildLoaded(BuildContext context, AutomationPolicyLoaded state) {
    final colors = context.vColors;
    final cubit = context.read<AutomationPolicyCubit>();
    final locked = state.issueLocked;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16), // overview-web.css:26
          child: Text(
            AutomationPolicyCopy.pageTitle,
            style: VTypography.headingH3.copyWith(
              fontSize: 18, // overview-web.css:26
              height: 26 / 18,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
              color: colors.textPrimary,
            ),
          ),
        ),
        Container(
          key: const Key('wgt_e01_u03_fr02_01'),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.borderDefault),
            borderRadius: BorderRadius.circular(10), // overview-web.css:74
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _WideAutomationRow(
                icon: VIcons.fileText, // overview-web.js:101
                title: AutomationPolicyCopy.autoIssueLabel,
                description: AutomationPolicyCopy.autoIssueSupporting,
                switchKey: const Key('switch_auto_issue'),
                value: state.autoIssueEnabled,
                enabled: !state.isSubmitting && !locked,
                onChanged: cubit.setAutoIssueEnabled,
                lockNote: locked
                    ? _WideLockNote(
                        onCompleteTap: () => context.go(
                          '/more/einvoice/${state.completeSection.name}',
                        ),
                      )
                    : null,
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: colors.borderDefault, // overview-web.css:76
              ),
              _WideAutomationRow(
                icon: VIcons.mail,
                title: AutomationPolicyCopy.autoSendLabel,
                description: AutomationPolicyCopy.autoSendSupporting,
                switchKey: const Key('switch_auto_send'),
                value: state.autoSendEnabled,
                enabled: !state.isSubmitting,
                onChanged: cubit.setAutoSendEnabled,
              ),
            ],
          ),
        ),
        Container(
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
                key: const Key('btn_automation_cancel'),
                label: AutomationPolicyCopy.cancelLabel,
                variant: VButtonVariant.secondary,
                size: VButtonSize.medium,
                onPressed: state.isSubmitting || !state.isDirty
                    ? null
                    : cubit.revert,
              ),
              const SizedBox(width: 12), // overview-web.css:37
              VButton(
                key: const Key('automation_policy_save'),
                label: AutomationPolicyCopy.saveLabel,
                variant: VButtonVariant.primary,
                size: VButtonSize.medium,
                isLoading: state.isSubmitting,
                onPressed: state.isSubmitting || !state.isDirty ? null : _save,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WideAutomationRow extends StatelessWidget {
  const _WideAutomationRow({
    required this.icon,
    required this.title,
    required this.description,
    required this.switchKey,
    required this.value,
    required this.enabled,
    required this.onChanged,
    this.lockNote,
  });

  final VIcons icon;
  final String title;
  final String description;
  final Key switchKey;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final Widget? lockNote;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Padding(
      padding: const EdgeInsets.all(16), // overview-web.css:75
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36, // overview-web.css:77
            height: 36,
            decoration: BoxDecoration(
              color: colors.background, // overview-web.css:77
              borderRadius: BorderRadius.circular(10), // overview-web.css:77
            ),
            alignment: Alignment.center,
            child: VIcon(
              icon: icon,
              size: 18, // overview-web.css:77
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(width: 14), // overview-web.css:75
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14, // overview-web.css:79
                    height: 20 / 14,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2), // overview-web.css:78
                Text(
                  description,
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13, // overview-web.css:80
                    height: 20 / 13,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
                ?lockNote,
              ],
            ),
          ),
          const SizedBox(width: 14), // overview-web.css:75
          VSwitch(
            key: switchKey,
            value: value,
            onChanged: enabled ? onChanged : null,
          ),
        ],
      ),
    );
  }
}

class _WideLockNote extends StatelessWidget {
  const _WideLockNote({required this.onCompleteTap});

  final VoidCallback onCompleteTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Padding(
      padding: const EdgeInsets.only(top: 8), // overview-web.css:84
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: VIcon(
              icon: VIcons.warning,
              size: 13, // overview-web.css:84
              color: colors.warning,
            ),
          ),
          const SizedBox(width: 6), // overview-web.css:84
          Expanded(
            child: Text.rich(
              TextSpan(
                style: VTypography.bodySmall.copyWith(
                  // `.t8a-t span` (overview-web.css:80) đè chữ của `.t8a-lock`: chữ phụ w500;
                  // icon giữ màu cảnh báo của `.t8a-lock` (proto-automation__not-ready-1280).
                  fontSize: 13, // overview-web.css:80
                  height: 20 / 13,
                  fontWeight: FontWeight.w500,
                  color: colors.textSecondary,
                ),
                children: [
                  const TextSpan(text: '${AutomationPolicyCopy.notReadyNote} '),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: GestureDetector(
                      key: const Key('btn_automation_complete'),
                      onTap: onCompleteTap,
                      child: Text(
                        AutomationPolicyCopy.completeLink,
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 20 / 13,
                          fontWeight: FontWeight.w700, // t8.css:398
                          color: colors.primary,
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
    );
  }
}
