import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_cubit.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_view.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_rules.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_segmented.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_blocks.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_search_field.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_decimal_formatter.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_flow_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_text_link.dart';
import 'package:erp/features/inventory/presentation/stocktake/widgets/stocktake_unexpected_add_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// SCR-044 Đếm mù — bản web (≥ 1024) (Q8 — `stocktake-count-web.js`, `t7.css:1328-1345`).
class StocktakeCountWide extends StatelessWidget {
  const StocktakeCountWide({
    super.key,
    required this.state,
    required this.cubit,
    required this.searchController,
    required this.searchFocusNode,
    required this.controllerFor,
    required this.focusNodeFor,
    required this.onBackToList,
    required this.onReload,
    required this.onSubmit,
    required this.onCancel,
    required this.onNextFocus,
    required this.onUnexpectedAdded,
  });

  final StocktakeCountState state;
  final StocktakeCountCubit cubit;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final TextEditingController Function(String lineId) controllerFor;
  final FocusNode Function(String lineId) focusNodeFor;
  final VoidCallback onBackToList;
  final VoidCallback onReload;
  final VoidCallback onSubmit;
  final VoidCallback onCancel;
  final ValueChanged<String> onNextFocus;
  final ValueChanged<StocktakeLine> onUnexpectedAdded;

  static const _steps = ['Tạo phiên', 'Đếm mù', 'Đếm lại', 'Ghi nhận'];

