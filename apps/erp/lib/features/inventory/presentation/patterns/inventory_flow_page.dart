import 'dart:math' as math;

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/widgets/flow/content_width_cap.dart';
import 'package:flutter/material.dart';

/// Khung trang toàn màn cho các luồng nhiều bước trên web (Q18 — `.t7hw-page.t7rn`, `t7.css:528, 1175-1213`).
///
/// Dùng chung cho F5 (Lập phiếu nhận), F6, F8–F11.
class InventoryFlowPage extends StatelessWidget {
  const InventoryFlowPage({
    super.key,
    required this.crumb,
    required this.onCrumb,
    required this.title,
    this.titleTrailing,
    this.subtitle,
    this.headTrailing,
    this.headTrailingTop = false,
    this.width,
    this.scrollBody = true,
    required this.body,
    this.footer,
  });

  final String crumb;
  final VoidCallback onCrumb;
  final String title;
  final Widget? titleTrailing;
  final String? subtitle;
  final Widget? headTrailing;

  /// `true` khi phần phải là `.t7-badge` (`t7.css:121` `align-self: flex-start`):
  /// căn đỉnh thay vì đáy của `.t7rn-head` (`align-items: flex-end`).
  final bool headTrailingTop;

  /// `720`, `960`, hoặc `null` (giãn hết vùng nội dung).
  final double? width;

  /// `true` → vùng nội dung cuộn dọc; `false` → [body] nhận chiều cao hữu hạn còn lại.
  final bool scrollBody;

  final Widget body;
  final Widget? footer;

  static const _bodyPadding = EdgeInsets.symmetric(
    horizontal: 32,
    vertical: 24,
  ); // t7.css:1176

  /// Trang có [width] (form 720): nút ở thanh dưới thẳng hai mép form, không
  /// theo bề ngang rộng hơn của khung ngoài.
  Widget _alignFooter(BuildContext context, Widget footer) {
    final formWidth = width;
    if (formWidth == null) return footer;
    final column = formWidth + _bodyPadding.horizontal;
    return ContentWidthCap(
      maxWidth: math.min(column, ContentWidthCap.of(context) ?? column),
      child: footer,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    final head = Row(
      crossAxisAlignment: headTrailingTop
          ? CrossAxisAlignment.start // t7.css:121
          : CrossAxisAlignment.end, // t7.css:1179
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                link: true,
                child: InkWell(
                  onTap: onCrumb,
                  mouseCursor: SystemMouseCursors.click,
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Transform.translate(
                      offset: const Offset(-4, 0), // t7.css:1181
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              crumb,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: VTypography.bodySmall.copyWith(
                                fontSize: 13,
                                height: 18 / 13, // t7.css:1181
                                fontWeight: FontWeight.w600,
                                color: colors.textBrand,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2), // t7.css:1180
              if (titleTrailing == null)
                Text(
                  title,
                  style: VTypography.headingH2.copyWith(
                    fontSize: 22,
                    height: 32 / 22, // t7.css:1180
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: VTypography.headingH2.copyWith(
                          fontSize: 22,
                          height: 32 / 22, // t7.css:1180
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12), // t7.css:1475
                    titleTrailing!,
                  ],
                ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 2), // t7.css:1377
                Text(
                  subtitle!,
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 18 / 13, // t7.css:1377
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (headTrailing != null) ...[
          const SizedBox(width: 24), // t7.css:1179
          headTrailing!,
        ],
      ],
    );

    Widget buildInner(Widget bodyWidget) {
      final col = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: scrollBody ? MainAxisSize.min : MainAxisSize.max,
        children: [
          head,
          const SizedBox(height: 16), // t7.css:1176
          if (scrollBody) bodyWidget else Expanded(child: bodyWidget),
        ],
      );
      if (width != null) {
        return Center(
          child: SizedBox(width: width, child: col),
        );
      }
      return col;
    }

    return Material(
      color: colors.background, // t7.css:528
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: scrollBody
                ? SingleChildScrollView(
                    child: CappedContent(
                      child: Padding(
                        padding: _bodyPadding,
                        child: buildInner(body),
                      ),
                    ),
                  )
                : CappedContent(
                    shrinkHeight: false,
                    child: Padding(
                      padding: _bodyPadding,
                      child: buildInner(body),
                    ),
                  ),
          ),
          if (footer != null) _alignFooter(context, footer!),
        ],
      ),
    );
  }
}

