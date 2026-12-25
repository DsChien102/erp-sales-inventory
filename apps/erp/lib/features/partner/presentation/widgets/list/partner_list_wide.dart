import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models/partner_enums.dart';
import '../../../data/models/partner_list_item.dart';
import '../../../logic/partner_list_state.dart';
import '../../../logic/partner_list_view.dart';
import '../../shared/partner_avatar.dart';
import '../../shared/partner_load_error.dart';
import '../../shared/partner_menu.dart';
import '../../shared/partner_search_field.dart';
import '../../shared/partner_status.dart';
import '../../shared/partner_table.dart';
import 'partner_active_filter_row.dart';
import 'partner_filter_button.dart';
import 'partner_list_empty.dart';
import 'package:erp/core/widgets/web_list/web_list.dart';

/// PT-01 Danh sách KH & NCC — bố cục web ≥ 840 (`.wp`).
class PartnerListWide extends StatelessWidget {
  const PartnerListWide({
    super.key,
    required this.state,
    required this.total,
    required this.canCreate,
    required this.scrollController,
    required this.onSearch,
    required this.onOpenFilter,
    required this.onRole,
    required this.onSort,
    required this.onRemoveFilter,
    required this.onOpen,
    required this.onCreate,
    required this.onRetry,
    required this.onClearQuery,
    required this.onClearFilters,
  });

  final PartnerListState state;
  final int total;
  final bool canCreate;
  final ScrollController scrollController;
  final ValueChanged<String> onSearch;
  final VoidCallback onOpenFilter;
  final ValueChanged<PartnerRoleFilter?> onRole;
  final ValueChanged<PartnerSortOption> onSort;
  final ValueChanged<String> onRemoveFilter;
  final ValueChanged<String> onOpen;
  final VoidCallback onCreate;
  final VoidCallback onRetry;
  final VoidCallback onClearQuery;
  final VoidCallback onClearFilters;

  static const _sortChoices = <(PartnerSortOption, String)>[
    (PartnerSortOption.updatedAtDesc, 'Cập nhật gần nhất'),
    (PartnerSortOption.updatedAtAsc, 'Cập nhật cũ nhất'),
    (PartnerSortOption.nameAsc, 'Tên A-Z'),
    (PartnerSortOption.nameDesc, 'Tên Z-A'),
  ];

  String _sortLabel(PartnerSortOption option) {
    return _sortChoices.firstWhere((e) => e.$1 == option).$2;
  }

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
    final chips = partnerActiveFilterChips(state);

