import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/widgets/profile_block/profile_block.dart';
import 'package:erp/features/partner/data/models/partner_action_log.dart';
import 'package:erp/features/partner/logic/partner_action_log_diff.dart';
import 'package:erp/features/partner/logic/partner_change_history_state.dart';
import 'package:flutter/material.dart';

String partnerHistoryMonth(DateTime at) {
  final ict = VDateTime.toIct(at);
  return 'Tháng ${ict.month}/${ict.year}';
}

String partnerHistoryShortAt(DateTime at) {
  final ict = VDateTime.toIct(at);
  final d = ict.day.toString().padLeft(2, '0');
  final m = ict.month.toString().padLeft(2, '0');
  final h = ict.hour.toString().padLeft(2, '0');
  final min = ict.minute.toString().padLeft(2, '0');
  return '$d/$m · $h:$min';
}

String partnerHistoryLongAt(DateTime at) {
  final ict = VDateTime.toIct(at);
  final y = ict.year.toString().padLeft(4, '0');
  final m = ict.month.toString().padLeft(2, '0');
  final d = ict.day.toString().padLeft(2, '0');
  final h = ict.hour.toString().padLeft(2, '0');
  final min = ict.minute.toString().padLeft(2, '0');
  return '$y-$m-$d $h:$min';
}

VIcons partnerHistoryIcon(PartnerActionType t) => switch (t) {
      PartnerActionType.create => VIcons.addCircle,
      PartnerActionType.update => VIcons.edit,
      PartnerActionType.addContact => VIcons.personAdd,
      PartnerActionType.removeContact => VIcons.personRemove,
      PartnerActionType.transform => VIcons.apartment,
      PartnerActionType.deactivate => VIcons.pause,
      PartnerActionType.reactivate => VIcons.power,
      PartnerActionType.delete => VIcons.delete,
    };

class _MonthGroup {
  const _MonthGroup(this.month, this.entries);

  final String month;
  final List<PartnerChangeHistoryEntry> entries;
}

List<_MonthGroup> _groupByMonth(List<PartnerChangeHistoryEntry> entries) {
  final groups = <_MonthGroup>[];
  for (final e in entries) {
    final m = partnerHistoryMonth(e.occurredAt);
    if (groups.isEmpty || groups.last.month != m) {
      groups.add(_MonthGroup(m, [e]));
    } else {
      groups.last.entries.add(e);
    }
  }
  return groups;
}

/// Dòng thời gian lịch sử thao tác nhóm theo tháng (Q17).
class PartnerHistoryTimeline extends StatelessWidget {
  const PartnerHistoryTimeline({
    super.key,
    required this.entries,
    required this.layout,
  });

  final List<PartnerChangeHistoryEntry> entries;
  final ProfileBlockLayout layout;

