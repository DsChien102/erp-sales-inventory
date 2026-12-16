import 'dart:math' as math;

import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Khung sheet chọn iPhone dùng chung PR-05 / PR-06 (T4-F4 Q14, Q19, Q22).
class PriceRulePickSheetFrame extends StatelessWidget {
  const PriceRulePickSheetFrame({
    super.key,
    required this.title,
    this.subtitle,
    required this.searchHint,
    required this.search,
    required this.onSearch,
    required this.onClear,
    required this.body,
    this.safeBottom = 0,
  });

  final String title;
  final String? subtitle;
  final String searchHint;
  final TextEditingController search;
  final ValueChanged<String> onSearch;
  final VoidCallback onClear;
  final Widget body;

  /// Đệm an toàn đáy (home indicator) đọc ở context form trước khi mở sheet.
  /// `showVBottomSheet` bọc thân trong `SafeArea` nên tự cộng đệm này **ngoài**
  /// thân, còn `MediaQuery` trong thân đã bị gỡ padding ⇒ phải truyền vào.
  final double safeBottom;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final mq = MediaQuery.of(context);
    final screenH = mq.size.height;

    return LayoutBuilder(
      builder: (context, constraints) {
        final fallbackMax = 0.95 * screenH - 20 - mq.viewInsets.bottom - mq.viewPadding.bottom;
        final effectiveMax = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : math.max(0.0, fallbackMax);
        final targetHeight = math.min(
          // t4.css:946 — cả sheet 88 %: trừ tay nắm 4 + đệm 16 và đệm an toàn
          // đáy SafeArea của showVBottomSheet cộng ngoài thân.
          0.88 * screenH - 20 - safeBottom,
          effectiveMax,
        );

        return SizedBox(
          height: math.max(0.0, targetHeight),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 8, 4), // t4.css:947
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              title,
                              style: VTypography.bodyDefault.copyWith(
                                fontSize: 17, // t4.css:948
                                height: 24 / 17, // t4.css:948
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle!,
                              style: VTypography.caption.copyWith(
                                height: 16 / 12, // t4.css:967
                                color: colors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: 'Đóng',
                      child: SizedBox(
                        width: 44, // t4.css:949
                        height: 44, // t4.css:949
                        child: IconButton(
                          key: const Key('btn_price_rule_pick_close'),
                          padding: EdgeInsets.zero,
                          tooltip: 'Đóng',
                          onPressed: () => Navigator.of(context).pop(null),
                          icon: VIcon(
                            icon: VIcons.close,
                            size: 22, // t4.css:949
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  4,
                  16,
                  12,
                ), // t4.css:950
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: colors.borderDefault),
                  ),
                ),
                child: SizedBox(
                  height: 44, // t4.css:951
                  child: VSearchBar(
                    key: const Key('input_price_rule_pick_search'),
                    controller: search,
                    hintText: searchHint,
                    autofocus: true,
                    onChanged: onSearch,
                    onClear: onClear,
                  ),
                ),
              ),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}

/// Khung xương 5 hàng cho sheet chọn iPhone (T4-F4 Q17, Q22).
class PriceRulePickSheetSkeleton extends StatelessWidget {
  const PriceRulePickSheetSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return VSkeletonScope(
      child: ListView.separated(
        key: const Key('price_rule_pick_skeleton'),
        // t4.css:952 đệm 34 — SafeArea của showVBottomSheet đã đệm đáy.
        padding: EdgeInsets.zero,
        itemCount: 5,
        separatorBuilder: (_, _) => Divider(indent: 68, height: 1, color: colors.borderDefault),
        itemBuilder: (_, _) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64), // t4.css:955
          child: const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ), // t4.css:955
            child: Row(
              children: [
                VSkeleton.circle(size: 40),
                SizedBox(width: 12), // t4.css:955
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      VSkeleton(width: 180, height: 14, borderRadius: 4),
                      SizedBox(height: 6),
                      VSkeleton(width: 110, height: 12, borderRadius: 4),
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
