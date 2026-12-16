import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_create_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_create_view.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_mobile_blocks.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dashed_border.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/stocktake/widgets/stocktake_counter_sheet.dart';
import 'package:erp/features/inventory/presentation/stocktake/widgets/stocktake_scope_items_sheet.dart';
import 'package:erp/features/inventory/presentation/stocktake/widgets/stocktake_scope_segmented.dart';
import 'package:erp/features/inventory/presentation/stocktake/widgets/stocktake_scope_sheet.dart';
import 'package:flutter/material.dart';

/// Tạo phiên kiểm kê iPhone < 1024 (Q12, Q15, Q16 — `mobileStocktakeCreate`, `stocktake.js:128-150`).
class StocktakeCreateNarrow extends StatefulWidget {
  const StocktakeCreateNarrow({
    super.key,
    required this.state,
    required this.reasonController,
    required this.onClose,
    required this.onRetry,
    required this.onSelectScopeKind,
    required this.onSelectProduct,
    required this.onSelectLot,
    required this.onSelectCounter,
    required this.onReasonChanged,
    required this.onConfirmOpen,
    required this.onOpenConflict,
  });

  final StocktakeCreateState state;
  final TextEditingController reasonController;
  final VoidCallback onClose;
  final VoidCallback onRetry;
  final ValueChanged<StocktakeScopeKind> onSelectScopeKind;
  final ValueChanged<String> onSelectProduct;
  final ValueChanged<String> onSelectLot;
  final ValueChanged<String> onSelectCounter;
  final ValueChanged<String> onReasonChanged;
  final VoidCallback onConfirmOpen;
  final void Function(String sessionId, StocktakeStatus status) onOpenConflict;

  @override
  State<StocktakeCreateNarrow> createState() => _StocktakeCreateNarrowState();
}

class _StocktakeCreateNarrowState extends State<StocktakeCreateNarrow> {
  final FocusNode _reasonFocus = FocusNode();
  bool _reasonFocused = false;

  @override
  void initState() {
    super.initState();
    _reasonFocus.addListener(() {
      if (mounted) setState(() => _reasonFocused = _reasonFocus.hasFocus);
    });
  }

  @override
  void dispose() {
    _reasonFocus.dispose();
    super.dispose();
  }

  Future<void> _pickScope(BuildContext context) async {
    final opts = widget.state.options;
    if (opts == null) return;
    final kind = widget.state.scopeKind;
    final selectedId = kind == StocktakeScopeKind.product
        ? widget.state.selectedProductId
        : widget.state.selectedLotId;
    final picked = await showStocktakeScopeSheet(
      context,
      kind: kind,
      products: opts.products,
      lots: opts.lots,
      selectedId: selectedId,
    );
    if (!mounted || picked == null) return;
    if (kind == StocktakeScopeKind.product) {
      widget.onSelectProduct(picked);
    } else {
      widget.onSelectLot(picked);
    }
  }

