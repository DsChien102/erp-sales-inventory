import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models/partner_enums.dart';
import '../../../data/models/partner_list_item.dart';
import '../../../logic/partner_list_state.dart';
import '../../../logic/partner_list_view.dart';
import '../../shared/partner_avatar.dart';
import '../../shared/partner_list_group.dart';
import '../../shared/partner_load_error.dart';
import '../../shared/partner_search_field.dart';
import '../../shared/partner_status.dart';
import 'partner_filter_button.dart';
import 'partner_list_empty.dart';
import 'partner_role_chips.dart';

/// PT-01 Danh sách KH & NCC — bố cục iPhone / cửa sổ hẹp (`.mp-*`).
class PartnerListNarrow extends StatelessWidget {
  const PartnerListNarrow({
    super.key,
    required this.state,
    required this.total,
    required this.canCreate,
    required this.scrollController,
    required this.onSearch,
    required this.onOpenFilter,
    required this.onRole,
    required this.onOpenSort,
    required this.onOpen,
    required this.onCreate,
    required this.onRetry,
    required this.onClearQuery,
    required this.onClearFilters,
    required this.onRefresh,
  });

  final PartnerListState state;
  final int total;
  final bool canCreate;
  final ScrollController scrollController;
  final ValueChanged<String> onSearch;
  final VoidCallback onOpenFilter;
  final ValueChanged<PartnerRoleFilter?> onRole;
  final VoidCallback onOpenSort;
  final ValueChanged<String> onOpen;
  final VoidCallback onCreate;
  final VoidCallback onRetry;
  final VoidCallback onClearQuery;
  final VoidCallback onClearFilters;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isError = state is PartnerListError;
    final isFirstLoad =
        state is PartnerListInitial ||
        (state is PartnerListLoading && (state as PartnerListLoading).isFirstLoad);
    final isLoadingMore = state is PartnerListLoading && !(state as PartnerListLoading).isFirstLoad;
    final items = switch (state) {
      PartnerListLoaded(:final items) => items,
      PartnerListLoading(:final items) => items,
      _ => const <PartnerListItemDto>[],
    };
    final hasReachedMax = state is PartnerListLoaded && (state as PartnerListLoaded).hasReachedMax;
    // Trang truyền `total` của lần tải gần nhất (0 khi chưa từng tải xong) → không nháy về 0 khi tìm / lọc.
    final headerTotal = total;

