import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/stock/stock_indicator_rules.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_cubit.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_rules.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_state.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_footer.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/stock/stock_indicator_badge.dart';
import 'package:erp/features/inventory/presentation/stock_policy/expiry_product_sheet.dart';
import 'package:erp/features/inventory/presentation/stock_policy/near_expiry_add_sheet.dart';
import 'package:erp/features/inventory/presentation/stock_policy/policy_fields.dart';
import 'package:erp/features/inventory/presentation/stock_policy/policy_rulers.dart';
import 'package:erp/features/inventory/presentation/stock_policy/threshold_edit_sheet.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const BoxShadow _kShadow1 = BoxShadow(
  offset: Offset(0, 2),
  blurRadius: 8,
  color: Color(0x0A0E1116), // tokens.css:154
);

/// Trang Chính sách tồn & cận hạn trên iPhone (Q14, Q15, Q21, Q22, Q24).
class StockPolicyNarrow extends StatefulWidget {
  const StockPolicyNarrow({
    super.key,
    required this.cubit,
    required this.state,
    required this.tabIndex,
    required this.onTabChanged,
  });

  final StockPolicyCubit cubit;
  final StockPolicyState state;
  final int tabIndex;
  final ValueChanged<int> onTabChanged;

  @override
  State<StockPolicyNarrow> createState() => _StockPolicyNarrowState();
}

class _StockPolicyNarrowState extends State<StockPolicyNarrow> {
  bool _confirmingLeave = false;

