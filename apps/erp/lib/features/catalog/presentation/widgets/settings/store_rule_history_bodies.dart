import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/product_settings_view.dart';
import '../../../logic/store_price_rule_change_history_state.dart';
import '../pcc/product_route_dialog.dart';
import 'settings_widgets.dart';

/// Thân hộp thoại SP-20 Lịch sử thay đổi khung giá trên web (Q27).
class StoreRuleHistoryWebBody extends StatelessWidget {
  const StoreRuleHistoryWebBody({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onLoadMore,
  });

  final StorePriceRuleChangeHistoryState state;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    final Widget body;
    if (state is StorePriceRuleChangeHistoryInitial ||
        state is StorePriceRuleChangeHistoryLoading) {
      body = SettingsStateBody.loading();
    } else if (state is StorePriceRuleChangeHistoryError) {
      body = SettingsStateBody.error(
        message: (state as StorePriceRuleChangeHistoryError).message,
        onRetry: onRetry,
      );
    } else if (state is StorePriceRuleChangeHistoryLoaded) {
      final loaded = state as StorePriceRuleChangeHistoryLoaded;
      final info = Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
          children: [
            VIcon(icon: VIcons.info, size: 16, color: colors.textSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Lịch sử chỉ ghi nhận các thay đổi khung giá cửa hàng.',
                style: VTypography.bodySmall.copyWith(
                  height: 20 / 13,
                  fontWeight: FontWeight.w500,
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      );

      if (loaded.items.isEmpty) {
        body = Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              info,
              SettingsStateBody.empty(
                icon: VIcons.history,
                message: 'Chưa có lịch sử thay đổi',
              ),
            ],
          ),
        );
      } else {
        body = NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.pixels >= notification.metrics.maxScrollExtent - 160) {
              onLoadMore();
            }
            return false;
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                info,
                SettingsTable(
                  header: SizedBox(
                    height: 36,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 13,
                            child: _headerText('Thời gian', colors),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 10,
                            child: _headerText(
                              'Giá niêm yết',
                              colors,
                              alignRight: true,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 10,
                            child: _headerText(
                              'Giá sàn',
                              colors,
                              alignRight: true,
                            ),
                          ),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: 100,
                            child: _headerText('Người làm', colors),
                          ),
                        ],
                      ),
                    ),
                  ),
                  body: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final entry in loaded.items) _WebHistoryRow(entry: entry),
                    ],
                  ),
                ),
                if (loaded.isLoadingMore)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      }
    } else {
      body = const SizedBox.shrink();
    }

    return ProductRouteDialog(
      title: 'Lịch sử thay đổi',
      body: body,
    );
  }

  Widget _headerText(
    String label,
    VColorScheme colors, {
    bool alignRight = false,
  }) {
    return Text(
      label,
      textAlign: alignRight ? TextAlign.right : TextAlign.left,
      style: VTypography.caption.copyWith(
        height: 18 / 12,
        fontWeight: FontWeight.w600,
        color: colors.textSecondary,
      ),
    );
  }
}

class _WebHistoryRow extends StatelessWidget {
  const _WebHistoryRow({required this.entry});

