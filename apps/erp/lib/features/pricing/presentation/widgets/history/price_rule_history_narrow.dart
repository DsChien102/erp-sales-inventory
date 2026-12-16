import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_detail_view.dart';
import 'package:erp/features/pricing/logic/price_rule_history_filter.dart';
import 'package:erp/features/pricing/logic/price_rule_history_state.dart';
import 'package:erp/features/pricing/logic/price_rule_history_view.dart';
import 'package:flutter/material.dart';

import '../price_rule_history_filter_sheet.dart';
import '../price_rule_history_shared.dart';
import 'price_rule_activity_dot.dart';
import 'price_rule_history_quick_segment.dart';
import 'price_rule_history_state_view.dart';

/// PR-10 Lịch sử giá riêng trên iPhone (`history.js`, T4-F6 Q8–Q10).
class PriceRuleHistoryNarrow extends StatefulWidget {
  const PriceRuleHistoryNarrow({
    super.key,
    required this.state,
    required this.visible,
    required this.quickCounts,
    required this.queryController,
    required this.onBack,
    required this.onRetry,
    required this.onQuick,
    required this.onApplyAdvanced,
    required this.onClearAdvanced,
    required this.onToggleOrder,
    required this.onResetAll,
    required this.onClearQuery,
    required this.onOpenActivity,
  });

  final PriceRuleHistoryState state;
  final List<CustomerPriceRuleActivityDto> visible;
  final Map<PriceRuleHistoryQuick, int> quickCounts;
  final TextEditingController queryController;
  final VoidCallback onBack;
  final VoidCallback onRetry;
  final ValueChanged<PriceRuleHistoryQuick> onQuick;
  final void Function(PriceRuleHistoryType, PriceRuleHistoryTime) onApplyAdvanced;
  final VoidCallback onClearAdvanced;
  final VoidCallback onToggleOrder;
  final VoidCallback onResetAll;
  final VoidCallback onClearQuery;
  final ValueChanged<CustomerPriceRuleActivityDto> onOpenActivity;

  @override
  State<PriceRuleHistoryNarrow> createState() => _PriceRuleHistoryNarrowState();
}

class _PriceRuleHistoryNarrowState extends State<PriceRuleHistoryNarrow> {
  late bool _searching;

  @override
  void initState() {
    super.initState();
    _searching = widget.state.filter.query.isNotEmpty;
  }

  Future<void> _openFilter() async {
    final filter = widget.state.filter;
    final result = await PriceRuleHistoryFilterSheet.show(
      context,
      type: filter.type,
      time: filter.time,
    );
    if (result != null) {
      widget.onApplyAdvanced(result.type, result.time);
    }
  }

  void _exitSearch() {
    widget.onClearQuery();
    setState(() => _searching = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final state = widget.state;
    final ready = state.status == PriceRuleHistoryStatus.loaded && state.items.isNotEmpty;

    return Scaffold(
      key: const Key('price_rule_history_narrow'),
      backgroundColor: colors.background,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: _TopBar(
              searching: _searching,
              ready: ready,
              isFiltered: state.filter.isFiltered,
              queryController: widget.queryController,
              onBack: _searching ? _exitSearch : widget.onBack,
              onStartSearch: () => setState(() => _searching = true),
              onClearSearch: widget.onClearQuery,
              onOpenFilter: _openFilter,
            ),
          ),
          Expanded(child: _buildBody(context)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final state = widget.state;
    switch (state.status) {
      case PriceRuleHistoryStatus.loading:
        return ListView(
          key: const Key('price_rule_history_skeleton'),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), // t4.css:1110
          children: [
            VSkeleton(
              height: 44, // t4.css:1110
              width: double.infinity,
              borderRadius: 8,
            ),
            const SizedBox(height: 12), // t4.css:1110
            VSkeleton(
              height: 40, // t4.css:1110
              width: double.infinity,
              borderRadius: 10,
            ),
            const SizedBox(height: 12), // t4.css:1110
            VSkeleton(
              height: 260, // t4.css:1110
              width: double.infinity,
              borderRadius: 12,
            ),
          ],
        );

      case PriceRuleHistoryStatus.noPermission:
        return Center(
          child: SingleChildScrollView(
            child: PriceRuleHistoryStateView(
              kind: PriceRuleHistoryStateKind.noPermission,
              wide: false,
              onAction: widget.onBack,
            ),
          ),
        );

      case PriceRuleHistoryStatus.error:
        return Center(
          child: SingleChildScrollView(
            child: PriceRuleHistoryStateView(
              kind: PriceRuleHistoryStateKind.error,
              wide: false,
              errorMessage: state.message,
              onAction: widget.onRetry,
            ),
          ),
        );

      case PriceRuleHistoryStatus.loaded:
        return _LoadedScroll(
          state: state,
          visible: widget.visible,
          quickCounts: widget.quickCounts,
          onQuick: widget.onQuick,
          onClearAdvanced: widget.onClearAdvanced,
          onToggleOrder: widget.onToggleOrder,
          onBack: widget.onBack,
          onResetAll: widget.onResetAll,
          onClearQuery: widget.onClearQuery,
          onOpenActivity: widget.onOpenActivity,
        );
    }
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.searching,
    required this.ready,
    required this.isFiltered,
    required this.queryController,
    required this.onBack,
    required this.onStartSearch,
    required this.onClearSearch,
    required this.onOpenFilter,
  });

