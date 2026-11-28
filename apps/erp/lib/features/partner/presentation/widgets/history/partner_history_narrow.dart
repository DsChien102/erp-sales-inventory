import 'package:erp/core/widgets/profile_block/profile_block.dart';
import 'package:erp/features/partner/logic/partner_change_history_state.dart';
import 'package:flutter/material.dart';

import 'partner_history_timeline.dart';

/// Thân lịch sử thao tác khổ iPhone (Q17).
class PartnerHistoryNarrow extends StatelessWidget {
  const PartnerHistoryNarrow({
    super.key,
    required this.entries,
    required this.onRefresh,
  });

  final List<PartnerChangeHistoryEntry> entries;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: PartnerHistoryTimeline(
        entries: entries,
        layout: ProfileBlockLayout.narrow,
      ),
    );
  }
}
