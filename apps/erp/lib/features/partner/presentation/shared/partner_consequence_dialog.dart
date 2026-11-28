import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'partner_alert_dialog.dart';
import 'partner_dialog.dart';

enum PartnerConsequenceKind { off, keep, del }

class PartnerConsequence {
  const PartnerConsequence(this.kind, this.icon, this.text);

  final PartnerConsequenceKind kind;
  final VIcons icon;
  final String text;
}

class PartnerConsequenceResult {
  const PartnerConsequenceResult({this.reason});

  final String? reason;
}

/// Hộp xác nhận web liệt kê hệ quả 460 có "+ Thêm lý do (không bắt buộc)" (Q7, Q9).
Future<PartnerConsequenceResult?> showPartnerConsequenceDialog({
  required BuildContext context,
  required String title,
  required List<PartnerConsequence> items,
  Widget? warn,
  required String confirmLabel,
  required PartnerTone tone,
  bool reason = true,
  String cancelLabel = 'Hủy',
}) {
  return showPartnerDialog<PartnerConsequenceResult>(
    context: context,
    maxWidth: 460,
    builder: (dialogContext) => _PartnerConsequenceDialogBody(
      title: title,
      items: items,
      warn: warn,
      confirmLabel: confirmLabel,
      tone: tone,
      reason: reason,
      cancelLabel: cancelLabel,
    ),
  );
}

class _PartnerConsequenceDialogBody extends StatefulWidget {
  const _PartnerConsequenceDialogBody({
    required this.title,
    required this.items,
    required this.warn,
    required this.confirmLabel,
    required this.tone,
    required this.reason,
    required this.cancelLabel,
  });

  final String title;
  final List<PartnerConsequence> items;
  final Widget? warn;
  final String confirmLabel;
  final PartnerTone tone;
  final bool reason;
  final String cancelLabel;

  @override
  State<_PartnerConsequenceDialogBody> createState() =>
      _PartnerConsequenceDialogBodyState();
}

class _PartnerConsequenceDialogBodyState extends State<_PartnerConsequenceDialogBody> {
  static const int _maxReasonLength = 200;
  bool _reasonOpen = false;
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final len = _reasonController.text.characters.length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: VTypography.headingH3.copyWith(
                    fontSize: 18,
                    height: 26 / 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const PartnerDialogCloseButton(),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < widget.items.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _ConsequenceRow(item: widget.items[i]),
                ],
                if (widget.warn != null) ...[
                  const SizedBox(height: 16),
                  widget.warn!,
                ],
                if (widget.reason) ...[
                  const SizedBox(height: 16),
                  if (!_reasonOpen)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: InkWell(
                        onTap: () => setState(() => _reasonOpen = true),
                        borderRadius: BorderRadius.circular(VRadius.r6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              VIcon(icon: VIcons.add, size: 16, color: colors.textBrand),
                              const SizedBox(width: 6),
                              Text(
                                'Thêm lý do (không bắt buộc)',
                                style: VTypography.bodySmall.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colors.textBrand,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Lý do (không bắt buộc)',
                          style: VTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _reasonController,
                          minLines: 3,
                          maxLines: 3,
                          maxLength: _maxReasonLength,
                          maxLengthEnforcement: MaxLengthEnforcement.enforced,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Nhập lý do (nếu có)',
                            counterText: '',
                            contentPadding: const EdgeInsets.all(12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(VRadius.input),
                              borderSide: BorderSide(color: colors.borderDefault),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(VRadius.input),
                              borderSide: BorderSide(color: colors.borderDefault),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(VRadius.input),
                              borderSide: BorderSide(color: colors.primary, width: 1.5),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            '$len/$_maxReasonLength',
                            style: VTypography.caption.copyWith(color: colors.textSecondary),
                          ),
                        ),
                      ],
                    ),
                ],
              ],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: colors.borderDefault)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: VSpacing.space6,
              vertical: VSpacing.space3,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                VButton(
                  label: widget.cancelLabel,
                  variant: VButtonVariant.secondary,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: VSpacing.space2),
                _buildConfirmButton(colors),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmButton(VColorScheme colors) {
    final trimmed = _reasonController.text.trim();
    void onConfirm() => Navigator.of(context).pop(
          PartnerConsequenceResult(reason: trimmed.isEmpty ? null : trimmed),
        );

    return switch (widget.tone) {
      PartnerTone.success => VButton(
          label: widget.confirmLabel,
          variant: VButtonVariant.primary,
          onPressed: onConfirm,
        ),
      PartnerTone.warning => VButton(
          label: widget.confirmLabel,
          variant: VButtonVariant.primary,
          tone: VComponentTone.warning,
          onPressed: onConfirm,
        ),
      PartnerTone.danger => VButton(
          label: widget.confirmLabel,
          variant: VButtonVariant.primary,
          tone: VComponentTone.danger,
          onPressed: onConfirm,
        ),
    };
  }
}

class _ConsequenceRow extends StatelessWidget {
  const _ConsequenceRow({required this.item});

  final PartnerConsequence item;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final iconColor = switch (item.kind) {
      PartnerConsequenceKind.off => colors.warning,
      PartnerConsequenceKind.keep => colors.success,
      PartnerConsequenceKind.del => colors.danger,
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: VIcon(icon: item.icon, size: 16, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            item.text,
            style: VTypography.bodyDefault.copyWith(color: colors.textPrimary),
          ),
        ),
      ],
    );
  }
}
