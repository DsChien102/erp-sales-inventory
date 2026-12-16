import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../logic/sales_compose_view.dart';
import 'web/sales_confirm_dialog_frame.dart';

/// O-02 — Thoát màn soạn đơn khi còn thay đổi chưa lưu.
enum SalesComposeLeaveAction {
  continueEditing,
  saveAndClose,
  discardAndClose,
}

Future<SalesComposeLeaveAction?> showSalesComposeLeaveSheet(
  BuildContext context,
) {
  if (composeUsesWebLayout(MediaQuery.sizeOf(context))) {
    return showSalesConfirmDialog<SalesComposeLeaveAction>(
      context,
      semanticLabel: 'Đơn có thay đổi chưa lưu',
      builder: (dialogContext) => _SalesComposeLeaveWebDialog(
        onClose: () => Navigator.of(dialogContext).pop(),
        onSelect: (action) => Navigator.of(dialogContext).pop(action),
      ),
    );
  }
  return showVBottomSheet<SalesComposeLeaveAction>(
    context: context,
    semanticLabel: 'Đơn có thay đổi chưa lưu',
    child: const _SalesComposeLeaveSheetBody(),
  );
}

class _SalesComposeLeaveSheetBody extends StatelessWidget {
  const _SalesComposeLeaveSheetBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Padding(
      key: const Key('wgt_sg02_leave_sheet'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8), // t5.css:1653
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 4, 0, 12), // t5.css:1654
            child: Text(
              'Đơn có thay đổi chưa lưu',
              style: VTypography.headingH3.copyWith(
                fontSize: 18, // t5.css:1654
                height: 26 / 18,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border.all(color: colors.borderDefault),
              borderRadius: BorderRadius.circular(VRadius.card), // t5.css:1655
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(VRadius.card),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _NarrowLeaveRow(
                    key: const Key('btn_compose_leave_save'),
                    icon: VIcons.save,
                    title: 'Lưu nháp và đóng',
                    subtitle: 'Lưu thay đổi rồi thoát',
                    tone: _LeaveTone.brand,
                    onTap: () => Navigator.of(context).pop(
                      SalesComposeLeaveAction.saveAndClose,
                    ),
                  ),
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 60, // t5.css:1658
                    color: colors.borderDefault,
                  ),
                  _NarrowLeaveRow(
                    key: const Key('btn_compose_leave_continue'),
                    icon: VIcons.edit,
                    title: 'Tiếp tục soạn đơn',
                    subtitle: 'Giữ nguyên dữ liệu và quay lại đơn',
                    tone: _LeaveTone.normal,
                    onTap: () => Navigator.of(context).pop(
                      SalesComposeLeaveAction.continueEditing,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12), // t5.css:1656
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border.all(color: colors.borderDefault),
              borderRadius: BorderRadius.circular(VRadius.card),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(VRadius.card),
              child: _NarrowLeaveRow(
                key: const Key('btn_compose_leave_discard'),
                icon: VIcons.delete,
                title: 'Bỏ thay đổi và đóng',
                subtitle: 'Không lưu các thay đổi',
                tone: _LeaveTone.danger,
                onTap: () => Navigator.of(context).pop(
                  SalesComposeLeaveAction.discardAndClose,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _LeaveTone { normal, brand, danger }

class _NarrowLeaveRow extends StatelessWidget {
  const _NarrowLeaveRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.onTap,
  });

  final VIcons icon;
  final String title;
  final String subtitle;
  final _LeaveTone tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final iconBg = switch (tone) {
      _LeaveTone.brand => colors.surfaceBrand,
      _LeaveTone.danger => colors.dangerBg,
      _LeaveTone.normal => colors.background,
    };
    final iconColor = switch (tone) {
      _LeaveTone.brand => colors.textBrand,
      _LeaveTone.danger => colors.danger,
      _LeaveTone.normal => colors.textSecondary,
    };
    final titleColor = switch (tone) {
      _LeaveTone.brand => colors.textBrand,
      _LeaveTone.danger => colors.danger,
      _LeaveTone.normal => colors.textPrimary,
    };

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        highlightColor: colors.background, // t5.css:1659
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60), // t5.css:1657
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ), // t5.css:1657
            child: Row(
              children: [
                Container(
                  width: 32, // t5.css:1660
                  height: 32,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(VRadius.r8),
                  ),
                  child: Center(
                    child: VIcon(
                      icon: icon,
                      size: 18, // t5.css:1660
                      color: iconColor,
                    ),
                  ),
                ),
                const SizedBox(width: 12), // t5.css:1657
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 15, // t5.css:1662
                          height: 20 / 15,
                          fontWeight: FontWeight.w600,
                          color: titleColor,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: VTypography.caption.copyWith(
                          height: 16 / 12, // t5.css:1663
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
    );
  }
}

class _SalesComposeLeaveWebDialog extends StatelessWidget {
  const _SalesComposeLeaveWebDialog({
    required this.onClose,
    required this.onSelect,
  });

