import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/logic/sales_draft_list_item_vm.dart';
import 'package:erp/features/sales/logic/sales_draft_list_state.dart';
import 'package:erp/features/sales/logic/sales_draft_list_view.dart';
import 'package:flutter/material.dart';

import '../web/sales_web_table.dart';
import 'sales_draft_list_parts.dart';

/// SG-01 Đơn nháp bố cục web (← `app/drafts-web.js`, `styles/t5.css:807-863`).
class SalesDraftListWide extends StatelessWidget {
  const SalesDraftListWide({
    super.key,
    required this.state,
    required this.searchController,
    required this.scrollController,
    required this.now,
    required this.onBack,
    required this.onCreate,
    required this.onOpen,
    required this.onDiscard,
    required this.onScope,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onRetry,
    required this.onLoadMore,
    required this.onRefresh,
  });

  final SalesDraftListState state;
  final TextEditingController searchController;
  final ScrollController scrollController;
  final DateTime now;
  final VoidCallback onBack;
  final VoidCallback onCreate;
  final ValueChanged<SalesDraftListItemVm> onOpen;
  final ValueChanged<SalesDraftListItemVm> onDiscard;
  final ValueChanged<SalesDraftScopeFilter> onScope;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final headerCount = draftHeaderCount(state);
    final counts = state.counts;
    final branch = draftListBodyBranch(state);