    return ColoredBox(
      color: colors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WebListPageHead(
            title: 'KH & NCC',
            subtitle: '$headerTotal đối tác',
            leftPadding: 32,
            action: canCreate
                ? SizedBox(
                    height: 40,
                    child: VButton(
                      key: const Key('btn_create_partner'),
                      label: 'Thêm KH & NCC',
                      leading: VIcons.add,
                      onPressed: onCreate,
                    ),
                  )
                : null,
          ),
          WebListCard(
            children: [
              WebListTabs(
                tabs: [
                  for (final (role, label) in _roleTabs)
                    WebListTab(key: Key('tab_partner_role_${role?.name ?? 'all'}'), label: label),
                ],
                selected: _roleTabs.indexWhere((t) => t.$1 == state.roleFilter),
                onSelected: (i) => onRole(_roleTabs[i].$1),
              ),
              WebListTools(
                child: _WideToolbar(
                  query: state.query ?? '',
                  filterCount: state.activeFilterCount,
                  sortOption: state.sortOption,
                  sortLabel: _sortLabel(state.sortOption),
                  sortChoices: _sortChoices,
                  onSearch: onSearch,
                  onOpenFilter: onOpenFilter,
                  onSort: onSort,
                ),
              ),
              if (chips.isNotEmpty || state.hasQuery)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: colors.borderDefault)),
                  ),
                  child: PartnerActiveFilterRow(
                    total: headerTotal,
                    chips: chips,
                    hasQuery: state.hasQuery,
                    onRemove: onRemoveFilter,
                    onClearAll: onClearFilters,
                  ),
                ),
              Expanded(
                child: isError
                    ? PartnerLoadError(
                        title: 'Không tải được danh sách',
                        message: 'Vui lòng kiểm tra kết nối internet\nhoặc thử lại sau.',
                        onRetry: onRetry,
                      )
                    : items.isEmpty && !isFirstLoad
                    ? PartnerListEmpty(
                        framed: false,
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
                    : PartnerTable(
                        framed: false,
                        semanticLabel: 'Danh sách đối tác',
                        controller: scrollController,
                        loadingRows: isFirstLoad ? 10 : 0,
                        trailingSkeletonRows: isLoadingMore ? 2 : 0,
                        columns: const [
                          PartnerTableColumn('Tên đối tác'),
                          PartnerTableColumn('Vai trò', width: 140),
                          PartnerTableColumn('Số điện thoại', width: 150),
                          PartnerTableColumn(
                            'Mã số thuế',
                            width: 150,
                            hideBelow: 900, // Q12
                          ),
                          PartnerTableColumn('Cập nhật', width: 120),
                          PartnerTableColumn('Trạng thái', width: 160),
                        ],
                        rows: [for (final item in items) _buildRow(context, item)],
                        // Hết danh sách thì bỏ chân bảng, không hiện "Đã ở cuối danh sách".
                        footer: hasReachedMax
                            ? null
                            : _buildFooter(
                                context,
                                isFirstLoad: isFirstLoad,
                                isLoadingMore: isLoadingMore,
                                shownCount: items.length,
                                total: headerTotal,
                              ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static const _roleTabs = <(PartnerRoleFilter?, String)>[
    (null, 'Tất cả'),
    (PartnerRoleFilter.customer, 'Khách hàng'),
    (PartnerRoleFilter.supplier, 'Nhà cung cấp'),
    (PartnerRoleFilter.both, 'KH & NCC'),
  ];

  PartnerTableRow _buildRow(BuildContext context, PartnerListItemDto item) {
    final colors = context.vColors;
    final off = item.status != PartnerStatus.active;
    final typeLabel = item.partnerType == PartnerType.person ? 'Cá nhân' : 'Tổ chức';
    final monoStyle = VTypography.monoNumeric.copyWith(
      fontSize: 13,
      color: colors.textPrimary,
    );

    Widget dash() => Text(
      '—',
      style: VTypography.bodyDefault.copyWith(color: colors.textMuted),
    );

    return PartnerTableRow(
      key: ValueKey('partner_row_${item.partnerId}'),
      semanticLabel: '${item.displayName}, $typeLabel',
      muted: off,
      onTap: () => onOpen(item.partnerId),
      cells: [
        Row(
          children: [
            PartnerInitialsAvatar(
              name: item.displayName,
              size: 32,
              muted: off,
            ),
            const SizedBox(width: VSpacing.space3),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w600,
                      color: off ? colors.textSecondary : colors.textPrimary,
                    ),
                  ),
                  Text(
                    typeLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.caption.copyWith(
                      height: 18 / 12,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Text(
          partnerRoleLabel(item.roles),
          style: VTypography.bodyDefault.copyWith(color: colors.textPrimary),
        ),
        item.phone != null && item.phone!.isNotEmpty ? Text(item.phone!, style: monoStyle) : dash(),
        item.taxCode != null && item.taxCode!.isNotEmpty
            ? Text(item.taxCode!, style: monoStyle)
            : dash(),
        item.updatedAt != null
            ? Text(
                VDateTime.date(item.updatedAt!),
                style: monoStyle.copyWith(color: colors.textSecondary),
              )
            : dash(),
        PartnerStatusDot(active: !off),
      ],
    );
  }

  Widget _buildFooter(
    BuildContext context, {
    required bool isFirstLoad,
    required bool isLoadingMore,
    required int shownCount,
    required int total,
  }) {
    final colors = context.vColors;
    final style = VTypography.bodySmall.copyWith(color: colors.textSecondary);

    if (isFirstLoad) {
      return Text('Đang tải…', style: style);
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Đang hiện $shownCount / $total đối tác', style: style),
        Text(
          isLoadingMore ? 'Đang tải thêm…' : 'Cuộn xuống để tải thêm',
          style: style,
        ),
      ],
    );
  }
}

class _WideToolbar extends StatelessWidget {
  const _WideToolbar({
    required this.query,
    required this.filterCount,
    required this.sortOption,
    required this.sortLabel,
    required this.sortChoices,
    required this.onSearch,
    required this.onOpenFilter,
    required this.onSort,
  });

  final String query;
  final int filterCount;
  final PartnerSortOption sortOption;
  final String sortLabel;
  final List<(PartnerSortOption, String)> sortChoices;
  final ValueChanged<String> onSearch;
  final VoidCallback onOpenFilter;
  final ValueChanged<PartnerSortOption> onSort;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    final search = PartnerSearchField(
      hint: 'Tìm tên, SĐT, email, MST...',
      initial: query,
      showSlashHint: true,
      onChanged: onSearch,
      fieldKey: const Key('input_partner_search'),
      clearKey: const Key('btn_clear_partner_search'),
    );
    final filterBtn = PartnerFilterButton(count: filterCount, onPressed: onOpenFilter);
    final sortMenu = PartnerMenu(
      width: 240, // list-web.css:146
      semanticLabel: 'Sắp xếp danh sách',
      entries: [
        for (final (opt, label) in sortChoices)
          PartnerMenuItem(
            label: label,
            checked: opt == sortOption,
            onSelected: () => onSort(opt),
          ),
      ],
      anchorBuilder: (context, controller) {
        final isOpen = controller.isOpen;
        return SizedBox(
          height: 40,
          child: OutlinedButton(
            onPressed: () => isOpen ? controller.close() : controller.open(),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              backgroundColor: isOpen ? VColors.neutral50 : colors.surface,
              side: BorderSide(
                color: isOpen ? colors.borderStrong : colors.borderInput,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(VRadius.button),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                VIcon(icon: VIcons.swapVert, size: 18, color: colors.textPrimary),
                const SizedBox(width: VSpacing.space2),
                Flexible(
                  child: Text(
                    sortLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodyDefault.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 20 / 14,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: VSpacing.space2),
                VIcon(
                  icon: isOpen ? VIcons.chevronUp : VIcons.chevronDown,
                  size: 16,
                  color: colors.textSecondary,
                ),
              ],
            ),
          ),
        );
      },
    );

    return SizedBox(
      height: 40,
      child: Row(
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440), // như Đơn hàng
              child: search,
            ),
          ),
          const SizedBox(width: VSpacing.space2),
          filterBtn,
          const SizedBox(width: VSpacing.space2),
          // Tối đa bằng menu (240) để chữ dài / phóng to thì `…`.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240),
            child: sortMenu,
          ),
        ],
      ),
    );
  }
}
