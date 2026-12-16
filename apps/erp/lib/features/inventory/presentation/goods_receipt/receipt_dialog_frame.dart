import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Khung hộp 960 cho phiếu đã ghi & kết quả web (Q10 — `.t7sd-dialog`, `t7.css:672-686`).
class ReceiptDialogFrame extends StatelessWidget {
  const ReceiptDialogFrame({
    super.key,
    required this.title,
    this.subtitle,
    required this.body,
    required this.footer,
    required this.onClose,
  });

  final Widget title;
  final String? subtitle;
  final List<Widget> body;
  final Widget footer;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: const Key('receipt_dialog_head'),
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 16), // t7.css:674
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(bottom: BorderSide(color: colors.borderDefault)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DefaultTextStyle.merge(
                      style: VTypography.headingH2.copyWith(
                        fontSize: 22,
                        height: 30 / 22, // t7.css:649
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                      child: title,
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 14,
                          height: 20 / 14, // t7.css:650
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12), // t7.css:674
              SizedBox.square(
                dimension: 40,
                child: IconButton(
                  tooltip: 'Đóng',
                  onPressed: onClose,
                  padding: EdgeInsets.zero,
                  icon: VIcon(
                    icon: VIcons.close,
                    size: 20,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        Flexible(
          child: ColoredBox(
            color: colors.background, // t7.css:672
            child: SingleChildScrollView(
              key: const Key('receipt_dialog_body_scroll'),
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 20,
              ), // t7.css:675
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < body.length; i++) ...[
                    if (i > 0) const SizedBox(height: 16), // t7.css:675
                    body[i],
                  ],
                ],
              ),
            ),
          ),
        ),
        Container(
          key: const Key('receipt_dialog_foot'),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 14,
          ), // t7.css:683
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(top: BorderSide(color: colors.borderDefault)),
          ),
          child: footer,
        ),
      ],
    );
  }
}

/// Khối thông báo căn giữa trong hộp (`.t7sd-center`, `t7.css:684-686`).
class ReceiptCenterMessage extends StatelessWidget {
  const ReceiptCenterMessage({
    super.key,
    required this.icon,
    required this.danger,
    this.warn = false,
    required this.title,
    required this.message,
    this.action,
  });

  final VIcons icon;
  final bool danger;
  final bool warn;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 40,
      ), // t7.css:684
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            key: const Key('receipt_center_icon_box'),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: danger
                  ? colors.dangerBg
                  : (warn ? colors.warningBg : colors.surfaceBrand), // t7.css:546, 547, 572
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: VIcon(
              icon: icon,
              size: 20,
              color: danger
                  ? colors.danger
                  : (warn ? colors.warning : colors.primary),
            ),
          ),
          const SizedBox(height: 6), // t7.css:684
          Text(
            title,
            textAlign: TextAlign.center,
            style: VTypography.bodyDefault.copyWith(
              fontSize: 16,
              height: 24 / 16, // t7.css:685
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(bottom: 10), // t7.css:686
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                height: 20 / 14, // t7.css:686
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}
