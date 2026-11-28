import 'dart:math' as math;

import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../data/vn_administrative_unit.dart';
import '../../shared/partner_dialog.dart';
import 'partner_unit_picker_controller.dart';

/// Hộp thoại chọn khu vực hành chính khổ web (`.wpk-*`), 640 × 600, một nút Đóng (Q11).
class PartnerUnitPickerDialog extends StatefulWidget {
  const PartnerUnitPickerDialog({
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
  State<PartnerUnitPickerDialog> createState() =>
      _PartnerUnitPickerDialogState();
}

class _PartnerUnitPickerDialogState extends State<PartnerUnitPickerDialog> {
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
    final height = math.min(600.0, MediaQuery.sizeOf(context).height * 0.85);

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
                padding: const EdgeInsets.fromLTRB(24, 16, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Khu vực hành chính',
                        style: VTypography.headingH3.copyWith(
                          fontSize: 18,
                          height: 26 / 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const PartnerDialogCloseButton(),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: colors.borderDefault)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    VSearchBar(
                      key: const Key('input_unit_search'),
                      controller: _searchController,
                      hintText: hint,
                      onChanged: _controller.setQuery,
                      onClear: () {
                        _searchController.clear();
                        _controller.setQuery('');
                      },
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _StepPill(
                          number: 1,
                          title: 'Tỉnh / thành phố',
                          subtitle: province?.fullName,
                          active: tab == 0,
                          done: province != null,
                          enabled: true,
                          onTap: () {
                            _searchController.clear();
                            _controller.setTab(0);
                          },
                        ),
                        VIcon(
                          icon: VIcons.chevronRight,
                          size: 16,
                          color: colors.textMuted,
                        ),
                        _StepPill(
                          number: 2,
                          title: 'Xã / phường',
                          subtitle: ward?.fullName,
                          active: tab == 1,
                          done: ward != null,
                          enabled: province != null,
                          onTap: () {
                            _searchController.clear();
                            _controller.setTab(1);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildGrid(context)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGrid(BuildContext context) {
    final colors = context.vColors;

    if (_controller.tab == 0) {
      final items = _controller.filteredProvinces;
      if (items.isEmpty) {
        return _EmptyGrid(
          title: 'Không tìm thấy tỉnh / thành phố',
          query: _controller.query,
          colors: colors,
        );
      }
      return _TwoColumnList(
        itemCount: items.length,
        itemBuilder: (index) {
          final item = items[index];
          return _GridCell(
            title: item.fullName,
            subtitle: '${item.wards.length} xã/phường',
            selected: item.code == _controller.selectedProvince?.code,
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
      return _EmptyGrid(
        title: 'Không tìm thấy xã / phường',
        query: _controller.query,
        colors: colors,
      );
    }
    return _TwoColumnList(
      key: const Key('list_wards'),
      itemCount: items.length,
      itemBuilder: (index) {
        final item = items[index];
        return _GridCell(
          title: item.fullName,
          selected: item.code == _controller.selectedWard?.code,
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

class _TwoColumnList extends StatelessWidget {
  const _TwoColumnList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
  });

  final int itemCount;
  final Widget Function(int index) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final rowCount = (itemCount + 1) ~/ 2;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      itemCount: rowCount,
      separatorBuilder: (_, _) => const SizedBox(height: 4),
      itemBuilder: (context, rowIndex) {
        final left = rowIndex * 2;
        final right = left + 1;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: itemBuilder(left)),
            const SizedBox(width: 8),
            Expanded(
              child: right < itemCount
                  ? itemBuilder(right)
                  : const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }
}

class _StepPill extends StatelessWidget {
  const _StepPill({
    required this.number,
    required this.title,
    this.subtitle,
    required this.active,
    required this.done,
    required this.enabled,
    required this.onTap,
  });

  final int number;
  final String title;
  final String? subtitle;
  final bool active;
  final bool done;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final showCheck = done && !active;

    return Opacity(
      opacity: enabled ? 1.0 : VOpacity.disabled,
      child: Material(
        color: active ? colors.surfaceBrand : Colors.transparent,
        borderRadius: BorderRadius.circular(VRadius.pill),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: 32),
            padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: (active || done)
                        ? colors.primary
                        : colors.borderDefault,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: showCheck
                      ? VIcon(
                          icon: VIcons.check,
                          size: 12,
                          color: colors.textInverse,
                        )
                      : Text(
                          '$number',
                          style: VTypography.caption.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: (active || done)
                                ? colors.textInverse
                                : colors.textSecondary,
                          ),
                        ),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: active ? colors.textBrand : colors.textSecondary,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  Text(
                    ' · ',
                    style: VTypography.caption.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  Text(
                    subtitle!,
                    style: VTypography.caption.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GridCell extends StatelessWidget {
  const _GridCell({
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Material(
      color: selected ? colors.surfaceBrand : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VRadius.button),
        side: BorderSide(
          color: selected ? colors.borderBrand : Colors.transparent,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: VTypography.bodyDefault.copyWith(
                        fontWeight: FontWeight.w600,
                        color: selected ? colors.textBrand : colors.textPrimary,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: VTypography.caption.copyWith(
                          fontSize: 12,
                          height: 18 / 12,
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 8),
                VIcon(
                  icon: VIcons.check,
                  size: 18,
                  color: colors.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyGrid extends StatelessWidget {
  const _EmptyGrid({
    required this.title,
    required this.query,
    required this.colors,
  });

  final String title;
  final String query;
  final VColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            VIcon(icon: VIcons.search, size: 32, color: colors.textMuted),
            const SizedBox(height: 10),
            Text(
              title,
              style: VTypography.bodyDefault.copyWith(
                fontWeight: FontWeight.w600,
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
