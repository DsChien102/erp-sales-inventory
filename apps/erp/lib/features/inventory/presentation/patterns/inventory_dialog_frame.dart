import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:flutter/material.dart';

/// Khung hộp thoại web dùng chung (Q7e — `.t7cp-d`, `t7.css:1399-1406, 1427-1431`).
class InventoryDialogFrame extends StatelessWidget {
  const InventoryDialogFrame({
    super.key,
    required this.title,
    this.titleSpan,
    this.leading,
    this.subtitle,
    required this.body,
    required this.footer,
    this.footerStart = false,
    required this.onClose,
    this.width = 560,
    this.bare = false,
    this.showClose = true,
    this.bodyPadding = const EdgeInsets.fromLTRB(24, 10, 24, 20),
  });

  final String title;

  /// Tuỳ chọn rich title (vd nhãn sans + chứng từ mono ở SCR-056); `null` ⇒ vẽ [title].
  final InlineSpan? titleSpan;
  final Widget? leading;
  final String? subtitle;
  final Widget? body;
  final List<Widget> footer;
  final bool footerStart;
  final VoidCallback onClose;
  final double width;
  final bool bare;

  /// `false`: hộp xác nhận không có nút × (vd `program-detail-web.js:61`).
  final bool showClose;
  final EdgeInsetsGeometry bodyPadding;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final maxH = MediaQuery.sizeOf(context).height - 64; // t7.css:1399

    final header = Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 0), // t7.css:1401
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start, // t7.css:1427
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 12), // t7.css:1428
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (titleSpan != null)
                  Text.rich(
                    titleSpan!,
                    style: VTypography.headingH3.copyWith(
                      fontSize: 18, // t7.css:1401
                      height: 1.55,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  )
                else
                  Text(
                    title,
                    style: VTypography.headingH3.copyWith(
                      fontSize: 18, // t7.css:1401
                      height: 1.55,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2), // t7.css:1428
                  Text(
                    subtitle!,
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13, // t7.css:1428 (--sh-fs-sm)
                      height: 1.55,
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (showClose) ...[
            const SizedBox(width: 8),
            SizedBox(
              width: 32,
              height: 32,
              child: IconButton(
                padding: EdgeInsets.zero,
                tooltip: 'Đóng',
                onPressed: onClose,
                icon: VIcon(
                  icon: VIcons.close,
                  size: 20,
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
    );

    final footerBar = Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14), // t7.css:1400
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        mainAxisAlignment: footerStart
            ? MainAxisAlignment.start
            : MainAxisAlignment.end, // t7.css:1400, 1427
        children: [
          for (var i = 0; i < footer.length; i++) ...[
            if (i > 0) const SizedBox(width: 8), // t7.css:1400
            footer[i],
          ],
        ],
      ),
    );

    final content = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: maxH > 120 ? maxH : 120,
      ),
      child: SizedBox(
        width: bare ? double.infinity : width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            if (body != null)
              Flexible(
                child: SingleChildScrollView(
                  padding: bodyPadding, // t7.css:1402
                  child: body,
                ),
              )
            else
              const SizedBox(height: 18),
            footerBar,
          ],
        ),
      ),
    );

    if (bare) {
      return ColoredBox(
        color: colors.surface,
        child: content,
      );
    }

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16), // t7.css:1399
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: kInventoryDialogShadow,
        ),
        child: content,
      ),
    );
  }
}
