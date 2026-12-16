import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_view.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_recount_cubit.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_recount_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_recount_view.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_rules.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_mobile_blocks.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_decimal_formatter.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_compact_segmented.dart';
import 'package:erp/features/inventory/presentation/stocktake/widgets/stocktake_matched_sheet.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_more_menu.dart';
import 'package:flutter/material.dart';

/// SCR-045 Chênh lệch và đếm lại — bản iPhone (< 1024) (Q14 — `mobileStocktakeRecount`, `stocktake.js:250-276`, `t7.css:1969-2010`).
class StocktakeRecountNarrow extends StatelessWidget {
  const StocktakeRecountNarrow({
    super.key,
    required this.state,
    required this.cubit,
    required this.controllerFor,
    required this.focusNodeFor,
    required this.onBackToList,
    required this.onReload,
    required this.onSubmit,
    required this.onCancel,
    required this.onKeepFirst,
    required this.onNextFocus,
  });

  final StocktakeRecountState state;
  final StocktakeRecountCubit cubit;
  final TextEditingController Function(String lineId) controllerFor;
  final FocusNode Function(String lineId) focusNodeFor;
  final VoidCallback onBackToList;
  final VoidCallback onReload;
  final VoidCallback onSubmit;
  final VoidCallback onCancel;
  final ValueChanged<StocktakeLine> onKeepFirst;
  final ValueChanged<String> onNextFocus;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final session = state.session;
    final hasStateChange = state.stateChangeKind != null;

    Widget backButton() => IconButton(
      tooltip: 'Quay lại',
      onPressed: onBackToList,
      icon: VIcon(
        icon: VIcons.arrowLeft,
        size: 20,
        color: colors.textPrimary,
      ),
    );

