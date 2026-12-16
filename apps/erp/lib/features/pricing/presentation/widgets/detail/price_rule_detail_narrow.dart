import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../../../core/formatting/money_formatter.dart';
import '../../../data/models.dart';
import '../../../logic/price_rule_detail_state.dart';
import '../../../logic/price_rule_detail_view.dart';
import '../../../logic/price_rule_form_view.dart';
import '../history/price_rule_activity_dot.dart';
import '../price_rule_history_shared.dart';
import 'price_rule_effective_timeline.dart';
import 'price_rule_status_pill.dart';

/// Màn chi tiết giá riêng khổ iPhone (`.t4md`, `detail.js:102-156`, `t4.css:986-1075`, T4-F5 Q8).
class PriceRuleDetailNarrow extends StatelessWidget {
  const PriceRuleDetailNarrow({
    super.key,
    required this.state,
    required this.onBack,
    required this.onRetry,
    required this.onEdit,
    required this.onHistory,
    required this.onDisable,
    required this.onReenable,
    this.toastHostKey,
    this.initialAdvancedOpen = false,
  });

  final PriceRuleDetailState state;
  final VoidCallback onBack;
  final VoidCallback onRetry;
  final VoidCallback onEdit;
  final VoidCallback onHistory;
  final VoidCallback onDisable;
  final VoidCallback onReenable;
  final Key? toastHostKey;
  final bool initialAdvancedOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final loaded = switch (state) {
      PriceRuleDetailLoaded() => state as PriceRuleDetailLoaded,
      _ => null,
    };
    final actions = loaded == null
        ? null
        : priceRuleDetailActions(loaded.rule.availableActions);

    return ScaffoldMessenger(
      key: const Key('price_rule_detail_narrow'),
      child: Scaffold(
        key: toastHostKey,
        backgroundColor: colors.background,
        body: Column(
          children: [
            SafeArea(
              bottom: false,
              child: _TopBar(
                showEdit: actions?.edit ?? false,
                onBack: onBack,
                onEdit: onEdit,
              ),
            ),
            Expanded(
              child: _NarrowBody(
                state: state,
                onBack: onBack,
                onRetry: onRetry,
                onHistory: onHistory,
                onDisable: onDisable,
                initialAdvancedOpen: initialAdvancedOpen,
              ),
            ),
          ],
        ),
        bottomNavigationBar: actions != null && actions.reenable
            ? _ReenableFooter(onReenable: onReenable)
            : null,
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.showEdit,
    required this.onBack,
    required this.onEdit,
  });

