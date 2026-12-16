import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/logic/sales_draft_list_item_vm.dart';
import 'package:erp/features/sales/logic/sales_draft_list_state.dart';
import 'package:erp/features/sales/logic/sales_draft_list_view.dart';
import 'package:flutter/material.dart';

import 'sales_draft_list_parts.dart';

/// SG-01 Đơn nháp bố cục iPhone (← `app/drafts.js`, `styles/t5.css:1559-1590`).
class SalesDraftListNarrow extends StatelessWidget {
  const SalesDraftListNarrow({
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
    this.initiallyRevealedDraftId,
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
  final String? initiallyRevealedDraftId;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final headerCount = draftHeaderCount(state);
    final branch = draftListBodyBranch(state);

    return Scaffold(
      key: const Key('wgt_e01_u01_page'),
      backgroundColor: colors.background,
      floatingActionButton: VFloatingActionButton(
        key: const Key('btn_create_sales_draft'),
        icon: VIcons.add,
        backgroundColor: colors.primary,
        semanticLabel: 'Tạo đơn mới',
        onTap: onCreate,
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // .t5dm-nav (t5.css:1560)
            Container(
              height: 44,
              color: colors.surface,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.centerLeft,
              child: Semantics(
                button: true,
                label: 'Quay lại',
                child: InkWell(
                  key: const Key('btn_sales_drafts_back'),
                  borderRadius: BorderRadius.circular(24),
                  onTap: onBack,
                  child: SizedBox(
                    width: 48,
                    height: 44,
                    child: Center(
                      child: VIcon(
                        icon: VIcons.chevronLeft,
                        size: 24,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // .t5dm-bar (t5.css:1561-1563)
            Container(
              color: colors.surface,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Đơn nháp',
                      style: TextStyle(
                        fontSize: 28, // t5.css:1562
                        height: 36 / 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  if (headerCount != null)
                    Text(
                      '$headerCount đơn nháp',
                      style: VTypography.caption.copyWith(
                        height: 16 / 12, // t5.css:1563
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
            // .t5dm-tools (t5.css:1564-1566)
            Container(
              color: colors.surface,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: SizedBox(
                height: 40, // t5.css:1565
                child: VSearchBar(
                  key: const Key('input_sales_draft_search'),
                  controller: searchController,
                  hintText: 'Tìm theo khách hàng, SĐT, ghi chú',
                  variant: VSearchBarVariant.filled,
                  onChanged: onSearchChanged,
                  onSubmitted: onSearchChanged,
                  onClear: onClearSearch,
                ),
              ),
            ),
            // .t5dm-segwrap (t5.css:1567-1570)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(bottom: BorderSide(color: colors.borderDefault)),
              ),
              child: _DraftScopeSegment(
                key: const Key('tabs_sales_draft_scope'),
                scope: state.scope,
                onScope: onScope,
              ),
            ),
            // .t5dm-body
            Expanded(
              child: switch (branch) {
                SalesDraftListBodyBranch.skeleton => const _DraftNarrowSkeleton(),
                SalesDraftListBodyBranch.blocked => const Center(
                  child: SalesDraftBlockedContent(warningTone: true),
                ),
                SalesDraftListBodyBranch.error => SingleChildScrollView(
                  padding: const EdgeInsets.all(16), // t5.css:329
                  child: SalesDraftErrorContent(
                    message: (state as SalesDraftListError).message,
                    onRetry: onRetry,
                    boxed: true,
                  ),
                ),
                SalesDraftListBodyBranch.empty => const SingleChildScrollView(
                  padding: EdgeInsets.all(16), // t5.css:329
                  child: SalesDraftEmptyContent(boxed: true),
                ),
                SalesDraftListBodyBranch.noResult => SingleChildScrollView(
                  padding: const EdgeInsets.all(16), // t5.css:329
                  child: SalesDraftNoResultContent(
                    query: state.query ?? '',
                    onClearSearch: onClearSearch,
                    boxed: true,
                  ),
                ),
                SalesDraftListBodyBranch.list => _DraftNarrowList(
                  state: state,
                  scrollController: scrollController,
                  now: now,
                  onOpen: onOpen,
                  onDiscard: onDiscard,
                  onLoadMore: onLoadMore,
                  onRefresh: onRefresh,
                  initiallyRevealedDraftId: initiallyRevealedDraftId,
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DraftScopeSegment extends StatelessWidget {
  const _DraftScopeSegment({
    super.key,
    required this.scope,
    required this.onScope,
  });

  final SalesDraftScopeFilter scope;
  final ValueChanged<SalesDraftScopeFilter> onScope;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    Widget tab(String label, SalesDraftScopeFilter value) {
      final isOn = scope == value;
      return Expanded(
        child: Semantics(
          selected: isOn,
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onScope(value),
            child: Container(
              height: 32, // t5.css:1569
              alignment: Alignment.center,
              decoration: isOn
                  ? BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(7), // t5.css:1569
                      boxShadow: [
                        BoxShadow(
                          color: VColors.neutral900.withValues(alpha: 0.12), // t5.css:1570
                          blurRadius: 2,
                          offset: const Offset(0, 1),
                        ),
                        BoxShadow(
                          color: VColors.neutral900.withValues(alpha: 0.04),
                          blurRadius: 1,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    )
                  : null,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isOn ? colors.textPrimary : colors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(2), // t5.css:1568
      decoration: BoxDecoration(
        color: VColors.neutral100, // t5.css:1568
        borderRadius: BorderRadius.circular(9), // t5.css:1568
      ),
      child: Row(
        children: [
          tab('Đơn của tôi', SalesDraftScopeFilter.mine),
          const SizedBox(width: 2), // t5.css:1568
          tab('Tất cả đơn nháp', SalesDraftScopeFilter.all),
        ],
      ),
    );
  }
}

class _DraftNarrowList extends StatelessWidget {
  const _DraftNarrowList({
    required this.state,
    required this.scrollController,
    required this.now,
    required this.onOpen,
    required this.onDiscard,
    required this.onLoadMore,
    required this.onRefresh,
    this.initiallyRevealedDraftId,
  });

  final SalesDraftListState state;
  final ScrollController scrollController;
  final DateTime now;
  final ValueChanged<SalesDraftListItemVm> onOpen;
  final ValueChanged<SalesDraftListItemVm> onDiscard;
  final VoidCallback onLoadMore;
  final Future<void> Function() onRefresh;
  final String? initiallyRevealedDraftId;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final items = switch (state) {
      SalesDraftListLoaded(:final items) => items,
      SalesDraftListLoading(:final items) => items,
      _ => const <SalesDraftListItemVm>[],
    };
    final showCreatedBy = state.scope == SalesDraftScopeFilter.all;
    final scopeKey = state.scope == SalesDraftScopeFilter.all ? 'all' : 'mine';
    final hasFooter = state.isLoadingMore || state.loadMoreError != null;

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (!state.hasMore || state.isLoadingMore || state.loadMoreError != null) {
          return false; // T5-F1 Q13: không tự gọi lại khi đang lỗi tải thêm
        }
        final metrics = notification.metrics;
        if (metrics.maxScrollExtent > 0 && metrics.pixels >= metrics.maxScrollExtent - 200) {
          onLoadMore();
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          key: Key('list_sales_drafts_$scopeKey'),
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(0, 12, 0, 96), // t5.css:1572
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  top: BorderSide(color: colors.borderDefault),
                  bottom: BorderSide(color: colors.borderDefault),
                ),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        thickness: 1,
                        indent: 16, // t5.css:1575
                        color: colors.borderDefault,
                      ),
                    _DraftRow(
                      key: Key('card_sales_draft_${items[i].draftId}'),
                      item: items[i],
                      showCreatedBy: showCreatedBy,
                      now: now,
                      initiallyRevealed: initiallyRevealedDraftId == items[i].draftId,
                      onOpen: () => onOpen(items[i]),
                      onDiscard: () => onDiscard(items[i]),
                    ),
                  ],
                ],
              ),
            ),
            if (hasFooter)
              if (state.isLoadingMore)
                Padding(
                  padding: const EdgeInsets.all(16), // t5.css:348
                  child: Center(
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: CircularProgressIndicator(
                        strokeWidth: 4,
                        color: colors.primary,
                      ),
                    ),
                  ),
                )
              else if (state.loadMoreError != null)
                Padding(
                  padding: const EdgeInsets.all(8), // t5.css:352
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
    );
  }
}

class _DraftRow extends StatelessWidget {
  const _DraftRow({
    super.key,
    required this.item,
    required this.showCreatedBy,
    required this.now,
    required this.onOpen,
    required this.onDiscard,
    this.initiallyRevealed = false,
  });

  final SalesDraftListItemVm item;
  final bool showCreatedBy;
  final DateTime now;
  final VoidCallback onOpen;
  final VoidCallback onDiscard;
  final bool initiallyRevealed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final note = (item.note ?? '').trim();
    final hasL3 = item.needsCheck || note.isNotEmpty;
    final total = MoneyFormatter.format(
      amountMinor: item.total.amountMinor,
      currencyCode: item.total.currencyCode,
    );

    return Semantics(
      label: item.customerLabel,
      button: true,
      child: VSwipeReveal(
        actionExtent: 88, // t5.css:1577 / Q19
        clipBorderRadius: BorderRadius.zero,
        initiallyRevealed: initiallyRevealed,
        semanticActions: [
          VSwipeSemanticAction(label: 'Xóa', onInvoke: onDiscard),
        ],
        actionsBuilder: (context, close) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 1),
          child: Container(
            width: 88,
            height: double.infinity,
            color: colors.danger, // t5.css:1577 bo 0, phủ kín cột 88
            child: VButton(
              label: 'Xóa',
              tone: VComponentTone.danger,
              fullWidth: true,
              onPressed: () {
                onDiscard();
                close();
              },
            ),
          ),
        ),
        child: Material(
          color: colors.surface,
          child: InkWell(
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // t5.css:1578
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          item.customerLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15, // t5.css:1581
                            height: 22 / 15,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12), // t5.css:1579
                      Text(
                        total,
                        style: TextStyle(
                          fontSize: 15, // t5.css:1582
                          height: 22 / 15,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2), // t5.css:1578
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          draftSummaryLine(item, showCreatedBy: showCreatedBy),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.bodySmall.copyWith(
                            height: 18 / 13, // t5.css:1583
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12), // t5.css:1579
                      Text(
                        draftTimestampLabel(item.updatedAt, now: now),
                        style: VTypography.caption.copyWith(
                          height: 18 / 12, // t5.css:1584
                          color: colors.textMuted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  if (hasL3) ...[
                    const SizedBox(height: 4), // gap 2 + margin-top 2 (t5.css:1585)
                    Row(
                      children: [
                        if (item.needsCheck) ...[
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6, // t5.css:1587
                                height: 6,
                                decoration: BoxDecoration(
                                  color: colors.warning,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5), // t5.css:1586
                              Text(
                                'Cần kiểm tra',
                                style: VTypography.caption.copyWith(
                                  height: 16 / 12, // t5.css:1586
                                  fontWeight: FontWeight.w600,
                                  color: colors.warning,
                                ),
                              ),
                            ],
                          ),
                          if (note.isNotEmpty) const SizedBox(width: 8), // t5.css:1585
                        ],
                        if (note.isNotEmpty)
                          Expanded(
                            child: Text(
                              note,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: VTypography.bodySmall.copyWith(
                                height: 18 / 13, // t5.css:1588
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DraftNarrowSkeleton extends StatelessWidget {
  const _DraftNarrowSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final bone = colors.borderDefault; // t5.css:165 .t5-skel
    return ListView(
      key: const Key('list_sales_drafts_skeleton'),
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 96),
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(
              top: BorderSide(color: colors.borderDefault),
              bottom: BorderSide(color: colors.borderDefault),
            ),
          ),
          child: VSkeletonScope(
            child: Column(
              children: [
                for (var i = 0; i < 8; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 16,
                      color: colors.borderDefault,
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ), // t5.css:1589
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            VSkeleton(width: 150, height: 16, borderRadius: 4, color: bone),
                            VSkeleton(width: 72, height: 16, borderRadius: 4, color: bone),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            VSkeleton(width: 180, height: 12, borderRadius: 4, color: bone),
                            VSkeleton(width: 36, height: 12, borderRadius: 4, color: bone),
                          ],
                        ),
                        const SizedBox(height: 8),
                        VSkeleton(width: 120, height: 12, borderRadius: 4, color: bone),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
