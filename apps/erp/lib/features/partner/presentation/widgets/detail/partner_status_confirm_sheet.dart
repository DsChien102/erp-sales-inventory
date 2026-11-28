import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum PartnerStatusConfirmKind { deactivate, reactivate }

/// Sheet xác nhận ngừng hoạt động / kích hoạt lại khổ iPhone (Q7, Q8).
/// Trả về `reason` (`''` khi không nhập; `reactivate` luôn `''`), `null` khi huỷ.
Future<String?> showPartnerStatusConfirmSheet(
  BuildContext context, {
  required PartnerStatusConfirmKind kind,
  String? primaryOf,
}) {
  return showVAdaptiveSheet<String>(
    context: context,
    child: PartnerStatusConfirmSheet(kind: kind, primaryOf: primaryOf),
  );
}

class PartnerStatusConfirmSheet extends StatefulWidget {
  const PartnerStatusConfirmSheet({
    super.key,
    required this.kind,
    this.primaryOf,
  });

  final PartnerStatusConfirmKind kind;
  final String? primaryOf;

  @override
  State<PartnerStatusConfirmSheet> createState() =>
      _PartnerStatusConfirmSheetState();
}

class _PartnerStatusConfirmSheetState extends State<PartnerStatusConfirmSheet> {
  static const int _maxReasonLength = 200;
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isDeactivate = widget.kind == PartnerStatusConfirmKind.deactivate;
    final len = _reasonController.text.characters.length;

    return Material(
      key: Key(isDeactivate ? 'wgt_e02_u01_fr05_01' : 'wgt_e02_u01_fr03_01'),
      color: Colors.transparent,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            VSpacing.space4,
            0,
            VSpacing.space4,
            VSpacing.space4,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDeactivate ? colors.warningBg : colors.successBg,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: VIcon(
                      icon: isDeactivate ? VIcons.pause : VIcons.power,
                      size: 20,
                      color: isDeactivate ? colors.warning : colors.success,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      isDeactivate ? 'Ngừng hoạt động KH & NCC?' : 'Kích hoạt lại KH & NCC?',
                      style: VTypography.headingH3.copyWith(
                        fontSize: 18,
                        height: 26 / 18,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: 'Đóng',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: VIcon(
                        icon: VIcons.close,
                        size: 22,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: VSpacing.space4),
              if (isDeactivate) ...[
                _ConsequenceLine(
                  icon: VIcons.ban,
                  color: colors.warning,
                  text: 'KH & NCC này sẽ không còn được chọn cho giao dịch mới.',
                ),
                const SizedBox(height: 10),
                _ConsequenceLine(
                  icon: VIcons.success,
                  color: colors.success,
                  text: 'Hồ sơ và lịch sử vẫn được giữ lại.',
                ),
                if (widget.primaryOf != null) ...[
                  const SizedBox(height: VSpacing.space4),
                  Container(
                    key: const Key('deactivate_primary_contact_warning'),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: colors.warningBg,
                      borderRadius: BorderRadius.circular(VRadius.card),
                      border: Border.all(color: colors.warning.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: VIcon(
                            icon: VIcons.warning,
                            size: 18,
                            color: colors.warning,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Người này đang là liên hệ chính của “${widget.primaryOf}”. '
                            'Sau khi ngừng hoạt động, tổ chức sẽ không còn người liên hệ chính.',
                            style: VTypography.bodySmall.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: VSpacing.space4),
                Text(
                  'Lý do (không bắt buộc)',
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const Key('deactivate_reason_input'),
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
              ] else
                _ConsequenceLine(
                  icon: VIcons.success,
                  color: colors.success,
                  text: 'KH & NCC này sẽ có thể được chọn lại cho giao dịch mới.',
                ),
              const SizedBox(height: VSpacing.space4),
              Row(
                children: [
                  Expanded(
                    child: VButton(
                      key: Key(isDeactivate ? 'deactivate_cancel' : 'reactivate_cancel'),
                      label: 'Hủy',
                      variant: VButtonVariant.secondary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: VSpacing.space3),
                  Expanded(
                    child: VButton(
                      key: Key(isDeactivate ? 'deactivate_confirm' : 'reactivate_confirm'),
                      label: isDeactivate ? 'Ngừng hoạt động' : 'Kích hoạt lại',
                      variant: VButtonVariant.primary,
                      onPressed: () => Navigator.of(context).pop(
                        isDeactivate ? _reasonController.text.trim() : '',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConsequenceLine extends StatelessWidget {
  const _ConsequenceLine({
    required this.icon,
    required this.color,
    required this.text,
  });

  final VIcons icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: VIcon(icon: icon, size: 18, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: VTypography.bodyDefault.copyWith(color: colors.textPrimary),
          ),
        ),
      ],
    );
  }
}