  final bool showEdit;
  final VoidCallback onBack;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      height: 52, // t4.css:987
      padding: const EdgeInsets.symmetric(horizontal: 4), // t4.css:987
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'Quay lại',
            child: InkWell(
              key: const Key('btn_price_rule_detail_back'),
              onTap: onBack,
              borderRadius: BorderRadius.circular(VRadius.pill),
              child: SizedBox(
                width: 44, // t4.css:989
                height: 44, // t4.css:989
                child: Center(
                  child: VIcon(
                    icon: VIcons.arrowBack,
                    size: 22, // t4.css:989
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4), // t4.css:987
          Expanded(
            child: Text(
              'Giá riêng',
              style: VTypography.bodyDefault.copyWith(
                fontSize: 17, // t4.css:988
                height: 24 / 17, // t4.css:988
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ),
          if (showEdit)
            TextButton(
              key: const Key('btn_price_rule_detail_edit'),
              onPressed: onEdit,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 44), // t4.css:990
                padding: const EdgeInsets.symmetric(horizontal: 12), // t4.css:990
                foregroundColor: colors.textBrand,
              ),
              child: Text(
                'Sửa',
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 16, // t4.css:990
                  fontWeight: FontWeight.w700,
                  color: colors.textBrand,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NarrowBody extends StatelessWidget {
  const _NarrowBody({
    required this.state,
    required this.onBack,
    required this.onRetry,
    required this.onHistory,
    required this.onDisable,
    required this.initialAdvancedOpen,
  });

  final PriceRuleDetailState state;
  final VoidCallback onBack;
  final VoidCallback onRetry;
  final VoidCallback onHistory;
  final VoidCallback onDisable;
  final bool initialAdvancedOpen;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      PriceRuleDetailInitial() || PriceRuleDetailLoading() =>
        const _NarrowSkeleton(),
      PriceRuleDetailNotFound() => VEmptyState(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const VEmptyHeader(
              children: [
                VEmptyMedia(icon: VIcons.search),
                VEmptyTitle('Không tìm thấy'),
                VEmptyDescription(
                  'Mức giá riêng này không tồn tại hoặc đã bị xóa.',
                ),
              ],
            ),
            VEmptyContent(
              child: VButton(
                label: 'Về danh sách',
                variant: VButtonVariant.secondary,
                onPressed: onBack,
              ),
            ),
          ],
        ),
      ),
      PriceRuleDetailNoPermission() => const VEmptyState(
        child: VEmptyHeader(
          children: [
            VEmptyMedia(icon: VIcons.lock),
            VEmptyTitle('Không có quyền truy cập'),
            VEmptyDescription('Bạn không có quyền xem mức giá riêng này.'),
          ],
        ),
      ),
      PriceRuleDetailError(:final message) => VEmptyState(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            VEmptyHeader(
              children: [
                const VEmptyMedia(icon: VIcons.error),
                const VEmptyTitle('Đã xảy ra lỗi'),
                VEmptyDescription(message),
              ],
            ),
            VEmptyContent(
              child: VButton(
                key: const Key('btn_price_rule_detail_retry'),
                label: 'Thử lại',
                onPressed: onRetry,
              ),
            ),
          ],
        ),
      ),
      PriceRuleDetailLoaded(
        :final rule,
        :final recentActivities,
        :final recentFailed,
      ) =>
        _NarrowLoadedContent(
          rule: rule,
          recentActivities: recentActivities,
          recentFailed: recentFailed,
          onHistory: onHistory,
          onDisable: onDisable,
          initialAdvancedOpen: initialAdvancedOpen,
        ),
    };
  }
}

class _NarrowSkeleton extends StatelessWidget {
  const _NarrowSkeleton();

  @override
  Widget build(BuildContext context) {
    return const VSkeletonScope(
      key: Key('price_rule_detail_skeleton'),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 24), // t4.css:991,994
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VSkeleton(
              width: double.infinity,
              height: 220,
              borderRadius: VRadius.card,
            ),
            SizedBox(height: 16), // t4.css:994
            VSkeleton(
              width: double.infinity,
              height: 96,
              borderRadius: VRadius.card,
            ),
            SizedBox(height: 16), // t4.css:994
            VSkeleton(
              width: double.infinity,
              height: 180,
              borderRadius: VRadius.card,
            ),
          ],
        ),
      ),
    );
  }
}

class _NarrowLoadedContent extends StatelessWidget {
  const _NarrowLoadedContent({
    required this.rule,
    required this.recentActivities,
    required this.recentFailed,
    required this.onHistory,
    required this.onDisable,
    required this.initialAdvancedOpen,
  });

  final CustomerPriceRuleDetailDto rule;
  final List<CustomerPriceRuleActivityDto> recentActivities;
  final bool recentFailed;
  final VoidCallback onHistory;
  final VoidCallback onDisable;
  final bool initialAdvancedOpen;

