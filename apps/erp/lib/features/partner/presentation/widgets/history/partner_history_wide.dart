import 'package:erp/core/widgets/profile_block/profile_block.dart';
import 'package:erp/features/partner/logic/partner_change_history_state.dart';
import 'package:flutter/material.dart';

import 'partner_history_timeline.dart';

/// Thân lịch sử thao tác khổ web (Q17).
class PartnerHistoryWide extends StatelessWidget {
  const PartnerHistoryWide({
    super.key,
    required this.entries,
  });

  final List<PartnerChangeHistoryEntry> entries;

  @override
  Widget build(BuildContext context) {
    return PartnerHistoryTimeline(
      entries: entries,
      layout: ProfileBlockLayout.wide,
    );
  }
}