    return Scaffold(
      key: const Key('wgt_e01_u01_page'),
      backgroundColor: colors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SalesWebPageHead(
            title: 'Đơn nháp',
            subtitle: headerCount != null ? '$headerCount đơn nháp' : null,
            backKey: const Key('btn_sales_drafts_back'),
            onBack: onBack,
            action: SizedBox(
              height: 40, // t5.css:815
              child: VButton(
                key: const Key('btn_create_sales_draft'),
                label: 'Tạo đơn mới',
                leading: VIcons.add,
                tone: VComponentTone.primary,
                onPressed: onCreate,
              ),
            ),
          ),
          SalesWebCard(
            children: [
              SalesWebTabs(
                key: const Key('tabs_sales_draft_scope'),
                tabs: [
                  SalesWebTab(label: 'Đơn của tôi', count: counts?.mine),
                  SalesWebTab(label: 'Tất cả đơn nháp', count: counts?.all),
                ],
                selected: state.scope == SalesDraftScopeFilter.all ? 1 : 0,
                onSelected: (index) => onScope(
                  index == 1 ? SalesDraftScopeFilter.all : SalesDraftScopeFilter.mine,
                ),
              ),
              SalesWebTools(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440), // t5.css:826
                    child: SizedBox(
                      height: 40, // t5.css:827
                      child: VSearchBar(
                        key: const Key('input_sales_draft_search'),
                        controller: searchController,
                        hintText: 'Tìm theo khách hàng, SĐT, ghi chú',
                        variant: VSearchBarVariant.outlined,
                        onChanged: onSearchChanged,
                        onSubmitted: onSearchChanged,
                        onClear: onClearSearch,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: switch (branch) {
                  SalesDraftListBodyBranch.blocked => const Column(
                    children: [
                      SalesWebCenter(
                        child: SalesDraftBlockedContent(warningTone: false),
                      ),
                    ],
                  ),
                  SalesDraftListBodyBranch.error => Column(
                    children: [
                      SalesWebCenter(
                        child: SalesDraftErrorContent(
                          message: (state as SalesDraftListError).message,
                          onRetry: onRetry,
                        ),
                      ),
                    ],
                  ),
                  SalesDraftListBodyBranch.empty => const Column(
                    children: [
                      SalesWebCenter(
                        child: SalesDraftEmptyContent(),
                      ),
                    ],
                  ),
                  SalesDraftListBodyBranch.noResult => Column(
                    children: [
                      SalesWebCenter(
                        child: SalesDraftNoResultContent(
                          query: state.query ?? '',
                          onClearSearch: onClearSearch,
                        ),
                      ),
                    ],
                  ),
                  SalesDraftListBodyBranch.skeleton ||
                  SalesDraftListBodyBranch.list => _DraftWideTable(
                    state: state,
                    isSkeleton: branch == SalesDraftListBodyBranch.skeleton,
                    scrollController: scrollController,
                    now: now,
                    onOpen: onOpen,
                    onDiscard: onDiscard,
                    onLoadMore: onLoadMore,
                  ),
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DraftWideTable extends StatelessWidget {
  const _DraftWideTable({
    required this.state,
    required this.isSkeleton,
    required this.scrollController,
    required this.now,
    required this.onOpen,
    required this.onDiscard,
    required this.onLoadMore,
  });

  final SalesDraftListState state;
  final bool isSkeleton;
  final ScrollController scrollController;
  final DateTime now;
  final ValueChanged<SalesDraftListItemVm> onOpen;
  final ValueChanged<SalesDraftListItemVm> onDiscard;
  final VoidCallback onLoadMore;

  List<SalesWebCell> _headCells(SalesDraftTableLayout layout) => [
    SalesWebCell(flexWidth: layout.customerWidth, child: const Text('Khách hàng')),
    if (layout.showNote) SalesWebCell(flexWidth: layout.noteWidth, child: const Text('Ghi chú')),
    const SalesWebCell(width: 96, alignEnd: true, child: Text('Mặt hàng')),
    const SalesWebCell(width: 136, alignEnd: true, child: Text('Tổng tiền')),
    const SalesWebCell(width: 104, child: Text('Cập nhật')),
    const SalesWebCell(width: 64, child: SizedBox.shrink()),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final items = switch (state) {
      SalesDraftListLoaded(:final items) => items,
      SalesDraftListLoading(:final items) => items,
      _ => const <SalesDraftListItemVm>[],
    };
    final all = state.scope == SalesDraftScopeFilter.all;
    final scopeKey = all ? 'all' : 'mine';
    final counts = state.counts;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Bề ngang ruột dòng = bề ngang thẻ − đệm trái 20 − đệm phải 12.
        final rowContentWidth = (constraints.maxWidth - 32).clamp(0.0, double.infinity);
        final layout = salesDraftTableLayout(rowContentWidth);

        if (isSkeleton) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SalesWebTableHeadRow(cells: _headCells(layout)),
              Expanded(
                child: VSkeletonScope(
                  child: ListView(
                    key: const Key('list_sales_drafts_skeleton'),
                    children: [
                      for (var i = 0; i < 8; i++) _DraftWideSkeletonRow(layout: layout),
                    ],
                  ),
                ),
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SalesWebTableHeadRow(cells: _headCells(layout)),
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (!state.hasMore || state.isLoadingMore || state.loadMoreError != null) {
                    return false; // T5-F1 Q13
                  }
                  final metrics = notification.metrics;
                  if (metrics.maxScrollExtent > 0 &&
                      metrics.pixels >= metrics.maxScrollExtent - 200) {
                    onLoadMore();
                  }
                  return false;
                },
                child: ListView(
                  key: Key('list_sales_drafts_$scopeKey'),
                  controller: scrollController,
                  children: [
                    for (final item in items)
                      _DraftWideRow(
                        key: Key('card_sales_draft_${item.draftId}'),
                        item: item,
                        all: all,
                        now: now,
                        layout: layout,
                        onOpen: () => onOpen(item),
                        onDiscard: () => onDiscard(item),
                      ),
                    if (state.isLoadingMore)
                      VSkeletonScope(
                        child: _DraftWideSkeletonRow(layout: layout),
                      )
                    else if (state.loadMoreError != null)
                      Padding(
                        padding: const EdgeInsets.all(8), // t5.css:856
                        child: Center(
                          child: SalesDraftLoadMoreErrorButton(
                            message: state.loadMoreError!,
                            onRetry: onLoadMore,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SalesWebTableFoot(
              text: TextSpan(
                children: [
                  const TextSpan(text: 'Hiển thị '),
                  TextSpan(
                    text: '${items.length}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  if (counts != null) TextSpan(text: ' / ${counts.filtered}'),
                  const TextSpan(text: ' đơn nháp'),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DraftWideRow extends StatelessWidget {
  const _DraftWideRow({
    super.key,
    required this.item,
    required this.all,
    required this.now,
    required this.layout,
    required this.onOpen,
    required this.onDiscard,
  });

  final SalesDraftListItemVm item;
  final bool all;
  final DateTime now;
  final SalesDraftTableLayout layout;
  final VoidCallback onOpen;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final noPhone = (item.phone ?? '').trim().isEmpty;
    final note = (item.note ?? '').trim();
    final total = MoneyFormatter.format(
      amountMinor: item.total.amountMinor,
      currencyCode: item.total.currencyCode,
    );

    return SalesWebTableRow(
      onOpen: onOpen,
      cells: (hovered) => [
        // Khách hàng
        SalesWebCell(
          flexWidth: layout.customerWidth,
          child: Row(
            children: [
              SalesWebAvatar(initials: draftInitials(item.customerLabel)),
              const SizedBox(width: 10), // t5.css:839
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.customerLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VTypography.bodyDefault.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        if (!layout.showNote && item.needsCheck) ...[
                          const SizedBox(width: 8),
                          const VBadge(
                            label: 'Cần kiểm tra',
                            tone: VComponentTone.warning,
                            variant: VBadgeVariant.soft,
                            isSmall: true,
                          ),
                        ],
                      ],
                    ),
                    Text(
                      draftPhoneLine(item, showCreatedBy: all),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodySmall.copyWith(
                        height: 20 / 13, // t5.css:842
                        fontWeight: FontWeight.w500,
                        color: (noPhone && !all) ? colors.textMuted : colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Ghi chú
        if (layout.showNote)
          SalesWebCell(
            flexWidth: layout.noteWidth,
            child: Row(
              children: [
                if (item.needsCheck) ...[
                  const VBadge(
                    label: 'Cần kiểm tra',
                    tone: VComponentTone.warning,
                    variant: VBadgeVariant.soft,
                    isSmall: true,
                  ),
                  const SizedBox(width: 8), // t5.css:844
                ],
                Expanded(
                  child: Text(
                    note.isEmpty ? '—' : note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodyDefault.copyWith(
                      color: note.isEmpty ? colors.textMuted : colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        // Mặt hàng
        SalesWebCell(
          width: 96,
          alignEnd: true,
          child: Text(
            '${item.lineCount}',
            style: VTypography.bodyDefault.copyWith(
              color: colors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        // Tổng tiền
        SalesWebCell(
          width: 136,
          alignEnd: true,
          child: Text(
            total,
            style: VTypography.bodyDefaultMono.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        // Cập nhật
        SalesWebCell(
          width: 104,
          child: Text(
            draftTimestampLabel(item.updatedAt, now: now),
            maxLines: 1,
            style: VTypography.bodySmall.copyWith(
              color: colors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        // Thao tác
        SalesWebCell(
          width: 64,
          alignEnd: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Opacity(
                opacity: hovered ? 1.0 : 0.0,
                child: IgnorePointer(
                  ignoring: !hovered,
                  child: Semantics(
                    button: true,
                    label: 'Xóa đơn nháp của ${item.customerLabel}',
                    child: _DraftRowDeleteButton(
                      key: Key('btn_sales_draft_delete_${item.draftId}'),
                      onTap: onDiscard,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 2), // t5.css:849
              VIcon(icon: VIcons.chevronRight, size: 18, color: colors.textMuted),
            ],
          ),
        ),
      ],
    );
  }
}

class _DraftRowDeleteButton extends StatefulWidget {
  const _DraftRowDeleteButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  State<_DraftRowDeleteButton> createState() => _DraftRowDeleteButtonState();
}

class _DraftRowDeleteButtonState extends State<_DraftRowDeleteButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Container(
          width: 32, // t5.css:850
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _hovered ? colors.dangerBg : Colors.transparent, // t5.css:852
            borderRadius: BorderRadius.circular(VRadius.input),
          ),
          child: VIcon(
            icon: VIcons.delete,
            size: 18, // t5.css:851
            color: _hovered ? colors.danger : colors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _DraftWideSkeletonRow extends StatelessWidget {
  const _DraftWideSkeletonRow({required this.layout});

  final SalesDraftTableLayout layout;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final bone = colors.borderDefault; // t5.css:165 .t5-skel
    return Container(
      padding: EdgeInsets.fromLTRB(20, 10, 12, 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: layout.customerWidth,
            child: Row(
              children: [
                VSkeleton.circle(size: 32, color: bone),
                SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VSkeleton(width: 160, height: 14, borderRadius: 4, color: bone),
                    SizedBox(height: 6),
                    VSkeleton(width: 90, height: 12, borderRadius: 4, color: bone),
                  ],
                ),
              ],
            ),
          ),
          if (layout.showNote) ...[
            SizedBox(width: 16),
            SizedBox(
              width: layout.noteWidth,
              child: Align(
                alignment: Alignment.centerLeft,
                child: VSkeleton(width: 200, height: 12, borderRadius: 4, color: bone),
              ),
            ),
          ],
          SizedBox(width: 16),
          SizedBox(
            width: 96,
            child: Align(
              alignment: Alignment.centerRight,
              child: VSkeleton(width: 24, height: 14, borderRadius: 4, color: bone),
            ),
          ),
          SizedBox(width: 16),
          SizedBox(
            width: 136,
            child: Align(
              alignment: Alignment.centerRight,
              child: VSkeleton(width: 88, height: 14, borderRadius: 4, color: bone),
            ),
          ),
          SizedBox(width: 16),
          SizedBox(
            width: 104,
            child: Align(
              alignment: Alignment.centerLeft,
              child: VSkeleton(width: 48, height: 12, borderRadius: 4, color: bone),
            ),
          ),
          SizedBox(width: 16),
          SizedBox(width: 64),
        ],
      ),
    );
  }
}
