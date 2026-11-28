import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/logic/partner_rules.dart';
import 'package:flutter/material.dart';

import '../../shared/partner_alert_dialog.dart';
import '../../shared/partner_consequence_dialog.dart';
import '../../shared/partner_menu.dart';
import '../partner_delete_blocked_sheet.dart';
import '../partner_delete_primary_contact_blocked_sheet.dart';
import '../partner_transform_primary_contact_blocked_sheet.dart';

/// Menu thả xuống dưới nút "Thao tác ▾" trên web (Q6).
class PartnerActionsMenu extends StatelessWidget {
  const PartnerActionsMenu({
    super.key,
    required this.dto,
    required this.onSelected,
  });

  final PartnerDetailDto dto;
  final ValueChanged<PartnerDetailAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final actions = partnerDetailActionsFor(dto);
    if (actions.isEmpty) return const SizedBox.shrink();

    final isInactive = dto.status == PartnerStatus.inactive;
    final hasDelete = actions.contains(PartnerDetailAction.delete);
    final topActions = <PartnerMenuItem>[
      if (actions.contains(PartnerDetailAction.transform))
        PartnerMenuItem(
          key: const Key('action_transform'),
          label: 'Chuyển thành tổ chức',
          subtitle: 'Chuyển hồ sơ cá nhân hiện tại sang hồ sơ tổ chức.',
          icon: VIcons.apartment,
          onSelected: () => onSelected(PartnerDetailAction.transform),
        ),
      if (actions.contains(PartnerDetailAction.toggleStatus))
        PartnerMenuItem(
          key: const Key('action_toggle_status'),
          label: isInactive ? 'Kích hoạt lại' : 'Ngừng hoạt động',
          subtitle: isInactive
              ? 'Cho phép sử dụng lại trong hệ thống.'
              : 'Tạm ngừng sử dụng trong hệ thống.',
          icon: isInactive ? VIcons.power : VIcons.pause,
          onSelected: () => onSelected(PartnerDetailAction.toggleStatus),
        ),
    ];

    final entries = <Object>[
      ...topActions,
      if (topActions.isNotEmpty && hasDelete) const PartnerMenuDivider(),
      if (hasDelete)
        PartnerMenuItem(
          key: const Key('action_delete'),
          label: 'Xóa hồ sơ',
          subtitle: 'Xóa mềm, không hiển thị trong danh sách.',
          icon: VIcons.delete,
          danger: true,
          onSelected: () => onSelected(PartnerDetailAction.delete),
        ),
    ];

