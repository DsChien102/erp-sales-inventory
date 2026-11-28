import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../logic/partner_list_state.dart';

/// Nút chia đoạn lọc nhanh vai trò ở web (`.wp-seg`).
class PartnerRoleSegment extends StatelessWidget {
  const PartnerRoleSegment({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final PartnerRoleFilter? selected;
  final ValueChanged<PartnerRoleFilter?> onSelected;

  static const _items = <(PartnerRoleFilter?, String)>[
    (null, 'Tất cả'),
    (PartnerRoleFilter.customer, 'Khách hàng'),
    (PartnerRoleFilter.supplier, 'Nhà cung cấp'),
    (PartnerRoleFilter.both, 'KH & NCC'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      padding: const EdgeInsets.all(3), // list-web.css:40
      decoration: BoxDecoration(
        color: VColors.neutral200,
        borderRadius: BorderRadius.circular(VRadius.button),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < _items.length; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Builder(
              builder: (context) {
                final (value, label) = _items[i];
                final isSelected = selected == value;
                return Semantics(
                  inMutuallyExclusiveGroup: true,
                  selected: isSelected,
                  button: true,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(VRadius.r6),
                      onTap: () => onSelected(value),
                      child: Container(
                        height: 34, // list-web.css:41
                        padding: const EdgeInsets.symmetric(horizontal: VSpacing.space3),
                        alignment: Alignment.center,
                        decoration: isSelected
                            ? BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(VRadius.r6),
                                boxShadow: VShadows.e1,
                              )
                            : null,
                        child: Text(
                          label,
                          style: VTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isSelected ? colors.textBrand : colors.textSecondary,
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
