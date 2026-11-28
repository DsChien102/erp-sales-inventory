import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models/partner_enums.dart';
import '../../../logic/partner_list_state.dart';
import '../../shared/partner_dialog.dart';

/// PT-02 Bộ lọc KH & NCC — hộp thoại web 520 (`.wpf-*`).
class PartnerFilterDialog extends StatefulWidget {
  const PartnerFilterDialog({super.key, required this.initial});

  final PartnerFilterSelection initial;

  @override
  State<PartnerFilterDialog> createState() => _PartnerFilterDialogState();
}

class _PartnerFilterDialogState extends State<PartnerFilterDialog> {
  late PartnerRoleFilter? _role;
  late PartnerType? _type;
  late PartnerStatus? _status;
  late PartnerUpdatedTimeFilter? _updated;

  @override
  void initState() {
    super.initState();
    _role = widget.initial.role;
    _type = widget.initial.partnerType;
    _status = widget.initial.status;
    _updated = widget.initial.updatedTime;
  }

  int get _selectedCount =>
      (_role != null ? 1 : 0) +
      (_type != null ? 1 : 0) +
      (_status != null ? 1 : 0) +
      (_updated != null ? 1 : 0);

  void _reset() {
    setState(() {
      _role = null;
      _type = null;
      _status = null;
      _updated = null;
    });
  }

  void _apply() {
    Navigator.of(context).pop(
      PartnerFilterSelection(
        role: _role,
        partnerType: _type,
        status: _status,
        updatedTime: _updated,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final count = _selectedCount;

    return Stack(
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 64, 16), // list-web.css:106
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Bộ lọc KH & NCC',
                    style: VTypography.headingH3.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 26 / 18,
                      letterSpacing: -0.2,
                      color: colors.textPrimary,
                    ),
                  ),
                  if (count > 0) ...[
                    const SizedBox(width: VSpacing.space3),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: VSpacing.space2),
                      decoration: BoxDecoration(
                        color: colors.surfaceBrand,
                        borderRadius: BorderRadius.circular(VRadius.pill),
                      ),
                      child: Text(
                        '$count đang chọn',
                        style: VTypography.caption.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 22 / 12,
                          color: colors.textBrand,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _WebFilterSection<PartnerRoleFilter?>(
                      title: 'Vai trò giao dịch',
                      selected: _role,
                      onSelect: (v) => setState(() => _role = v),
                      options: const [
                        (null, 'Tất cả'),
                        (PartnerRoleFilter.customer, 'Khách hàng'),
                        (PartnerRoleFilter.supplier, 'Nhà cung cấp'),
                        (PartnerRoleFilter.both, 'KH & NCC'),
                      ],
                    ),
                    _WebFilterSection<PartnerType?>(
                      title: 'Loại hồ sơ',
                      selected: _type,
                      onSelect: (v) => setState(() => _type = v),
                      options: const [
                        (null, 'Tất cả'),
                        (PartnerType.person, 'Cá nhân'),
                        (PartnerType.organization, 'Tổ chức'),
                      ],
                    ),
                    _WebFilterSection<PartnerStatus?>(
                      title: 'Trạng thái',
                      selected: _status,
                      onSelect: (v) => setState(() => _status = v),
                      options: const [
                        (null, 'Tất cả'),
                        (PartnerStatus.active, 'Đang hoạt động'),
                        (PartnerStatus.inactive, 'Ngừng hoạt động'),
                      ],
                    ),
                    _WebFilterSection<PartnerUpdatedTimeFilter?>(
                      key: const Key('partner_updated_time_filters'),
                      title: 'Thời gian cập nhật',
                      selected: _updated,
                      onSelect: (v) => setState(() => _updated = v),
                      options: const [
                        (null, 'Tất cả'),
                        (PartnerUpdatedTimeFilter.last7Days, '7 ngày gần đây'),
                        (PartnerUpdatedTimeFilter.last30Days, '30 ngày gần đây'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(top: BorderSide(color: colors.borderDefault)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: VSpacing.space6,
                  vertical: VSpacing.space3,
                ),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: _reset,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: VSpacing.space3),
                        foregroundColor: colors.textBrand,
                      ),
                      child: Text(
                        'Đặt lại',
                        style: VTypography.bodyDefault.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.textBrand,
                        ),
                      ),
                    ),
                    const Spacer(),
                    VButton(
                      label: 'Áp dụng',
                      onPressed: _apply,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const Positioned(
          top: 8,
          right: 8,
          child: PartnerDialogCloseButton(size: 48),
        ),
      ],
    );
  }
}

class _WebFilterSection<T> extends StatelessWidget {
  const _WebFilterSection({
    super.key,
    required this.title,
    required this.selected,
    required this.options,
    required this.onSelect,
  });

  final String title;
  final T selected;
  final List<(T value, String label)> options;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 20), // list-web.css:109
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: VTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              height: 20 / 13,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: VSpacing.space2,
            runSpacing: VSpacing.space2,
            children: [
              for (final (value, label) in options)
                _WebFilterChip(
                  label: label,
                  selected: selected == value,
                  onTap: () => onSelect(value),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WebFilterChip extends StatelessWidget {
  const _WebFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      child: Material(
        color: selected ? colors.surfaceBrand : colors.surface,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? colors.borderBrand : colors.borderStrong,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          hoverColor: VColors.neutral50,
          onTap: onTap,
          child: Container(
            height: 36,
            padding: EdgeInsets.only(left: selected ? 10 : 14, right: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected) ...[
                  VIcon(icon: VIcons.check, size: 16, color: colors.textBrand),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: selected ? colors.textBrand : colors.textPrimary,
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