  final VoidCallback onClose;
  final ValueChanged<SalesComposeLeaveAction> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return SalesConfirmDialogFrame(
      key: const Key('wgt_sg02_leave_sheet'),
      width: 460, // t5.css:674
      title: 'Đơn có thay đổi chưa lưu',
      onClose: onClose,
      closeKey: const Key('btn_compose_leave_close'),
      bodyPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12), // t5.css:683
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _WebLeaveOption(
            key: const Key('btn_compose_leave_save'),
            icon: VIcons.save,
            title: 'Lưu nháp và đóng',
            subtitle: 'Lưu thay đổi rồi thoát',
            tone: _LeaveTone.brand,
            onTap: () => onSelect(SalesComposeLeaveAction.saveAndClose),
          ),
          _WebLeaveOption(
            key: const Key('btn_compose_leave_continue'),
            icon: VIcons.edit,
            title: 'Tiếp tục soạn đơn',
            subtitle: 'Giữ nguyên dữ liệu và quay lại đơn',
            tone: _LeaveTone.normal,
            onTap: () => onSelect(SalesComposeLeaveAction.continueEditing),
          ),
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ), // t5.css:696
            color: colors.borderDefault,
          ),
          _WebLeaveOption(
            key: const Key('btn_compose_leave_discard'),
            icon: VIcons.delete,
            title: 'Bỏ thay đổi và đóng',
            subtitle: 'Không lưu các thay đổi',
            tone: _LeaveTone.danger,
            onTap: () => onSelect(SalesComposeLeaveAction.discardAndClose),
          ),
        ],
      ),
    );
  }
}

class _WebLeaveOption extends StatelessWidget {
  const _WebLeaveOption({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.onTap,
  });

  final VIcons icon;
  final String title;
  final String subtitle;
  final _LeaveTone tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final iconBg = switch (tone) {
      _LeaveTone.brand => colors.surfaceBrand,
      _LeaveTone.danger => colors.dangerBg,
      _LeaveTone.normal => VColors.neutral150, // t5.css:686
    };
    final iconColor = switch (tone) {
      _LeaveTone.brand => colors.textBrand,
      _LeaveTone.danger => colors.danger,
      _LeaveTone.normal => colors.textSecondary,
    };
    final titleColor = tone == _LeaveTone.danger ? colors.danger : colors.textPrimary;
    final hoverColor = tone == _LeaveTone.danger
        ? colors.dangerBg // t5.css:695
        : VColors.neutral50; // t5.css:685

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(VRadius.r8), // t5.css:684
      child: InkWell(
        onTap: onTap,
        hoverColor: hoverColor,
        borderRadius: BorderRadius.circular(VRadius.r8),
        child: Padding(
          padding: const EdgeInsets.all(12), // t5.css:684
          child: Row(
            children: [
              Container(
                width: 36, // t5.css:686
                height: 36,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(VRadius.r8),
                ),
                child: Center(
                  child: VIcon(
                    icon: icon,
                    size: 18, // t5.css:687
                    color: iconColor,
                  ),
                ),
              ),
              const SizedBox(width: 12), // t5.css:684
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: VTypography.bodyDefault.copyWith(
                        height: 22 / 14, // t5.css:689
                        fontWeight: FontWeight.w600,
                        color: titleColor,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: VTypography.bodySmall.copyWith(
                        height: 20 / 13, // t5.css:690
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12), // t5.css:684
              VIcon(
                icon: VIcons.chevronRight,
                size: 18, // t5.css:691
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
