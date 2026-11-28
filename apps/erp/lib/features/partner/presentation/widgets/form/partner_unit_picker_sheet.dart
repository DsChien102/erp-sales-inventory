import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../data/vn_administrative_unit.dart';
import 'partner_unit_picker_controller.dart';

/// Sheet chọn khu vực hành chính khổ iPhone (`.mpk-*`), cao 75% màn hình (Q11).
class PartnerUnitPickerSheet extends StatefulWidget {
  const PartnerUnitPickerSheet({
    super.key,
    required this.units,
    this.initialProvinceName,
    this.initialWardName,
    this.initialTab = 0,
  });

  final List<VnAdministrativeUnit> units;
  final String? initialProvinceName;
  final String? initialWardName;
  final int initialTab;

  @override
  State<PartnerUnitPickerSheet> createState() => _PartnerUnitPickerSheetState();
}

class _PartnerUnitPickerSheetState extends State<PartnerUnitPickerSheet> {
  late final PartnerUnitPickerController _controller;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = PartnerUnitPickerController(
      units: widget.units,
      initialProvinceName: widget.initialProvinceName,
      initialWardName: widget.initialWardName,
      initialTab: widget.initialTab,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final height = MediaQuery.sizeOf(context).height * 0.75;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final tab = _controller.tab;
        final province = _controller.selectedProvince;
        final ward = _controller.selectedWard;
        final hint = tab == 0
            ? 'Tìm kiếm tỉnh, thành phố...'
            : 'Tìm kiếm xã, phường tại ${province?.fullName ?? ''}...';

        return SizedBox(
          height: height,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 8, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Khu vực hành chính',
                        style: VTypography.headingH3.copyWith(
                          fontSize: 18,
                          height: 26 / 18,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        tooltip: 'Đóng',
                        onPressed: () => Navigator.of(context).pop(null),
                        icon: VIcon(
                          icon: VIcons.close,
                          size: 22,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: VSearchBar(
                  key: const Key('input_unit_search'),
                  controller: _searchController,
                  hintText: hint,
                  onChanged: _controller.setQuery,
                  onClear: () {
                    _searchController.clear();
                    _controller.setQuery('');
                  },
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: colors.borderDefault)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _UnderlineTab(
                        label: 'Tỉnh / thành phố',
                        value: province?.fullName,
                        active: tab == 0,
                        enabled: true,
                        onTap: () {
                          _searchController.clear();
                          _controller.setTab(0);
                        },
                      ),
                    ),
                    Expanded(
                      child: _UnderlineTab(
                        label: 'Xã / phường',
                        value: ward?.fullName,
                        active: tab == 1,
                        enabled: province != null,
                        onTap: () {
                          _searchController.clear();
                          _controller.setTab(1);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildList(context)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildList(BuildContext context) {
    final colors = context.vColors;
    if (_controller.tab == 0) {
      final items = _controller.filteredProvinces;
      if (items.isEmpty) {
        return _EmptySearch(
          title: 'Không tìm thấy tỉnh / thành phố',
          query: _controller.query,
        );
      }
      return ListView.separated(
        itemCount: items.length,
        separatorBuilder: (_, _) =>
            Divider(height: 1, color: colors.borderDefault),
        itemBuilder: (context, index) {
          final item = items[index];
          final selected = item.code == _controller.selectedProvince?.code;
          return _PickerRow(
            name: item.fullName,
            trailingText: '${item.wards.length} xã/phường',
            selected: selected,
            onTap: () {
              _searchController.clear();
              _controller.selectProvince(item);
            },
          );
        },
      );
    }

    final items = _controller.filteredWards;
    if (items.isEmpty) {
      return _EmptySearch(
        title: 'Không tìm thấy xã / phường',
        query: _controller.query,
      );
    }
    return ListView.separated(
      key: const Key('list_wards'),
      itemCount: items.length,
      separatorBuilder: (_, _) => Divider(height: 1, color: colors.borderDefault),
      itemBuilder: (context, index) {
        final item = items[index];
        final selected = item.code == _controller.selectedWard?.code;
        return _PickerRow(
          name: item.fullName,
          selected: selected,
          onTap: () {
            final result = _controller.selectWard(item);
            if (result != null) {
              Navigator.of(context).pop(result);
            }
          },
        );
      },
    );
  }
}

class _UnderlineTab extends StatelessWidget {
  const _UnderlineTab({
    required this.label,
    this.value,
    required this.active,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final String? value;
  final bool active;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Opacity(
      opacity: enabled ? 1.0 : VOpacity.disabled,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: active ? colors.primary : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.bodyDefault.copyWith(
                  fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                  color: active ? colors.textBrand : colors.textSecondary,
                ),
              ),
              if (value != null && value!.isNotEmpty)
                Text(
                  value!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.caption.copyWith(
                    fontSize: 12,
                    height: 16 / 12,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.name,
    this.trailingText,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String? trailingText;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Material(
      color: selected ? colors.surfaceBrand : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 15,
                    height: 22 / 15,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? colors.textBrand : colors.textPrimary,
                  ),
                ),
              ),
              if (trailingText != null) ...[
                const SizedBox(width: 12),
                Text(
                  trailingText!,
                  style: VTypography.bodySmall.copyWith(
                    color: selected ? colors.textSecondary : colors.textMuted,
                  ),
                ),
              ],
              if (selected) ...[
                const SizedBox(width: 12),
                VIcon(icon: VIcons.check, size: 20, color: colors.primary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  const _EmptySearch({required this.title, required this.query});

  final String title;
  final String query;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 64),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            VIcon(icon: VIcons.search, size: 32, color: colors.textSecondary),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: VTypography.bodyDefault.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            if (query.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Không có kết quả nào khớp với "$query"',
                textAlign: TextAlign.center,
                style: VTypography.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
