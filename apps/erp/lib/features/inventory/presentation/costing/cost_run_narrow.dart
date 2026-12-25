import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/logic/costing/cost_run_state.dart';
import 'package:erp/features/inventory/logic/costing/cost_run_view.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/presentation/costing/cost_run_blocks.dart';
import 'package:erp/features/inventory/presentation/costing/widgets/cost_run_hero.dart';
import 'package:erp/features/inventory/presentation/costing/widgets/cost_run_steps.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_mobile_blocks.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_inset_group.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_more_menu.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:flutter/material.dart';

/// Màn Chốt kỳ / Cập nhật giá vốn iPhone (< 1024) — Q9 (`costing.js:260-332`, `t7.css:2131-2197`).
class CostRunNarrow extends StatelessWidget {
  const CostRunNarrow({
    super.key,
    required this.state,
    required this.productCount,
    required this.onBack,
    required this.onCalculate,
    required this.onDiscard,
    required this.onOpenPublishSheet,
    required this.onOpenProductsSheet,
    required this.onOpenDetailSheet,
    required this.onOpenCompareSheet,
    required this.onBlockerAction,
    required this.onRetry,
  });

  final CostRunState state;
  final int? productCount;
  final VoidCallback onBack;
  final VoidCallback onCalculate;
  final VoidCallback onDiscard;
  final VoidCallback onOpenPublishSheet;
  final VoidCallback onOpenProductsSheet;
  final VoidCallback onOpenDetailSheet;
  final VoidCallback onOpenCompareSheet;
  final void Function(CostBlocker blocker, BlockerView view) onBlockerAction;
  final VoidCallback onRetry;

  String _titleFor(CostRunState state) {
    final run = state.run;
    if (run != null) return runTitle(run.kind, run.periodMonth);
    return runTitle(state.kind, state.period ?? DateTime.now());
  }

  Widget _methodLine(BuildContext context, CostMethod method) {
    final colors = context.vColors;
    final (mLabel, mSentence) = methodCopy(method);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 0), // t7.css:2174
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: VIcon(
              icon: VIcons.info,
              size: 16, // t7.css:2175
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(width: 8), // t7.css:2174
          Expanded(
            child: Text.rich(
              TextSpan(
                text: mLabel,
                style: VTypography.caption.copyWith(
                  fontSize: 12, // t7.css:2174
                  height: 17 / 12,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
                children: [
                  TextSpan(
                    text:
                        ' — $mSentence Theo chính sách của cửa hàng; không đổi theo lần tính.',
                    style: VTypography.caption.copyWith(
                      fontSize: 12,
                      height: 17 / 12,
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final run = state.run;
    final title = _titleFor(state);
    final backBtn = IconButton(
      icon: const VIcon(icon: VIcons.arrowLeft),
      tooltip: 'Quay về Giá vốn',
      onPressed: onBack,
    );

    if (state.phase == CostRunPhase.loading ||
        state.phase == CostRunPhase.calculating) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(title: title, leading: backBtn),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const InventoryLoading(
                blocks: [
                  InventorySkeletonBlock.heading,
                  InventorySkeletonBlock.card,
                  InventorySkeletonBlock.card,
                ],
              ),
              if (state.phase == CostRunPhase.calculating) ...[
                const SizedBox(height: 12),
                Text(
                  'Có thể rời màn hình. Kết quả được lưu trong cùng lần tính.',
                  style: VTypography.caption.copyWith(
                    fontSize: 12,
                    height: 1.55,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    if (state.phase == CostRunPhase.denied) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(title: title, leading: backBtn),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: InventoryEmpty(
              title: 'Bạn chưa có quyền xem giá vốn',
              description: 'Liên hệ chủ cửa hàng nếu cần.',
              actionLabel: 'Quay lại',
              onAction: onBack,
            ),
          ),
        ),
      );
    }

    if (state.phase == CostRunPhase.error) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(title: title, leading: backBtn),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: InventoryEmpty(
              title: 'Không tải được lần tính giá vốn',
              description: 'Kiểm tra kết nối rồi thử lại.',
              actionLabel: 'Thử lại',
              onAction: onRetry,
            ),
          ),
        ),
      );
    }

    if (state.phase == CostRunPhase.draft || run == null) {
      final period = state.period ?? DateTime.now();
      final cutOff = draftCutOff(state.kind, period);
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(title: title, leading: backBtn),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CostRunSteps(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), // t7.css:2169
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4), // t7.css:2182
                      child: Text(
                        'Tính giá vốn kỳ ${periodLabel(period)}',
                        style: VTypography.headingH3.copyWith(
                          fontSize: 20, // t7.css:2182
                          height: 26 / 20,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 6, 4, 16), // t7.css:2183
                      child: Text(
                        draftSentence(productCount),
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13, // t7.css:2183
                          height: 19 / 13,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    InventoryInsetGroup(
                      rows: [
                        _FactRow(
                          label: 'Kỳ',
                          value: periodLabel(period),
                          mono: true,
                        ),
                        const _FactRow(
                          label: 'Phạm vi',
                          value: 'Toàn bộ sản phẩm',
                        ),
                        if (cutOff != null)
                          _FactRow(
                            label: 'Thời điểm chốt',
                            value: cutOff,
                            mono: true,
                          ),
                      ],
                    ),
                    if (run?.method ?? state.method case final method?)
                      _methodLine(context, method),
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: ReceiptBottomBar(
          children: [
            VButton(
              label: 'Tính giá vốn',
              variant: VButtonVariant.primary,
              fullWidth: true,
              onPressed: onCalculate,
            ),
          ],
        ),
      );
    }

    final subtitle = runSubtitle(run);

    if (run.status == CostRunStatus.superseded) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: _CostRunMobileAppBar(title: title, subtitle: subtitle, leading: backBtn),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: InventoryStale(
            title: 'Lần tính đã được thay',
            description:
                'Lần tính này đã bị bỏ hoặc thay bằng lần tính kế tiếp.',
            actionLabel: 'Về giá vốn',
            onAction: onBack,
          ),
        ),
      );
    }

