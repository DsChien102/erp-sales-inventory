import 'dart:math' as math;

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_history_filter.dart';
import 'package:erp/features/pricing/logic/price_rule_history_state.dart';
import 'package:erp/features/pricing/logic/price_rule_history_view.dart';
import 'package:flutter/material.dart';

import '../form/pricing_dialog_frame.dart';
import '../price_rule_history_shared.dart';
import 'price_rule_history_filter_panel.dart';
import 'price_rule_history_quick_segment.dart';
import 'price_rule_history_state_view.dart';

/// PR-10 Lịch sử giá riêng trên web (`history-web.js`, T4-F6 Q15–Q21).
class PriceRuleHistoryWide extends StatelessWidget {
  const PriceRuleHistoryWide({
    super.key,
    required this.state,
    required this.visible,
    required this.quickCounts,
    required this.queryController,
    required this.onBack,
    required this.onClose,
    required this.onRetry,
    required this.onQuick,
    required this.onApplyAdvanced,
    required this.onClearType,
    required this.onClearTime,
    required this.onClearAdvanced,
    required this.onToggleOrder,
    required this.onResetAll,
    required this.onClearQuery,
  });

  final PriceRuleHistoryState state;
  final List<CustomerPriceRuleActivityDto> visible;
  final Map<PriceRuleHistoryQuick, int> quickCounts;
  final TextEditingController queryController;
  final VoidCallback onBack;
  final VoidCallback onClose;
  final VoidCallback onRetry;
  final ValueChanged<PriceRuleHistoryQuick> onQuick;
  final void Function(PriceRuleHistoryType, PriceRuleHistoryTime) onApplyAdvanced;
  final VoidCallback onClearType;
  final VoidCallback onClearTime;
  final VoidCallback onClearAdvanced;
  final VoidCallback onToggleOrder;
  final VoidCallback onResetAll;
  final VoidCallback onClearQuery;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final rule = state.rule;
    final known = state.status != PriceRuleHistoryStatus.loading;
    final showTools =
        state.status != PriceRuleHistoryStatus.noPermission &&
        state.status != PriceRuleHistoryStatus.error;
    final subtitle = known && rule != null
        ? '${rule.customer.displayName} · ${rule.productUnit.productName} · ${rule.productUnit.unitName}'
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final boxHeight = constraints.hasBoundedHeight ? constraints.maxHeight : null;
        return SizedBox(
          key: const Key('price_rule_history_wide'),
          height: boxHeight,
          child: PricingDialogFrame(
            title: 'Lịch sử giá riêng',
            subtitle: subtitle,
            onBack: onBack,
            onClose: onClose,
            closeButtonKey: const Key('btn_price_rule_history_close'),
            scrollBody: false,
            bodyPadding: EdgeInsets.zero,
            footer: null,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showTools) ...[
                  _ToolsRow(
                    filter: state.filter,
                    queryController: queryController,
                    onQuick: onQuick,
                    onApplyAdvanced: onApplyAdvanced,
                    onToggleOrder: onToggleOrder,
                    onClearQuery: onClearQuery,
                  ),
                  if (state.filter.isFiltered)
                    _TagsRow(
                      filter: state.filter,
                      onClearType: onClearType,
                      onClearTime: onClearTime,
                      onClearAdvanced: onClearAdvanced,
                    ),
                ],
                Expanded(child: _buildBody(context, showTools)),
                if (known && showTools)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24, // t4.css:781
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: colors.borderDefault),
                      ),
                    ),
                    child: Text(
                      state.truncated
                          ? '${priceRuleHistoryCountText(visible.length, wide: true)} · Chỉ hiện 1.000 hoạt động gần nhất.'
                          : priceRuleHistoryCountText(
                              visible.length,
                              wide: true,
                            ),
                      style: VTypography.bodySmall.copyWith(
                        height: 20 / 13, // t4.css:781
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, bool showTools) {
    switch (state.status) {
      case PriceRuleHistoryStatus.noPermission:
        return PriceRuleHistoryStateView(
          kind: PriceRuleHistoryStateKind.noPermission,
          wide: true,
          onAction: onBack,
        );

      case PriceRuleHistoryStatus.error:
        return PriceRuleHistoryStateView(
          kind: PriceRuleHistoryStateKind.error,
          wide: true,
          errorMessage: state.message,
          onAction: onRetry,
        );

      case PriceRuleHistoryStatus.loading:
        return _HistoryTable(
          isLoading: true,
          items: const [],
        );

      case PriceRuleHistoryStatus.loaded:
        if (state.items.isEmpty) {
          return PriceRuleHistoryStateView(
            kind: PriceRuleHistoryStateKind.empty,
            wide: true,
            onAction: onBack,
          );
        }
        if (visible.isEmpty) {
          return PriceRuleHistoryStateView(
            kind: PriceRuleHistoryStateKind.noResult,
            wide: true,
            onAction: onResetAll,
          );
        }
        return _HistoryTable(
          isLoading: false,
          items: visible,
        );
    }
  }
}