  Future<void> _handleBack() async {
    if (_confirmingLeave) return;
    if (widget.state.hasUnsavedChanges) {
      _confirmingLeave = true;
      var confirmed = false;
      await showVConfirmDialog(
        context: context,
        title: 'Bỏ thay đổi chưa lưu?',
        message: 'Các giá trị vừa sửa sẽ không được lưu.',
        cancelLabel: 'Ở lại',
        actionLabel: 'Bỏ thay đổi',
        isDestructive: true,
        onAction: () => confirmed = true,
      );
      _confirmingLeave = false;
      if (!confirmed || !mounted) return;
    }
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/warehouse');
    }
  }

  Future<void> _openThresholdSheet(StockPolicyProduct p) async {
    final saved = await ThresholdEditSheet.show(
      context,
      cubit: widget.cubit,
      product: p,
    );
    if (saved == true && mounted) {
      final rev = widget.cubit.state.savedRevision;
      if (rev != null) {
        VToast.show(
          context,
          title: 'Đã lưu chính sách · Lần $rev',
          message: '',
          type: VToastType.success,
        );
        widget.cubit.consumeSavedRevision();
      }
    }
  }

  Future<void> _openExpirySheet(StockPolicyProduct p) async {
    final saved = await ExpiryProductSheet.show(
      context,
      cubit: widget.cubit,
      product: p,
    );
    if (saved == true && mounted) {
      final rev = widget.cubit.state.savedRevision;
      if (rev != null) {
        VToast.show(
          context,
          title: 'Đã lưu chính sách · Lần $rev',
          message: '',
          type: VToastType.success,
        );
        widget.cubit.consumeSavedRevision();
      }
    }
  }

  Future<void> _openAddProductFlow() async {
    final picked = await NearExpiryAddSheet.show(context, widget.cubit);
    if (picked == null || !mounted) return;
    await _openExpirySheet(picked);
  }

  Future<void> _saveExpiryFooter() async {
    final ok = await widget.cubit.saveNearExpiry();
    if (ok && mounted) {
      final rev = widget.cubit.state.savedRevision;
      if (rev != null) {
        VToast.show(
          context,
          title: 'Đã lưu chính sách · Lần $rev',
          message: '',
          type: VToastType.success,
        );
        widget.cubit.consumeSavedRevision();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final state = widget.state;

    final appBar = VAppBar(
      title: 'Chính sách tồn & cận hạn',
      leading: IconButton(
        tooltip: 'Quay về Kho',
        icon: VIcon(
          icon: VIcons.arrowLeft,
          size: 24,
          color: c.textPrimary,
        ),
        onPressed: _handleBack,
      ),
    );

    if (state.status == StockPolicyStatus.loading && state.snapshot == null) {
      return Scaffold(
        backgroundColor: c.background,
        appBar: appBar,
        body: const Padding(
          padding: EdgeInsets.all(16),
          // policy.js:132 invLoading(['card', 'row', 'row', 'row'])
          child: InventoryLoading(
            blocks: [
              InventorySkeletonBlock.card,
              InventorySkeletonBlock.row,
              InventorySkeletonBlock.row,
              InventorySkeletonBlock.row,
            ],
          ),
        ),
      );
    }

    if (state.status == StockPolicyStatus.loadError) {
      return Scaffold(
        backgroundColor: c.background,
        appBar: appBar,
        body: InventoryEmpty(
          title: 'Không thể tải chính sách',
          description: state.saveError?.userMessage() ??
              'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.',
          actionLabel: 'Thử lại',
          onAction: widget.cubit.reload,
        ),
      );
    }

    final snapshot = state.snapshot!;
    final showExpiryFooter = widget.tabIndex == 1;
    final canSaveFooter = state.expiryDirty &&
        !state.expiryHasError &&
        !state.saving &&
        !state.readOnly;

    return PopScope(
      canPop: !state.hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        backgroundColor: c.background,
        appBar: appBar,
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (state.status == StockPolicyStatus.conflict) ...[
              InventoryStale(
                title: 'Chính sách vừa được cập nhật',
                description:
                    'Tải lại giá trị hiện hành trước khi lưu thay đổi.',
                actionLabel: 'Tải lại',
                onAction: widget.cubit.reloadKeepingView,
              ),
              const SizedBox(height: 12),
            ] else if (state.saveError != null) ...[
              VBanner(
                tone: VComponentTone.danger,
                title: 'Chưa lưu được chính sách',
                description: state.saveError!.userMessage(),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: VButton(
                  variant: VButtonVariant.secondary,
                  label: 'Thử lại',
                  onPressed: () async {
                    await widget.cubit.retryLastSave();
                    if (!context.mounted) return;
                    final rev = widget.cubit.state.savedRevision;
                    if (rev != null) {
                      VToast.show(
                        context,
                        title: 'Đã lưu chính sách · Lần $rev',
                        message: '',
                        type: VToastType.success,
                      );
                      widget.cubit.consumeSavedRevision();
                    }
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],
            // .t7thm-seg (t7.css:2595-2597)
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: VColors.neutral200,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _MobileSegTab(
                      label: 'Ngưỡng tồn',
                      selected: widget.tabIndex == 0,
                      onTap: () => widget.onTabChanged(0),
                    ),
                  ),
                  Expanded(
                    child: _MobileSegTab(
                      label: 'Cận hạn',
                      selected: widget.tabIndex == 1,
                      onTap: () => widget.onTabChanged(1),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.tabIndex == 0)
              _buildThresholdTab(c, snapshot, state)
            else ...[
              const SizedBox(height: 12),
              _buildExpiryTab(c, snapshot, state),
            ],
          ],
        ),
        bottomNavigationBar: showExpiryFooter
            ? Container(
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border(top: BorderSide(color: c.borderDefault)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: InventoryFooter(
                      actions: [
                        InventoryFooterAction(
                          label: 'Lưu thay đổi',
                          primary: true,
                          onPressed: canSaveFooter ? _saveExpiryFooter : null,
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildThresholdTab(
    VColorScheme c,
    StockPolicySnapshot snapshot,
    StockPolicyState state,
  ) {
    final all = snapshot.products;
    final unsetCount = all.where((p) => !p.configured).length;
    final visible = state.filter == ThresholdFilter.unset
        ? all.where((p) => !p.configured).toList()
        : all;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // .t7thm-chips (t7.css:2598-2602)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              _MobileChip(
                label: 'Tất cả',
                count: all.length,
                selected: state.filter == ThresholdFilter.all,
                onTap: () => widget.cubit.setFilter(ThresholdFilter.all),
              ),
              const SizedBox(width: 6),
              _MobileChip(
                label: 'Chưa có ngưỡng',
                count: unsetCount,
                selected: state.filter == ThresholdFilter.unset,
                onTap: () => widget.cubit.setFilter(ThresholdFilter.unset),
              ),
            ],
          ),
        ),
        if (visible.isEmpty)
          InventoryEmpty(
            title: 'Không còn sản phẩm nào chưa có ngưỡng',
            description: 'Mọi sản phẩm đã có ngưỡng cảnh báo.',
            actionLabel: 'Xem tất cả',
            onAction: () => widget.cubit.setFilter(ThresholdFilter.all),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            foregroundDecoration: BoxDecoration(
              border: Border.all(color: c.borderDefault),
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < visible.length; i++) ...[
                  if (i > 0)
                    Container(
                      height: 1,
                      margin: const EdgeInsets.only(left: 16),
                      color: c.borderDefault,
                    ),
                  _MobileThresholdRow(
                    key: Key('policy_row_${visible[i].productId}'),
                    product: visible[i],
                    onTap: () => _openThresholdSheet(visible[i]),
                  ),
                ],
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
          child: Text(
            'Thay đổi chính sách không làm đổi số tồn.',
            style: VTypography.caption.copyWith(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w400,
              color: c.textMuted,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExpiryTab(
    VColorScheme c,
    StockPolicySnapshot snapshot,
    StockPolicyState state,
  ) {
    final daysStr = state.expiryDraft.defaultDays;
    final daysErr = defaultDaysError(daysStr);
    final isSet = daysStr.trim().isNotEmpty;
    final overrides = snapshot.products
        .where((p) => p.nearExpiryDaysOverride != null)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 8), // t7.css:2625, 2649
          child: Text(
            'Mặc định cho mọi sản phẩm',
            style: VTypography.caption.copyWith(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w700,
              color: c.textSecondary,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          foregroundDecoration: BoxDecoration(
            border: Border.all(color: c.borderDefault),
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Số ngày cận hạn',
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  PolicyDaysInlineField(
                    fieldKey: const Key('expiry_default_inline_field'),
                    value: daysStr,
                    error: daysErr != null,
                    onChanged: widget.cubit.editDefaultDays,
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Text(
            daysErr ??
                (isSet
                    ? 'Lô còn ≤ ${daysStr.trim()} ngày tới hạn dùng sẽ được đánh dấu cận hạn.'
                    : 'Chưa đặt: không đánh dấu lô cận hạn.'),
            style: VTypography.caption.copyWith(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w400,
              color: daysErr != null ? c.danger : c.textSecondary,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 8), // t7.css:2625
          child: Row(
            children: [
              Text(
                'Sản phẩm có số ngày riêng',
                style: VTypography.caption.copyWith(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w700,
                  color: c.textSecondary,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: VColors.neutral150,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${overrides.length}',
                  style: VTypography.caption.copyWith(
                    fontSize: 12,
                    height: 16 / 12,
                    fontWeight: FontWeight.w700,
                    color: c.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          foregroundDecoration: BoxDecoration(
            border: Border.all(color: c.borderDefault),
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              if (overrides.isEmpty)
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Chưa có sản phẩm nào có chính sách riêng.',
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                  ),
                )
              else
                for (var i = 0; i < overrides.length; i++) ...[
                  if (i > 0)
                    Container(
                      height: 1,
                      margin: const EdgeInsets.only(left: 16),
                      color: c.borderDefault,
                    ),
                  InkWell(
                    key: Key('expiry_override_row_${overrides[i].productId}'),
                    onTap: () => _openExpirySheet(overrides[i]),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 52),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    overrides[i].name,
                                    style: VTypography.bodyDefault.copyWith(
                                      fontSize: 15,
                                      height: 20 / 15,
                                      fontWeight: FontWeight.w600,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${overrides[i].code}${isSet && daysErr == null ? ' · mặc định ${daysStr.trim()} ngày' : ''}',
                                    style: VTypography.caption.copyWith(
                                      fontSize: 12,
                                      height: 16 / 12,
                                      fontWeight: FontWeight.w400,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${overrides[i].nearExpiryDaysOverride} ngày',
                              style: TextStyle(
                                fontFamily: VTypography.monoFontFamily,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: c.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            VIcon(
                              icon: VIcons.chevronRight,
                              size: 18,
                              color: c.textMuted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              Container(
                height: 1,
                margin: const EdgeInsets.only(left: 16),
                color: c.borderDefault,
              ),
              InkWell(
                key: const Key('expiry_add_product_row'),
                onTap: _openAddProductFlow,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                    child: Row(
                      children: [
                        VIcon(
                          icon: VIcons.add,
                          size: 18,
                          color: c.textBrand,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Thêm sản phẩm',
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: c.textBrand,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 0),
          child: Text(
            'Thay đổi chính sách không làm đổi số tồn.',
            style: VTypography.caption.copyWith(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w400,
              color: c.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _MobileSegTab extends StatelessWidget {
  const _MobileSegTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 32,
        decoration: selected
            ? BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(7),
                boxShadow: const [_kShadow1],
              )
            : null,
        alignment: Alignment.center,
        child: Text(
          label,
          style: VTypography.bodySmall.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? c.textPrimary : c.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _MobileChip extends StatelessWidget {
  const _MobileChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? c.textPrimary : c.surface,
          border: Border.all(
            color: selected ? c.textPrimary : c.borderDefault,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? c.surface : c.textSecondary,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '$count',
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected
                    ? c.surface.withValues(alpha: 0.7)
                    : c.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileThresholdRow extends StatelessWidget {
  const _MobileThresholdRow({
    super.key,
    required this.product,
    required this.onTap,
  });

  final StockPolicyProduct product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final p = product;

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
          child: Row(
            children: [
              Expanded(
                child: p.threshold == null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            style: VTypography.bodyDefault.copyWith(
                              fontSize: 15,
                              height: 20 / 15,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text.rich(
                            TextSpan(
                              style: VTypography.caption.copyWith(
                                fontSize: 12,
                                height: 16 / 12,
                                fontWeight: FontWeight.w400,
                                color: c.textSecondary,
                              ),
                              children: [
                                const TextSpan(text: 'Chưa có ngưỡng · '),
                                TextSpan(
                                  text: 'Đặt ngưỡng',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: c.textBrand,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : _buildConfigured(c, p),
              ),
              const SizedBox(width: 10),
              VIcon(
                icon: VIcons.chevronRight,
                size: 18,
                color: c.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConfigured(VColorScheme c, StockPolicyProduct p) {
    final indicators = stockIndicators(
      available: p.available,
      threshold: p.threshold,
      hasExpired: p.hasExpired,
      hasNearExpiry: p.hasNearExpiry,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                p.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 15,
                  height: 20 / 15,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            StockIndicatorBadge(indicators: indicators),
          ],
        ),
        const SizedBox(height: 4),
        ThresholdRowMeter(
          available: p.available,
          threshold: p.threshold!,
          target: p.target ?? p.threshold!,
        ),
        const SizedBox(height: 4),
        Text.rich(
          TextSpan(
            style: TextStyle(
              fontFamily: VTypography.monoFontFamily,
              fontFeatures: const [FontFeature.tabularFigures()],
              fontSize: 11, // t7.css:2614
              height: 16 / 11,
              fontWeight: FontWeight.w400,
              color: c.textSecondary,
            ),
            children: [
              const TextSpan(text: 'Khả dụng '),
              TextSpan(
                text: formatQuantity(p.available.toDouble()),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
              TextSpan(
                text:
                    ' · Ngưỡng ${formatQuantity(p.threshold!.toDouble())} · Mục tiêu ${formatQuantity((p.target ?? 0).toDouble())} ${p.uom}',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
