import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../../../core/config/wide_layout.dart';
import '../../../data/models/partner_enums.dart';
import '../../../logic/partner_list_state.dart';
import '../../shared/partner_dialog.dart';
import 'partner_filter_dialog.dart';

Future<PartnerFilterSelection?> showPartnerFilter(
  BuildContext context,
  PartnerFilterSelection initial,
) {
  if (isWideLayout(context)) {
    return showPartnerDialog<PartnerFilterSelection>(
      context: context,
      maxWidth: 520,
      builder: (_) => PartnerFilterDialog(initial: initial),
    );
  }
  return showVAdaptiveSheet<PartnerFilterSelection>(
    context: context,
    child: PartnerFilterSheet(initial: initial),
  );
}

/// PT-02 Bộ lọc KH & NCC — sheet iPhone (`.mf-*`).
class PartnerFilterSheet extends StatefulWidget {
  const PartnerFilterSheet({super.key, required this.initial});

  final PartnerFilterSelection initial;

  @override
  State<PartnerFilterSheet> createState() => _PartnerFilterSheetState();
}

class _PartnerFilterSheetState extends State<PartnerFilterSheet> {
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

    return Column(
      mainAxisSize: MainAxisSize.min,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Bộ lọc KH & NCC',
                  style: VTypography.headingH3.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 26 / 18,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              TextButton(
                onPressed: _reset,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: VSpacing.space2),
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
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: VSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _FilterGroup<PartnerRoleFilter?>(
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
                _FilterGroup<PartnerType?>(
                  title: 'Loại hồ sơ',
                  selected: _type,
                  onSelect: (v) => setState(() => _type = v),
                  options: const [
                    (null, 'Tất cả'),
                    (PartnerType.person, 'Cá nhân'),
                    (PartnerType.organization, 'Tổ chức'),
                  ],
                ),
                _FilterGroup<PartnerStatus?>(
                  title: 'Trạng thái',
                  selected: _status,
                  onSelect: (v) => setState(() => _status = v),
                  options: const [
                    (null, 'Tất cả'),
                    (PartnerStatus.active, 'Đang hoạt động'),
                    (PartnerStatus.inactive, 'Ngừng hoạt động'),
                  ],
                ),
                _FilterGroup<PartnerUpdatedTimeFilter?>(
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
            border: Border(top: BorderSide(color: colors.borderDefault)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              VSpacing.space4,
              VSpacing.space3,
              VSpacing.space4,
              VSpacing.space4,
            ),
            child: VButton(
              label: 'Áp dụng',
              fullWidth: true,
              onPressed: _apply,
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterGroup<T> extends StatelessWidget {
  const _FilterGroup({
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

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: VSpacing.space3, bottom: VSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: VTypography.bodyDefault.copyWith(
                fontWeight: FontWeight.w600,
                height: 20 / 14,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: VSpacing.space2,
              runSpacing: VSpacing.space2,
              children: [
                for (final (value, label) in options)
                  _FilterChip(
                    label: label,
                    selected: selected == value,
                    onTap: () => onSelect(value),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: EdgeInsets.only(
              left: selected ? 10 : 14,
              right: 14,
              top: 6,
              bottom: 6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected) ...[
                  VIcon(icon: VIcons.check, size: 16, color: colors.textBrand),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    style: VTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 20 / 13,
                      color: selected ? colors.textBrand : colors.textPrimary,
                    ),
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