  final StorePriceRuleChangeHistoryEntryDto entry;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final ict = toIct(entry.occurredAt);
    final atText =
        '${ict.year}-${ict.month.toString().padLeft(2, '0')}-${ict.day.toString().padLeft(2, '0')} '
        '${ict.hour.toString().padLeft(2, '0')}:${ict.minute.toString().padLeft(2, '0')}';

    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 13,
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  atText,
                  style: VTypography.bodyDefault.copyWith(
                    height: 22 / 14,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (entry.isCurrent)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                    decoration: BoxDecoration(
                      color: colors.surfaceBrand,
                      borderRadius: BorderRadius.circular(VRadius.pill),
                    ),
                    child: Text(
                      'Hiện tại',
                      style: VTypography.caption.copyWith(
                        height: 18 / 12,
                        fontWeight: FontWeight.w600,
                        color: colors.textBrand,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 10,
            child: _WebRatioCell(
              before: entry.listMarkupBefore,
              after: entry.listMarkupAfter,
              plus: true,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 10,
            child: _WebRatioCell(
              before: entry.floorMarkupBefore,
              after: entry.floorMarkupAfter,
              plus: false,
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 100,
            child: Text(
              entry.actorDisplayName,
              style: VTypography.bodySmall.copyWith(
                height: 20 / 13,
                fontWeight: FontWeight.w500,
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WebRatioCell extends StatelessWidget {
  const _WebRatioCell({
    required this.before,
    required this.after,
    required this.plus,
  });

  final double? before;
  final double? after;
  final bool plus;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final afterText = after != null ? storeRulePercent(after!, plus: plus) : '—';
    final deltaText = after != null ? storeRuleDelta(before, after!, plus: plus) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          afterText,
          style: VTypography.bodyDefault.copyWith(
            height: 22 / 14,
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (deltaText != null)
          Text(
            deltaText,
            style: VTypography.caption.copyWith(
              height: 18 / 12,
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
      ],
    );
  }
}

/// Trang SP-20 Lịch sử thay đổi khung giá trên iPhone (Q27).
class StoreRuleHistoryMobileBody extends StatelessWidget {
  const StoreRuleHistoryMobileBody({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onLoadMore,
  });

  final StorePriceRuleChangeHistoryState state;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    final Widget body;
    if (state is StorePriceRuleChangeHistoryInitial ||
        state is StorePriceRuleChangeHistoryLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (state is StorePriceRuleChangeHistoryError) {
      body = SettingsStateBody.error(
        message: (state as StorePriceRuleChangeHistoryError).message,
        onRetry: onRetry,
      );
    } else if (state is StorePriceRuleChangeHistoryLoaded) {
      final loaded = state as StorePriceRuleChangeHistoryLoaded;
      if (loaded.items.isEmpty) {
        body = SettingsStateBody.empty(
          icon: VIcons.history,
          message: 'Chưa có lịch sử thay đổi',
        );
      } else {
        final groups = _groupByMonth(loaded.items);
        body = NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.pixels >= notification.metrics.maxScrollExtent - 160) {
              onLoadMore();
            }
            return false;
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (var gi = 0; gi < groups.length; gi++) ...[
                Padding(
                  padding: EdgeInsets.fromLTRB(4, gi == 0 ? 0 : 12, 4, 8),
                  child: Text(
                    groups[gi].monthLabel,
                    style: VTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                SettingsRowBlock(
                  children: [
                    for (final entry in groups[gi].entries) _MobileHistoryRow(entry: entry),
                  ],
                ),
              ],
              if (loaded.isLoadingMore)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
                child: Text(
                  'Chỉ ghi nhận các thay đổi khung giá cửa hàng.',
                  style: VTypography.caption.copyWith(
                    height: 17 / 12,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        );
      }
    } else {
      body = const SizedBox.shrink();
    }

    return VPageScaffold(
      title: 'Lịch sử thay đổi',
      showBackButton: true,
      body: body,
    );
  }

  List<({String monthLabel, List<StorePriceRuleChangeHistoryEntryDto> entries})> _groupByMonth(
    List<StorePriceRuleChangeHistoryEntryDto> items,
  ) {
    final result = <({String monthLabel, List<StorePriceRuleChangeHistoryEntryDto> entries})>[];
    final map = <String, List<StorePriceRuleChangeHistoryEntryDto>>{};
    for (final item in items) {
      final label = storeRuleHistoryMonth(item.occurredAt);
      final bucket = map.putIfAbsent(label, () {
        final list = <StorePriceRuleChangeHistoryEntryDto>[];
        result.add((monthLabel: label, entries: list));
        return list;
      });
      bucket.add(item);
    }
    return result;
  }
}

class _MobileHistoryRow extends StatelessWidget {
  const _MobileHistoryRow({required this.entry});

  final StorePriceRuleChangeHistoryEntryDto entry;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final ict = toIct(entry.occurredAt);
    final ddMm = '${ict.day.toString().padLeft(2, '0')}/${ict.month.toString().padLeft(2, '0')}';
    final hhMm = '${ict.hour.toString().padLeft(2, '0')}:${ict.minute.toString().padLeft(2, '0')}';

    final listValue =
        storeRuleDelta(
          entry.listMarkupBefore,
          entry.listMarkupAfter,
          plus: true,
        ) ??
        storeRulePercent(entry.listMarkupAfter, plus: true);
    final floorValue =
        storeRuleDelta(
          entry.floorMarkupBefore,
          entry.floorMarkupAfter,
          plus: false,
        ) ??
        storeRulePercent(entry.floorMarkupAfter);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ddMm,
                  style: TextStyle(
                    fontSize: 15, // t2.css:1536
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hhMm,
                  style: VTypography.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                if (entry.isCurrent) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: colors.successBg,
                      borderRadius: BorderRadius.circular(VRadius.pill),
                    ),
                    child: Text(
                      'Hiện tại',
                      style: VTypography.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.success,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _line(colors, 'Niêm yết', listValue),
                const SizedBox(height: 3),
                _line(colors, 'Sàn', floorValue),
                const SizedBox(height: 5),
                Text(
                  'Bởi: ${entry.actorDisplayName}',
                  style: VTypography.caption.copyWith(color: colors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(VColorScheme colors, String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 64,
          child: Text(
            label,
            style: VTypography.bodyDefault.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: VTypography.bodyDefault.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
