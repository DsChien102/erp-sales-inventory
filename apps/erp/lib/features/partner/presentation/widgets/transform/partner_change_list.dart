import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

class PartnerChangeItem {
  const PartnerChangeItem(this.label, this.from, this.to);

  final String label;
  final String? from;
  final String to;
}

/// Danh sách "Sẽ thay đổi" ở cột phải bước 2 PT-11 web (`.w2-list`, Q12).
class PartnerChangeList extends StatelessWidget {
  const PartnerChangeList({super.key, required this.items});

  final List<PartnerChangeItem> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                items[i].label,
                style: VTypography.caption.copyWith(
                  fontSize: 12,
                  height: 18 / 12,
                  color: colors.textSecondary,
                ),
              ),
              Text.rich(
                TextSpan(
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                  children: [
                    if (items[i].from != null && items[i].from!.isNotEmpty) ...[
                      TextSpan(
                        text: items[i].from,
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: colors.textSecondary,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: colors.borderInput,
                        ),
                      ),
                      const TextSpan(text: ' → '),
                    ],
                    TextSpan(text: items[i].to),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