class _ToolsRow extends StatelessWidget {
  const _ToolsRow({
    required this.filter,
    required this.queryController,
    required this.onQuick,
    required this.onApplyAdvanced,
    required this.onToggleOrder,
    required this.onClearQuery,
  });

  final PriceRuleHistoryFilter filter;
  final TextEditingController queryController;
  final ValueChanged<PriceRuleHistoryQuick> onQuick;
  final void Function(PriceRuleHistoryType, PriceRuleHistoryTime) onApplyAdvanced;
  final VoidCallback onToggleOrder;
  final VoidCallback onClearQuery;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final search = ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: 300, // t4.css:758
        maxWidth: 380,
      ),
      child: SizedBox(
        height: 40, // t4.css:759
        child: VSearchBar(
          key: const Key('input_price_rule_history_search'),
          hintText: 'Tìm theo hành động, người thực hiện...',
          controller: queryController,
          onClear: onClearQuery,
        ),
      ),
    );

    final segment = PriceRuleHistoryQuickSegment(
      selected: filter.quick,
      onChanged: onQuick,
      wide: true,
    );

    final filterBtn = PriceRuleHistoryFilterPanelAnchor(
      applied: filter,
      onApply: onApplyAdvanced,
      builder: (context, controller) => _ToolButton(
        buttonKey: const Key('btn_price_rule_history_filter'),
        icon: VIcons.tune,
        label: 'Bộ lọc',
        isActive: filter.isFiltered,
        showDot: filter.isFiltered,
        semanticLabel: 'Lọc lịch sử thay đổi',
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );

    final orderBtn = _ToolButton(
      buttonKey: const Key('btn_price_rule_history_order'),
      icon: VIcons.swapVert,
      label: filter.newestFirst ? 'Mới nhất trước' : 'Cũ nhất trước',
      onTap: onToggleOrder,
    );

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 24, // t4.css:757
        vertical: 12,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 900) {
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                search,
                segment,
                filterBtn,
                orderBtn,
              ],
            );
          }
          // t4.css:758 `flex: 1 1 340px; max 380` + `.t4hw-grow { flex: 1 }`: ô tìm
          // lớn tới 380 trước, chỗ dư nằm giữa nút chuyển và "Bộ lọc"; chật thì
          // ô tìm co trước. Bản trước (Flexible + Spacer cùng flex) chia đôi
          // chỗ dư ⇒ ô chỉ ~278 ở 1280 (Review T4-F6 R1).
          return Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(child: search),
                    const SizedBox(width: 8), // t4.css:757
                    segment,
                  ],
                ),
              ),
              const SizedBox(width: 8), // t4.css:757
              filterBtn,
              const SizedBox(width: 8), // t4.css:757
              orderBtn,
            ],
          );
        },
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.buttonKey,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
    this.showDot = false,
    this.semanticLabel,
  });

  final Key buttonKey;
  final VIcons icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;
  final bool showDot;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Semantics(
      button: true,
      label: semanticLabel ?? label,
      child: InkWell(
        key: buttonKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(VRadius.input),
        hoverColor: isActive ? colors.surfaceBrand : VColors.neutral50,
        child: Container(
          height: 40, // t4.css:764
          padding: const EdgeInsets.symmetric(horizontal: 12), // t4.css:764
          decoration: BoxDecoration(
            color: isActive ? colors.surfaceBrand : colors.surface,
            borderRadius: BorderRadius.circular(VRadius.input),
            border: Border.all(
              color: isActive ? colors.borderBrand : colors.borderInput,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              VIcon(
                icon: icon,
                size: 18, // t4.css:766
                color: isActive ? colors.primary : colors.textSecondary,
              ),
              const SizedBox(width: 6), // t4.css:764
              Text(
                label,
                style: VTypography.bodyDefault.copyWith(
                  fontWeight: FontWeight.w600, // t4.css:764
                  color: isActive ? colors.textBrand : colors.textPrimary,
                ),
              ),
              if (showDot) ...[
                const SizedBox(width: 6),
                Container(
                  key: const Key('price_rule_history_filter_dot'),
                  width: 8, // t4.css:769
                  height: 8, // t4.css:769
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TagsRow extends StatelessWidget {
  const _TagsRow({
    required this.filter,
    required this.onClearType,
    required this.onClearTime,
    required this.onClearAdvanced,
  });

  final PriceRuleHistoryFilter filter;
  final VoidCallback onClearType;
  final VoidCallback onClearTime;
  final VoidCallback onClearAdvanced;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 24, // t4.css:770
        vertical: 10,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Wrap(
        spacing: 8, // t4.css:770
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (filter.type != PriceRuleHistoryType.all)
            VChip(
              label: filter.type.label,
              tone: VComponentTone.primary,
              isSelected: true,
              onRemove: onClearType,
            ),
          if (filter.time != PriceRuleHistoryTime.all)
            VChip(
              label: filter.time.label,
              tone: VComponentTone.primary,
              isSelected: true,
              onRemove: onClearTime,
            ),
          VButton(
            key: const Key('btn_price_rule_history_clear_filters'),
            label: 'Xóa lọc',
            variant: VButtonVariant.tertiary,
            size: VButtonSize.small,
            foregroundColor: colors.danger,
            onPressed: onClearAdvanced,
          ),
        ],
      ),
    );
  }
}

class _HistoryTable extends StatelessWidget {
  const _HistoryTable({
    required this.isLoading,
    required this.items,
  });

  final bool isLoading;
  final List<CustomerPriceRuleActivityDto> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final minTableWidth = 980.0; // Q20
        final needScroll = constraints.maxWidth < minTableWidth;
        final tableWidth = math.max(minTableWidth, constraints.maxWidth);

        final content = SizedBox(
          width: needScroll ? tableWidth : constraints.maxWidth,
          height: constraints.maxHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _TableHeader(),
              Expanded(
                child: isLoading
                    ? ListView(
                        key: const Key('price_rule_history_skeleton'),
                        children: const [
                          _SkeletonRow(),
                          _SkeletonRow(),
                          _SkeletonRow(),
                          _SkeletonRow(),
                          _SkeletonRow(),
                        ],
                      )
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) => _TableRow(activity: items[index]),
                      ),
              ),
            ],
          ),
        );

        if (needScroll) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: content,
          );
        }
        return content;
      },
    );
  }
}