    return PartnerMenu(
      width: 340,
      entries: entries,
      semanticLabel: 'Thao tác hồ sơ',
      anchorBuilder: (context, controller) => VButton(
        label: 'Thao tác',
        variant: VButtonVariant.secondary,
        trailing: controller.isOpen ? VIcons.chevronUp : VIcons.chevronDown,
        onPressed: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

/// Hộp xác nhận ngừng hoạt động web (Q7).
Future<String?> showPartnerDeactivateDialog(
  BuildContext context, {
  String? primaryOf,
}) async {
  final colors = context.vColors;
  final res = await showPartnerConsequenceDialog(
    context: context,
    title: 'Ngừng hoạt động KH & NCC?',
    items: const [
      PartnerConsequence(
        PartnerConsequenceKind.off,
        VIcons.ban,
        'KH & NCC này sẽ không còn được chọn cho giao dịch mới.',
      ),
      PartnerConsequence(
        PartnerConsequenceKind.keep,
        VIcons.check,
        'Hồ sơ và lịch sử vẫn được giữ lại.',
      ),
    ],
    warn: primaryOf != null
        ? Container(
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
                  child: VIcon(icon: VIcons.warning, size: 18, color: colors.warning),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Người này đang là liên hệ chính của “$primaryOf”. '
                    'Sau khi ngừng hoạt động, tổ chức sẽ không còn người liên hệ chính.',
                    style: VTypography.bodySmall.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          )
        : null,
    confirmLabel: 'Ngừng hoạt động',
    tone: PartnerTone.warning,
  );
  if (res == null) return null;
  return res.reason ?? '';
}

/// Hộp cảnh báo kích hoạt lại web (Q8).
Future<bool> showPartnerReactivateDialog(BuildContext context) async {
  final res = await showPartnerAlertDialog<bool>(
    context: context,
    icon: VIcons.power,
    tone: PartnerTone.success,
    title: 'Kích hoạt lại KH & NCC?',
    lines: const ['KH & NCC này sẽ có thể được chọn lại cho giao dịch mới.'],
    actions: (dialogContext) => [
      VButton(
        label: 'Hủy',
        variant: VButtonVariant.secondary,
        onPressed: () => Navigator.of(dialogContext).pop(false),
      ),
      VButton(
        label: 'Kích hoạt lại',
        variant: VButtonVariant.primary,
        onPressed: () => Navigator.of(dialogContext).pop(true),
      ),
    ],
  );
  return res == true;
}

/// Hộp xác nhận xóa hồ sơ web (Q9).
Future<String?> showPartnerSoftDeleteDialog(BuildContext context) async {
  final res = await showPartnerConsequenceDialog(
    context: context,
    title: 'Xóa hồ sơ KH & NCC?',
    items: const [
      PartnerConsequence(
        PartnerConsequenceKind.del,
        VIcons.delete,
        'Hồ sơ sẽ bị xóa khỏi danh sách làm việc và không còn được chọn cho giao dịch mới.',
      ),
      PartnerConsequence(
        PartnerConsequenceKind.keep,
        VIcons.check,
        'Thao tác này không xóa giao dịch hoặc chứng từ đã phát sinh.',
      ),
    ],
    confirmLabel: 'Xóa hồ sơ',
    tone: PartnerTone.danger,
  );
  if (res == null) return null;
  return res.reason ?? '';
}

/// Hộp cảnh báo không thể xóa hồ sơ (có giao dịch) trên web (Q9).
Future<PartnerDeleteBlockedResult> showPartnerDeleteBlockedDialog(
  BuildContext context, {
  required bool showDeactivateAction,
}) async {
  final res = await showPartnerAlertDialog<PartnerDeleteBlockedResult>(
    context: context,
    icon: VIcons.warning,
    tone: PartnerTone.warning,
    title: 'Không thể xóa hồ sơ',
    lines: [
      'KH & NCC đã phát sinh giao dịch hoặc chứng từ liên quan nên không thể xóa.',
      if (showDeactivateAction)
        'Bạn có thể ngừng hoạt động để tránh sử dụng trong giao dịch mới.',
    ],
    actions: (dialogContext) {
      return [
        VButton(
          label: 'Quay lại',
          variant: VButtonVariant.secondary,
          onPressed: () => Navigator.of(dialogContext).pop(PartnerDeleteBlockedResult.dismissed),
        ),
        if (showDeactivateAction)
          VButton(
            label: 'Ngừng hoạt động',
            variant: VButtonVariant.primary,
            tone: VComponentTone.warning,
            onPressed: () =>
                Navigator.of(dialogContext).pop(PartnerDeleteBlockedResult.deactivate),
          ),
      ];
    },
  );
  return res ?? PartnerDeleteBlockedResult.dismissed;
}

/// Hộp cảnh báo không thể xóa hồ sơ vì đang là liên hệ chính trên web (Q10).
Future<PartnerDeletePrimaryContactBlockedAction?> showPartnerDeletePrimaryBlockedDialog(
  BuildContext context, {
  required String organizationName,
}) {
  return showPartnerAlertDialog<PartnerDeletePrimaryContactBlockedAction>(
    context: context,
    icon: VIcons.delete,
    tone: PartnerTone.danger,
    title: 'Không thể xóa hồ sơ',
    lines: [
      'Hồ sơ này đang là người liên hệ chính của “$organizationName”. '
          'Hãy đổi hoặc gỡ người liên hệ chính trước khi xóa hồ sơ.',
    ],
    actions: (dialogContext) => [
      VButton(
        label: 'Đóng',
        variant: VButtonVariant.secondary,
        onPressed: () =>
            Navigator.of(dialogContext).pop(PartnerDeletePrimaryContactBlockedAction.close),
      ),
      VButton(
        label: 'Xem tổ chức',
        variant: VButtonVariant.primary,
        onPressed: () => Navigator.of(dialogContext)
            .pop(PartnerDeletePrimaryContactBlockedAction.viewOrganization),
      ),
    ],
  );
}

/// Hộp cảnh báo không thể chuyển thành tổ chức vì đang là liên hệ chính trên web (Q10).
Future<PartnerTransformPrimaryContactBlockedAction?> showPartnerTransformPrimaryBlockedDialog(
  BuildContext context, {
  required String organizationName,
}) {
  return showPartnerAlertDialog<PartnerTransformPrimaryContactBlockedAction>(
    context: context,
    icon: VIcons.apartment,
    tone: PartnerTone.warning,
    title: 'Không thể chuyển thành tổ chức',
    lines: [
      'Hồ sơ này đang là người liên hệ chính của “$organizationName”. '
          'Hãy đổi người liên hệ chính của tổ chức trước khi thực hiện chuyển đổi.',
    ],
    actions: (dialogContext) => [
      VButton(
        label: 'Đóng',
        variant: VButtonVariant.secondary,
        onPressed: () =>
            Navigator.of(dialogContext).pop(PartnerTransformPrimaryContactBlockedAction.close),
      ),
      VButton(
        label: 'Xem tổ chức',
        variant: VButtonVariant.primary,
        onPressed: () => Navigator.of(dialogContext)
            .pop(PartnerTransformPrimaryContactBlockedAction.viewOrganization),
      ),
    ],
  );
}
