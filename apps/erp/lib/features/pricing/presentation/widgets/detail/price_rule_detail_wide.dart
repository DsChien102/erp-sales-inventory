import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../../../core/formatting/money_formatter.dart';
import '../../../data/models.dart';
import '../../../logic/price_rule_detail_state.dart';
import '../../../logic/price_rule_detail_view.dart';
import '../../../logic/price_rule_form_view.dart';
import '../form/pricing_dialog_frame.dart';
import '../price_rule_history_shared.dart';
import '../price_rule_status_badge.dart';

/// Màn chi tiết giá riêng khổ web trong hộp 760 (`.t4dd`, `detail-web.js:15-86`, `t4.css:667-711`, T4-F5 Q10).
class PriceRuleDetailWide extends StatelessWidget {
  const PriceRuleDetailWide({
    super.key,
    required this.state,
    required this.onBack,
    required this.onRetry,
    required this.onEdit,
    required this.onHistory,
    required this.onDisable,
    required this.onReenable,
  });

  final PriceRuleDetailState state;
  final VoidCallback onBack;
  final VoidCallback onRetry;
  final VoidCallback onEdit;
  final VoidCallback onHistory;
  final VoidCallback onDisable;
  final VoidCallback onReenable;

  @override
  Widget build(BuildContext context) {
    final loaded = switch (state) {
      PriceRuleDetailLoaded() => state as PriceRuleDetailLoaded,
      _ => null,
    };

    return PricingDialogFrame(
      key: const Key('price_rule_detail_wide'),
      title: 'Chi tiết giá riêng',
      subtitle: loaded?.rule.customer.displayName,
      onClose: onBack,
      bodyPadding: const EdgeInsets.fromLTRB(24, 18, 24, 22), // t4.css:664
      body: _WideBody(
        state: state,
        onRetry: onRetry,
        onHistory: onHistory,
      ),
      footer: loaded == null || loaded.rule.availableActions.isEmpty
          ? null
          : _WideFooter(
              actions: loaded.rule.availableActions,
              onHistory: onHistory,
              onDisable: onDisable,
              onReenable: onReenable,
              onEdit: onEdit,
            ),
    );
  }
}

class _WideBody extends StatelessWidget {
  const _WideBody({
    required this.state,
    required this.onRetry,
    required this.onHistory,
  });

  final PriceRuleDetailState state;
  final VoidCallback onRetry;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      PriceRuleDetailInitial() || PriceRuleDetailLoading() =>
        const _WideSkeleton(),
      PriceRuleDetailNotFound() => const _CenteredEmpty(
        icon: VIcons.search,
        title: 'Không tìm thấy',
        description: 'Mức giá riêng này không tồn tại hoặc đã bị xóa.',
      ),
      PriceRuleDetailNoPermission() => const _CenteredEmpty(
        icon: VIcons.lock,
        title: 'Không có quyền truy cập',
        description: 'Bạn không có quyền xem mức giá riêng này.',
      ),
      PriceRuleDetailError(:final message) => _CenteredEmpty(
        icon: VIcons.error,
        title: 'Đã xảy ra lỗi',
        description: message,
        action: VButton(
          key: const Key('btn_price_rule_detail_retry'),
          label: 'Thử lại',
          onPressed: onRetry,
        ),
      ),
      PriceRuleDetailLoaded(
        :final rule,
        :final recentActivities,
        :final recentFailed,
      ) =>
        _WideLoadedContent(
          rule: rule,
          recentActivities: recentActivities,
          recentFailed: recentFailed,
          onHistory: onHistory,
        ),
    };
  }
}

class _CenteredEmpty extends StatelessWidget {
  const _CenteredEmpty({
    required this.icon,
    required this.title,
    required this.description,
    this.action,
  });