    return ColoredBox(
      color: colors.background,
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _NarrowHeader(
                  total: headerTotal,
                  state: state,
                  isError: isError,
                  onSearch: onSearch,
                  onOpenFilter: onOpenFilter,
                  onRole: onRole,
                ),
                Expanded(
                  child: isError
                      ? PartnerLoadError(
                          title: 'Không tải được danh sách',
                          message: 'Vui lòng kiểm tra kết nối internet\nhoặc thử lại sau.',
                          onRetry: onRetry,
                        )
                      : RefreshIndicator(
                          onRefresh: onRefresh,
                          child: ListView(
                            controller: scrollController,
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(
                              VSpacing.space4, // list-mobile.css:29
                              0,
                              VSpacing.space4,
                              88,
                            ),
                            children: [
                              _NarrowListHead(
                                label: partnerListHeaderLabel(state, headerTotal),
                                showSort: !isFirstLoad,
                                onOpenSort: onOpenSort,
                              ),
                              if (isFirstLoad)
                                VSkeletonScope(
                                  child: PartnerListGroup(
                                    children: List.generate(
                                      8,
                                      (_) => const _NarrowSkeletonRow(),
                                    ),
                                  ),
                                )
                              else if (items.isEmpty)
                                PartnerListEmpty(
                                  kind: partnerListEmptyKind(
                                    hasQuery: state.hasQuery,
                                    isFiltered: state.isFiltered,
                                  ),
                                  query: state.query,
                                  canCreate: canCreate,
                                  onClearFilters: onClearFilters,
                                  onClearQuery: onClearQuery,
                                  onCreate: onCreate,
                                )
                              else ...[
                                PartnerListGroup(
                                  children: [
                                    for (final item in items)
                                      _NarrowPartnerRow(
                                        item: item,
                                        onTap: () => onOpen(item.partnerId),
                                      ),
                                    if (isLoadingMore) ...[
                                      const _NarrowSkeletonRow(),
                                      const _NarrowSkeletonRow(),
                                    ],
                                  ],
                                ),
                                if (hasReachedMax)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 12,
                                      bottom: 8,
                                    ), // list-mobile.css:53
                                    child: Text(
                                      'Đã ở cuối danh sách',
                                      textAlign: TextAlign.center,
                                      style: VTypography.caption.copyWith(
                                        fontSize: 11,
                                        height: 16 / 11,
                                        fontWeight: FontWeight.w600,
                                        color: colors.textMuted,
                                      ),
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                ),
              ],
            ),
            if (canCreate)
              Positioned(
                right: VSpacing.space4,
                bottom: VSpacing.space4,
                child: VFloatingActionButton(
                  key: const Key('btn_create_partner'),
                  icon: VIcons.add,
                  tone: VComponentTone.primary,
                  semanticLabel: 'Thêm KH & NCC',
                  onTap: onCreate,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NarrowHeader extends StatelessWidget {
  const _NarrowHeader({
    required this.total,
    required this.state,
    required this.isError,
    required this.onSearch,
    required this.onOpenFilter,
    required this.onRole,
  });

  final int total;
  final PartnerListState state;
  final bool isError;
  final ValueChanged<String> onSearch;
  final VoidCallback onOpenFilter;
  final ValueChanged<PartnerRoleFilter?> onRole;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            constraints: const BoxConstraints(minHeight: 56), // list-mobile.css:8
            padding: const EdgeInsets.symmetric(horizontal: VSpacing.space4, vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'KH & NCC',
                  style: VTypography.headingH3.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 26 / 18,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  '$total đối tác',
                  style: VTypography.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 18 / 12,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Opacity(
            opacity: isError ? VOpacity.disabled : 1,
            child: IgnorePointer(
              ignoring: isError,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      VSpacing.space4,
                      VSpacing.space1,
                      VSpacing.space4,
                      VSpacing.space2,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: PartnerSearchField(
                            hint: 'Tìm tên, SĐT, email, MST...',
                            initial: state.query ?? '',
                            onChanged: onSearch,
                            fieldKey: const Key('input_partner_search'),
                            clearKey: const Key('btn_clear_partner_search'),
                            enabled: !isError,
                          ),
                        ),
                        const SizedBox(width: VSpacing.space2),
                        PartnerFilterButton(
                          count: state.activeFilterCount,
                          compact: true,
                          onPressed: onOpenFilter,
                          enabled: !isError,
                        ),
                      ],
                    ),
                  ),
                  PartnerRoleChips(
                    selected: state.roleFilter,
                    onSelected: onRole,
                    enabled: !isError,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NarrowListHead extends StatelessWidget {
  const _NarrowListHead({
    required this.label,
    required this.showSort,
    required this.onOpenSort,
  });

  final String label;
  final bool showSort;
  final VoidCallback onOpenSort;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      constraints: const BoxConstraints(minHeight: 44), // list-mobile.css:30
      margin: const EdgeInsets.only(top: VSpacing.space1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                height: 20 / 13,
                color: colors.textSecondary,
              ),
            ),
          ),
          if (showSort)
            InkWell(
              onTap: onOpenSort,
              borderRadius: BorderRadius.circular(VRadius.button),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: VSpacing.space2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      VIcon(
                        icon: VIcons.swapVert,
                        size: 16,
                        color: colors.textBrand,
                      ),
                      const SizedBox(width: VSpacing.space1),
                      Text(
                        'Sắp xếp',
                        style: VTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.textBrand,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NarrowPartnerRow extends StatelessWidget {
  const _NarrowPartnerRow({
    required this.item,
    required this.onTap,
  });

  final PartnerListItemDto item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final off = item.status != PartnerStatus.active;
    final meta = partnerItemMeta(item);
    final updated = item.updatedAt == null ? null : VDateTime.date(item.updatedAt!).substring(0, 5);

    return PartnerListRow(
      onTap: onTap,
      muted: off,
      semanticLabel: item.displayName,
      leading: PartnerInitialsAvatar(
        name: item.displayName,
        size: 36,
        muted: off,
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  item.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 22 / 14,
                    color: off ? colors.textSecondary : colors.textPrimary,
                  ),
                ),
              ),
              if (updated != null) ...[
                const SizedBox(width: VSpacing.space2),
                Text(
                  updated,
                  style: VTypography.caption.copyWith(
                    fontWeight: FontWeight.w500,
                    height: 18 / 12,
                    color: colors.textMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Wrap(
            spacing: 6,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                partnerItemSubtitle(item),
                style: VTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w500,
                  height: 20 / 13,
                  color: colors.textSecondary,
                ),
              ),
              if (off)
                const PartnerStatusPill(
                  label: 'Ngừng hoạt động',
                  tone: PartnerPillTone.warning,
                ),
            ],
          ),
          if (meta.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              meta,
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w500,
                height: 20 / 13,
                color: colors.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NarrowSkeletonRow extends StatelessWidget {
  const _NarrowSkeletonRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(VSpacing.space3), // list-mobile.css:51
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VSkeleton.circle(size: 36, color: VColors.neutral200),
          const SizedBox(width: VSpacing.space3),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FractionallySizedBox(
                    widthFactor: 0.62,
                    child: VSkeleton(
                      height: 14,
                      borderRadius: VRadius.r4,
                      color: VColors.neutral200,
                    ),
                  ),
                  const SizedBox(height: VSpacing.space2),
                  FractionallySizedBox(
                    widthFactor: 0.40,
                    child: VSkeleton(
                      height: 12,
                      borderRadius: VRadius.r4,
                      color: VColors.neutral200,
                    ),
                  ),
                  const SizedBox(height: VSpacing.space2),
                  FractionallySizedBox(
                    widthFactor: 0.54,
                    child: VSkeleton(
                      height: 12,
                      borderRadius: VRadius.r4,
                      color: VColors.neutral200,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