    if (run.status == CostRunStatus.stale) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: _CostRunMobileAppBar(title: title, subtitle: subtitle, leading: backBtn),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InventoryStale(
                title: 'Dữ liệu đầu vào đã thay đổi',
                description:
                    'Kết quả cũ được giữ để truy vết nhưng không còn đủ điều kiện công bố.',
                actionLabel: 'Tạo lần tính kế tiếp',
                onAction: onCalculate,
              ),
              const SizedBox(height: 16),
              CostMethodBlock(method: run.method),
            ],
          ),
        ),
      );
    }

    if (run.status == CostRunStatus.blocked) {
      final blockers = run.blockers;
      final n = blockers.length;
      return Scaffold(
        backgroundColor: colors.background,
        appBar: _CostRunMobileAppBar(
          title: title,
          subtitle: subtitle,
          leading: backBtn,
          actions: [
            InventoryMoreMenu(
              label: 'Bỏ lần tính',
              tooltip: 'Thao tác khác: Bỏ lần tính',
              onSelected: onDiscard,
            ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CostRunSteps(warn: n > 0),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        n > 0
                            ? 'Chưa công bố được'
                            : 'Đã xử lý hết việc chặn',
                        style: VTypography.headingH3.copyWith(
                          fontSize: 20,
                          height: 26 / 20,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 6, 4, 16),
                      child: Text(
                        n > 0
                            ? 'Xử lý $n việc dưới đây rồi tính lại.'
                            : 'Tính lại để có kết quả mới.',
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 19 / 13,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    if (n > 0)
                      InventoryInsetGroup(
                        dividerIndent: 48, // t7.css:2191
                        rows: [
                          for (final b in blockers)
                            Builder(
                              builder: (_) {
                                final bv = blockerView(b);
                                return ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minHeight: 60, // t7.css:2190
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      14,
                                      12,
                                      12,
                                      12, // t7.css:2190
                                    ),
                                    child: Row(
                                      children: [
                                        VIcon(
                                          icon: VIcons.warning,
                                          size: 22, // t7.css:2195
                                          color: colors.warning,
                                        ),
                                        const SizedBox(width: 12), // t7.css:2190
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                bv.title,
                                                style: VTypography.bodyDefault
                                                    .copyWith(
                                                  fontSize: 14, // t7.css:2193
                                                  height: 20 / 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: colors.textPrimary,
                                                ),
                                              ),
                                              if (bv.detail != null) ...[
                                                const SizedBox(height: 2),
                                                Text(
                                                  bv.detail!,
                                                  style: VTypography.bodySmall
                                                      .copyWith(
                                                    fontSize: 13, // t7.css:2194
                                                    height: 18 / 13,
                                                    fontWeight: FontWeight.w400,
                                                    color: colors.textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        if (bv.actionLabel != null) ...[
                                          const SizedBox(width: 8),
                                          OutlinedButton(
                                            style: OutlinedButton.styleFrom(
                                              minimumSize: const Size(0, 34), // t7.css:2186
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                              ),
                                              side: BorderSide(
                                                color: colors.borderStrong,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(17),
                                              ),
                                              backgroundColor: colors.surface,
                                            ),
                                            onPressed: () =>
                                                onBlockerAction(b, bv),
                                            child: Text(
                                              bv.actionLabel!,
                                              style: VTypography.bodySmall
                                                  .copyWith(
                                                fontSize: 13, // t7.css:2186
                                                height: 1.55,
                                                fontWeight: FontWeight.w600,
                                                color: colors.textPrimary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    _methodLine(context, run.method),
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: ReceiptBottomBar(
          children: [
            if (n > 0)
              Text(
                'Còn $n việc chặn',
                textAlign: TextAlign.center,
                style: VTypography.caption.copyWith(
                  fontSize: 12, // t7.css:2185
                  height: 16 / 12,
                  fontWeight: FontWeight.w400,
                  color: colors.textSecondary,
                ),
              ),
            VButton(
              label: 'Tính lại',
              variant: VButtonVariant.primary,
              fullWidth: true,
              onPressed: onCalculate,
            ),
          ],
        ),
      );
    }

    // READY_FOR_REVIEW or PUBLISHED
    final isPublished = run.status == CostRunStatus.published;
    final adj = adjustedLines(run.lines);
    final rest = run.lines.length - adj.length;
    final altLabel = methodCopy(run.alt.method).$1;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: _CostRunMobileAppBar(
        title: title,
        subtitle: subtitle,
        leading: backBtn,
        actions: isPublished
            ? null
            : [
                InventoryMoreMenu(
                  label: 'Bỏ lần tính',
                  tooltip: 'Thao tác khác: Bỏ lần tính',
                  onSelected: onDiscard,
                ),
              ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), // t7.css:2148
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CostRunHero(run: run, published: isPublished),
            const SizedBox(height: 12), // t7.css:2158
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12), // t7.css:2158
                border: Border.all(color: colors.borderDefault),
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14, // t7.css:2159
                          vertical: 10,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Giá trị tồn cuối',
                              style: VTypography.caption.copyWith(
                                fontSize: 12, // t7.css:2161
                                height: 16 / 12,
                                fontWeight: FontWeight.w400,
                                color: colors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              moneyWithSpace(run.totals.closingValue),
                              style: VTypography.monoNumeric.copyWith(
                                fontSize: 16, // t7.css:2162
                                height: 22 / 16,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(width: 1, color: colors.borderDefault),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Giá vốn xuất',
                              style: VTypography.caption.copyWith(
                                fontSize: 12,
                                height: 16 / 12,
                                fontWeight: FontWeight.w400,
                                color: colors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              moneyWithSpace(run.totals.cogsValue),
                              style: VTypography.monoNumeric.copyWith(
                                fontSize: 16,
                                height: 22 / 16,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 20, 4, 8), // t7.css:2163
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    child: Text(
                      'Theo sản phẩm',
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 18 / 13,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${adj.length} có điều chỉnh · $rest không',
                    style: VTypography.caption.copyWith(
                      fontSize: 12, // t7.css:2164
                      height: 1.55,
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            InventoryInsetGroup(
              rows: [
                for (final l in adj)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 56), // t7.css:2134
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.name,
                                  style: VTypography.bodyDefault.copyWith(
                                    fontSize: 15, // t7.css:2138
                                    height: 20 / 15,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  oldToNew(l),
                                  style: VTypography.monoNumeric.copyWith(
                                    fontSize: 12, // t7.css:2139
                                    height: 18 / 12,
                                    fontWeight: FontWeight.w400,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            signedMoney(l.lineAdjust),
                            style: VTypography.monoNumeric.copyWith(
                              fontSize: 15, // t7.css:2140
                              height: 1.55,
                              fontWeight: FontWeight.w700,
                              color: l.lineAdjust < 0
                                  ? colors.warning // t7.css:2141
                                  : colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                InkWell(
                  key: const Key('cost_run_view_all_products'),
                  onTap: onOpenProductsSheet,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48), // t7.css:2165
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Xem ${run.lines.length} sản phẩm',
                              style: VTypography.bodySmall.copyWith(
                                fontSize: 13, // t7.css:2165
                                height: 1.55,
                                fontWeight: FontWeight.w600,
                                color: colors.textBrand,
                              ),
                            ),
                          ),
                          VIcon(
                            icon: VIcons.chevronRight,
                            size: 18, // t7.css:2167
                            color: colors.textBrand,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12), // t7.css:2142
            InventoryInsetGroup(
              rows: [
                _LinkRow(
                  icon: VIcons.listView,
                  label: 'Xem chi tiết tính',
                  onTap: onOpenDetailSheet,
                ),
                _LinkRow(
                  icon: VIcons.swapVert,
                  label: 'Xem đối chiếu theo $altLabel',
                  onTap: onOpenCompareSheet,
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: isPublished
          ? null
          : ReceiptBottomBar(
              children: [
                VButton(
                  label: 'Công bố giá vốn',
                  variant: VButtonVariant.primary,
                  fullWidth: true,
                  isLoading: state.phase == CostRunPhase.publishing,
                  onPressed: state.phase == CostRunPhase.publishing
                      ? null
                      : onOpenPublishSheet,
                ),
              ],
            ),
    );
  }
}

class _CostRunMobileAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const _CostRunMobileAppBar({
    required this.title,
    this.subtitle,
    this.leading,
    this.actions,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget>? actions;

  @override
  Size get preferredSize => Size.fromHeight(subtitle != null ? 72 : 56);

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Material(
      color: colors.surface,
      child: SafeArea(
        bottom: false,
        child: Container(
          constraints: BoxConstraints(
            minHeight: subtitle != null ? 72 : 56,
          ),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.borderDefault)),
          ),
          child: Row(
            children: [
              // Khớp VAppBar / proto `.t7-appbar`: ô leading 56, tiêu đề bắt đầu x = 72.
              if (leading != null)
                SizedBox(width: 56, child: Center(child: leading))
              else
                const SizedBox(width: 16),
              if (leading != null) const SizedBox(width: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4), // tiêu đề 24 + 2 + phụ 2×16 vừa 72
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.headingH3.copyWith(
                          fontSize: 18,
                          height: 24 / 18,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          maxLines: 2,
                          style: VTypography.caption.copyWith(
                            fontSize: 12,
                            height: 16 / 12,
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (actions != null && actions!.isNotEmpty)
                Row(mainAxisSize: MainAxisSize.min, children: actions!)
              else
                const SizedBox(width: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({
    required this.label,
    required this.value,
    this.mono = false,
  });

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48), // t7.css:2171
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 14, // t7.css:2171
                  height: 1.55,
                  fontWeight: FontWeight.w400,
                  color: colors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              value,
              style: (mono ? VTypography.monoNumeric : VTypography.bodyDefault)
                  .copyWith(
                fontSize: 15, // t7.css:2173
                height: 1.55,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final VIcons icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48), // t7.css:2143
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              VIcon(
                icon: icon,
                size: 18, // t7.css:2145
                color: colors.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14, // t7.css:2143
                    height: 1.55,
                    fontWeight: FontWeight.w500,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              VIcon(
                icon: VIcons.chevronRight,
                size: 18,
                color: colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
