import 'package:c45_design_system/design_system.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../logic/automation_policy_state.dart';
import '../../support/automation_policy_copy.dart';
import 'settings_info_group.dart';

/// Thân HD-05 iPhone — PA1 "Nhóm iOS" (`t8.css:370-379, 397-398`, Q18).
class AutomationPolicyNarrow extends StatelessWidget {
  const AutomationPolicyNarrow({
    super.key,
    required this.state,
    required this.onAutoIssueChanged,
    required this.onAutoSendChanged,
    required this.onCompleteTap,
  });

  final AutomationPolicyLoaded state;
  final ValueChanged<bool> onAutoIssueChanged;
  final ValueChanged<bool> onAutoSendChanged;
  final VoidCallback onCompleteTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final locked = state.issueLocked;

    return ListView(
      padding: const EdgeInsets.all(16), // t8.css:282
      children: [
        const SettingsSectionLabel(AutomationPolicyCopy.sectionTitle),
        Container(
          key: const Key('wgt_e01_u03_fr02_01'),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.borderDefault),
            borderRadius: BorderRadius.circular(12), // t8.css:372
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _AutomationRuleRow(
                icon: VIcons.fileCheck,
                title: AutomationPolicyCopy.autoIssueLabel,
                supporting: AutomationPolicyCopy.autoIssueSupporting,
                switchKey: const Key('switch_auto_issue'),
                value: state.autoIssueEnabled,
                enabled: !state.isSubmitting && !locked,
                onChanged: onAutoIssueChanged,
                lockNote: locked
                    ? _LockNote(onCompleteTap: onCompleteTap)
                    : null,
              ),
              Divider(
                height: 1,
                thickness: 1,
                indent: 60, // t8.css:374
                color: colors.borderDefault,
              ),
              _AutomationRuleRow(
                icon: VIcons.mail,
                title: AutomationPolicyCopy.autoSendLabel,
                supporting: AutomationPolicyCopy.autoSendSupporting,
                switchKey: const Key('switch_auto_send'),
                value: state.autoSendEnabled,
                enabled: !state.isSubmitting,
                onChanged: onAutoSendChanged,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AutomationRuleRow extends StatelessWidget {
  const _AutomationRuleRow({
    required this.icon,
    required this.title,
    required this.supporting,
    required this.switchKey,
    required this.value,
    required this.enabled,
    required this.onChanged,
    this.lockNote,
  });

  final VIcons icon;
  final String title;
  final String supporting;
  final Key switchKey;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final Widget? lockNote;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), // t8.css:373
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32, // t8.css:375
            height: 32,
            decoration: BoxDecoration(
              color: colors.surfaceBrand,
              borderRadius: BorderRadius.circular(8), // t8.css:375
            ),
            alignment: Alignment.center,
            child: VIcon(
              icon: icon,
              size: 18, // t8.css:375
              color: colors.primary,
            ),
          ),
          const SizedBox(width: 12), // t8.css:373
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 32), // t8.css:377
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 15, // t8.css:378
                            height: 20 / 15,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12), // t8.css:377
                      VSwitch(
                        key: switchKey,
                        value: value,
                        onChanged: enabled ? onChanged : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4), // t8.css:379
                Text(
                  supporting,
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13, // t8.css:379
                    height: 20 / 13,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
                ?lockNote,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LockNote extends StatefulWidget {
  const _LockNote({required this.onCompleteTap});

  final VoidCallback onCompleteTap;

  @override
  State<_LockNote> createState() => _LockNoteState();
}

class _LockNoteState extends State<_LockNote> {
  late final TapGestureRecognizer _recognizer;

  @override
  void initState() {
    super.initState();
    _recognizer = TapGestureRecognizer()..onTap = widget.onCompleteTap;
  }

  @override
  void dispose() {
    _recognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Padding(
      // `.t8au .t8au-txt p` (t8.css:404) đè `.t8au-lock` (t8.css:422): lề 4, chữ phụ w500,
      // icon theo màu chữ (proto-automation__not-ready-390).
      padding: const EdgeInsets.only(top: 4), // t8.css:404
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: VIcon(
              icon: VIcons.warning,
              size: 13, // t8.css:422
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(width: 6), // t8.css:397
          Expanded(
            child: Text.rich(
              TextSpan(
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13, // t8.css:404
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
                      onTap: widget.onCompleteTap,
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