    if (state.status == StocktakeRecountStatus.loading) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(title: 'Chênh lệch và đếm lại', leading: backButton()),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: InventoryLoading(
            blocks: [
              InventorySkeletonBlock.text,
              InventorySkeletonBlock.row,
              InventorySkeletonBlock.row,
            ],
          ),
        ),
      );
    }

    if (state.status == StocktakeRecountStatus.loadError || session == null) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(title: 'Chênh lệch và đếm lại', leading: backButton()),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: InventoryEmpty(
              title: 'Không tải được phiên kiểm kê',
              description: 'Kiểm tra kết nối rồi thử lại.',
              actionLabel: 'Thử lại',
              onAction: onReload,
            ),
          ),
        ),
      );
    }

    final subtitle = '${session.code} · Đếm lại lần 1';

    if (hasStateChange) {
      final isLockLost =
          state.stateChangeKind == StocktakeStateChangeKind.lockLost;
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(
          title: 'Chênh lệch và đếm lại',
          subtitle: subtitle,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: InventoryStale(
            title: isLockLost
                ? 'Phiên không còn hiệu lực'
                : 'Người khác vừa nộp phiên này',
            description: isLockLost
                ? 'Phiên đã bị hủy hoặc đã mở khóa. Số đã đếm vẫn được lưu.'
                : 'Tải lại để xem bước hiện hành của phiên.',
            actionLabel: isLockLost ? 'Về kiểm kê' : 'Tải lại',
            onAction: isLockLost ? onBackToList : onReload,
          ),
        ),
      );
    }

    final varianceLines = state.varianceLines;
    final matchedLines = state.matchedLines;
    final missing = state.missingCount;
    final done = varianceLines.length - missing;
    final isBusy = state.status == StocktakeRecountStatus.submitting;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: VAppBar(
        title: 'Chênh lệch và đếm lại',
        subtitle: subtitle,
        leading: backButton(),
        actions: [
          InventoryMoreMenu(
            label: 'Hủy phiên',
            enabled: !isBusy,
            onSelected: onCancel,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), // t7.css:1980
              children: [
                _buildSummaryStrip(
                  context,
                  varianceCount: varianceLines.length,
                  matchedLines: matchedLines,
                  doneCount: done,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 10, 4, 14), // t7.css:1992
                  child: Text(
                    'Kết quả vòng trước được giữ nguyên trong lịch sử.',
                    style: VTypography.caption.copyWith(
                      fontSize: 12,
                      height: 16 / 12, // t7.css:1992
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(13, 0, 13, 6), // t7.css:1994
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Theo sổ',
                          style: VTypography.caption.copyWith(
                            fontSize: 12,
                            height: 16 / 12, // t7.css:1994
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8), // t7.css:1993
                      Expanded(
                        child: Text(
                          'Đếm đầu',
                          style: VTypography.caption.copyWith(
                            fontSize: 12,
                            height: 16 / 12,
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 128, // t7.css:1993
                        child: Text(
                          'Đếm lại',
                          textAlign: TextAlign.right, // t7.css:1995
                          style: VTypography.caption.copyWith(
                            fontSize: 12,
                            height: 16 / 12,
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                for (var i = 0; i < varianceLines.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8), // t7.css:1997
                  _MobileRecountCard(
                    line: varianceLines[i],
                    inputText: state.inputs[varianceLines[i].lineId] ?? '',
                    selectedReason: state.reasons[varianceLines[i].lineId],
                    controller: controllerFor(varianceLines[i].lineId),
                    focusNode: focusNodeFor(varianceLines[i].lineId),
                    onChanged: (v) =>
                        cubit.setCount(varianceLines[i].lineId, v),
                    onSubmitted: () => onNextFocus(varianceLines[i].lineId),
                    onKeepFirst: () => onKeepFirst(varianceLines[i]),
                    onSelectReason: (r) =>
                        cubit.setReason(varianceLines[i].lineId, r),
                  ),
                ],
              ],
            ),
          ),
          ReceiptBottomBar(
            children: [
              if (state.submitError != null) ...[
                VBanner(
                  tone: VComponentTone.warning,
                  title: stocktakeRecountSubmitError(
                    network: state.submitErrorIsNetwork,
                    message: state.submitError!,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (missing > 0) ...[
                Text(
                  'Còn $missing mặt hàng chưa đếm lại',
                  textAlign: TextAlign.center,
                  style: VTypography.caption.copyWith(
                    fontSize: 12,
                    height: 16 / 12, // t7.css:1972
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              VButton(
                label: 'Ghi nhận điều chỉnh',
                fullWidth: true,
                isLoading: isBusy,
                onPressed: missing == 0 && !isBusy ? onSubmit : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStrip(
    BuildContext context, {
    required int varianceCount,
    required List<StocktakeLine> matchedLines,
    required int doneCount,
  }) {
    final colors = context.vColors;
    final labelStyle = VTypography.caption.copyWith(
      fontSize: 12,
      height: 16 / 12, // t7.css:1984
      fontWeight: FontWeight.w400,
      color: colors.textSecondary,
    );
    final numStyle = VTypography.headingH3.copyWith(
      fontSize: 20,
      height: 26 / 20, // t7.css:1985
      fontWeight: FontWeight.w700,
      fontFamily: VTypography.monoFontFamily,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: colors.textPrimary,
    );

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12), // t7.css:1981
        border: Border.all(color: colors.borderDefault),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Material(
          color: colors.surface,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ), // t7.css:1982
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Mặt hàng lệch', maxLines: 1, style: labelStyle),
                        const SizedBox(height: 2),
                        Text(
                          '$varianceCount',
                          style: numStyle.copyWith(color: colors.warning), // t7.css:1986
                        ),
                      ],
                    ),
                  ),
                ),
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: colors.borderDefault,
                ),
                Expanded(
                  child: Semantics(
                    button: true,
                    label: 'Xem ${matchedLines.length} mặt hàng khớp',
                    child: InkWell(
                      onTap: () =>
                          showStocktakeMatchedSheet(context, matchedLines),
                      child: Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Khớp', maxLines: 1, style: labelStyle),
                                const SizedBox(height: 2),
                                Text('${matchedLines.length}', style: numStyle),
                              ],
                            ),
                          ),
                          Positioned(
                            right: 8, // t7.css:1990
                            top: 10,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Xem',
                                  style: VTypography.caption.copyWith(
                                    fontSize: 12,
                                    height: 16 / 12, // t7.css:1988
                                    fontWeight: FontWeight.w600,
                                    color: colors.textBrand,
                                  ),
                                ),
                                VIcon(
                                  icon: VIcons.chevronRight,
                                  size: 14, // t7.css:1991
                                  color: colors.textBrand,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: colors.borderDefault,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Đã đếm lại', maxLines: 1, style: labelStyle),
                        const SizedBox(height: 2),
                        Text('$doneCount/$varianceCount', style: numStyle),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileRecountCard extends StatefulWidget {
  const _MobileRecountCard({
    required this.line,
    required this.inputText,
    required this.selectedReason,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    required this.onKeepFirst,
    required this.onSelectReason,
  });

  final StocktakeLine line;
  final String inputText;
  final StocktakeLossReason? selectedReason;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final VoidCallback onKeepFirst;
  final ValueChanged<StocktakeLossReason> onSelectReason;

  @override
  State<_MobileRecountCard> createState() => _MobileRecountCardState();
}

class _MobileRecountCardState extends State<_MobileRecountCard> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(covariant _MobileRecountCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_onFocus);
      widget.focusNode.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocus);
    super.dispose();
  }

  void _onFocus() {
    if (mounted) setState(() => _focused = widget.focusNode.hasFocus);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final line = widget.line;
    final needsReason = stocktakeNeedsReason(line, widget.inputText);
    final activeReason = widget.selectedReason ?? defaultLossReason(line);

    return Container(
      padding: const EdgeInsets.all(12), // t7.css:1996
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(12), // t7.css:1996
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.productName,
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 15,
                        height: 20 / 15, // t7.css:2000
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2), // t7.css:1999
                    Text.rich(
                      TextSpan(
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 18 / 13, // t7.css:2001
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                        children: [
                          TextSpan(text: stocktakeLotText(line)),
                          if (line.isExpired) ...[
                            const TextSpan(text: ' · '),
                            TextSpan(
                              text: 'Hết hạn',
                              style: TextStyle(
                                fontWeight: FontWeight.w600, // t7.css:1969
                                color: colors.danger,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8), // t7.css:1998
              VBadge(
                label: varianceLabel(line.variance ?? 0, line.uom),
                tone: VComponentTone.warning,
                isSmall: true,
              ),
            ],
          ),
          const SizedBox(height: 10), // t7.css:1996
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8), // t7.css:2002
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: colors.borderDefault),
                bottom: BorderSide(color: colors.borderDefault),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildQtyReadout(
                    colors,
                    qty: formatQuantity((line.bookQty ?? 0).toDouble()),
                    uom: line.uom,
                    isFirst: false,
                  ),
                ),
                const SizedBox(width: 8), // t7.css:1993
                Expanded(
                  child: _buildQtyReadout(
                    colors,
                    qty: formatQuantity((line.firstQty ?? 0).toDouble()),
                    uom: line.uom,
                    isFirst: true,
                  ),
                ),
                const SizedBox(width: 8),
                Semantics(
                  label: 'Đếm lại ${line.productName}',
                  child: Container(
                    width: 128, // t7.css:1993
                    height: 44, // t7.css:1976
                    padding: EdgeInsets.symmetric(
                      horizontal: _focused ? 9 : 10,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      border: Border.all(
                        color: _focused ? colors.primary : colors.borderInput,
                        width: _focused ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: Key('recount_input_${line.lineId}'),
                            controller: widget.controller,
                            focusNode: widget.focusNode,
                            textAlign: TextAlign.right,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            textInputAction: TextInputAction.next,
                            inputFormatters: const [
                              InventoryDecimalInputFormatter(),
                            ],
                            onChanged: widget.onChanged,
                            onSubmitted: (_) => widget.onSubmitted(),
                            style: VTypography.bodyDefault.copyWith(
                              fontSize: 17, // t7.css:1978
                              height: 22 / 17,
                              fontWeight: FontWeight.w700,
                              fontFamily: VTypography.monoFontFamily,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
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
                              hintStyle: VTypography.bodyDefault.copyWith(
                                fontSize: 17,
                                height: 22 / 17,
                                fontWeight: FontWeight.w700,
                                fontFamily: VTypography.monoFontFamily,
                                color: colors.textMuted,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6), // t7.css:1979
                        Text(
                          line.uom,
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13,
                            height: 18 / 13, // t7.css:1979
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
          const SizedBox(height: 6), // t7.css:1996 (10) + t7.css:2006 (-4)
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: widget.onKeepFirst,
              borderRadius: BorderRadius.circular(16), // t7.css:2007
              child: Container(
                height: 32, // t7.css:2007
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border.all(color: colors.borderDefault),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    stocktakeKeepLabel(line, web: false),
                    style: VTypography.caption.copyWith(
                      fontSize: 12,
                      height: 16 / 12, // t7.css:2007
                      fontWeight: FontWeight.w600,
                      color: colors.textBrand,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (needsReason) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                SizedBox(
                  width: 36, // t7.css:2009
                  child: Text(
                    'Lý do',
                    style: VTypography.caption.copyWith(
                      fontSize: 12,
                      height: 16 / 12, // t7.css:2009
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 10), // t7.css:2008
                Expanded(
                  child: InventoryCompactSegmented<StocktakeLossReason>(
                    semanticsLabel: 'Lý do',
                    items: const [
                      (StocktakeLossReason.loss, 'Thất thoát', null),
                      (StocktakeLossReason.damaged, 'Hỏng', null),
                      (StocktakeLossReason.expired, 'Hết hạn', null),
                    ],
                    selected: activeReason,
                    onChanged: widget.onSelectReason,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQtyReadout(
    VColorScheme colors, {
    required String qty,
    required String uom,
    required bool isFirst,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          qty,
          style: VTypography.bodyDefault.copyWith(
            fontSize: 18, // t7.css:2003
            height: 24 / 18,
            fontWeight: FontWeight.w700,
            fontFamily: VTypography.monoFontFamily,
            fontFeatures: const [FontFeature.tabularFigures()],
            color: isFirst ? colors.warning : colors.textPrimary, // t7.css:2004
          ),
        ),
        const SizedBox(width: 4), // t7.css:2005
        Flexible(
          child: Text(
            uom,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: VTypography.caption.copyWith(
              fontSize: 12,
              height: 16 / 12, // t7.css:2005
              fontWeight: FontWeight.w500,
              color: colors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
