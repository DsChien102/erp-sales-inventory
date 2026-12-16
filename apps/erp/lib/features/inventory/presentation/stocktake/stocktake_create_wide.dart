import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_create_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_create_view.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_blocks.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_choice_tile.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_flow_page.dart';
import 'package:erp/features/inventory/presentation/stocktake/widgets/stocktake_chip.dart';
import 'package:erp/features/inventory/presentation/stocktake/widgets/stocktake_scope_picker_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tạo phiên kiểm kê web ≥ 1024 (Q11–Q13 — `webStocktakeCreatePage`, `stocktake-new-web.js:9-71`).
class StocktakeCreateWide extends StatelessWidget {
  const StocktakeCreateWide({
    super.key,
    required this.state,
    required this.reasonController,
    required this.scopeSearchController,
    required this.scopeSearchFocusNode,
    required this.onCrumb,
    required this.onCancel,
    required this.onRetry,
    required this.onSelectScopeKind,
    required this.onSelectProduct,
    required this.onSelectLot,
    required this.onChangeTarget,
    required this.onSelectCounter,
    required this.onReasonChanged,
    required this.onPickReasonChip,
    required this.onConfirmOpen,
    required this.onOpenConflict,
  });

  final StocktakeCreateState state;
  final TextEditingController reasonController;
  final TextEditingController scopeSearchController;
  final FocusNode scopeSearchFocusNode;
  final VoidCallback onCrumb;
  final VoidCallback onCancel;
  final VoidCallback onRetry;
  final ValueChanged<StocktakeScopeKind> onSelectScopeKind;
  final ValueChanged<String> onSelectProduct;
  final ValueChanged<String> onSelectLot;
  final VoidCallback onChangeTarget;
  final ValueChanged<String> onSelectCounter;
  final ValueChanged<String> onReasonChanged;
  final ValueChanged<String> onPickReasonChip;
  final VoidCallback onConfirmOpen;
  final void Function(String sessionId, StocktakeStatus status) onOpenConflict;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    final footer = _buildFooter();