  @override
  Widget build(BuildContext context) {
    final groups = _groupByMonth(entries);

    if (layout == ProfileBlockLayout.narrow) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          for (final group in groups) ...[
            SliverPersistentHeader(
              pinned: true,
              delegate: _StickyMonthHeaderDelegate(group.month),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              sliver: SliverList.builder(
                itemCount: group.entries.length,
                itemBuilder: (context, index) => _TimelineEntryTile(
                  entry: group.entries[index],
                  layout: layout,
                  isFirst: index == 0,
                  isLast: index == group.entries.length - 1,
                ),
              ),
            ),
          ],
          const SliverPadding(padding: EdgeInsets.only(bottom: 16)),
        ],
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var g = 0; g < groups.length; g++) ...[
                if (g > 0) const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    groups[g].month,
                    style: VTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.vColors.textSecondary,
                    ),
                  ),
                ),
                for (var i = 0; i < groups[g].entries.length; i++)
                  _TimelineEntryTile(
                    entry: groups[g].entries[i],
                    layout: layout,
                    isFirst: i == 0,
                    isLast: i == groups[g].entries.length - 1,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StickyMonthHeaderDelegate extends SliverPersistentHeaderDelegate {
  _StickyMonthHeaderDelegate(this.month);

  final String month;

  @override
  double get minExtent => 40;

  @override
  double get maxExtent => 40;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final colors = context.vColors;
    return Container(
      height: 40,
      color: colors.background,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      alignment: Alignment.centerLeft,
      child: Text(
        month,
        style: VTypography.bodySmall.copyWith(
          fontWeight: FontWeight.w700,
          color: colors.textSecondary,
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _StickyMonthHeaderDelegate oldDelegate) =>
      oldDelegate.month != month;
}

class _TimelineEntryTile extends StatelessWidget {
  const _TimelineEntryTile({
    required this.entry,
    required this.layout,
    required this.isFirst,
    required this.isLast,
  });

  final PartnerChangeHistoryEntry entry;
  final ProfileBlockLayout layout;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isWide = layout == ProfileBlockLayout.wide;
    final actionType = PartnerActionType.parse(entry.changeType);
    final isWarning =
        actionType == PartnerActionType.deactivate || actionType == PartnerActionType.delete;
    final isCreateOrReactivate = actionType == PartnerActionType.create ||
        actionType == PartnerActionType.reactivate ||
        actionType == PartnerActionType.addContact ||
        actionType == PartnerActionType.transform;

    final Color dotBg;
    final Color dotFg;
    if (isWarning) {
      dotBg = colors.warningBg;
      dotFg = colors.warning;
    } else if (!isWide && isCreateOrReactivate) {
      dotBg = colors.successBg;
      dotFg = colors.primary;
    } else {
      dotBg = isWide ? colors.surface : VColors.neutral150;
      dotFg = colors.textSecondary;
    }

    final reason = entry.reason?.trim() ?? '';
    final timeText = isWide
        ? partnerHistoryLongAt(entry.occurredAt)
        : partnerHistoryShortAt(entry.occurredAt);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 32,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                if (!isFirst || !isLast)
                  Positioned(
                    top: isFirst ? 16 : 0,
                    bottom: isLast ? null : 0,
                    height: isLast ? 16 : null,
                    width: isWide ? 1 : 2,
                    child: ColoredBox(
                      color: isWide ? colors.borderStrong : colors.borderDefault,
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.only(top: isWide ? 0 : 6),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: dotBg,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isWide
                            ? (isWarning ? colors.warning.withValues(alpha: 0.4) : colors.borderStrong)
                            : colors.background,
                        width: isWide ? 1 : 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: VIcon(
                      icon: partnerHistoryIcon(actionType),
                      size: 16,
                      color: dotFg,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: isWide ? 16 : 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                top: isWide ? 0 : 6,
                bottom: isWide ? 16 : 6,
              ),
              child: Container(
                key: Key('partner_change_history_entry_${entry.id}'),
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 16 : 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(VRadius.card),
                  border: Border.all(color: colors.borderStrong),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Text(
                            entry.summary,
                            style: VTypography.bodyDefault.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          timeText,
                          style: VTypography.caption.copyWith(
                            fontFamily: VTypography.monoFontFamily,
                            fontWeight: FontWeight.w500,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    if (entry.changes.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      for (var i = 0; i < entry.changes.length; i++) ...[
                        if (i > 0) SizedBox(height: isWide ? 4 : 6),
                        _ChangeRow(
                          key: Key('partner_change_${entry.id}_$i'),
                          change: entry.changes[i],
                          isWide: isWide,
                        ),
                      ],
                    ],
                    if (reason.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Lý do: $reason',
                        style: VTypography.bodySmall.copyWith(
                          fontStyle: FontStyle.italic,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        VIcon(icon: VIcons.person, size: 13, color: colors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          'bởi ',
                          style: VTypography.caption.copyWith(color: colors.textSecondary),
                        ),
                        Text(
                          entry.actorDisplayName,
                          style: VTypography.caption.copyWith(
                            fontFamily: VTypography.monoFontFamily,
                            fontWeight: FontWeight.w500,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChangeRow extends StatelessWidget {
  const _ChangeRow({
    super.key,
    required this.change,
    required this.isWide,
  });

  final PartnerFieldChange change;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final tagBg = isWide ? colors.surfaceAlt : VColors.neutral150;

    Widget valueWidget = switch (change.kind) {
      PartnerFieldChangeKind.added => Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              change.after,
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            _SmallTag(label: 'Thêm mới', bg: tagBg, fg: colors.textSecondary),
          ],
        ),
      PartnerFieldChangeKind.removed => Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              change.before,
              style: VTypography.bodySmall.copyWith(
                color: colors.textSecondary,
                decoration: TextDecoration.lineThrough,
              ),
            ),
            _SmallTag(label: 'Đã xóa', bg: tagBg, fg: colors.textSecondary),
          ],
        ),
      PartnerFieldChangeKind.modified => Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              change.before,
              style: VTypography.bodySmall.copyWith(
                color: colors.textSecondary,
                decoration: TextDecoration.lineThrough,
              ),
            ),
            VIcon(icon: VIcons.arrowRight, size: 13, color: colors.textMuted),
            Text(
              change.after,
              style: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
    };

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              change.label,
              style: VTypography.bodySmall.copyWith(color: colors.textSecondary),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(child: valueWidget),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          change.label,
          style: VTypography.caption.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        valueWidget,
      ],
    );
  }
}

class _SmallTag extends StatelessWidget {
  const _SmallTag({required this.label, required this.bg, required this.fg});

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(VRadius.pill),
      ),
      child: Text(
        label,
        style: VTypography.caption.copyWith(
          fontSize: 11,
          height: 16 / 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