  final bool searching;
  final bool ready;
  final bool isFiltered;
  final TextEditingController queryController;
  final VoidCallback onBack;
  final VoidCallback onStartSearch;
  final VoidCallback onClearSearch;
  final VoidCallback onOpenFilter;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      height: 52, // t4.css:987
      padding: const EdgeInsets.symmetric(horizontal: 4), // t4.css:987
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 44, // t4.css:989
            height: 44, // t4.css:989
            child: Semantics(
              button: true,
              label: 'Quay lại',
              child: IconButton(
                key: const Key('btn_price_rule_history_back'),
                padding: EdgeInsets.zero,
                onPressed: onBack,
                icon: VIcon(
                  icon: VIcons.arrowBack,
                  size: 22, // t4.css:989
                  color: colors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4), // t4.css:987
          if (searching)
            Expanded(
              child: Container(
                height: 40, // t4.css:1080
                margin: const EdgeInsets.only(right: 8), // t4.css:1080
                padding: const EdgeInsets.fromLTRB(12, 0, 4, 0), // t4.css:1080
                decoration: BoxDecoration(
                  color: VColors.neutral150, // t4.css:1080
                  borderRadius: BorderRadius.circular(10), // t4.css:1080
                ),
                child: Row(
                  children: [
                    VIcon(
                      icon: VIcons.search,
                      size: 16, // t4.css:1080
                      color: colors.textMuted,
                    ),
                    const SizedBox(width: 8), // t4.css:1080
                    Expanded(
                      child: Semantics(
                        textField: true,
                        label: 'Tìm theo việc hoặc người thực hiện',
                        child: TextField(
                          key: const Key('input_price_rule_history_search'),
                          controller: queryController,
                          autofocus: true,
                          style: VTypography.bodyDefault.copyWith(
                            color: colors.textPrimary,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 32, // t4.css:1082
                      height: 32, // t4.css:1082
                      child: Semantics(
                        button: true,
                        label: 'Xóa',
                        child: IconButton(
                          key: const Key('btn_price_rule_history_search_clear'),
                          padding: EdgeInsets.zero,
                          onPressed: onClearSearch,
                          icon: VIcon(
                            icon: VIcons.close,
                            size: 16, // t4.css:1082
                            color: colors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            Expanded(
              child: Text(
                'Lịch sử',
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 17, // t4.css:988
                  height: 24 / 17,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
            ),
            if (ready) ...[
              SizedBox(
                width: 44, // t4.css:989
                height: 44,
                child: Semantics(
                  button: true,
                  label: 'Tìm',
                  child: IconButton(
                    key: const Key('btn_price_rule_history_search'),
                    padding: EdgeInsets.zero,
                    onPressed: onStartSearch,
                    icon: VIcon(
                      icon: VIcons.search,
                      size: 22, // t4.css:989
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              SizedBox(
                width: 44, // t4.css:989
                height: 44,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Center(
                      child: Semantics(
                        button: true,
                        label: 'Lọc lịch sử',
                        child: IconButton(
                          key: const Key('btn_price_rule_history_filter'),
                          padding: EdgeInsets.zero,
                          onPressed: onOpenFilter,
                          icon: VIcon(
                            icon: VIcons.tune,
                            size: 22, // t4.css:989
                            color: isFiltered ? colors.textBrand : colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    if (isFiltered)
                      Positioned(
                        top: 10, // t4.css:1079
                        right: 10, // t4.css:1079
                        child: Container(
                          key: const Key('price_rule_history_filter_dot'),
                          width: 8, // t4.css:1079
                          height: 8, // t4.css:1079
                          decoration: BoxDecoration(
                            color: colors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.surface,
                              width: 1.5, // t4.css:1079
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _LoadedScroll extends StatelessWidget {
  const _LoadedScroll({
    required this.state,
    required this.visible,
    required this.quickCounts,
    required this.onQuick,
    required this.onClearAdvanced,
    required this.onToggleOrder,
    required this.onBack,
    required this.onResetAll,
    required this.onClearQuery,
    required this.onOpenActivity,
  });

  final PriceRuleHistoryState state;
  final List<CustomerPriceRuleActivityDto> visible;
  final Map<PriceRuleHistoryQuick, int> quickCounts;
  final ValueChanged<PriceRuleHistoryQuick> onQuick;
  final VoidCallback onClearAdvanced;
  final VoidCallback onToggleOrder;
  final VoidCallback onBack;
  final VoidCallback onResetAll;
  final VoidCallback onClearQuery;
  final ValueChanged<CustomerPriceRuleActivityDto> onOpenActivity;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final rule = state.rule;
    final filter = state.filter;
    final filterLabels = [
      if (filter.type != PriceRuleHistoryType.all) filter.type.label,
      if (filter.time != PriceRuleHistoryTime.all) filter.time.label,
    ];
    final groups = priceRuleHistoryGroupByMonth(visible);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), // t4.css:1024
      children: [
        if (rule != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 0), // t4.css:1083
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rule.customer.displayName,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 16, // t4.css:1084
                    height: 22 / 16,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  '${rule.productUnit.productName} · ${rule.productUnit.unitName}',
                  style: VTypography.bodySmall.copyWith(
                    height: 18 / 13, // t4.css:1085
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        if (state.items.isEmpty)
          PriceRuleHistoryStateView(
            kind: PriceRuleHistoryStateKind.empty,
            wide: false,
            onAction: onBack,
          )
        else ...[
          PriceRuleHistoryQuickSegment(
            selected: filter.quick,
            onChanged: onQuick,
            wide: false,
            counts: quickCounts,
          ),
          if (filterLabels.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 10), // t4.css:1090
              padding: const EdgeInsets.fromLTRB(12, 6, 4, 6), // t4.css:1090
              decoration: BoxDecoration(
                color: colors.surfaceBrand, // t4.css:1090
                borderRadius: BorderRadius.circular(10), // t4.css:1090
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Đang lọc: ',
                            style: VTypography.bodySmall.copyWith(
                              height: 18 / 13, // t4.css:1090
                              color: colors.textSecondary,
                            ),
                          ),
                          TextSpan(
                            text: filterLabels.join(' · '),
                            style: VTypography.bodySmall.copyWith(
                              height: 18 / 13, // t4.css:1092
                              fontWeight: FontWeight.w600,
                              color: colors.textBrand,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8), // t4.css:1090
                  TextButton(
                    key: const Key('btn_price_rule_history_clear_filters'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 32), // t4.css:1093
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: onClearAdvanced,
                    child: Text(
                      'Xóa lọc',
                      style: VTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w600, // t4.css:1093
                        color: colors.textBrand,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0), // t4.css:1094
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text(
                    priceRuleHistoryCountText(visible.length, wide: false),
                    style: VTypography.caption.copyWith(
                      fontWeight: FontWeight.w400, // t4.css:1094
                      color: colors.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  InkWell(
                    key: const Key('btn_price_rule_history_order'),
                    onTap: onToggleOrder,
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10), // minH ~36
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            filter.newestFirst ? 'Mới nhất trước' : 'Cũ nhất trước',
                            style: VTypography.caption.copyWith(
                              fontWeight: FontWeight.w600, // t4.css:1095
                              color: colors.textBrand,
                            ),
                          ),
                          const SizedBox(width: 4), // t4.css:1095
                          VIcon(
                            icon: VIcons.swapVert,
                            size: 14,
                            color: colors.textBrand,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (visible.isEmpty)
            PriceRuleHistoryStateView(
              kind: PriceRuleHistoryStateKind.noResult,
              wide: false,
              query: filter.query,
              onAction: filter.query.trim().isNotEmpty ? onClearQuery : onResetAll,
            )
          else ...[
            for (var gi = 0; gi < groups.length; gi++) ...[
              Padding(
                padding: EdgeInsets.fromLTRB(
                  4,
                  gi == 0 ? 4 : 20, // t4.css:1096, 1025
                  4,
                  6,
                ),
                child: Semantics(
                  header: true,
                  child: Text(
                    groups[gi].label,
                    style: VTypography.caption.copyWith(
                      height: 16 / 12, // t4.css:1025
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(VRadius.card),
                  border: Border.all(color: colors.borderDefault),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(VRadius.card),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4), // :1097
                    child: Column(
                      children: [
                        for (var i = 0; i < groups[gi].items.length; i++)
                          _HistoryRow(
                            activity: groups[gi].items[i],
                            isLast: i == groups[gi].items.length - 1,
                            onTap: () => onOpenActivity(groups[gi].items[i]),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.only(top: 16), // t4.css:1108
              child: Text(
                state.truncated ? 'Chỉ hiện 1.000 hoạt động gần nhất.' : 'Đã hiện toàn bộ lịch sử',
                textAlign: TextAlign.center,
                style: VTypography.caption.copyWith(
                  fontWeight: FontWeight.w400, // t4.css:1108
                  color: colors.textMuted,
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.activity,
    required this.isLast,
    required this.onTap,
  });

  final CustomerPriceRuleActivityDto activity;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final label = PriceRuleHistoryShared.activityLabelDetail(
      activity.activityType,
    );
    final timeText = priceRuleHistoryRowTime(activity.createdAt);
    final summary = priceRuleRecentLine(activity);
    final actorName = activity.actor.displayName;

    return Semantics(
      button: true,
      label: '$label, $timeText, $actorName',
      child: InkWell(
        key: Key('price_rule_history_row_${activity.id}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 12, 0), // t4.css:1098
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 12), // t4.css:1099
                  child: Column(
                    children: [
                      PriceRuleActivityDot(activity.activityType),
                      if (!isLast)
                        Expanded(
                          child: Container(
                            width: 2, // t4.css:1100
                            margin: const EdgeInsets.only(top: 4), // :1100
                            color: colors.borderDefault,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12), // t4.css:1098
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12), // :1101
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8, // t4.css:1102
                            runSpacing: 2,
                            children: [
                              Text(
                                label,
                                style: VTypography.bodyDefault.copyWith(
                                  height: 20 / 14, // t4.css:1103
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                              Text(
                                timeText,
                                style: VTypography.caption.copyWith(
                                  height: 20 / 12, // t4.css:1104
                                  fontWeight: FontWeight.w400,
                                  color: colors.textSecondary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (summary.isNotEmpty) ...[
                          const SizedBox(height: 2), // t4.css:1101
                          Text(
                            summary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VTypography.bodySmall.copyWith(
                              height: 18 / 13, // t4.css:1105
                              color: colors.textPrimary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 2), // t4.css:1101
                        Text(
                          actorName,
                          style: VTypography.caption.copyWith(
                            height: 16 / 12, // t4.css:1106
                            fontWeight: FontWeight.w400,
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12), // t4.css:1098
                Center(
                  child: VIcon(
                    icon: VIcons.chevronRight,
                    size: 16, // t4.css:1107
                    color: colors.textMuted,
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