/// Thanh các bước ở góc phải đầu trang web (Q18 — `.t7rn-steps`, `t7.css:1183-1190`).
class InventoryFlowSteps extends StatelessWidget {
  const InventoryFlowSteps({
    super.key,
    required this.labels,
    required this.current,
  });

  final List<String> labels;
  final int current;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4), // t7.css:1183
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0)
              Container(
                width: 24, // t7.css:1190
                height: 1,
                margin: const EdgeInsets.symmetric(horizontal: 8), // t7.css:1183
                color: colors.borderStrong,
              ),
            _WebStepItem(
              index: i,
              label: labels[i],
              isDone: i < current,
              isCurrent: i == current,
            ),
          ],
        ],
      ),
    );
  }
}

class _WebStepItem extends StatelessWidget {
  const _WebStepItem({
    required this.index,
    required this.label,
    required this.isDone,
    required this.isCurrent,
  });

  final int index;
  final String label;
  final bool isDone;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    final Color bg;
    final Color border;
    if (isDone) {
      bg = colors.surfaceBrand; // t7.css:1189
      border = colors.borderBrand;
    } else if (isCurrent) {
      bg = colors.primary; // t7.css:1188
      border = colors.primary;
    } else {
      bg = colors.surface;
      border = colors.borderStrong; // t7.css:1185
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 22, // t7.css:1185
          height: 22,
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: border),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: isDone
              ? VIcon(
                  icon: VIcons.check,
                  size: 14, // t7.css:1186
                  color: colors.primary,
                )
              : Text(
                  '${index + 1}',
                  style: VTypography.caption.copyWith(
                    fontSize: 12,
                    height: 16 / 12, // t7.css:1185
                    fontWeight: FontWeight.w700,
                    color: isCurrent ? colors.surface : colors.textSecondary,
                  ),
                ),
        ),
        const SizedBox(width: 6), // t7.css:1184
        Text(
          label,
          softWrap: false,
          style: VTypography.bodySmall.copyWith(
            fontSize: 13,
            height: 18 / 13, // t7.css:1184
            fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400, // t7.css:1187
            color: isCurrent ? colors.textPrimary : colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Chân dính đáy của trang luồng web (Q18 — `.t7rn-foot`, `t7.css:1208-1209, 1322, 1426`).
class InventoryFlowFooter extends StatelessWidget {
  const InventoryFlowFooter({
    super.key,
    this.leading,
    this.reason = '',
    this.warning,
    this.banner,
    required this.actions,
  });

  final Widget? leading;
  final String reason;
  final String? warning;
  final Widget? banner;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final hasWarning = warning != null && warning!.isNotEmpty;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface, // t7.css:1208
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      // Nền kéo hết bề ngang, nút thẳng cột với nội dung phía trên.
      child: CappedContent(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 32,
            vertical: 12,
          ), // t7.css:1208
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (banner != null) ...[
                banner!,
                const SizedBox(height: 8), // t7.css:1500 (.t7rb-ferr)
              ],
              Row(
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8), // t7.css:1209
                      child: hasWarning
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                VIcon(
                                  icon: VIcons.warning,
                                  size: 18, // t7.css:1322
                                  color: colors.warning,
                                ),
                                const SizedBox(width: 6), // t7.css:1322
                                Flexible(
                                  child: Text(
                                    warning!,
                                    textAlign: TextAlign.right,
                                    style: VTypography.bodySmall.copyWith(
                                      fontSize: 13,
                                      height: 18 / 13, // t7.css:1209, 1322
                                      fontWeight: FontWeight.w600, // t7.css:1322
                                      color: colors.warning,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Text(
                              reason,
                              textAlign: TextAlign.right,
                              style: VTypography.bodySmall.copyWith(
                                fontSize: 13,
                                height: 18 / 13, // t7.css:1209
                                fontWeight: FontWeight.w400,
                                color: colors.textSecondary,
                              ),
                            ),
                    ),
                  ),
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8), // t7.css:1208
                    actions[i],
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