  final VIcons icon;
  final String title;
  final String description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 40, 0, 48), // t4.css:702
      child: Center(
        child: VEmptyState(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              VEmptyHeader(
                children: [
                  VEmptyMedia(icon: icon),
                  VEmptyTitle(title),
                  VEmptyDescription(description),
                ],
              ),
              if (action != null) ...[
                const SizedBox(height: 24), // detail-web.js:70
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WideSkeleton extends StatelessWidget {
  const _WideSkeleton();

  @override
  Widget build(BuildContext context) {
    return const VSkeletonScope(
      key: Key('price_rule_detail_skeleton'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VSkeleton(width: double.infinity, height: 72, borderRadius: 8), // t4.css:703
          SizedBox(height: 20), // t4.css:703
          Row(
            children: [
              Expanded(
                child: VSkeleton(
                  width: double.infinity,
                  height: 140,
                  borderRadius: 8,
                ),
              ),
              SizedBox(width: 28), // t4.css:675
              Expanded(
                child: VSkeleton(
                  width: double.infinity,
                  height: 140,
                  borderRadius: 8,
                ),
              ),
            ],
          ),
          SizedBox(height: 20), // t4.css:703
          VSkeleton(width: double.infinity, height: 120, borderRadius: 8),
        ],
      ),
    );
  }
}

class _WideLoadedContent extends StatelessWidget {
  const _WideLoadedContent({
    required this.rule,
    required this.recentActivities,
    required this.recentFailed,
    required this.onHistory,
  });

  final CustomerPriceRuleDetailDto rule;
  final List<CustomerPriceRuleActivityDto> recentActivities;
  final bool recentFailed;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final actions = priceRuleDetailActions(rule.availableActions);
    final off = rule.persistedStatus == CustomerPriceRuleStatus.disabled;
    final below = priceRuleIsBelowFloor(rule);
    final showReview = priceRuleShowsReview(rule);
    final issues = priceRuleReviewIssues(rule);

    final listMoney = rule.validationOutcome.listPrice;
    final diffMinor = listMoney == null
        ? null
        : rule.price.amountMinor - listMoney.amountMinor;
    final floorInfo = priceRuleFloorText(rule, wide: true);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showReview || off) ...[
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showReview)
                VBanner(
                  tone: VComponentTone.warning,
                  title: 'Cần kiểm tra',
                  description: issues.map((i) => '• $i').join('\n'),
                ),
              if (showReview && off) const SizedBox(height: 8), // t4.css:666
              if (off)
                const VBanner(
                  tone: VComponentTone.info,
                  title: 'Giá riêng đã tắt',
                  description: 'Không áp dụng cho đơn hàng mới.',
                ),
            ],
          ),
          const SizedBox(height: 20), // t4.css:664
        ],
        Container(
          padding: const EdgeInsets.only(bottom: 16), // t4.css:667
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.borderDefault)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Giá riêng',
                    style: VTypography.caption.copyWith(
                      height: 18 / 12, // t4.css:669
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8, // t4.css:668
                    children: [
                      Text(
                        MoneyFormatter.format(
                          amountMinor: rule.price.amountMinor,
                          currencyCode: rule.price.currencyCode,
                        ),
                        style: VTypography.bodyDefaultMono.copyWith(
                          fontSize: 28, // t4.css:670
                          height: 40 / 28, // t4.css:670
                          fontWeight: FontWeight.w700,
                          color: below ? colors.danger : colors.textPrimary,
                        ),
                      ),
                      Text(
                        '/ ${rule.productUnit.unitName}',
                        style: VTypography.bodyDefault.copyWith(
                          fontWeight: FontWeight.w500,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 16), // t4.css:667
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${rule.productUnit.productName} · ${rule.productUnit.unitName}',
                      textAlign: TextAlign.right,
                      style: VTypography.bodyDefault.copyWith(
                        height: 22 / 14, // t4.css:674
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6), // t4.css:673
                    PriceRuleStatusBadge(status: rule.derivedStatus),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20), // t4.css:664
        _Grid2(
          left: _Section(
            title: 'Thông tin giá',
            child: _Dl(
              rows: [
                _KvItem(
                  label: 'Giá niêm yết',
                  value: listMoney == null
                      ? '—'
                      : MoneyFormatter.format(
                          amountMinor: listMoney.amountMinor,
                          currencyCode: listMoney.currencyCode,
                        ),
                  isMono: listMoney != null,
                ),
                _KvItem(
                  label: 'Giá sàn',
                  value: floorInfo.text,
                  isMono: floorInfo.money,
                  isPlain: !floorInfo.money,
                ),
                _KvItem(
                  label: 'Chênh lệch',
                  value: diffMinor == null
                      ? '—'
                      : signedDiff(
                          diffMinor,
                          listMoney!.amountMinor,
                          currencyCode: rule.price.currencyCode,
                        ),
                  isMono: diffMinor != null,
                ),
              ],
            ),
          ),
          right: _Section(
            title: 'Hiệu lực & nguồn',
            child: _Dl(
              rows: [
                _KvItem(
                  label: 'Từ ngày',
                  value: VDateTime.date(rule.effectivePeriod.effectiveFrom),
                  isMono: true,
                ),
                _KvItem(
                  label: 'Đến ngày',
                  value: rule.effectivePeriod.effectiveTo == null
                      ? 'Không giới hạn'
                      : VDateTime.date(rule.effectivePeriod.effectiveTo!),
                  isMono: rule.effectivePeriod.effectiveTo != null,
                  isPlain: rule.effectivePeriod.effectiveTo == null,
                ),
                _KvItem(
                  label: 'Nguồn tạo',
                  value: PriceRuleHistoryShared.sourceLabel(rule.sourceType),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20), // t4.css:664
        _Grid2(
          left: _Section(
            title: 'Thông tin áp dụng',
            child: _Dl(
              rows: [
                _KvItem(label: 'Khách hàng', value: rule.customer.displayName),
                _KvItem(
                  label: 'Số điện thoại',
                  value: rule.customer.phone ?? '—',
                  isMono: rule.customer.phone != null,
                ),
                _KvItem(label: 'Sản phẩm', value: rule.productUnit.productName),
                _KvItem(label: 'Đơn vị bán', value: rule.productUnit.unitName),
              ],
            ),
          ),
          right: actions.history
              ? _Section(
                  title: 'Lịch sử gần đây',
                  child: _WideHistory(
                    recentActivities: recentActivities,
                    recentFailed: recentFailed,
                    onHistory: onHistory,
                  ),
                )
              : const SizedBox.shrink(),
        ),
        if (off) ...[
          const SizedBox(height: 20), // t4.css:664
          _Grid2(
            left: _Section(
              title: 'Thông tin tắt',
              child: _Dl(
                rows: [
                  _KvItem(
                    label: 'Người tắt',
                    value: rule.disabledByName ?? '—',
                  ),
                  _KvItem(
                    label: 'Thời gian',
                    value: rule.disabledAt == null
                        ? '—'
                        : PriceRuleHistoryShared.formatDateTime(
                            rule.disabledAt!,
                          ),
                    isMono: rule.disabledAt != null,
                  ),
                  _KvItem(
                    label: 'Lý do',
                    value: priceRuleDisabledReasonText(rule.disabledReason),
                  ),
                ],
              ),
            ),
            right: const SizedBox.shrink(),
          ),
        ],
      ],
    );
  }
}

class _Grid2 extends StatelessWidget {
  const _Grid2({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 28), // t4.css:675
        Expanded(child: right),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: VTypography.caption.copyWith(
            height: 18 / 12, // t4.css:676
            fontWeight: FontWeight.w600,
            letterSpacing: 0.24, // t4.css:676
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 4), // t4.css:676
        child,
      ],
    );
  }
}

