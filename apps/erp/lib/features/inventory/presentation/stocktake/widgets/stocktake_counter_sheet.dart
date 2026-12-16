import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:flutter/material.dart';

/// Sheet chọn người đếm trên iPhone (Q16).
Future<String?> showStocktakeCounterSheet(
  BuildContext context, {
  required List<StocktakeMember> members,
  required String selectedUserId,
}) {
  return showVAdaptiveSheet<String>(
    context: context,
    title: 'Người đếm',
    child: Padding(
      padding: const EdgeInsets.all(VSpacing.space4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < members.length; i++) ...[
            if (i > 0) const SizedBox(height: VSpacing.space2),
            VListRow(
              title: members[i].name,
              subtitle: members[i].roleLabel.isEmpty
                  ? null
                  : members[i].roleLabel,
              trailing: members[i].userId == selectedUserId
                  ? VIcon(
                      icon: VIcons.check,
                      size: 20,
                      color: context.vColors.primary,
                    )
                  : null,
              onTap: () => Navigator.of(context).pop(members[i].userId),
            ),
          ],
        ],
      ),
    ),
  );
}
