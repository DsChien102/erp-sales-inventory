import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:flutter/material.dart';

/// Khung hộp 560 dùng chung `.t7pa.t7pa--560` (Q18, `t7.css:736, 773-784`).
class PolicyDialogFrame extends StatelessWidget {
  const PolicyDialogFrame({
    super.key,
    required this.title,
    this.subtitle,
    required this.body,
    required this.footer,
    required this.onClose,
  });

  final String title;
  final String? subtitle;
  final List<Widget> body;
  final Widget footer;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          key: const Key('policy_dialog_header_pad'),
          padding: const EdgeInsets.fromLTRB(24, 18, 16, 12), // t7.css:775
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: VTypography.headingH3.copyWith(
                        fontSize: 18, // t7.css:776
                        height: 26 / 18,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2), // t7.css:777
                      Text(
                        subtitle!,
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13, // t7.css:777
                          height: 20 / 13,
                          fontWeight: FontWeight.w400,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12), // t7.css:775
              IconButton(
                constraints: const BoxConstraints.tightFor(width: 40, height: 40),
                padding: EdgeInsets.zero,
                tooltip: 'Đóng',
                icon: VIcon(
                  icon: VIcons.close,
                  size: 20,
                  color: c.textSecondary,
                ),
                onPressed: onClose,
              ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16), // t7.css:778
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < body.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12), // t7.css:778
                  body[i],
                ],
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14), // t7.css:783
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.borderDefault)),
          ),
          child: footer,
        ),
      ],
    );
  }
}

/// Mở hộp 560 trên navigator gốc (`showDialog`, nền chắn α 0.48, bóng e4 — Q18).
Future<T?> showPolicyDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showDialog<T>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierColor: VColors.neutral900.withValues(alpha: 0.48),
    builder: (dialogCtx) {
      final c = dialogCtx.vColors;
      final maxHeight = MediaQuery.sizeOf(dialogCtx).height * 0.85; // t7.css:773
      return Dialog(
        insetPadding: const EdgeInsets.all(24),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 560, // t7.css:736
            maxHeight: maxHeight,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16), // t7.css:773
              boxShadow: kInventoryDialogShadow,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Material(
                color: c.surface,
                child: builder(dialogCtx),
              ),
            ),
          ),
        ),
      );
    },
  );
}
