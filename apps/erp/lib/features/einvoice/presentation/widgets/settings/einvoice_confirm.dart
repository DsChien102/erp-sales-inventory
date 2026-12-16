import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/einvoice_settings_view.dart';
import '../../../logic/order_einvoice_view.dart';
import '../web/einvoice_dialog_frame.dart';

/// Hộp xác nhận dùng chung cho HD-03 ("Ngắt kết nối MISA?") và "Bỏ thay đổi?" (Q13).
///
/// - Hẹp (< 1024): sheet đáy cảnh báo giữa (`t8.css:377-381, 425`), nút xác nhận trên.
/// - Rộng (≥ 1024): hộp thoại 440 (`overview-web.css:50-55`), không gạch đầu, nút huỷ trái.
Future<bool> showEInvoiceConfirm(
  BuildContext context, {
  required VIcons icon,
  required bool warn,
  required String title,
  required String text,
  required String confirmLabel,
  required String cancelLabel,
  Key? contentKey,
  Key? confirmKey,
  Key? cancelKey,
}) async {
  final wide = einvoiceUsesWebLayout(MediaQuery.sizeOf(context));
  final result = wide
      ? await showEInvoiceDialog<bool>(
          context,
          maxWidth: 440, // overview-web.css:50
          builder: (dialogContext) => _WideConfirmDialog(
            key: contentKey,
            title: title,
            text: text,
            confirmLabel: confirmLabel,
            cancelLabel: cancelLabel,
            confirmKey: confirmKey,
            cancelKey: cancelKey,
          ),
        )
      : await showVBottomSheet<bool>(
          context: context,
          title: null,
          semanticLabel: title,
          child: _NarrowConfirmSheet(
            key: contentKey,
            icon: icon,
            warn: warn,
            title: title,
            text: text,
            confirmLabel: confirmLabel,
            cancelLabel: cancelLabel,
            confirmKey: confirmKey,
            cancelKey: cancelKey,
          ),
        );
  return result == true;
}

/// HD-03: Xác nhận ngắt kết nối MISA.
Future<bool> showDisconnectProviderConfirm(
  BuildContext context,
  ProviderConnectionStatus status,
) =>
    showEInvoiceConfirm(
      context,
      icon: VIcons.power,
      warn: false,
      title: 'Ngắt kết nối MISA?',
      text:
          'Sau khi ngắt kết nối, không thể phát hành hóa đơn điện tử mới. Hóa đơn và lịch sử đã phát sinh vẫn được giữ nguyên.',
      confirmLabel: 'Ngắt kết nối',
      cancelLabel: keepConnectionLabel(status),
      contentKey: const Key('wgt_e01_u01_fr08_01'),
      confirmKey: const Key('btn_disconnect_confirm'),
      cancelKey: const Key('btn_disconnect_keep'),
    );

/// Hộp "Bỏ thay đổi?" khi rời màn / đổi mục lúc còn thay đổi chưa lưu.
Future<bool> showEInvoiceLeaveConfirm(BuildContext context) =>
    showEInvoiceConfirm(
      context,
      icon: VIcons.warning,
      warn: true,
      title: 'Bỏ thay đổi?',
      text:
          'Thay đổi vừa chọn chưa được lưu. Bỏ thay đổi sẽ giữ nguyên thiết lập đang dùng.',
      confirmLabel: 'Bỏ thay đổi',
      cancelLabel: 'Tiếp tục sửa',
      contentKey: const Key('wgt_einvoice_leave'),
      confirmKey: const Key('btn_leave_discard'),
      cancelKey: const Key('btn_leave_keep'),
    );

class _NarrowConfirmSheet extends StatelessWidget {
  const _NarrowConfirmSheet({
    super.key,
    required this.icon,
    required this.warn,
    required this.title,
    required this.text,
    required this.confirmLabel,
    required this.cancelLabel,
    this.confirmKey,
    this.cancelKey,
  });

  final VIcons icon;
  final bool warn;
  final String title;
  final String text;
  final String confirmLabel;
  final String cancelLabel;
  final Key? confirmKey;
  final Key? cancelKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final badgeBg = warn ? colors.warningBg : colors.dangerBg;
    final badgeFg = warn ? colors.warning : colors.danger;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16), // t8.css:352
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56, // t8.css:353
            height: 56,
            margin: const EdgeInsets.only(bottom: 14), // t8.css:353
            decoration: BoxDecoration(
              color: badgeBg,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: VIcon(
              icon: icon,
              size: 26, // t8.css:353
              color: badgeFg,
            ),
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: VTypography.headingH2.copyWith(
              fontSize: 20, // t8.css:354
              height: 28 / 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 6), // t8.css:355
          Text(
            text,
            textAlign: TextAlign.center,
            style: VTypography.bodyDefault.copyWith(
              fontSize: 14, // t8.css:355
              height: 22 / 14,
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 24), // t8.css:355
          SizedBox(
            width: double.infinity,
            child: VButton(
              key: confirmKey,
              label: confirmLabel,
              variant: VButtonVariant.primary,
              tone: VComponentTone.danger,
              size: VButtonSize.medium,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ),
          const SizedBox(height: 8), // t8.css:356
          SizedBox(
            width: double.infinity,
            child: VButton(
              key: cancelKey,
              label: cancelLabel,
              variant: VButtonVariant.secondary,
              size: VButtonSize.medium,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ),
        ],
      ),
    );
  }
}

class _WideConfirmDialog extends StatelessWidget {
  const _WideConfirmDialog({
    super.key,
    required this.title,
    required this.text,
    required this.confirmLabel,
    required this.cancelLabel,
    this.confirmKey,
    this.cancelKey,
  });

  final String title;
  final String text;
  final String confirmLabel;
  final String cancelLabel;
  final Key? confirmKey;
  final Key? cancelKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(VRadius.sheet),
          boxShadow: VShadows.e4, // t8.css:189 --c45-v2-elevation-e4
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(VRadius.sheet),
          child: Material(
            color: colors.surface,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 60), // overview-web.css:53
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 12, 0), // overview-web.css:53
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: VTypography.headingH3.copyWith(
                              fontSize: 18, // overview-web.css:51
                              height: 26 / 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12), // overview-web.css:53
                        Tooltip(
                          message: 'Đóng',
                          child: SizedBox.square(
                            dimension: 40,
                            child: IconButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              padding: EdgeInsets.zero,
                              icon: VIcon(
                                icon: VIcons.close,
                                size: 20, // overview-web.css:52
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 0), // overview-web.css:54
                  child: Text(
                    text,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 14, // overview-web.css:54
                      height: 22 / 14,
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24), // overview-web.css:55
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 12, // overview-web.css:55
                    runSpacing: 8,
                    children: [
                      VButton(
                        key: cancelKey,
                        label: cancelLabel,
                        variant: VButtonVariant.secondary,
                        size: VButtonSize.medium,
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                      VButton(
                        key: confirmKey,
                        label: confirmLabel,
                        variant: VButtonVariant.primary,
                        tone: VComponentTone.danger,
                        size: VButtonSize.medium,
                        onPressed: () => Navigator.of(context).pop(true),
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
