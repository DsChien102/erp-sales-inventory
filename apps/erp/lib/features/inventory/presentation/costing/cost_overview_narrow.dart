import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/logic/costing/cost_overview_state.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/costing/valuation_view.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_mobile_blocks.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_mobile_switch.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_compact_segmented.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_footer.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_inset_group.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:flutter/material.dart';

/// Màn "Giá trị kho" iPhone (< 1024) — Q6 (`costing.js:138-175`, `t7.css:2067-2129, 2739-2743`).
class CostOverviewNarrow extends StatelessWidget {
  const CostOverviewNarrow({
    super.key,
    required this.state,
    required this.onBack,
    required this.onSwitchTab,
    required this.onSelectFilter,
    required this.onRetry,
    required this.onOpenRun,
    required this.onCreateMidPeriod,
    required this.onClosePeriodAction,
    required this.onChangeMethod,
  });

  final CostOverviewState state;
  final VoidCallback onBack;
  final ValueChanged<int> onSwitchTab;
  final ValueChanged<CostRunFilter> onSelectFilter;
  final VoidCallback onRetry;
  final ValueChanged<CostRunRow> onOpenRun;
  final VoidCallback onCreateMidPeriod;
  final ValueChanged<CostCloseAction> onClosePeriodAction;
  final VoidCallback onChangeMethod;

  String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final data = state.data;
    final isReady = state.status == CostOverviewStatus.ready && data != null;
    final subtitle = isReady ? 'Giá vốn: ${methodCopy(data.method).$1}' : null;

    final switchBar = WarehouseMobileSwitch(
      items: const ['Giá vốn', 'Chương trình NCC'],
      selected: 0,
      onSelected: onSwitchTab,
    );