    return InventoryFlowPage(
      crumb: 'Kho · Kiểm kê',
      onCrumb: onCrumb,
      title: 'Tạo phiên kiểm kê',
      headTrailing: const InventoryFlowSteps(
        labels: ['Tạo phiên', 'Đếm mù', 'Đếm lại', 'Ghi nhận'],
        current: 0,
      ),
      width: 720,
      body: _buildBody(context, colors),
      footer: footer,
    );
  }

  Widget _buildFooter() {
    if (state.status == StocktakeCreateStatus.loading ||
        state.status == StocktakeCreateStatus.loadError) {
      return InventoryFlowFooter(
        reason: '',
        actions: [
          VButton(
            label: 'Huỷ',
            variant: VButtonVariant.secondary,
            onPressed: onCancel,
          ),
          const VButton(
            label: 'Mở phiên kiểm kê',
            variant: VButtonVariant.primary,
            onPressed: null,
          ),
        ],
      );
    }

    final blocker = webCreateBlocker(state);
    final warning = state.submitError == null
        ? null
        : (state.submitErrorIsNetwork
            ? 'Không mở được phiên. Kiểm tra kết nối rồi thử lại.'
            : state.submitError);
    final submitting = state.status == StocktakeCreateStatus.submitting;

    return InventoryFlowFooter(
      reason: blocker ?? 'Sẽ đếm ${state.scopeLineCount} mặt hàng',
      warning: warning,
      actions: [
        VButton(
          label: 'Huỷ',
          variant: VButtonVariant.secondary,
          onPressed: onCancel,
        ),
        VButton(
          label: 'Mở phiên kiểm kê',
          variant: VButtonVariant.primary,
          isLoading: submitting,
          onPressed: blocker == null && !submitting ? onConfirmOpen : null,
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context, VColorScheme colors) {
    if (state.status == StocktakeCreateStatus.loading) {
      return WarehouseWebCard(
        key: const Key('stocktake_create_loading'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SkeletonBox(width: 120, height: 22, radius: 6),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _SkeletonBox(height: 64, radius: 10)),
                      const SizedBox(width: 8),
                      Expanded(child: _SkeletonBox(height: 64, radius: 10)),
                      const SizedBox(width: 8),
                      Expanded(child: _SkeletonBox(height: 64, radius: 10)),
                    ],
                  ),
                ],
              ),
            ),
            Divider(height: 1, thickness: 1, color: colors.borderDefault),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SkeletonBox(width: 120, height: 22, radius: 6),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _SkeletonBox(height: 64, radius: 10)),
                      const SizedBox(width: 8),
                      Expanded(child: _SkeletonBox(height: 64, radius: 10)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (state.status == StocktakeCreateStatus.loadError) {
      return WarehouseWebCard(
        child: ReceiptCenterMessage(
          icon: VIcons.error,
          danger: true,
          title: 'Không tải được dữ liệu kiểm kê',
          message: 'Kiểm tra kết nối rồi thử lại.',
          action: VButton(
            label: 'Thử lại',
            variant: VButtonVariant.secondary,
            onPressed: onRetry,
          ),
        ),
      );
    }

    final opts = state.options!;
    final conflict = state.activeConflict;
    final reasonEmpty = state.reason.trim().isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (conflict != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ), // t7.css:1319
            decoration: BoxDecoration(
              color: colors.warningBg, // t7.css:1319
              border: Border.all(color: colors.warning), // t7.css:1319
              borderRadius: BorderRadius.circular(12), // t7.css:1319
            ),
            child: Row(
              children: [
                VIcon(
                  icon: VIcons.warning,
                  size: 20, // t7.css:1320
                  color: colors.warning,
                ),
                const SizedBox(width: 12), // t7.css:1319
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Phạm vi đang có phiên khác',
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 18 / 13, // t7.css:1321
                          fontWeight: FontWeight.w700,
                          color: colors.warning,
                        ),
                      ),
                      Text(
                        '${conflict.code} đang kiểm ${conflict.scopeLabel}. Mở phiên đó hoặc chọn phạm vi khác.',
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 18 / 13, // t7.css:1321
                          fontWeight: FontWeight.w400,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                VButton(
                  label: 'Mở phiên đang kiểm',
                  variant: VButtonVariant.secondary,
                  size: VButtonSize.small,
                  onPressed: () => onOpenConflict(
                    conflict.sessionId,
                    conflict.status ?? StocktakeStatus.counting,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        WarehouseWebCard(
          key: const Key('stocktake_create_card'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ), // t7.css:1192
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionTitle(title: 'Phạm vi'),
                    const SizedBox(height: 10), // t7.css:1192
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: InventoryChoiceTile(
                              key: const Key('scope_tile_ALL'),
                              title: 'Toàn kho',
                              subtitle: webScopeHelp(StocktakeScopeKind.all, opts),
                              selected: state.scopeKind == StocktakeScopeKind.all,
                              onTap: () => onSelectScopeKind(StocktakeScopeKind.all),
                            ),
                          ),
                          const SizedBox(width: 8), // t7.css:1313
                          Expanded(
                            child: InventoryChoiceTile(
                              key: const Key('scope_tile_PRODUCT'),
                              title: 'Theo sản phẩm',
                              subtitle: webScopeHelp(
                                StocktakeScopeKind.product,
                                opts,
                              ),
                              selected:
                                  state.scopeKind == StocktakeScopeKind.product,
                              onTap: () =>
                                  onSelectScopeKind(StocktakeScopeKind.product),
                            ),
                          ),
                          const SizedBox(width: 8), // t7.css:1313
                          Expanded(
                            child: InventoryChoiceTile(
                              key: const Key('scope_tile_LOT'),
                              title: 'Theo lô',
                              subtitle: webScopeHelp(StocktakeScopeKind.lot, opts),
                              selected: state.scopeKind == StocktakeScopeKind.lot,
                              onTap: () => onSelectScopeKind(StocktakeScopeKind.lot),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (state.scopeKind != StocktakeScopeKind.all) ...[
                      const SizedBox(height: 10), // t7.css:1192
                      StocktakeScopePickerWide(
                        state: state,
                        searchController: scopeSearchController,
                        searchFocusNode: scopeSearchFocusNode,
                        onSelectProduct: onSelectProduct,
                        onSelectLot: onSelectLot,
                        onChangeTarget: onChangeTarget,
                      ),
                    ],
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1, color: colors.borderDefault), // t7.css:1193
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ), // t7.css:1192
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionTitle(title: 'Người đếm'),
                    const SizedBox(height: 10), // t7.css:1192
                    for (var i = 0; i < opts.members.length; i += 2) ...[
                      if (i > 0) const SizedBox(height: 8), // t7.css:1197
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: InventoryChoiceTile(
                                key: Key('counter_tile_${opts.members[i].userId}'),
                                title: opts.members[i].name,
                                subtitle: opts.members[i].roleLabel.isEmpty
                                    ? null
                                    : opts.members[i].roleLabel,
                                selected:
                                    opts.members[i].userId == state.counterUserId,
                                onTap: () =>
                                    onSelectCounter(opts.members[i].userId),
                              ),
                            ),
                            const SizedBox(width: 8), // t7.css:1197
                            if (i + 1 < opts.members.length)
                              Expanded(
                                child: InventoryChoiceTile(
                                  key: Key(
                                    'counter_tile_${opts.members[i + 1].userId}',
                                  ),
                                  title: opts.members[i + 1].name,
                                  subtitle: opts.members[i + 1].roleLabel.isEmpty
                                      ? null
                                      : opts.members[i + 1].roleLabel,
                                  selected: opts.members[i + 1].userId ==
                                      state.counterUserId,
                                  onTap: () => onSelectCounter(
                                    opts.members[i + 1].userId,
                                  ),
                                ),
                              )
                            else
                              const Expanded(child: SizedBox.shrink()),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1, color: colors.borderDefault), // t7.css:1193
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ), // t7.css:1192
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    VField(
                      invalid: reasonEmpty,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              style: VTypography.bodyDefault.copyWith(
                                fontSize: 14,
                                height: 20 / 14, // t7.css:78
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                              children: [
                                const TextSpan(text: 'Lý do kiểm kê '),
                                TextSpan(
                                  text: '*',
                                  style: TextStyle(color: colors.danger), // t7.css:1312
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8), // t7.css:78
                          VTextField(
                            key: const Key('stocktake_reason_field'),
                            controller: reasonController,
                            hintText: 'Nhập lý do kiểm kê',
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(200),
                            ],
                            onChanged: onReasonChanged,
                          ),
                          if (reasonEmpty) ...[
                            const SizedBox(height: 8), // t7.css:81
                            Text(
                              'Nhập lý do kiểm kê',
                              style: VTypography.bodySmall.copyWith(
                                fontSize: 13,
                                height: 20 / 13, // t7.css:81
                                fontWeight: FontWeight.w500,
                                color: colors.danger,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 8), // t7.css:1314
                    Wrap(
                      spacing: 6, // t7.css:1314
                      runSpacing: 6,
                      children: [
                        for (final chip in kStocktakeReasonChips)
                          StocktakeChip(
                            label: chip,
                            selected: state.reason.trim() == chip,
                            onTap: () => onPickReasonChip(chip),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10), // t7.css:1192
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        VIcon(
                          icon: VIcons.info,
                          size: 16, // t7.css:1223
                          color: colors.textSecondary,
                        ),
                        const SizedBox(width: 6), // t7.css:1222
                        Expanded(
                          child: Text(
                            'Đếm mù: người đếm không thấy số sổ cho tới khi nộp lần đếm đầu. Hàng vẫn bán, nhận bình thường trong lúc kiểm.',
                            style: VTypography.bodySmall.copyWith(
                              fontSize: 13,
                              height: 20 / 13, // t7.css:1222
                              fontWeight: FontWeight.w400,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Text.rich(
      TextSpan(
        style: VTypography.bodyDefault.copyWith(
          fontSize: 14,
          height: 22 / 14, // t7.css:1194
          fontWeight: FontWeight.w700,
          color: colors.textPrimary,
        ),
        children: [
          TextSpan(text: '$title '),
          TextSpan(
            text: '*',
            style: TextStyle(color: colors.danger), // t7.css:1195
          ),
        ],
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    this.width,
    required this.height,
    required this.radius,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: VColors.neutral150,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
