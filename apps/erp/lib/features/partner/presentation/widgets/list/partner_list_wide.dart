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
import '../../shared/partner_web_page_header.dart';
import 'partner_active_filter_row.dart';
import 'partner_filter_button.dart';
import 'partner_list_empty.dart';
import 'partner_role_segment.dart';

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
          PartnerWebPageHeader(
            title: 'KH & NCC',
            subtitle: '$headerTotal đối tác',
            action: canCreate
                ? VButton(
                    key: const Key('btn_create_partner'),
                    label: 'Thêm KH & NCC',
                    leading: VIcons.add,
                    onPressed: onCreate,
                  )
                : null,
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120), // list-web.css:16
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    VSpacing.space8,
                    VSpacing.space5,
                    VSpacing.space8,
                    VSpacing.space6,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _WideToolbar(
                        query: state.query ?? '',
                        roleFilter: state.roleFilter,
                        filterCount: state.activeFilterCount,
                        sortOption: state.sortOption,
                        sortLabel: _sortLabel(state.sortOption),
                        sortChoices: _sortChoices,
                        onSearch: onSearch,
                        onRole: onRole,
                        onOpenFilter: onOpenFilter,
                        onSort: onSort,
                      ),
                      if (chips.isNotEmpty || state.hasQuery) ...[
                        const SizedBox(height: VSpacing.space3),
                        PartnerActiveFilterRow(
                          total: headerTotal,
                          chips: chips,
                          hasQuery: state.hasQuery,
                          onRemove: onRemoveFilter,
                          onClearAll: onClearFilters,
                        ),
                      ],
                      const SizedBox(height: VSpacing.space4),
                      Expanded(
                        child: isError
                            ? Container(
                                decoration: BoxDecoration(
                                  color: colors.surface,
                                  border: Border.all(color: colors.borderStrong),
                                  borderRadius: BorderRadius.circular(VRadius.card),
                                ),
                                child: PartnerLoadError(
                                  title: 'Không tải được danh sách',
                                  message: 'Vui lòng kiểm tra kết nối internet\nhoặc thử lại sau.',
                                  onRetry: onRetry,
                                ),
                              )
                            : items.isEmpty && !isFirstLoad
                            ? PartnerListEmpty(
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
                                rows: [
                                  for (final item in items) _buildRow(context, item),
                                ],
                                footer: _buildFooter(
                                  context,
                                  isFirstLoad: isFirstLoad,
                                  isLoadingMore: isLoadingMore,
                                  hasReachedMax: hasReachedMax,
                                  shownCount: items.length,
                                  total: headerTotal,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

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
    required bool hasReachedMax,
    required int shownCount,
    required int total,
  }) {
    final colors = context.vColors;
    final style = VTypography.bodySmall.copyWith(color: colors.textSecondary);

    if (isFirstLoad) {
      return Text('Đang tải…', style: style);
    }
    if (hasReachedMax) {
      return Center(child: Text('Đã ở cuối danh sách', style: style));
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
    required this.roleFilter,
    required this.filterCount,
    required this.sortOption,
    required this.sortLabel,
    required this.sortChoices,
    required this.onSearch,
    required this.onRole,
    required this.onOpenFilter,
    required this.onSort,
  });

  final String query;
  final PartnerRoleFilter? roleFilter;
  final int filterCount;
  final PartnerSortOption sortOption;
  final String sortLabel;
  final List<(PartnerSortOption, String)> sortChoices;
  final ValueChanged<String> onSearch;
  final ValueChanged<PartnerRoleFilter?> onRole;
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
    final seg = PartnerRoleSegment(selected: roleFilter, onSelected: onRole);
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

    return LayoutBuilder(
      builder: (context, constraints) {
        // Q23: vùng thân < 1000 tách 2 hàng để ô tìm ≥ 200.
        if (constraints.maxWidth < 1000) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 200),
                      child: search,
                    ),
                  ),
                  const SizedBox(width: VSpacing.space3),
                  filterBtn,
                  const SizedBox(width: VSpacing.space3),
                  sortMenu,
                ],
              ),
              const SizedBox(height: VSpacing.space3),
              Align(
                alignment: Alignment.centerLeft,
                child: seg,
              ),
            ],
          );
        }

        // list-web.css:31 `.wp-search { flex: 0 1 340px }`, `.wp-grow` nhận phần dư;
        // "Bộ lọc" và sắp xếp không nhận phần dư. Ô tìm + chia đoạn chung một vùng
        // `Expanded`: chia đoạn đo trước, ô tìm lấy phần còn lại tối đa 340,
        // khoảng trống còn thừa nằm bên phải chia đoạn.
        return Row(
          children: [
            Expanded(
              child: ClipRect(
                child: CustomMultiChildLayout(
                  delegate: _SearchSegLayout(),
                  children: [
                    LayoutId(id: _SearchSegSlot.search, child: search),
                    LayoutId(id: _SearchSegSlot.seg, child: seg),
                  ],
                ),
              ),
            ),
            const SizedBox(width: VSpacing.space3),
            filterBtn,
            const SizedBox(width: VSpacing.space3),
            // Không nhận phần dư; tối đa bằng menu (240) để chữ dài / phóng to thì `…`.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 240),
              child: sortMenu,
            ),
          ],
        );
      },
    );
  }
}

enum _SearchSegSlot { search, seg }

/// Ô tìm (340, co tới 200 khi thiếu chỗ — Q23) rồi khe 12 rồi chia đoạn vai trò; cao 40.
/// Nhánh này chỉ dùng khi vùng thân ≥ 1000 nên với font thật luôn đủ chỗ; chữ phóng to
/// quá mức thì chia đoạn bị cắt (ClipRect) thay vì tràn.
class _SearchSegLayout extends MultiChildLayoutDelegate {
  static const double _searchMax = 340; // list-web.css:31
  static const double _searchMin = 200; // Q23
  static const double _gap = VSpacing.space3;

  @override
  void performLayout(Size size) {
    final segSize = layoutChild(
      _SearchSegSlot.seg,
      BoxConstraints(maxHeight: size.height),
    );
    final searchWidth = (size.width - _gap - segSize.width).clamp(_searchMin, _searchMax);
    final searchSize = layoutChild(
      _SearchSegSlot.search,
      BoxConstraints.tightFor(width: searchWidth, height: size.height),
    );
    positionChild(_SearchSegSlot.search, Offset(0, (size.height - searchSize.height) / 2));
    final segX = searchWidth + _gap;
    positionChild(
      _SearchSegSlot.seg,
      Offset(segX, (size.height - segSize.height) / 2),
    );
  }

  @override
  Size getSize(BoxConstraints constraints) =>
      Size(constraints.maxWidth, constraints.hasBoundedHeight ? constraints.maxHeight : 40);

  @override
  bool shouldRelayout(_SearchSegLayout oldDelegate) => false;
}
