import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/product_change_history_state.dart';
import '../../utils/product_change_history_formatters.dart';

/// SP-22. [compact] = iPhone: dòng thời gian theo ngày (`historyTimeline`);
/// ngược lại là bảng 4 cột trong hộp thoại web (`historyDialog`).
class ProductChangeHistoryView extends StatelessWidget {
  const ProductChangeHistoryView({
    super.key,
    required this.state,
    required this.controller,
    required this.onRetry,
    required this.compact,
  });

  final ProductChangeHistoryState state;
  final ScrollController controller;
  final VoidCallback onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    if (state.status == ProductChangeHistoryStatus.initial ||
        state.status == ProductChangeHistoryStatus.loading && state.items.isEmpty) {
      return _centered(const CircularProgressIndicator());
    }
    if (state.status == ProductChangeHistoryStatus.failure && state.items.isEmpty) {
      return _centered(
        Column(
          mainAxisSize: MainAxisSize.min,
          spacing: VSpacing.space4,
          children: [
            VIcon(icon: VIcons.error, size: 48, color: colors.danger),
            _stateText(context, state.errorMessage ?? 'Đã xảy ra lỗi'),
            VButton(label: 'Thử lại', variant: VButtonVariant.secondary, onPressed: onRetry),
          ],
        ),
      );
    }
    if (state.items.isEmpty) {
      return _centered(
        Column(
          mainAxisSize: MainAxisSize.min,
          spacing: VSpacing.space4,
          children: [
            VIcon(icon: VIcons.history, size: 48, color: colors.textMuted),
            _stateText(context, 'Chưa có lịch sử thay đổi nào'),
          ],
        ),
      );
    }
    return compact ? _timeline(context) : _table(context);
  }

  Widget _centered(Widget child) => Center(
    heightFactor: compact ? null : 1,
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: VSpacing.space6,
        vertical: VSpacing.space12,
      ),
      child: child,
    ),
  );

  Widget _stateText(BuildContext context, String text) => Text(
    text,
    textAlign: TextAlign.center,
    style: VTypography.bodyDefault.copyWith(
      color: context.vColors.textSecondary,
      fontWeight: FontWeight.w500,
    ),
  );

  static const _loader = Padding(
    padding: EdgeInsets.all(VSpacing.space4),
    child: Center(child: CircularProgressIndicator()),
  );

  Widget _timeline(BuildContext context) {
    final colors = context.vColors;
    final days = <(String, List<ProductChangeHistoryEntryDto>)>[];
    for (final entry in state.items) {
      final day = productHistoryDay(entry.occurredAt);
      if (days.isEmpty || days.last.$1 != day) days.add((day, []));
      days.last.$2.add(entry);
    }

    return ListView.builder(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(VSpacing.space4),
      itemCount: days.length + (state.hasReachedMax ? 0 : 1),
      itemBuilder: (context, index) {
        if (index >= days.length) return _loader;
        final (day, entries) = days[index];
        return Padding(
          padding: EdgeInsets.only(top: index == 0 ? 0 : VSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, VSpacing.space2),
                child: Text(
                  day,
                  style: VTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border.all(color: colors.borderDefault),
                  borderRadius: BorderRadius.circular(VRadius.r12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < entries.length; i++) ...[
                      if (i > 0) Divider(height: 1, thickness: 1, color: colors.borderDefault),
                      _TimelineEntry(entry: entries[i]),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _table(BuildContext context) {
    final colors = context.vColors;
    final headStyle = VTypography.caption.copyWith(
      color: colors.textSecondary,
      fontWeight: FontWeight.w600,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: VSpacing.space6, vertical: 8),
          decoration: BoxDecoration(
            color: VColors.neutral50,
            border: Border(bottom: BorderSide(color: colors.borderDefault)),
          ),
          child: _TableRow(
            time: Text('Thời gian', style: headStyle),
            change: Text('Thay đổi', style: headStyle),
            detail: Text('Chi tiết', style: headStyle),
            actor: Text('Người làm', style: headStyle),
          ),
        ),
        Flexible(
          child: ListView.builder(
            controller: controller,
            itemCount: state.items.length + (state.hasReachedMax ? 0 : 1),
            itemBuilder: (context, index) {
              if (index >= state.items.length) return _loader;
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: VSpacing.space6,
                  vertical: VSpacing.space3,
                ),
                decoration: index == 0
                    ? null
                    : BoxDecoration(
                        border: Border(top: BorderSide(color: colors.borderDefault)),
                      ),
                child: _tableEntry(context, state.items[index]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _tableEntry(BuildContext context, ProductChangeHistoryEntryDto entry) {
    final colors = context.vColors;
    final meta = VTypography.bodySmall.copyWith(
      color: colors.textSecondary,
      fontWeight: FontWeight.w500,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final band = _bandOf(entry);
    final value = productHistoryValueText(entry);
    final reason = entry.reason;
    final hasReason = reason != null && reason.isNotEmpty;

    return _TableRow(
      time: Text(formatProductChangeHistoryDateTime(entry.occurredAt), style: meta),
      change: Text(
        _titleOf(entry),
        style: VTypography.bodyDefault.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      detail: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          if (band != null) ...[
            for (final (label, text) in _bandRows(band))
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: VSpacing.space4,
                children: [
                  SizedBox(width: 88, child: Text(label, style: meta)),
                  Expanded(
                    child: Text(
                      text,
                      style: meta.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            Text(
              _causeOf(band),
              style: VTypography.caption.copyWith(color: colors.textSecondary),
            ),
          ] else ...[
            if (value.isNotEmpty) Text(value, style: meta),
            if (hasReason)
              Text(
                'Lý do: $reason',
                style: VTypography.caption.copyWith(
                  color: colors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            if (value.isEmpty && !hasReason)
              Text('—', style: meta.copyWith(color: colors.textMuted)),
          ],
        ],
      ),
      actor: Text(entry.actorDisplayName, style: meta),
    );
  }
}

/// Giá ẩn thì không lộ chi tiết khung giá.
ProductPriceBandHistoryChangeDto? _bandOf(ProductChangeHistoryEntryDto entry) =>
    entry.isSensitiveMasked ? null : entry.priceBandChange;

String _titleOf(ProductChangeHistoryEntryDto entry) {
  final band = _bandOf(entry);
  if (band != null) {
    return band.before == null
        ? 'Tạo khung giá — ${band.unitName}'
        : 'Cập nhật khung giá — ${band.unitName}';
  }
  return formatProductChangeHistorySummary(summary: entry.summary, changeType: entry.changeType);
}

List<(String, String)> _bandRows(ProductPriceBandHistoryChangeDto band) {
  final before = band.before;
  String money(int? value) => formatProductPriceBandHistoryMoney(value, band.currency);
  return [
    (
      'Cách tính',
      '${formatProductPriceBandSourceType(before?.sourceType)} → '
          '${formatProductPriceBandSourceType(band.after.sourceType)}',
    ),
    ('Giá niêm yết', '${money(before?.listPrice)} → ${money(band.after.listPrice)}'),
    ('Giá sàn', '${money(before?.floorPrice)} → ${money(band.after.floorPrice)}'),
  ];
}

String _causeOf(ProductPriceBandHistoryChangeDto band) =>
    'Nguyên nhân: ${formatProductPriceBandHistoryTrigger(band.trigger)}';

/// Cột 132 · 200 · 1fr · 88, khe 16.
class _TableRow extends StatelessWidget {
  const _TableRow({
    required this.time,
    required this.change,
    required this.detail,
    required this.actor,
  });

  final Widget time;
  final Widget change;
  final Widget detail;
  final Widget actor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: VSpacing.space4,
      children: [
        SizedBox(width: 132, child: time),
        SizedBox(width: 200, child: change),
        Expanded(child: detail),
        SizedBox(width: 88, child: actor),
      ],
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({required this.entry});

  final ProductChangeHistoryEntryDto entry;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final band = _bandOf(entry);
    final value = productHistoryValueText(entry);
    final reason = entry.reason;
    final secondary = VTypography.bodySmall.copyWith(color: colors.textSecondary);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 40),
            child: Text(
              productHistoryTime(entry.occurredAt),
              style: secondary.copyWith(
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6, right: 4),
            decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                Text(
                  _titleOf(entry),
                  style: VTypography.bodyDefault.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (band != null) ...[
                  for (final (label, text) in _bandRows(band))
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: VSpacing.space3,
                      children: [
                        Text(label, style: secondary),
                        Expanded(
                          child: Text(
                            text,
                            textAlign: TextAlign.right,
                            style: VTypography.bodySmall.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  Text(
                    _causeOf(band),
                    style: VTypography.caption.copyWith(color: colors.textSecondary),
                  ),
                ] else ...[
                  if (value.isNotEmpty) Text(value, style: secondary),
                  if (reason != null && reason.isNotEmpty)
                    Text('Lý do: $reason', style: secondary.copyWith(fontStyle: FontStyle.italic)),
                ],
                Text(
                  'bởi ${entry.actorDisplayName}',
                  style: VTypography.caption.copyWith(color: colors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