  Future<void> _pickCounter(BuildContext context) async {
    final opts = widget.state.options;
    if (opts == null) return;
    final picked = await showStocktakeCounterSheet(
      context,
      members: opts.members,
      selectedUserId: widget.state.counterUserId,
    );
    if (!mounted || picked == null) return;
    widget.onSelectCounter(picked);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final state = widget.state;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: VAppBar(
        title: 'Tạo phiên kiểm kê',
        leading: IconButton(
          tooltip: 'Đóng',
          onPressed: widget.onClose,
          icon: VIcon(
            icon: VIcons.close,
            size: 20,
            color: colors.textPrimary,
          ),
        ),
      ),
      body: _buildBody(context, colors, state),
    );
  }

  Widget _buildBody(
    BuildContext context,
    VColorScheme colors,
    StocktakeCreateState state,
  ) {
    if (state.status == StocktakeCreateStatus.loading) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Semantics(
          key: const Key('stocktake_create_loading'),
          label: 'Đang tải',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 96,
                decoration: BoxDecoration(
                  color: VColors.neutral200, // t7.css:484
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                height: 64,
                decoration: BoxDecoration(
                  color: VColors.neutral200,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                height: 64,
                decoration: BoxDecoration(
                  color: VColors.neutral200,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (state.status == StocktakeCreateStatus.loadError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: InventoryEmpty(
            title: 'Không tải được dữ liệu kiểm kê',
            description: 'Kiểm tra kết nối rồi thử lại.',
            actionLabel: 'Thử lại',
            onAction: widget.onRetry,
          ),
        ),
      );
    }

    final conflict = state.activeConflict;
    final previewItems = scopePreviewItems(state);
    final reasonEmpty = state.reason.trim().isEmpty;
    final blocker = mobileCreateBlocker(state);
    final submitting = state.status == StocktakeCreateStatus.submitting;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), // t7.css:1891
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (conflict != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8), // t7.css:1894
                    child: InventoryStale(
                      title: 'Phạm vi đang có phiên khác',
                      description:
                          '${conflict.code} đang kiểm ${conflict.scopeLabel}. Mở phiên đó hoặc chọn phạm vi khác.',
                      actionLabel: 'Mở phiên đang kiểm',
                      onAction: () => widget.onOpenConflict(
                        conflict.sessionId,
                        conflict.status ?? StocktakeStatus.counting,
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 18, 4, 8), // t7.css:1895
                  child: Text(
                    'Kiểm kê gì',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 18 / 13, // t7.css:1895
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                StocktakeScopeSegmented(
                  selected: state.scopeKind,
                  onSelected: widget.onSelectScopeKind,
                ),
                if (state.scopeKind != StocktakeScopeKind.all) ...[
                  const SizedBox(height: 8), // t7.css:1900
                  _buildScopePickTile(context, colors, state),
                ],
                if (state.isScopeKnown)
                  _buildSummaryCard(context, colors, state, previewItems),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 18, 4, 8), // t7.css:1895
                  child: Text(
                    'Thông tin phiên',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 18 / 13, // t7.css:1895
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.borderDefault), // t7.css:1916
                    borderRadius: BorderRadius.circular(12), // t7.css:1916
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Material(
                      color: colors.surface,
                      child: InkWell(
                        onTap: () => _pickCounter(context),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48), // t7.css:1917
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8), // t7.css:1917
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Người đếm',
                                    style: VTypography.bodyDefault.copyWith(
                                      fontSize: 14,
                                      height: 20 / 14, // t7.css:1918
                                      fontWeight: FontWeight.w400,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                                Text(
                                  state.counterName ?? '',
                                  style: VTypography.bodyDefault.copyWith(
                                    fontSize: 14,
                                    height: 20 / 14, // t7.css:1919
                                    fontWeight: FontWeight.w600,
                                    color: colors.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 10), // t7.css:1917
                                VIcon(
                                  icon: VIcons.chevronRight,
                                  size: 18, // t7.css:1896
                                  color: colors.textMuted,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12), // t7.css:1920
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lý do kiểm kê',
                      style: VTypography.caption.copyWith(
                        fontSize: 12,
                        height: 16 / 12, // t7.css:1921
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4), // t7.css:1920
                    Container(
                      height: 44, // t7.css:1922
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        border: Border.all(
                          color: reasonEmpty
                              ? colors.danger // t7.css:1925
                              : _reasonFocused
                              ? colors.primary // t7.css:1923
                              : colors.borderInput, // t7.css:1922
                        ),
                        borderRadius: BorderRadius.circular(VRadius.input),
                      ),
                      alignment: Alignment.center,
                      child: TextField(
                        key: const Key('stocktake_reason_field'),
                        controller: widget.reasonController,
                        focusNode: _reasonFocus,
                        onChanged: widget.onReasonChanged,
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 14,
                          height: 20 / 14, // t7.css:1924
                          fontWeight: FontWeight.w500,
                          color: colors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          hintText: 'Nhập lý do kiểm kê',
                          hintStyle: VTypography.bodyDefault.copyWith(
                            fontSize: 14,
                            height: 20 / 14,
                            fontWeight: FontWeight.w500,
                            color: colors.textMuted,
                          ),
                        ),
                      ),
                    ),
                    if (reasonEmpty) ...[
                      const SizedBox(height: 4), // t7.css:1920
                      Text(
                        'Nhập lý do kiểm kê',
                        style: VTypography.caption.copyWith(
                          fontSize: 12,
                          height: 16 / 12, // t7.css:1926
                          fontWeight: FontWeight.w400,
                          color: colors.danger,
                        ),
                      ),
                    ],
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 16, 4, 0), // t7.css:1927
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: VIcon(
                          icon: VIcons.info,
                          size: 16, // t7.css:1928
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 8), // t7.css:1927
                      Expanded(
                        child: Text(
                          'Hàng vẫn bán, nhận bình thường trong lúc kiểm; chênh lệch tính theo tồn lúc ghi nhận.',
                          style: VTypography.caption.copyWith(
                            fontSize: 12,
                            height: 16 / 12, // t7.css:1927
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        ReceiptBottomBar(
          children: [
            if (state.submitError != null)
              VBanner(
                tone: VComponentTone.warning,
                title: state.isScopeEmptyError
                    ? state.submitError!
                    : 'Không mở được phiên',
                description: state.isScopeEmptyError
                    ? null
                    : (state.submitErrorIsNetwork
                        ? 'Kiểm tra kết nối rồi thử lại.'
                        : state.submitError!),
              ),
            if (blocker != null) ReceiptWhy(blocker),
            VButton(
              label: mobileOpenLabel(state),
              variant: VButtonVariant.primary,
              fullWidth: true,
              isLoading: submitting,
              onPressed: state.canOpenMobile && !submitting
                  ? widget.onConfirmOpen
                  : null,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildScopePickTile(
    BuildContext context,
    VColorScheme colors,
    StocktakeCreateState state,
  ) {
    final isProduct = state.scopeKind == StocktakeScopeKind.product;
    final picked = state.isScopeKnown;

    if (!picked) {
      return CustomPaint(
        painter: InventoryDashedBorderPainter(
          color: colors.borderBrand,
          radius: 12,
        ),
        child: Material(
          color: colors.surfaceBrand, // t7.css:1901
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _pickScope(context),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52), // t7.css:1900
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 12, 8), // t7.css:1900
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isProduct ? 'Chọn sản phẩm' : 'Chọn lô',
                            style: VTypography.bodyDefault.copyWith(
                              fontSize: 15,
                              height: 20 / 15, // t7.css:1903
                              fontWeight: FontWeight.w600,
                              color: colors.textBrand, // t7.css:1904
                            ),
                          ),
                          Text(
                            'Bắt buộc với phạm vi này',
                            style: VTypography.caption.copyWith(
                              fontSize: 12,
                              height: 16 / 12, // t7.css:1905
                              fontWeight: FontWeight.w400,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10), // t7.css:1900
                    VIcon(
                      icon: VIcons.chevronRight,
                      size: 18, // t7.css:1896
                      color: colors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: colors.borderDefault), // t7.css:1900
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _pickScope(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52), // t7.css:1900
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 12, 8), // t7.css:1900
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isProduct ? 'Sản phẩm' : 'Lô',
                          style: VTypography.caption.copyWith(
                            fontSize: 12,
                            height: 16 / 12, // t7.css:1905
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                        Text(
                          state.scopeDisplayName ?? '',
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 15,
                            height: 20 / 15, // t7.css:1903
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Đổi',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 18 / 13, // t7.css:1906
                      fontWeight: FontWeight.w600,
                      color: colors.textBrand,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    VColorScheme colors,
    StocktakeCreateState state,
    List<({String name, String lot})> previewItems,
  ) {
    final visiblePreview = previewItems.take(3).toList(growable: false);

    return Container(
      margin: const EdgeInsets.only(top: 12), // t7.css:1907
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), // t7.css:1907
      decoration: BoxDecoration(
        color: colors.surface, // t7.css:1907
        border: Border.all(color: colors.borderDefault), // t7.css:1907
        borderRadius: BorderRadius.circular(12), // t7.css:1907
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center, // t7.css:1908
            children: [
              Text(
                '${state.scopeLineCount}',
                style: VTypography.monoNumeric.copyWith(
                  fontSize: 34,
                  height: 38 / 34, // t7.css:1909
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: colors.textBrand,
                ),
              ),
              const SizedBox(width: 12), // t7.css:1908
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'mặt hàng sẽ được đếm',
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 14,
                        height: 20 / 14, // t7.css:1910
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      mobileScopeDesc(state.scopeKind),
                      style: VTypography.caption.copyWith(
                        fontSize: 12,
                        height: 16 / 12, // t7.css:1911
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (visiblePreview.isNotEmpty) ...[
            Container(
              margin: const EdgeInsets.only(top: 12), // t7.css:1912
              padding: const EdgeInsets.only(top: 8), // t7.css:1912
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.borderDefault)), // t7.css:1912
              ),
              child: Column(
                children: [
                  for (final item in visiblePreview)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4), // t7.css:1913
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: VTypography.bodySmall.copyWith(
                                fontSize: 13,
                                height: 18 / 13, // t7.css:1913
                                fontWeight: FontWeight.w400,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8), // t7.css:1913
                          Text(
                            item.lot,
                            style: VTypography.caption.copyWith(
                              fontSize: 12,
                              height: 16 / 12, // t7.css:1914
                              fontWeight: FontWeight.w400,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (state.scopeLineCount > 3)
            InkWell(
              onTap: () =>
                  showStocktakeScopeItemsSheet(context, items: previewItems),
              borderRadius: BorderRadius.circular(4),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 32), // t7.css:1915
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Xem cả ${state.scopeLineCount} mặt hàng',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 18 / 13, // t7.css:1915
                        fontWeight: FontWeight.w600,
                        color: colors.textBrand,
                      ),
                    ),
                    const SizedBox(width: 2), // t7.css:1915
                    VIcon(
                      icon: VIcons.chevronRight,
                      size: 16,
                      color: colors.textBrand,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