    if (state.status == CostOverviewStatus.loading) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(
          title: 'Giá trị kho',
          leading: IconButton(
            icon: const VIcon(icon: VIcons.arrowLeft),
            tooltip: 'Quay về Kho',
            onPressed: onBack,
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            switchBar,
            const Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: InventoryLoading(
                  blocks: [
                    InventorySkeletonBlock.row,
                    InventorySkeletonBlock.row,
                    InventorySkeletonBlock.row,
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    final denied = state.status == CostOverviewStatus.denied;
    if (denied ||
        state.status == CostOverviewStatus.error ||
        data == null) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(
          title: 'Giá trị kho',
          leading: IconButton(
            icon: const VIcon(icon: VIcons.arrowLeft),
            tooltip: 'Quay về Kho',
            onPressed: onBack,
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            switchBar,
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: denied
                      ? InventoryDenied(
                          what: 'xem giá vốn',
                          next: 'Liên hệ chủ cửa hàng nếu cần.',
                          onExit: onBack,
                        )
                      : InventoryEmpty(
                          title: 'Không tải được dữ liệu giá vốn',
                          description: 'Kiểm tra kết nối rồi thử lại.',
                          actionLabel: 'Thử lại',
                          onAction: onRetry,
                        ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final split = splitOverviewRuns(data.runs);
    final todo = split.todo;
    final done = split.done;
    final total = todo.length + done.length;
    final rows = state.filter == CostRunFilter.done ? done : todo;
    final closeAction = closePeriodAction(data);
    final footerActions = <InventoryFooterAction>[
      if (showMidPeriodAction(data))
        InventoryFooterAction(
          label: 'Cập nhật giữa kỳ',
          primary: false,
          onPressed: onCreateMidPeriod,
        ),
      if (closeAction != null)
        InventoryFooterAction(
          label: closeAction.label,
          primary: true,
          onPressed: () => onClosePeriodAction(closeAction),
        ),
    ];

    Widget body;
    if (total == 0) {
      final (mLabel, mSentence) = methodCopy(data.method);
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28), // t7.css:2099
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16), // t7.css:2099
              border: Border.all(color: colors.borderDefault),
            ),
            child: Column(
              children: [
                Container(
                  width: 48, // t7.css:2100
                  height: 48,
                  margin: const EdgeInsets.only(bottom: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: VColors.neutral150, // t7.css:2100
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: VIcon(
                    icon: VIcons.coins,
                    size: 24, // t7.css:2101
                    color: colors.textSecondary,
                  ),
                ),
                Text(
                  'Không có công việc giá vốn',
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 16, // t7.css:2102
                    height: 22 / 16,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Chưa có phạm vi cần cập nhật hoặc chốt kỳ.',
                  textAlign: TextAlign.center,
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13, // t7.css:2103
                    height: 18 / 13,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (showChangeMethodAction(data)) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 20, 4, 8), // t7.css:2096
              child: Text(
                'Chính sách',
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13,
                  height: 18 / 13,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
            ),
            Material(
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12), // t7.css:2104
                side: BorderSide(color: colors.borderDefault),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: const Key('cost_overview_change_method'),
                onTap: onChangeMethod,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 12, 14), // t7.css:2104
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Phương pháp giá vốn',
                              style: VTypography.caption.copyWith(
                                fontSize: 12, // t7.css:2105
                                height: 16 / 12,
                                fontWeight: FontWeight.w600,
                                color: colors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              mLabel,
                              style: VTypography.bodyDefault.copyWith(
                                fontSize: 15, // t7.css:2105
                                height: 20 / 15,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _cap(mSentence),
                              style: VTypography.bodySmall.copyWith(
                                fontSize: 13, // t7.css:2106
                                height: 18 / 13,
                                fontWeight: FontWeight.w400,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Đổi',
                            style: VTypography.bodySmall.copyWith(
                              fontSize: 13, // t7.css:2106
                              height: 1.55,
                              fontWeight: FontWeight.w600,
                              color: colors.textBrand,
                            ),
                          ),
                          const SizedBox(width: 2),
                          VIcon(
                            icon: VIcons.chevronRight,
                            size: 16, // t7.css:2106
                            color: colors.textBrand,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 0), // t7.css:2107
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VIcon(
                    icon: VIcons.info,
                    size: 16, // t7.css:2108
                    color: colors.textSecondary,
                  ),
                  const SizedBox(width: 8), // t7.css:2107
                  Expanded(
                    child: Text(
                      'Chỉ đổi được trước lần công bố giá vốn đầu tiên.',
                      style: VTypography.caption.copyWith(
                        fontSize: 12, // t7.css:2107
                        height: 16 / 12,
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      );
    } else if (rows.isEmpty && state.filter == CostRunFilter.todo) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28), // t7.css:2093
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16), // t7.css:2093
              border: Border.all(color: colors.borderDefault),
            ),
            child: Column(
              children: [
                VIcon(
                  icon: VIcons.success,
                  size: 32, // t7.css:2093
                  color: colors.success,
                ),
                const SizedBox(height: 4),
                Text(
                  'Không còn việc cần làm',
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 16, // t7.css:2094
                    height: 22 / 16,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Chọn mục khác để xem thêm.',
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13, // t7.css:2095
                    height: 18 / 13,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (done.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 20, 4, 8), // t7.css:2096
              child: Text(
                'Công bố gần nhất',
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13,
                  height: 18 / 13,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
            ),
            InventoryInsetGroup(
              rows: [_PublishedRunRow(row: done.first, onTap: onOpenRun)],
            ),
          ],
          SizedBox(
            height: 44, // t7.css:2097
            child: TextButton(
              onPressed: () => onSelectFilter(CostRunFilter.done),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Xem tất cả',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 1.55,
                      fontWeight: FontWeight.w600,
                      color: colors.textBrand,
                    ),
                  ),
                  const SizedBox(width: 2),
                  VIcon(
                    icon: VIcons.chevronRight,
                    size: 16,
                    color: colors.textBrand,
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    } else if (rows.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.only(top: 32), // t7.css:2083
        child: InventoryEmpty(
          title: 'Chưa có kỳ nào được công bố',
          description: 'Chọn mục khác để xem thêm.',
          actionLabel: 'Xem tất cả',
          onAction: () => onSelectFilter(CostRunFilter.todo),
        ),
      );
    } else if (state.filter == CostRunFilter.done) {
      body = InventoryInsetGroup(
        rows: [
          for (final r in rows) _PublishedRunRow(row: r, onTap: onOpenRun),
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 12), // t7.css:2082
            _TodoRunCard(row: rows[i], onTap: () => onOpenRun(rows[i])),
          ],
          if (rows.any((r) => r.status == CostRunStatus.readyForReview))
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 0), // t7.css:2080
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VIcon(
                    icon: VIcons.info,
                    size: 16, // t7.css:2081
                    color: colors.textSecondary,
                  ),
                  const SizedBox(width: 8), // t7.css:2080
                  Expanded(
                    child: Text(
                      'Mở lần tính để xem từng sản phẩm trước khi công bố.',
                      style: VTypography.caption.copyWith(
                        fontSize: 12, // t7.css:2080
                        height: 16 / 12,
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: colors.background,
      appBar: VAppBar(
        title: 'Giá trị kho',
        subtitle: subtitle,
        leading: IconButton(
          icon: const VIcon(icon: VIcons.arrowLeft),
          tooltip: 'Quay về Kho',
          onPressed: onBack,
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          switchBar,
          if (total > 0)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12), // t7.css:2068
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(bottom: BorderSide(color: colors.borderDefault)),
              ),
              child: InventoryCompactSegmented<CostRunFilter>(
                items: [
                  (CostRunFilter.todo, 'Cần làm', todo.length),
                  (CostRunFilter.done, 'Đã công bố', done.length),
                ],
                selected: state.filter,
                onChanged: onSelectFilter,
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16), // t7.css:2073
              child: body,
            ),
          ),
        ],
      ),
      bottomNavigationBar: footerActions.isNotEmpty
          ? ReceiptBottomBar(
              children: [InventoryFooter(actions: footerActions)],
            )
          : null,
    );
  }
}

class _TodoRunCard extends StatelessWidget {
  const _TodoRunCard({required this.row, required this.onTap});

  final CostRunRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final meta = runStatus(row);
    final tone = meta.tone == CostStatusTone.success
        ? VComponentTone.success
        : VComponentTone.warning;
    final adj = row.valueAdjustVnd != null ? signedMoney(row.valueAdjustVnd!) : '—';

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16), // t7.css:2074
        side: BorderSide(color: colors.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('cost_run_card_${row.runId}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16), // t7.css:2074
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  VBadge(label: meta.label, tone: tone),
                  VIcon(
                    icon: VIcons.chevronRight,
                    size: 20, // t7.css:2075
                    color: colors.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 8), // t7.css:2075
              Text(
                runTitle(row.kind, row.periodMonth),
                style: VTypography.headingH3.copyWith(
                  fontSize: 20, // t7.css:2076
                  height: 26 / 20,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 4), // t7.css:2074
              Text(
                meta.subtitle,
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13, // t7.css:2077
                  height: 18 / 13,
                  fontWeight: FontWeight.w400,
                  color: colors.textSecondary,
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 14), // t7.css:2078
                padding: const EdgeInsets.only(top: 12), // t7.css:2078
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: colors.borderDefault)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: Text(
                        'Chênh lệch sẽ ghi',
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13, // t7.css:2078
                          height: 1.55,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      adj,
                      style: VTypography.monoNumeric.copyWith(
                        fontSize: 20, // t7.css:2079
                        height: 1.55,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PublishedRunRow extends StatelessWidget {
  const _PublishedRunRow({required this.row, required this.onTap});

  final CostRunRow row;
  final ValueChanged<CostRunRow> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final meta = runStatus(row);
    final adj = row.valueAdjustVnd != null ? signedMoney(row.valueAdjustVnd!) : '—';
    return InkWell(
      key: Key('cost_run_row_${row.runId}'),
      onTap: () => onTap(row),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60), // t7.css:2085
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10), // t7.css:2085
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      runTitle(row.kind, row.periodMonth),
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 15, // t7.css:2089
                        height: 20 / 15,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2), // t7.css:2088
                    Text(
                      meta.subtitle,
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13, // t7.css:2090
                        height: 18 / 13,
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10), // t7.css:2085
              Text(
                adj,
                style: VTypography.monoNumeric.copyWith(
                  fontSize: 15, // t7.css:2091
                  height: 1.55,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              VIcon(
                icon: VIcons.chevronRight,
                size: 18, // t7.css:2087
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