class _KvItem {
  const _KvItem({
    required this.label,
    required this.value,
    this.isMono = false,
    this.isPlain = false,
  });

  final String label;
  final String value;
  final bool isMono;
  final bool isPlain;
}

class _Dl extends StatelessWidget {
  const _Dl({required this.rows});

  final List<_KvItem> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rows.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8), // t4.css:678
            decoration: i == rows.length - 1
                ? null
                : BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: colors.borderDefault),
                    ),
                  ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rows[i].label,
                  style: VTypography.bodyDefault.copyWith(
                    height: 22 / 14, // t4.css:680
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(width: 16), // t4.css:678
                Flexible(
                  child: Text(
                    rows[i].value,
                    textAlign: TextAlign.right,
                    style: (rows[i].isMono
                            ? VTypography.bodyDefaultMono
                            : VTypography.bodyDefault)
                        .copyWith(
                          height: 22 / 14, // t4.css:681
                          fontWeight: rows[i].isMono || rows[i].isPlain
                              ? FontWeight.w500 // t4.css:682-683
                              : FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _WideHistory extends StatelessWidget {
  const _WideHistory({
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (recentFailed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8), // Q9
            child: Text(
              'Không tải được lịch sử gần đây.',
              style: VTypography.bodySmall.copyWith(color: colors.textSecondary),
            ),
          )
        else
          for (final a in recentActivities.take(3)) _WideActivityRow(a),
        Padding(
          padding: const EdgeInsets.only(top: 4), // t4.css:694
          child: TextButton(
            key: const Key('btn_price_rule_detail_history'),
            onPressed: onHistory,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 36), // t4.css:694
              padding: EdgeInsets.zero,
              foregroundColor: colors.textBrand,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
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
                const SizedBox(width: 4), // t4.css:694
                VIcon(
                  icon: VIcons.chevronRight,
                  size: 16, // t4.css:695
                  color: colors.textBrand,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WideActivityRow extends StatelessWidget {
  const _WideActivityRow(this.activity);

  final CustomerPriceRuleActivityDto activity;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final summary =
        PriceRuleHistoryShared.activitySummary(activity) ??
        'Giá áp dụng: ${(activity.newValue['rule_price_minor'] as num?) != null ? PriceRuleHistoryShared.formatMoney((activity.newValue['rule_price_minor'] as num).toInt()) : '—'}';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10), // t4.css:687
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VIconBox(
            icon: PriceRuleHistoryShared.activityIcon(activity.activityType),
            size: 28,
            iconSize: 14,
            tone: PriceRuleHistoryShared.activityTone(activity.activityType),
            isCircular: true,
          ),
          const SizedBox(width: 12), // t4.css:687
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        PriceRuleHistoryShared.activityLabelDetail(
                          activity.activityType,
                        ),
                        style: VTypography.bodyDefault.copyWith(
                          height: 20 / 14, // t4.css:690
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8), // t4.css:689
                    Text(
                      PriceRuleHistoryShared.formatDateTime(activity.createdAt),
                      maxLines: 1,
                      style: VTypography.bodySmall.copyWith(
                        height: 20 / 13, // t4.css:691
                        fontWeight: FontWeight.w500,
                        color: colors.textMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                Text(
                  '${activity.actor.displayName} · ${PriceRuleHistoryShared.sourceLabel(activity.sourceType)}',
                  style: VTypography.bodySmall.copyWith(
                    height: 20 / 13, // t4.css:692
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2), // t4.css:693
                Text(
                  summary,
                  style: VTypography.bodySmall.copyWith(
                    height: 20 / 13, // t4.css:693
                    fontWeight: FontWeight.w500,
                    color: colors.textPrimary,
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

class _WideFooter extends StatelessWidget {
  const _WideFooter({
    required this.actions,
    required this.onHistory,
    required this.onDisable,
    required this.onReenable,
    required this.onEdit,
  });

  final List<String> actions;
  final VoidCallback onHistory;
  final VoidCallback onDisable;
  final VoidCallback onReenable;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final flags = priceRuleDetailActions(actions);
    final rightButtons = <Widget>[
      if (flags.disable)
        VButton(
          key: const Key('btn_price_rule_disable'),
          label: 'Tắt giá riêng',
          leading: VIcons.powerOff,
          variant: VButtonVariant.secondary,
          foregroundColor: colors.danger,
          onPressed: onDisable,
        ),
      if (flags.reenable)
        VButton(
          key: const Key('btn_price_rule_reenable'),
          label: 'Bật lại giá riêng',
          leading: VIcons.power,
          variant: VButtonVariant.secondary,
          onPressed: onReenable,
        ),
      if (flags.edit)
        VButton(
          key: const Key('btn_price_rule_detail_edit'),
          label: 'Sửa giá riêng',
          leading: VIcons.edit,
          variant: VButtonVariant.primary,
          onPressed: onEdit,
        ),
    ];

    // t4.css:690-696 — `.t4dd-foot` justify space-between: nút lịch sử bên trái,
    // cụm nút phải sát mép phải. Nút giữ cỡ tự nhiên (không Flexible — VButton bị
    // ép sẽ thu nhỏ chữ); chỉ vùng bên trái co khi thiếu chỗ.
    return Row(
      children: [
        Expanded(
          child: flags.history
              ? Align(
                  alignment: Alignment.centerLeft,
                  child: VButton(
                    key: const Key('btn_price_rule_detail_history_footer'),
                    label: 'Lịch sử áp dụng & thay đổi',
                    leading: VIcons.history,
                    variant: VButtonVariant.secondary,
                    onPressed: onHistory,
                  ),
                )
              : const SizedBox.shrink(),
        ),
        for (final button in rightButtons) ...[
          const SizedBox(width: 8), // t4.css:696
          button,
        ],
      ],
    );
  }
}