  @override
  Widget build(BuildContext context) {
    final session = state.session;
    final title = stocktakeCountTitle(session);
    final hasStateChange = state.stateChangeKind != null;

    Widget body;
    Widget footer;

    if (state.status == StocktakeCountStatus.loading) {
      body = _buildLoading(context);
      footer = InventoryFlowFooter(
        actions: [
          VButton(
            label: 'Nộp kết quả đếm',
            onPressed: null,
          ),
        ],
      );
    } else if (state.status == StocktakeCountStatus.loadError || session == null) {
      body = WarehouseWebCard(
        child: ReceiptCenterMessage(
          icon: VIcons.error,
          danger: true,
          title: 'Không tải được phiên kiểm kê',
          message: 'Kiểm tra kết nối rồi thử lại.',
          action: VButton(
            label: 'Thử lại',
            variant: VButtonVariant.secondary,
            onPressed: onReload,
          ),
        ),
      );
      footer = const InventoryFlowFooter(actions: []);
    } else if (hasStateChange) {
      final isLockLost = state.stateChangeKind == StocktakeStateChangeKind.lockLost;
      body = WarehouseWebCard(
        child: ReceiptCenterMessage(
          icon: isLockLost ? VIcons.lock : VIcons.warning,
          danger: false,
          warn: true,
          title: isLockLost
              ? 'Phiên không còn hiệu lực'
              : 'Người khác vừa nộp phiên này',
          message: isLockLost
              ? 'Phiên đã bị hủy. Số đã đếm vẫn được lưu.'
              : 'Tải lại để xem bước hiện hành của phiên.',
          action: VButton(
            label: isLockLost ? 'Về kiểm kê' : 'Tải lại',
            variant: VButtonVariant.secondary,
            onPressed: isLockLost ? onBackToList : onReload,
          ),
        ),
      );
      footer = const InventoryFlowFooter(actions: []);
    } else {
      final uncounted = state.uncountedCount;
      final isBusy = state.status == StocktakeCountStatus.submitting;
      final blocker = firstCountBlocker(uncounted) ?? '';
      final warning = state.submitError != null
          ? stocktakeCountSubmitError(
              network: state.submitErrorIsNetwork,
              message: state.submitError!,
            )
          : null;

      body = _buildReadyCard(context, session);
      footer = InventoryFlowFooter(
        leading: InventoryTextLink(
          label: 'Hủy phiên',
          danger: true,
          onTap: isBusy ? null : onCancel,
        ),
        reason: blocker,
        warning: warning,
        actions: [
          VButton(
            label: 'Nộp kết quả đếm',
            isLoading: isBusy,
            onPressed: uncounted == 0 && !isBusy ? onSubmit : null,
          ),
        ],
      );
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.slash): () {
          final focusCtx = FocusManager.instance.primaryFocus?.context;
          if (focusCtx != null &&
              (focusCtx.widget is EditableText ||
                  focusCtx.findAncestorWidgetOfExactType<EditableText>() !=
                      null)) {
            return;
          }
          searchFocusNode.requestFocus();
        },
      },
      child: FocusScope(
        child: InventoryFlowPage(
          crumb: 'Kho · Kiểm kê',
          onCrumb: onBackToList,
          title: title,
          headTrailing: const InventoryFlowSteps(labels: _steps, current: 1),
          width: null,
          body: body,
          footer: footer,
        ),
      ),
    );
  }

  Widget _buildLoading(BuildContext context) {
    final colors = context.vColors;
    return WarehouseWebCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: VSkeleton(width: 240, height: 32, borderRadius: 6),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: VSkeleton(width: 520, height: 40, borderRadius: 8),
            ),
          ),
          for (var i = 0; i < 5; i++)
            Container(
              height: 52,
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.borderDefault)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.centerLeft,
              child: const VSkeleton(
                width: double.infinity,
                height: 16,
                borderRadius: 4,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReadyCard(BuildContext context, StocktakeSession session) {
    final colors = context.vColors;
    final counted = state.countedCount;
    final total = state.totalCount;
    final progress = total > 0 ? (counted / total).clamp(0.0, 1.0) : 0.0;
    final visible = state.visibleLines;

    final selectedFilterIdx = switch (state.filter) {
      StocktakeCountFilter.todo => 0,
      StocktakeCountFilter.done => 1,
      StocktakeCountFilter.all => 2,
    };

    return WarehouseWebCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // (a) Đầu thẻ .t7cn1-h (t7.css:1332-1333)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$counted',
                            style: VTypography.headingH2.copyWith(
                              fontSize: 24,
                              height: 1.55, // shared/components.css:256
                              fontWeight: FontWeight.w700,
                              fontFamily: VTypography.monoFontFamily,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              color: colors.textPrimary,
                            ),
                          ),
                          TextSpan(
                            text: '/$total',
                            style: VTypography.bodyDefault.copyWith(
                              fontSize: 16,
                              height: 1.55, // shared/components.css:256
                              fontWeight: FontWeight.w700,
                              fontFamily: VTypography.monoFontFamily,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12), // t7.css:1333
                    Text(
                      'mặt hàng đã đếm',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 1.55, // shared/components.css:256
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    ClipRRect(
                      key: const Key('count_progress_bar'),
                      borderRadius: BorderRadius.circular(999), // t7.css:1328
                      child: Container(
                        width: 180,
                        height: 8,
                        color: VColors.neutral200, // t7.css:1328
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: progress,
                          child: Container(
                            key: const Key('count_progress_fill'),
                            height: 8,
                            color: colors.info, // t7.css:1328
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 24), // t7.css:1332
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VIcon(
                      icon: VIcons.info,
                      size: 16, // t7.css:1223
                      color: colors.textSecondary,
                    ),
                    const SizedBox(width: 6), // t7.css:1222
                    Text(
                      'Số theo sổ chỉ hiện sau khi nộp lần đếm đầu.',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 1.55, // shared/components.css:256
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // (b) Hàng công cụ .t7k-tool (t7.css:1058, 1087, 1330, 1334)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      WarehouseSegmented(
                        items: [
                          WarehouseSegment(label: 'Chưa đếm', count: state.uncountedCount),
                          WarehouseSegment(label: 'Đã đếm', count: counted),
                          WarehouseSegment(label: 'Tất cả', count: total),
                        ],
                        selected: selectedFilterIdx,
                        onSelected: (idx) {
                          const filters = [
                            StocktakeCountFilter.todo,
                            StocktakeCountFilter.done,
                            StocktakeCountFilter.all,
                          ];
                          cubit.setFilter(filters[idx]);
                        },
                      ),
                      const SizedBox(width: 12), // t7.css:1087
                      Flexible(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 320),
                          child: WarehouseWebSearchField(
                            fieldKey: const Key('count_wide_search'),
                            controller: searchController,
                            focusNode: searchFocusNode,
                            width: double.infinity, // t7.css:1330 (tối đa 320)
                            hint: 'Tìm hoặc quét sản phẩm',
                            onChanged: cubit.setQuery,
                            onClear: () {
                              searchController.clear();
                              cubit.setQuery('');
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ), // t7.css:1334
                      decoration: BoxDecoration(
                        border: Border.all(color: colors.borderDefault),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Enter',
                        style: VTypography.caption.copyWith(
                          fontSize: 12,
                          height: 1.55, // shared/components.css:256
                          fontWeight: FontWeight.w600,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    Text(
                      ' sang dòng tiếp',
                      style: VTypography.caption.copyWith(
                        fontSize: 12,
                        height: 1.55, // shared/components.css:256
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // (c) Bảng .t7sw-table.t7cn-t (t7.css:608-610, 1335-1339)
          _buildTableHeader(context),
          if (visible.isEmpty)
            _buildEmptyTableRow(context)
          else
            for (final line in visible)
              _CountTableRow(
                key: ValueKey(line.lineId),
                indexLabel: stocktakeLineIndexLabel(session, line),
                line: line,
                controller: controllerFor(line.lineId),
                focusNode: focusNodeFor(line.lineId),
                onChanged: (v) => cubit.setCount(line.lineId, v),
                onSubmitted: () => onNextFocus(line.lineId),
              ),

          // (d) Hàng thêm .t7cn-addrow (t7.css:1338)
          Padding(
            padding: const EdgeInsets.only(bottom: 0),
            child: Row(
              children: [
                const SizedBox(width: 49),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 20, 16), // t7.css:1338
                    child: StocktakeUnexpectedAddField(
                      cubit: cubit,
                      onAdded: onUnexpectedAdded,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(BuildContext context) {
    final colors = context.vColors;
    final thStyle = VTypography.caption.copyWith(
      fontSize: 12,
      height: 18 / 12, // t7.css:609
      fontWeight: FontWeight.w700,
      color: colors.textSecondary,
    );
    return Container(
      height: 40, // t7.css:609
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(
          top: BorderSide(color: colors.borderDefault),
          bottom: BorderSide(color: colors.borderDefault),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 49,
            child: Padding(
              padding: const EdgeInsets.only(left: 20, right: 12), // t7.css:1336
              child: Text('#', style: thStyle),
            ),
          ),
          Expanded(
            flex: 351,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Sản phẩm', style: thStyle),
            ),
          ),
          Expanded(
            flex: 193,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Lô', style: thStyle),
            ),
          ),
          Expanded(
            flex: 289,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Tình trạng lô', style: thStyle),
            ),
          ),
          SizedBox(
            width: 172,
            child: Padding(
              padding: const EdgeInsets.only(left: 12, right: 20), // t7.css:1336
              child: Text('Đếm được', style: thStyle, textAlign: TextAlign.right),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyTableRow(BuildContext context) {
    final colors = context.vColors;
    final isAllDone =
        state.filter == StocktakeCountFilter.todo && state.query.trim().isEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 28), // t7.css:1261
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      alignment: Alignment.center,
      child: isAllDone
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                VIcon(
                  icon: VIcons.check,
                  size: 16, // t7.css:1339
                  color: colors.success,
                ),
                const SizedBox(width: 4),
                Text(
                  'Đã đếm hết các mặt hàng. Kiểm lại ở "Đã đếm" hoặc nộp kết quả.',
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14,
                    height: 1.55, // shared/components.css:256 // t7.css:610
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Không tìm thấy sản phẩm',
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14,
                    height: 1.55, // shared/components.css:256
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
                Text(
                  'Thử mã, tên hoặc bộ lọc khác.',
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14,
                    height: 1.55, // shared/components.css:256
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
    );
  }
}

class _CountTableRow extends StatefulWidget {
  const _CountTableRow({
    super.key,
    required this.indexLabel,
    required this.line,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
  });

  final String indexLabel;
  final StocktakeLine line;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  @override
  State<_CountTableRow> createState() => _CountTableRowState();
}

class _CountTableRowState extends State<_CountTableRow> {
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant _CountTableRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_onFocusChange);
      widget.focusNode.addListener(_onFocusChange);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  void _onFocusChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final focused = widget.focusNode.hasFocus;
    final bg = focused
        ? colors.surfaceBrand // t7.css:1337
        : (_hovered ? colors.background : Colors.transparent);

    final lotState = stocktakeLotState(widget.line);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Container(
        key: Key('count_row_${widget.line.lineId}'),
        constraints: const BoxConstraints(minHeight: 52), // t7.css:1335
        padding: const EdgeInsets.symmetric(vertical: 8), // t7.css:610
        decoration: BoxDecoration(
          color: bg,
          border: Border(bottom: BorderSide(color: colors.borderDefault)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 49,
              child: Padding(
                padding: const EdgeInsets.only(left: 20, right: 12), // t7.css:1336
                child: Text(
                  widget.indexLabel,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14,
                    height: 1.55, // shared/components.css:256
                    fontWeight: FontWeight.w400,
                    fontFamily: VTypography.monoFontFamily,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 351,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.line.productName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 14,
                        height: 1.55, // shared/components.css:256
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    if (widget.line.productCode.trim().isNotEmpty)
                      Text(
                        widget.line.productCode,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.caption.copyWith(
                          fontSize: 12,
                          height: 1.55, // shared/components.css:256
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 193,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: widget.line.lotCode != null
                    ? Text(
                        widget.line.lotCode!,
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 14,
                          height: 1.55, // shared/components.css:256
                          fontWeight: FontWeight.w400,
                          fontFamily: VTypography.monoFontFamily,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: colors.textPrimary,
                        ),
                      )
                    : Text(
                        'Không theo lô',
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 14,
                          height: 1.55, // shared/components.css:256
                          fontWeight: FontWeight.w400,
                          color: colors.textMuted, // t7.css:620
                        ),
                      ),
              ),
            ),
            Expanded(
              flex: 289,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: switch (lotState) {
                    StocktakeLotState.unexpected => const VBadge(
                      label: 'Hàng thực tế',
                      tone: VComponentTone.info,
                      isSmall: true,
                    ),
                    StocktakeLotState.expired => const VBadge(
                      label: 'Hết hạn',
                      tone: VComponentTone.danger,
                      isSmall: true,
                    ),
                    StocktakeLotState.sellable => Text(
                      'Bán được',
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 14,
                        height: 20 / 14,
                        fontWeight: FontWeight.w400,
                        color: colors.textMuted,
                      ),
                    ),
                  },
                ),
              ),
            ),
            SizedBox(
              width: 172,
              child: Padding(
                padding: const EdgeInsets.only(left: 12, right: 20), // t7.css:1336
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _CountNumberInput(
                    lineId: widget.line.lineId,
                    uom: widget.line.uom,
                    controller: widget.controller,
                    focusNode: widget.focusNode,
                    focused: focused,
                    onChanged: widget.onChanged,
                    onSubmitted: widget.onSubmitted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountNumberInput extends StatelessWidget {
  const _CountNumberInput({
    required this.lineId,
    required this.uom,
    required this.controller,
    required this.focusNode,
    required this.focused,
    required this.onChanged,
    required this.onSubmitted,
  });

  final String lineId;
  final String uom;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool focused;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      width: 140, // t7.css:1329
      height: 36, // t7.css:1214
      padding: const EdgeInsets.symmetric(horizontal: 10), // t7.css:1214
      decoration: BoxDecoration(
        color: colors.surface, // t7.css:1214
        border: Border.all(
          color: focused ? colors.primary : colors.borderInput, // t7.css:1329
        ),
        borderRadius: BorderRadius.circular(8), // t7.css:1214
        boxShadow: focused
            ? [
                BoxShadow(
                  color: colors.surfaceBrand,
                  spreadRadius: 3, // t7.css:1329
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: Key('count_input_$lineId'),
              controller: controller,
              focusNode: focusNode,
              textAlign: TextAlign.right, // t7.css:1329
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
              inputFormatters: const [InventoryDecimalInputFormatter()],
              onChanged: onChanged,
              onSubmitted: (_) => onSubmitted(),
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                height: 18 / 13, // t7.css:1215
                fontWeight: FontWeight.w400,
                fontFamily: VTypography.monoFontFamily,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: colors.textPrimary,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: '—',
                hintStyle: VTypography.bodySmall.copyWith(
                  fontSize: 13,
                  height: 18 / 13,
                  fontWeight: FontWeight.w400,
                  fontFamily: VTypography.monoFontFamily,
                  color: colors.textMuted,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6), // t7.css:1216
          Text(
            uom,
            style: VTypography.caption.copyWith(
              fontSize: 12,
              height: 16 / 12, // t7.css:1216
              fontWeight: FontWeight.w400,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
