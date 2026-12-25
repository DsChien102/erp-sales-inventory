import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/logic/costing/cost_run_state.dart';
import 'package:erp/features/inventory/logic/costing/cost_run_view.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/presentation/costing/widgets/cost_calc_table.dart';
import 'package:erp/features/inventory/presentation/costing/widgets/cost_product_table.dart';
import 'package:erp/features/inventory/presentation/costing/widgets/cost_strip.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_segmented.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_blocks.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_flow_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_icon_box.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_text_link.dart';
import 'package:flutter/material.dart';

/// Trang toàn màn Chốt kỳ / Cập nhật giá vốn web (≥ 1024) — Q8 (`cost-run-web.js`).
class CostRunWide extends StatefulWidget {
  const CostRunWide({
    super.key,
    required this.state,
    required this.productCount,
    required this.onCrumb,
    required this.onCalculate,
    required this.onDiscard,
    required this.onOpenPublishDialog,
    required this.onOpenCompareDialog,
    required this.onBlockerAction,
    required this.onRetry,
    this.initialDetailView = false,
  });

  final CostRunState state;
  final int? productCount;
  final VoidCallback onCrumb;
  final VoidCallback onCalculate;
  final VoidCallback onDiscard;
  final VoidCallback onOpenPublishDialog;
  final VoidCallback onOpenCompareDialog;
  final void Function(CostBlocker blocker, BlockerView view) onBlockerAction;
  final VoidCallback onRetry;
  final bool initialDetailView;

  @override
  State<CostRunWide> createState() => _CostRunWideState();
}

class _CostRunWideState extends State<CostRunWide> {
  late bool _detailView;
  bool _onlyAdjusted = true;

  @override
  void initState() {
    super.initState();
    _detailView = widget.initialDetailView;
  }