  @override
  Widget build(BuildContext context) {
    final actions = priceRuleDetailActions(rule.availableActions);
    final off = rule.persistedStatus == CustomerPriceRuleStatus.disabled;
    final today = rule.serverToday ?? priceRuleToday();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), // t4.css:991
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HeroCard(rule: rule),
          if (off) ...[
            const _SectionCaption('Thông tin tắt'),
            _GroupCard(
              children: [
                _KvRow(
                  label: 'Người tắt',
                  value: rule.disabledByName ?? '—',
                ),
                _KvRow(
                  label: 'Thời gian',
                  value: rule.disabledAt == null
                      ? '—'
                      : PriceRuleHistoryShared.formatDateTime(rule.disabledAt!),
                  tabular: true,
                ),
                _KvRow(
                  label: 'Lý do',
                  value: priceRuleDisabledReasonText(rule.disabledReason),
                ),
              ],
            ),
          ],
          const _SectionCaption('Hiệu lực'),
          _GroupCard(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14, // t4.css:1036
                ),
                child: PriceRuleEffectiveTimeline(
                  from: rule.effectivePeriod.effectiveFrom,
                  to: rule.effectivePeriod.effectiveTo,
                  today: today,
                  off: off,
                ),
              ),
            ],
          ),
          if (actions.history) ...[
            const _SectionCaption('Lịch sử gần đây'),
            _HistoryGroup(
              recentActivities: recentActivities,
              recentFailed: recentFailed,
              onHistory: onHistory,
            ),
          ],
          if (actions.disable)
            _AdvancedSection(
              initialOpen: initialAdvancedOpen,
              onDisable: onDisable,
            ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.rule});

  final CustomerPriceRuleDetailDto rule;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final below = priceRuleIsBelowFloor(rule);
    final off = rule.persistedStatus == CustomerPriceRuleStatus.disabled;
    final issues = priceRuleReviewIssues(rule);
    final showReview = priceRuleShowsReview(rule);

    final listMoney = rule.validationOutcome.listPrice;
    final pctText = priceRulePercentVsListText(
      rule.price.amountMinor,
      listMoney?.amountMinor,
    );
    final floorInfo = priceRuleFloorText(rule, wide: false);

    return Container(
      margin: const EdgeInsets.only(top: 16), // t4.css:995
      padding: const EdgeInsets.all(16), // t4.css:995
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showReview) ...[
            _WarnBanner(issues: issues),
            const SizedBox(height: 14), // t4.css:996
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PriceRuleStatusPill(status: rule.derivedStatus),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  PriceRuleHistoryShared.sourceLabel(rule.sourceType),
                  style: VTypography.caption.copyWith(color: colors.textMuted),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10), // t4.css:1017
          Text(
            rule.customer.displayName,
            style: VTypography.headingH3.copyWith(
              fontSize: 18, // t4.css:1017
              height: 26 / 18, // t4.css:1017
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          Text(
            '${rule.productUnit.productName} · ${rule.productUnit.unitName}',
            style: VTypography.bodyDefault.copyWith(
              height: 20 / 14, // t4.css:1018
              color: colors.textSecondary,
            ),
          ),
          if (rule.customer.phone != null &&
              rule.customer.phone!.trim().isNotEmpty) ...[
            const SizedBox(height: 4), // t4.css:1019
            Row(
              children: [
                VIcon(
                  icon: VIcons.phone,
                  size: 13, // t4.css:1020
                  color: colors.textSecondary,
                ),
                const SizedBox(width: 6), // t4.css:1019
                Text(
                  rule.customer.phone!,
                  style: VTypography.bodySmall.copyWith(
                    height: 18 / 13, // t4.css:1019
                    color: colors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14), // t4.css:1021
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 12,
                  child: _PriceTile(
                    label: 'Giá riêng',
                    value: MoneyFormatter.format(
                      amountMinor: rule.price.amountMinor,
                      currencyCode: rule.price.currencyCode,
                    ),
                    isMain: true,
                    isDanger: below,
                    isOff: off,
                  ),
                ),
                const SizedBox(width: 8), // t4.css:1021
                Expanded(
                  flex: 10,
                  child: _PriceTile(
                    label: 'Niêm yết',
                    value: listMoney == null
                        ? '—'
                        : MoneyFormatter.format(
                            amountMinor: listMoney.amountMinor,
                            currencyCode: listMoney.currencyCode,
                          ),
                    sub: pctText,
                  ),
                ),
                const SizedBox(width: 8), // t4.css:1021
                Expanded(
                  flex: 10,
                  child: _PriceTile(
                    label: 'Giá sàn',
                    value: floorInfo.text,
                    isDanger: below,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WarnBanner extends StatelessWidget {
  const _WarnBanner({required this.issues});

  final List<String> issues;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12, // t4.css:996
        vertical: 10, // t4.css:996
      ),
      decoration: BoxDecoration(
        color: VColors.yellow50,
        borderRadius: BorderRadius.circular(10), // t4.css:996
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2), // t4.css:997
            child: VIcon(
              icon: VIcons.warning,
              size: 16, // t4.css:997
              color: colors.warning,
            ),
          ),
          const SizedBox(width: 10), // t4.css:996
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cần kiểm tra',
                  style: VTypography.bodySmall.copyWith(
                    height: 18 / 13, // t4.css:999
                    fontWeight: FontWeight.w700,
                    color: colors.warning,
                  ),
                ),
                for (final issue in issues) ...[
                  const SizedBox(height: 2), // t4.css:998
                  Text(
                    issue,
                    style: VTypography.caption.copyWith(
                      height: 16 / 12, // t4.css:1000
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceTile extends StatelessWidget {
  const _PriceTile({
    required this.label,
    required this.value,
    this.sub,
    this.isMain = false,
    this.isDanger = false,
    this.isOff = false,
  });

  final String label;
  final String value;
  final String? sub;
  final bool isMain;
  final bool isDanger;
  final bool isOff;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    final Color bg;
    final Color border;
    final Color valueColor;
    if (isMain) {
      if (isDanger) {
        bg = colors.dangerBg;
        border = colors.danger;
        valueColor = colors.danger;
      } else if (isOff) {
        bg = VColors.neutral50;
        border = colors.borderDefault;
        valueColor = colors.textSecondary;
      } else {
        bg = colors.surfaceBrand;
        border = colors.borderBrand;
        valueColor = colors.textBrand;
      }
    } else {
      bg = VColors.neutral50;
      border = colors.borderDefault;
      valueColor = isDanger ? colors.danger : colors.textPrimary;
    }

    return Container(
      padding: const EdgeInsets.all(10), // t4.css:1022
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(10), // t4.css:1022
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: VTypography.caption.copyWith(
              fontSize: 11, // t4.css:1025
              height: 14 / 11, // t4.css:1025
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 2), // t4.css:1022
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: VTypography.bodyDefaultMono.copyWith(
              fontSize: isMain ? 16 : 14, // t4.css:1026-1027
              height: 20 / (isMain ? 16 : 14),
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
          if (sub != null) ...[
            const SizedBox(height: 2), // t4.css:1022
            Text(
              sub!,
              style: VTypography.caption.copyWith(
                fontSize: 11, // t4.css:1029
                height: 14 / 11,
                color: colors.textMuted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionCaption extends StatelessWidget {
  const _SectionCaption(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 6), // t4.css:1034
        child: Text(
          title,
          style: VTypography.caption.copyWith(
            height: 16 / 12, // t4.css:1034
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(VRadius.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) Divider(height: 1, thickness: 1, color: colors.borderDefault),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _KvRow extends StatelessWidget {
  const _KvRow({
    required this.label,
    required this.value,
    this.tabular = false,
  });

  final String label;
  final String value;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48), // t4.css:1037
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16), // t4.css:1037
        child: Row(
          children: [
            Text(
              label,
              style: VTypography.bodyDefault.copyWith(
                height: 20 / 14, // t4.css:1039
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(width: 12), // t4.css:1037
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: VTypography.bodyDefault.copyWith(
                  height: 20 / 14, // t4.css:1040
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                  fontFeatures: tabular
                      ? const [FontFeature.tabularFigures()]
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryGroup extends StatelessWidget {
  const _HistoryGroup({
    required this.recentActivities,
    required this.recentFailed,
    required this.onHistory,
  });

  final List<CustomerPriceRuleActivityDto> recentActivities;
  final bool recentFailed;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return _GroupCard(
      children: [
        if (recentFailed)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), // t4.css:1066
            child: Text(
              'Không tải được lịch sử gần đây.',
              style: VTypography.bodySmall.copyWith(color: colors.textSecondary),
            ),
          )
        else if (recentActivities.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), // t4.css:1066
            child: Text(
              'Chưa có hoạt động nào.',
              style: VTypography.bodySmall.copyWith(color: colors.textSecondary),
            ),
          )
        else
          for (final a in recentActivities.take(3)) _RecentActivityRow(a),
        Material(
          color: Colors.transparent,
          child: InkWell(
            key: const Key('btn_price_rule_detail_history'),
            onTap: onHistory,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44), // t4.css:1067
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        'Xem tất cả lịch sử',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodyDefault.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.textBrand,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4), // t4.css:1067
                    VIcon(
                      icon: VIcons.chevronRight,
                      size: 16, // t4.css:1068
                      color: colors.textBrand,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RecentActivityRow extends StatelessWidget {
  const _RecentActivityRow(this.activity);

  final CustomerPriceRuleActivityDto activity;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final summary = priceRuleRecentLine(activity);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // t4.css:1057
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PriceRuleActivityDot(activity.activityType),
          const SizedBox(width: 12), // t4.css:1057
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  PriceRuleHistoryShared.activityLabelDetail(
                    activity.activityType,
                  ),
                  style: VTypography.bodyDefault.copyWith(
                    height: 20 / 14, // t4.css:1064
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                if (summary.isNotEmpty) ...[
                  const SizedBox(height: 2), // t4.css:1063
                  Text(
                    summary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VTypography.bodySmall.copyWith(
                      height: 18 / 13, // t4.css:1065
                      color: colors.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                VDateTime.date(VDateTime.toIct(activity.createdAt)),
                style: VTypography.caption.copyWith(
                  height: 16 / 12, // t4.css:1066
                  color: colors.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                activity.actor.displayName,
                style: VTypography.caption.copyWith(
                  fontSize: 11, // t4.css:1067
                  height: 14 / 11,
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdvancedSection extends StatefulWidget {
  const _AdvancedSection({
    required this.initialOpen,
    required this.onDisable,
  });

  final bool initialOpen;
  final VoidCallback onDisable;

  @override
  State<_AdvancedSection> createState() => _AdvancedSectionState();
}

class _AdvancedSectionState extends State<_AdvancedSection> {
  late bool _open = widget.initialOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      margin: const EdgeInsets.only(top: 20), // t4.css:1069
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(VRadius.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              expanded: _open,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const Key('btn_price_rule_detail_advanced'),
                  onTap: () => setState(() => _open = !_open),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48), // t4.css:1070
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16), // t4.css:1070
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Nâng cao',
                            style: VTypography.bodyDefault.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                            ),
                          ),
                          AnimatedRotation(
                            turns: _open ? 0.5 : 0,
                            duration: const Duration(milliseconds: 180),
                            child: VIcon(
                              icon: VIcons.chevronDown,
                              size: 16, // t4.css:1071
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_open) ...[
              Divider(height: 1, thickness: 1, color: colors.borderDefault),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const Key('btn_price_rule_disable'),
                  onTap: widget.onDisable,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14), // t4.css:1072
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2), // t4.css:1073
                          child: VIcon(
                            icon: VIcons.powerOff,
                            size: 18, // t4.css:1073
                            color: colors.danger,
                          ),
                        ),
                        const SizedBox(width: 12), // t4.css:1072
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tắt giá riêng',
                                style: VTypography.bodyDefault.copyWith(
                                  height: 20 / 14, // t4.css:1074
                                  fontWeight: FontWeight.w600,
                                  color: colors.danger,
                                ),
                              ),
                              const SizedBox(height: 2), // t4.css:1073
                              Text(
                                'Không áp dụng cho đơn hàng mới. Lịch sử vẫn được giữ.',
                                style: VTypography.caption.copyWith(
                                  height: 16 / 12, // t4.css:1075
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReenableFooter extends StatelessWidget {
  const _ReenableFooter({required this.onReenable});

  final VoidCallback onReenable;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16, // t4.css:1076
            vertical: 10, // t4.css:1076
          ),
          child: SizedBox(
            height: 48, // t4.css:1077
            child: VButton(
              key: const Key('btn_price_rule_reenable'),
              label: 'Bật lại giá riêng',
              variant: VButtonVariant.primary,
              fullWidth: true,
              onPressed: onReenable,
            ),
          ),
        ),
      ),
    );
  }
}
