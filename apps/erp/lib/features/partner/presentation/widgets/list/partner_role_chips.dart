import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../logic/partner_list_state.dart';

/// Hàng chip lọc nhanh vai trò ở iPhone (`.mp-chips`).
class PartnerRoleChips extends StatelessWidget {
  const PartnerRoleChips({
    super.key,
    required this.selected,
    required this.onSelected,
    this.enabled = true,
  });

  final PartnerRoleFilter? selected;
  final ValueChanged<PartnerRoleFilter?> onSelected;
  final bool enabled;

  static const _items = <(PartnerRoleFilter?, String)>[
    (null, 'Tất cả'),
    (PartnerRoleFilter.customer, 'Khách hàng'),
    (PartnerRoleFilter.supplier, 'Nhà cung cấp'),
    (PartnerRoleFilter.both, 'KH & NCC'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        VSpacing.space4, // list-mobile.css:23
        0,
        VSpacing.space4,
        VSpacing.space3,
      ),
      child: Row(
        children: [
          for (var i = 0; i < _items.length; i++) ...[
            if (i > 0) const SizedBox(width: VSpacing.space2),
            Builder(
              builder: (context) {
                final (value, label) = _items[i];
                final isSelected = selected == value;
                return Semantics(
                  inMutuallyExclusiveGroup: true,
                  selected: isSelected,
                  button: true,
                  child: Material(
                    color: isSelected ? colors.surfaceBrand : colors.surface,
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: isSelected ? colors.borderBrand : colors.borderStrong,
                      ),
                    ),
                    child: InkWell(
                      customBorder: const StadiumBorder(),
                      onTap: enabled ? () => onSelected(value) : null,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 32), // list-mobile.css:25
                        padding: const EdgeInsets.symmetric(horizontal: VSpacing.space3),
                        alignment: Alignment.center,
                        child: Text(
                          label,
                          style: VTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 20 / 13,
                            color: isSelected ? colors.textBrand : colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