  String _titleFor(CostRunState state) {
    final run = state.run;
    if (run != null) return runTitle(run.kind, run.periodMonth);
    return runTitle(state.kind, state.period ?? DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final state = widget.state;
    final run = state.run;
    final badge = runBadge(state);
    final title = _titleFor(state);

    Widget? headTrailing;
    if (badge != null) {
      headTrailing = VBadge(label: badge.label, tone: badge.tone);
    }

    String? subtitle;
    Widget body;
    Widget? footer;

    if (state.phase == CostRunPhase.denied) {
      body = const WarehouseWebCard(
        child: _RunCenter(
          icon: VIcons.lock,
          tone: InventoryIconTone.neutral,
          title: 'Bạn chưa có quyền xem giá vốn',
          description: 'Liên hệ chủ cửa hàng nếu cần.',
        ),
      );
    } else if (state.phase == CostRunPhase.error) {
      body = WarehouseWebCard(
        child: _RunCenter(
          icon: VIcons.error,
          tone: InventoryIconTone.danger,
          title: 'Không tải được lần tính giá vốn',
          description: 'Kiểm tra kết nối rồi thử lại.',
          action: VButton(
            label: 'Thử lại',
            variant: VButtonVariant.secondary,
            onPressed: widget.onRetry,
          ),
        ),
      );
    } else if (state.phase == CostRunPhase.loading ||
        state.phase == CostRunPhase.calculating) {
      final isCalculating = state.phase == CostRunPhase.calculating;
      if (isCalculating && run != null) {
        subtitle = runHeadSubtitle(run);
      }
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 84, // cost-run-web.js:70
            decoration: BoxDecoration(
              color: VColors.neutral150,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(height: 16),
          WarehouseWebCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 280,
                      height: 36,
                      decoration: BoxDecoration(
                        color: VColors.neutral150,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                for (var i = 0; i < 4; i++)
                  Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: VColors.neutral150,
                      border: Border(
                        top: BorderSide(color: colors.borderDefault),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
      if (isCalculating) {
        footer = InventoryFlowFooter(
          reason:
              'Có thể rời màn hình. Kết quả được lưu trong cùng lần tính.',
          actions: [
            VButton(
              label: 'Công bố giá vốn',
              variant: VButtonVariant.primary,
              onPressed: null,
            ),
          ],
        );
      }
    } else if (state.phase == CostRunPhase.draft || run == null) {
      final period = state.period ?? DateTime.now();
      final cutOff = draftCutOff(state.kind, period);
      final method = run?.method ?? state.method;
      final methodText = method == null ? null : methodCopy(method);
      body = Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 24), // t7.css:1387
          child: SizedBox(
            width: 560, // t7.css:1387
            child: WarehouseWebCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32, // t7.css:1387
                  vertical: 28, // t7.css:1387
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const InventoryIconBox(icon: VIcons.calendar),
                    const SizedBox(height: 16),
                    Text(
                      'Tính giá vốn kỳ ${periodLabel(period)}',
                      style: VTypography.headingH3.copyWith(
                        fontSize: 20, // t7.css:1388
                        height: 1.55,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      draftSentence(widget.productCount),
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13, // t7.css:1388
                        height: 1.55,
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10), // t7.css:1389
                        border: Border.all(color: colors.borderDefault),
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _DraftFact(
                              label: 'Kỳ',
                              value: periodLabel(period),
                              mono: true,
                            ),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  border: Border(
                                    left: BorderSide(
                                      color: colors.borderDefault,
                                    ),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Phạm vi',
                                      style: VTypography.caption.copyWith(
                                        fontSize: 12,
                                        height: 1.55,
                                        fontWeight: FontWeight.w400,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Toàn bộ sản phẩm',
                                      maxLines: 1,
                                      style: VTypography.bodySmall.copyWith(
                                        fontSize: 13,
                                        height: 1.55,
                                        fontWeight: FontWeight.w600,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (cutOff != null)
                              Container(
                                decoration: BoxDecoration(
                                  border: Border(
                                    left: BorderSide(
                                      color: colors.borderDefault,
                                    ),
                                  ),
                                ),
                                child: _DraftFact(
                                  label: 'Thời điểm chốt',
                                  value: cutOff,
                                  mono: true,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (methodText != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8), // t7.css:1392
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: VIcon(
                                icon: VIcons.info,
                                size: 16,
                                color: colors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text.rich(
                                TextSpan(
                                  text: methodText.$1,
                                  style: VTypography.caption.copyWith(
                                    fontSize: 12,
                                    height: 1.55,
                                    fontWeight: FontWeight.w700,
                                    color: colors.textPrimary,
                                  ),
                                  children: [
                                    TextSpan(
                                      text:
                                          ' — ${methodText.$2} Theo chính sách của cửa hàng.',
                                      style: VTypography.caption.copyWith(
                                        fontSize: 12,
                                        height: 1.55,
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
                      ),
                    const SizedBox(height: 12),
                    VButton(
                      label: 'Tính giá vốn',
                      variant: VButtonVariant.primary,
                      fullWidth: true,
                      onPressed: widget.onCalculate,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    } else if (run.status == CostRunStatus.blocked) {
      subtitle = runHeadSubtitle(run);
      final blockers = run.blockers;
      final hasBlockers = blockers.isNotEmpty;
      final banner = Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14), // t7.css:1394
        decoration: BoxDecoration(
          color: hasBlockers ? colors.warningBg : colors.surfaceBrand, // t7.css:1394-1395
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.borderDefault),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InventoryIconBox(
              icon: hasBlockers ? VIcons.warning : VIcons.check,
              tone: hasBlockers
                  ? InventoryIconTone.warn
                  : InventoryIconTone.brand,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasBlockers
                        ? 'Chưa công bố được — xử lý ${blockers.length} việc rồi tính lại'
                        : 'Đã xử lý hết việc chặn',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13, // t7.css:1396
                      height: 1.55,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (hasBlockers)
                    Wrap(
                      spacing: 24, // t7.css:1396
                      runSpacing: 4,
                      children: [
                        for (final b in blockers)
                          Builder(
                            builder: (_) {
                              final v = blockerView(b);
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${v.title} · ',
                                    style: VTypography.bodySmall.copyWith(
                                      fontSize: 13,
                                      height: 1.55,
                                      fontWeight: FontWeight.w400,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                  if (v.actionLabel != null)
                                    InventoryTextLink(
                                      label: v.actionLabel!,
                                      onTap: () => widget.onBlockerAction(b, v),
                                    )
                                  else
                                    Text(
                                      'Liên hệ hỗ trợ',
                                      style: VTypography.bodySmall.copyWith(
                                        fontSize: 13,
                                        height: 1.55,
                                        fontWeight: FontWeight.w400,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                      ],
                    )
                  else
                    Text(
                      'Tính lại để có kết quả mới.',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 1.55,
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          banner,
          const SizedBox(height: 16),
          Opacity(
            opacity: 0.6, // t7.css:1397
            child: CostStrip(totals: run.totals, placeholder: true),
          ),
          const SizedBox(height: 16),
          const Opacity(
            opacity: 0.6,
            child: WarehouseWebCard(
              child: _RunCenter(
                icon: VIcons.coins,
                title: 'Chưa có kết quả',
                description:
                    'Kết quả theo sản phẩm hiện ở đây sau khi tính lại thành công.',
              ),
            ),
          ),
        ],
      );
      footer = InventoryFlowFooter(
        leading: InventoryTextLink(
          label: 'Bỏ lần tính',
          danger: true,
          onTap: widget.onDiscard,
        ),
        reason: hasBlockers ? 'Còn ${blockers.length} việc chặn' : '',
        actions: [
          VButton(
            label: 'Tính lại',
            variant: VButtonVariant.primary,
            onPressed: widget.onCalculate,
          ),
        ],
      );
    } else if (run.status == CostRunStatus.stale) {
      subtitle = runHeadSubtitle(run);
      body = WarehouseWebCard(
        child: _RunCenter(
          icon: VIcons.refresh,
          tone: InventoryIconTone.warn,
          title: 'Dữ liệu đầu vào đã thay đổi',
          description:
              'Kết quả cũ được giữ để truy vết nhưng không còn đủ điều kiện công bố.',
          action: VButton(
            label: 'Tạo lần tính kế tiếp',
            variant: VButtonVariant.primary,
            onPressed: widget.onCalculate,
          ),
        ),
      );
    } else if (run.status == CostRunStatus.superseded) {
      subtitle = runHeadSubtitle(run);
      body = WarehouseWebCard(
        child: _RunCenter(
          icon: VIcons.info,
          title: 'Lần tính đã được thay',
          description:
              'Lần tính này đã bị bỏ hoặc thay bằng lần tính kế tiếp.',
          action: VButton(
            label: 'Về Giá trị kho',
            variant: VButtonVariant.secondary,
            onPressed: widget.onCrumb,
          ),
        ),
      );
    } else {
      // READY_FOR_REVIEW or PUBLISHED
      final isPublished = run.status == CostRunStatus.published;
      subtitle = runHeadSubtitle(run);
      final adj = adjustedLines(run.lines);
      final shown = _onlyAdjusted ? adj : run.lines;
      final rest = run.lines.length - adj.length;
      final altLabel = methodCopy(run.alt.method).$1;

      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CostStrip(totals: run.totals, published: isPublished),
          const SizedBox(height: 16),
          WarehouseWebCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            WarehouseSegmented(
                              items: const [
                                WarehouseSegment(label: 'Tóm tắt'),
                                WarehouseSegment(label: 'Chi tiết tính'),
                              ],
                              selected: _detailView ? 1 : 0,
                              onSelected: (i) =>
                                  setState(() => _detailView = i == 1),
                            ),
                            if (!_detailView)
                              WarehouseSegmented(
                                items: [
                                  WarehouseSegment(
                                    label: 'Có điều chỉnh',
                                    count: adj.length,
                                  ),
                                  WarehouseSegment(
                                    label: 'Tất cả',
                                    count: run.lines.length,
                                  ),
                                ],
                                selected: _onlyAdjusted ? 0 : 1,
                                onSelected: (i) =>
                                    setState(() => _onlyAdjusted = i == 0),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      VButton(
                        label: 'Đối chiếu $altLabel',
                        variant: VButtonVariant.tertiary,
                        onPressed: widget.onOpenCompareDialog,
                      ),
                    ],
                  ),
                ),
                if (_detailView)
                  CostCalcTable(run: run)
                else
                  CostProductTable(
                    lines: shown,
                    footerNote: _onlyAdjusted
                        ? '$rest sản phẩm còn lại giữ giá vốn, không tạo điều chỉnh'
                        : null,
                  ),
              ],
            ),
          ),
        ],
      );

      if (!isPublished) {
        footer = InventoryFlowFooter(
          leading: InventoryTextLink(
            label: 'Bỏ lần tính',
            danger: true,
            onTap: widget.onDiscard,
          ),
          reason: 'Chỉ ghi phần chênh lệch; chứng từ lịch sử không bị sửa.',
          actions: [
            VButton(
              label: 'Công bố giá vốn',
              variant: VButtonVariant.primary,
              isLoading: state.phase == CostRunPhase.publishing,
              onPressed: state.phase == CostRunPhase.publishing
                  ? null
                  : widget.onOpenPublishDialog,
            ),
          ],
        );
      }
    }

    return InventoryFlowPage(
      crumb: 'Kho · Giá trị kho',
      onCrumb: widget.onCrumb,
      title: title,
      subtitle: subtitle,
      headTrailing: headTrailing,
      headTrailingTop: true,
      width: null,
      body: body,
      footer: footer,
    );
  }
}

class _DraftFact extends StatelessWidget {
  const _DraftFact({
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), // t7.css:1390
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: VTypography.caption.copyWith(
              fontSize: 12,
              height: 1.55,
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            style: (mono ? VTypography.monoNumeric : VTypography.bodySmall)
                .copyWith(
              fontSize: 13,
              height: 1.55,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RunCenter extends StatelessWidget {
  const _RunCenter({
    required this.icon,
    this.tone = InventoryIconTone.brand,
    required this.title,
    required this.description,
    this.action,
  });

  final VIcons icon;
  final InventoryIconTone tone;
  final String title;
  final String description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InventoryIconBox(icon: icon, tone: tone),
          const SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: VTypography.bodyDefault.copyWith(
              fontSize: 16,
              height: 24 / 16,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                height: 20 / 14,
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}