class _TableColumns extends StatelessWidget {
  const _TableColumns({
    required this.c1,
    required this.c2,
    required this.c3,
    required this.c4,
    required this.c5,
    required this.c6,
  });

  final Widget c1;
  final Widget c2;
  final Widget c3;
  final Widget c4;
  final Widget c5;
  final Widget c6;

  @override
  Widget build(BuildContext context) {
    // 112 · 124 · 128 · 172 · 190 · Expanded, gap 14, padding H 24 (t4.css:772)
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(width: 112, child: c1),
        const SizedBox(width: 14),
        SizedBox(width: 124, child: c2),
        const SizedBox(width: 14),
        SizedBox(width: 128, child: c3),
        const SizedBox(width: 14),
        SizedBox(width: 172, child: c4),
        const SizedBox(width: 14),
        SizedBox(width: 190, child: c5),
        const SizedBox(width: 14),
        Expanded(child: c6),
      ],
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final style = VTypography.caption.copyWith(
      height: 18 / 12, // t4.css:773
      fontWeight: FontWeight.w600,
      color: colors.textSecondary,
    );

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 24, // t4.css:772
        vertical: 8, // t4.css:773
      ),
      decoration: BoxDecoration(
        color: VColors.neutral50, // t4.css:773
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: _TableColumns(
        c1: Text('Thời gian', style: style),
        c2: Text('Hoạt động', style: style),
        c3: Text('Người thực hiện', style: style),
        c4: Text('Giá riêng', style: style),
        c5: Text('Hiệu lực', style: style),
        c6: Text('Ghi chú / lý do', style: style),
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({required this.activity});

  final CustomerPriceRuleActivityDto activity;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final ict = VDateTime.toIct(activity.createdAt);
    final datePart =
        '${ict.day.toString().padLeft(2, '0')}/${ict.month.toString().padLeft(2, '0')}/${ict.year}';
    final timePart =
        '${ict.hour.toString().padLeft(2, '0')}:${ict.minute.toString().padLeft(2, '0')}';

    final priceCell = priceRuleHistoryPriceCell(activity);
    final periodCell = priceRuleHistoryPeriodCell(activity);
    final reason = activity.reason?.trim() ?? '';

    return Container(
      key: Key('price_rule_history_tr_${activity.id}'),
      constraints: const BoxConstraints(minHeight: 56), // t4.css:775
      padding: const EdgeInsets.symmetric(
        horizontal: 24, // t4.css:772
        vertical: 8, // t4.css:775
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: _TableColumns(
        c1: Text(
          '$datePart\n$timePart',
          style: VTypography.bodySmall.copyWith(
            height: 20 / 13, // t4.css:776
            fontWeight: FontWeight.w500,
            color: colors.textSecondary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        c2: Row(
          children: [
            VIconBox(
              icon: PriceRuleHistoryShared.activityIcon(activity.activityType),
              size: 28,
              iconSize: 14,
              tone: PriceRuleHistoryShared.activityTone(activity.activityType),
              isCircular: true,
            ),
            const SizedBox(width: 8), // t4.css:777
            Expanded(
              child: Text(
                PriceRuleHistoryShared.activityLabel(activity.activityType),
                style: VTypography.bodyDefault.copyWith(
                  height: 22 / 14, // t4.css:778
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        c3: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              activity.actor.displayName,
              style: VTypography.bodyDefault.copyWith(
                height: 20 / 14, // t4.css:779
                fontWeight: FontWeight.w500,
                color: colors.textPrimary,
              ),
            ),
            Text(
              PriceRuleHistoryShared.sourceLabel(activity.sourceType),
              style: VTypography.caption.copyWith(
                height: 18 / 12, // t4.css:780
                fontWeight: FontWeight.w500, // t4.css:779 (kế thừa)
                color: colors.textMuted,
              ),
            ),
          ],
        ),
        c4: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6, // t4.css:790
          runSpacing: 2,
          children: [
            if (priceCell.old != null) ...[
              Text(
                priceCell.old!,
                style: VTypography.bodyDefaultMono.copyWith(
                  height: 22 / 14, // t4.css:790
                  fontWeight: FontWeight.w500,
                  color: colors.textMuted,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: colors.textMuted,
                ),
              ),
              Text(
                '→',
                style: VTypography.bodyDefault.copyWith(
                  height: 22 / 14, // t4.css:793
                  color: colors.textMuted,
                ),
              ),
            ],
            Text(
              priceCell.current,
              style: VTypography.bodyDefaultMono.copyWith(
                height: 22 / 14, // t4.css:791
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
        c5: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              periodCell.current,
              style: VTypography.bodySmall.copyWith(
                height: 20 / 13, // t4.css:794
                fontWeight: FontWeight.w500,
                color: colors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (periodCell.previous != null)
              Text(
                periodCell.previous!,
                style: VTypography.caption.copyWith(
                  height: 18 / 12, // t4.css:795
                  fontWeight: FontWeight.w500, // t4.css:794 (kế thừa)
                  color: colors.textMuted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
          ],
        ),
        c6: Text(
          reason.isNotEmpty ? reason : 'Không có ghi chú',
          style: VTypography.bodySmall.copyWith(
            height: 20 / 13, // t4.css:796
            fontWeight: FontWeight.w500,
            color: reason.isNotEmpty ? colors.textPrimary : colors.textMuted,
            fontStyle: reason.isEmpty ? FontStyle.italic : FontStyle.normal,
          ),
        ),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      constraints: const BoxConstraints(minHeight: 56), // t4.css:775
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: _TableColumns(
        c1: const Align(
          alignment: Alignment.centerLeft,
          child: VSkeleton(height: 12, width: 100, borderRadius: 4),
        ),
        c2: const Row(
          children: [
            VSkeleton(height: 28, width: 28, borderRadius: 14),
            SizedBox(width: 8),
            VSkeleton(height: 14, width: 60, borderRadius: 4),
          ],
        ),
        c3: const Align(
          alignment: Alignment.centerLeft,
          child: VSkeleton(height: 14, width: 100, borderRadius: 4),
        ),
        c4: const Align(
          alignment: Alignment.centerLeft,
          child: VSkeleton(height: 14, width: 120, borderRadius: 4),
        ),
        c5: const Align(
          alignment: Alignment.centerLeft,
          child: VSkeleton(height: 12, width: 130, borderRadius: 4),
        ),
        c6: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: 0.7,
          child: const VSkeleton(height: 12, width: double.infinity, borderRadius: 4),
        ),
      ),
    );
  }
}
