import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_history_view.dart';
import 'package:flutter/material.dart';

import 'price_rule_history_shared.dart';

/// D-05 & D-07 SG-06 — Sheet chi tiết Activity (T4-F6 Q11).
class PriceRuleActivityDetailSheet extends StatelessWidget {
  const PriceRuleActivityDetailSheet({
    super.key,
    required this.activity,
    this.onViewRuleDetail,
  });

  final CustomerPriceRuleActivityDto activity;
  final VoidCallback? onViewRuleDetail;

  static Future<void> show({
    required BuildContext context,
    required CustomerPriceRuleActivityDto activity,
    VoidCallback? onViewRuleDetail,
  }) {
    return showVBottomSheet(
      context: context,
      title: 'Chi tiết hoạt động',
      semanticLabel: 'Chi tiết hoạt động giá riêng',
      child: PriceRuleActivityDetailSheet(
        activity: activity,
        onViewRuleDetail: onViewRuleDetail,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final oldValue = activity.oldValue;
    final newValue = activity.newValue;

    final oldPrice = priceRuleActivityOldPrice(activity);
    final newPrice = priceRuleActivityNewPrice(activity);
    final hasPeriod = priceRuleActivityHasPeriod(activity);
    final showCompare = hasPeriod || newPrice != null;

    final oldFrom = _beforeDateText(oldValue, 'effective_from');
    final newFrom = PriceRuleHistoryShared.formatDateStr(
      newValue['effective_from'] as String?,
    );
    final oldTo = _beforeDateText(oldValue, 'effective_to');
    final newTo = PriceRuleHistoryShared.formatDateStr(
      newValue['effective_to'] as String?,
    );
    final oldToRaw = oldValue?['effective_to'] as String?;
    final newToRaw = newValue['effective_to'] as String?;

    return Material(
      color: Colors.transparent,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            VSpacing.space4,
            VSpacing.space2,
            VSpacing.space4,
            VSpacing.space4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (activity.sensitiveValuesHidden) ...[
                const VBanner(
                  tone: VComponentTone.info,
                  title: 'Quyền hạn chế',
                  description: 'Bạn không có quyền xem một số dữ liệu nhạy cảm.',
                ),
                const VGap.md(),
              ],

              // Header Card
              VCard(
                padding: const EdgeInsets.all(VSpacing.space4),
                child: Row(
                  children: [
                    VIconBox(
                      icon: PriceRuleHistoryShared.activityIcon(
                        activity.activityType,
                      ),
                      size: 44,
                      iconSize: 22,
                      tone: PriceRuleHistoryShared.activityTone(
                        activity.activityType,
                      ),
                      isCircular: true,
                    ),
                    const VGap.horizontalMd(),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          VText(
                            PriceRuleHistoryShared.activityLabelDetail(
                              activity.activityType,
                            ),
                            variant: VTextVariant.bodyDefault,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const VGap.xs(),
                          VText(
                            '${PriceRuleHistoryShared.formatDateTime(activity.createdAt)} · ${activity.actor.displayName}',
                            variant: VTextVariant.caption,
                            color: colors.textSecondary,
                          ),
                          VText(
                            'Nguồn: ${PriceRuleHistoryShared.sourceLabel(activity.sourceType)}',
                            variant: VTextVariant.caption,
                            color: colors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const VGap.md(),

              // Card 1: So sánh trước / sau (chỉ hiện khi có giá mới hoặc ngày hiệu lực)
              if (showCompare) ...[
                VCard(
                  padding: const EdgeInsets.all(VSpacing.space4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const VText(
                        'So sánh trước / sau',
                        variant: VTextVariant.bodyDefault,
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const VGap.sm(),
                      Divider(height: 1, color: colors.borderDefault),
                      const VGap.sm(),
                      _DiffHeaderRow(),
                      const VGap.xs(),
                      _DiffRow(
                        label: 'Giá riêng',
                        before: oldPrice != null
                            ? PriceRuleHistoryShared.formatMoney(oldPrice)
                            : '—',
                        after: newPrice != null
                            ? PriceRuleHistoryShared.formatMoney(newPrice)
                            : '—',
                        highlightAfter: true,
                      ),
                      const VGap.xs(),
                      _DiffRow(
                        label: 'Ngày bắt đầu',
                        before: oldFrom,
                        after: newFrom,
                      ),
                      const VGap.xs(),
                      _DiffRow(
                        label: 'Ngày kết thúc',
                        before: oldTo,
                        after: newTo,
                        highlightAfter:
                            oldValue != null &&
                            oldValue.containsKey('effective_to') &&
                            oldToRaw != newToRaw,
                      ),
                    ],
                  ),
                ),
                const VGap.md(),
              ],

              // Card 2: Ghi chú / lý do
              VCard(
                padding: const EdgeInsets.all(VSpacing.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const VText(
                      'Ghi chú / lý do',
                      variant: VTextVariant.bodyDefault,
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const VGap.xs(),
                    VText(
                      activity.reason != null && activity.reason!.isNotEmpty
                          ? activity.reason!
                          : 'Không có ghi chú',
                      variant: VTextVariant.bodySmall,
                      color: colors.textSecondary,
                      style: activity.reason == null
                          ? const TextStyle(fontStyle: FontStyle.italic)
                          : null,
                    ),
                  ],
                ),
              ),
              const VGap.lg(),

              if (onViewRuleDetail != null)
                VButton(
                  label: 'Xem chi tiết giá riêng >',
                  variant: VButtonVariant.secondary,
                  fullWidth: true,
                  onPressed: () {
                    Navigator.of(context).pop();
                    onViewRuleDetail?.call();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _beforeDateText(Map<String, Object?>? oldValue, String key) {
    if (oldValue == null || !oldValue.containsKey(key)) {
      return '—';
    }
    return PriceRuleHistoryShared.formatDateStr(oldValue[key] as String?);
  }
}

class _DiffHeaderRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: VText(
            'Trường',
            variant: VTextVariant.caption,
            color: colors.textMuted,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: VSpacing.space2),
        Expanded(
          flex: 4,
          child: VText(
            'Trước',
            variant: VTextVariant.caption,
            color: colors.textMuted,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: VSpacing.space2),
        Expanded(
          flex: 4,
          child: VText(
            'Sau',
            variant: VTextVariant.caption,
            color: colors.textMuted,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _DiffRow extends StatelessWidget {
  const _DiffRow({
    required this.label,
    required this.before,
    required this.after,
    this.highlightAfter = false,
  });

  final String label;
  final String before;
  final String after;
  final bool highlightAfter;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: VText(
            label,
            variant: VTextVariant.bodySmall,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(width: VSpacing.space2),
        Expanded(
          flex: 4,
          child: Padding(
            padding: const EdgeInsets.only(right: VSpacing.space2),
            child: VText(
              before,
              variant: VTextVariant.bodySmall,
              color: colors.textPrimary,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(width: VSpacing.space2),
        Expanded(
          flex: 4,
          child: VText(
            after,
            variant: VTextVariant.bodySmall,
            color: highlightAfter ? colors.success : colors.textPrimary,
            style: highlightAfter
                ? const TextStyle(fontWeight: FontWeight.w700)
                : const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
