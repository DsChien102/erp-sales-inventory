import 'dart:math' as math;

import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../data/stock/stock_models.dart';
import '../../logic/inventory_format.dart';
import '../../logic/stock/stock_list_cubit.dart';
import '../../logic/stock/stock_list_rules.dart';
import '../../logic/stock/stock_list_state.dart';
import '../../logic/stock/stock_list_view.dart';
import '../hub/warehouse_segmented.dart';
import '../hub/warehouse_web_search_field.dart';
import '../patterns/inventory_meta_text.dart';
import '../patterns/inventory_states.dart';
import 'stock_indicator_badge.dart';

/// Màn Tồn kho web (>= 1024) đặt trong `WarehouseWebFrame` (Q19–Q21; stock-web.js).
/// Chiếm hết chiều cao khung cho: bộ lọc, dòng tên cột và chân bảng đứng yên,
/// chỉ các dòng sản phẩm cuộn (như Đơn hàng, Sản phẩm).

// R4 (review T7-F1): bảng HTML tự co — đo trên proto-stock__loaded-1280 cột
// Sản phẩm ≈ 248, Chỉ báo ≈ 226; hai cột này chia phần dư theo tỉ lệ đó, các
// cột số giữ cố định (Q20).
const int _kProductFlex = 248;
const int _kIndicatorFlex = 226;

class StockListWide extends StatefulWidget {
  const StockListWide({
    super.key,
    required this.cubit,
    required this.state,
    required this.searchController,
    required this.searchFocusNode,
    required this.onOpenDetail,
  });

  final StockListCubit cubit;
  final StockListState state;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final ValueChanged<StockOverviewItem> onOpenDetail;

  @override
  State<StockListWide> createState() => _StockListWideState();
}

class _StockListWideState extends State<StockListWide> {
  StockListCubit get cubit => widget.cubit;
  StockListState get state => widget.state;
  TextEditingController get searchController => widget.searchController;
  FocusNode get searchFocusNode => widget.searchFocusNode;
  ValueChanged<StockOverviewItem> get onOpenDetail => widget.onOpenDetail;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleGlobalKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleGlobalKey);
    super.dispose();
  }

  bool _handleGlobalKey(KeyEvent event) {
    if (!mounted) return false;
    // Q21: chỉ khi tab Tồn kho đang hiện (route trên cùng), không bắt khi bị
    // trang chi tiết / hộp thoại che (route cũ vẫn sống do maintainState).
    if (ModalRoute.of(context)?.isCurrent == false) return false;
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.slash &&
        !HardwareKeyboard.instance.isControlPressed &&
        !HardwareKeyboard.instance.isMetaPressed &&
        !HardwareKeyboard.instance.isAltPressed) {
      final focusContext = FocusManager.instance.primaryFocus?.context;
      final inEditable =
          focusContext != null &&
          (focusContext.widget is EditableText ||
              focusContext.findAncestorWidgetOfExactType<EditableText>() != null);
      if (!inEditable) {
        searchFocusNode.requestFocus();
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return _buildContent(context);
  }

  Widget _buildContent(BuildContext context) {
    final vColors = context.vColors;

    if (state.status == StockListStatus.denied) {
      return SingleChildScrollView(
        child: _WebCard(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: InventoryDenied(
              what: 'xem tồn kho',
              next: 'Bạn chưa được cấp quyền xem tồn kho. Liên hệ chủ cửa hàng nếu cần.',
              onExit: () => context.go('/warehouse'),
            ),
          ),
        ),
      );
    }

    if (state.status == StockListStatus.loadError && state.data == null) {
      return _StartCard(
        icon: VIcons.warning,
        iconBg: vColors.dangerBg,
        iconColor: vColors.danger,
        title: 'Không thể tải dữ liệu tồn kho',
        description:
            state.error?.userMessage() ??
            'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.',
        actionLabel: 'Thử lại',
        actionVariant: VButtonVariant.secondary,
        onAction: cubit.load,
      );
    }

    if (state.status == StockListStatus.loading && state.data == null) {
      return _WebCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildToolbar(context, showCounts: false, allProducts: const []),
            Expanded(
              child: _buildTable(
                vColors,
                itemCount: 6,
                itemBuilder: (_, _) => _SkeletonRow(vColors: vColors),
              ),
            ),
          ],
        ),
      );
    }

    final data = state.data;
    if (data == null || data.products.isEmpty) {
      return _StartCard(
        icon: VIcons.inbox,
        iconBg: vColors.surfaceBrand,
        iconColor: vColors.primary,
        title: 'Chưa có dữ liệu tồn kho',
        description: 'Kho chưa có hàng. Lập phiếu nhận đầu tiên để bắt đầu theo dõi tồn kho.',
        actionLabel: 'Lập phiếu nhận',
        actionVariant: VButtonVariant.primary,
        onAction: () => context.push('/warehouse/receipts/new'),
      );
    }

    final visible = state.visible;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.stale) ...[
          _StaleStrip(onRefresh: cubit.refresh),
          const SizedBox(height: 16), // t7.css:1057
        ],
        Expanded(
          child: _WebCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildToolbar(context, showCounts: true, allProducts: data.products),
                if (visible.isEmpty)
                  Expanded(
                    child: SingleChildScrollView(
                      child: _NoResultBlock(
                        onReset: () {
                          searchController.clear();
                          cubit.clearSearchAndFilter();
                        },
                      ),
                    ),
                  )
                else ...[
                  Expanded(
                    child: _buildTable(
                      vColors,
                      // Đổi bộ lọc / từ khoá thì danh sách về lại đầu.
                      listKey: ValueKey((state.filter, state.query)),
                      itemCount: visible.length,
                      itemBuilder: (_, i) => _StockTableRow(
                        key: Key('stock_row_${visible[i].productId}'),
                        item: visible[i],
                        filter: state.filter,
                        divider: i < visible.length - 1,
                        onTap: () => onOpenDetail(visible[i]),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // t7.css:626
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: vColors.borderDefault)),
                    ),
                    child: Text(
                      'Hiển thị ${visible.length} / ${data.products.length} sản phẩm',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13, // t7.css:626 --sh-fs-sm
                        height: 20 / 13,
                        fontWeight: FontWeight.w400, // t7.css:626
                        color: vColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Dòng tên cột đứng yên, các dòng cuộn dọc; thẻ hẹp hơn 960 thì cả bảng cuộn ngang.
  Widget _buildTable(
    VColorScheme vColors, {
    Key? listKey,
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: math.max(constraints.maxWidth, 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTableHeader(vColors),
              Expanded(
                child: ListView.builder(
                  key: listKey,
                  padding: EdgeInsets.zero,
                  itemCount: itemCount,
                  itemBuilder: itemBuilder,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToolbar(
    BuildContext context, {
    required bool showCounts,
    required List<StockOverviewItem> allProducts,
  }) {
    final selectedIndex = StockFilter.values.indexOf(state.filter);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // t7.css:1058
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // t7.css:1058-1059: nhóm viên inline-flex không co; ô tìm 320 co lại
          // khi chật (flex-shrink mặc định) — khổ 1024 không cắt viên lọc.
          WarehouseSegmented(
            showCounts: showCounts,
            selected: selectedIndex < 0 ? 0 : selectedIndex,
            items: [
              for (final f in StockFilter.values)
                WarehouseSegment(
                  label: f.label,
                  count: showCounts ? filterCount(allProducts, f) : null,
                ),
            ],
            onSelected: (i) => cubit.setFilter(StockFilter.values[i]),
          ),
          const SizedBox(width: 16), // t7.css:1058
          Flexible(
            child: WarehouseWebSearchField(
              fieldKey: const Key('stock_search_field'),
              controller: searchController,
              focusNode: searchFocusNode,
              hint: 'Tên, mã sản phẩm hoặc mã vạch',
              width: 320, // t7.css:1065
              onChanged: cubit.setQuery,
              onClear: () {
                searchController.clear();
                cubit.setQuery('');
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(VColorScheme vColors) {
    final style = VTypography.caption.copyWith(
      fontSize: 12, // t7.css:609
      height: 18 / 12, // t7.css:609
      fontWeight: FontWeight.w700, // t7.css:609
      color: vColors.textSecondary,
    );
    return Container(
      height: 40, // t7.css:609
      decoration: BoxDecoration(
        color: vColors.background, // t7.css:609
        border: Border(
          top: BorderSide(color: vColors.borderDefault), // t7.css:609
          bottom: BorderSide(color: vColors.borderDefault), // t7.css:609
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: _kProductFlex,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12), // t7.css:609
              child: Text('Sản phẩm', style: style),
            ),
          ),
          SizedBox(
            width: 120, // Q20
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Khả dụng', textAlign: TextAlign.right, style: style),
            ),
          ),
          SizedBox(
            width: 104, // Q20
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Tồn vật lý', textAlign: TextAlign.right, style: style),
            ),
          ),
          SizedBox(
            width: 176, // Q20
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'Ngưỡng / mục tiêu',
                textAlign: TextAlign.right,
                style: style,
              ),
            ),
          ),
          SizedBox(
            width: 152, // Q20
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Lô gần hạn nhất', style: style),
            ),
          ),
          Expanded(
            flex: _kIndicatorFlex,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Chỉ báo', style: style),
            ),
          ),
          const SizedBox(width: 32), // Q20
        ],
      ),
    );
  }
}

class _WebCard extends StatelessWidget {
  const _WebCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: vColors.borderDefault), // t7.css:540
        borderRadius: BorderRadius.circular(12), // t7.css:540
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ColoredBox(
          color: vColors.surface, // t7.css:540
          child: child,
        ),
      ),
    );
  }
}

class _StockTableRow extends StatefulWidget {
  const _StockTableRow({
    super.key,
    required this.item,
    required this.filter,
    required this.divider,
    required this.onTap,
  });

  final StockOverviewItem item;
  final StockFilter filter;
  final bool divider;
  final VoidCallback onTap;

  @override
  State<_StockTableRow> createState() => _StockTableRowState();
}

class _StockTableRowState extends State<_StockTableRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;
    final item = widget.item;
    final lot = item.nearestLot;
    final subCode = joinMeta([item.code, if (item.isLotTracked) 'theo lô']);
    final thresholdLabel = stockThresholdLabel(item);
    final isZero = item.available == 0;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Focus(
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              (event.logicalKey == LogicalKeyboardKey.enter ||
                  event.logicalKey == LogicalKeyboardKey.space)) {
            widget.onTap();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: InkWell(
          onTap: widget.onTap,
          hoverColor: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56), // t7.css:610
            decoration: BoxDecoration(
              color: _hovered ? vColors.background : vColors.surface, // t7.css:612
              border: widget.divider
                  ? Border(
                      bottom: BorderSide(color: vColors.borderDefault), // t7.css:610
                    )
                  : null,
            ),
            padding: const EdgeInsets.symmetric(vertical: 8), // t7.css:610
            child: Row(
              children: [
                // Sản phẩm
                Expanded(
                  flex: _kProductFlex,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12), // t7.css:610
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 14, // t7.css:610
                            height: 20 / 14, // t7.css:614
                            fontWeight: FontWeight.w600, // t7.css:614
                            color: vColors.textPrimary,
                          ),
                        ),
                        if (subCode.isNotEmpty)
                          Text(
                            subCode,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VTypography.caption.copyWith(
                              fontSize: 12, // t7.css:615
                              height: 16 / 12, // t7.css:615
                              fontWeight: FontWeight.w400, // t7.css:615
                              color: vColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // Khả dụng
                SizedBox(
                  width: 120,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          formatQuantity(item.available.toDouble()),
                          style: TextStyle(
                            fontFamily: VTypography.monoFontFamily,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            fontSize: 15, // t7.css:617
                            height: 20 / 15,
                            fontWeight: FontWeight.w700, // t7.css:617
                            color: isZero ? vColors.danger : vColors.textPrimary, // t7.css:618
                          ),
                        ),
                        const SizedBox(width: 4), // t7.css:619
                        Text(
                          item.uom,
                          style: VTypography.caption.copyWith(
                            fontSize: 12, // t7.css:619
                            height: 16 / 12,
                            fontWeight: FontWeight.w400, // t7.css:619
                            color: vColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Tồn vật lý
                SizedBox(
                  width: 104,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      formatQuantity(item.physical.toDouble()),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontFamily: VTypography.monoFontFamily,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        fontSize: 14, // t7.css:610
                        height: 20 / 14,
                        fontWeight: FontWeight.w400,
                        color: vColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                // Ngưỡng / mục tiêu
                SizedBox(
                  width: 176,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: item.threshold == null
                        ? Text(
                            thresholdLabel,
                            textAlign: TextAlign.right,
                            style: VTypography.bodyDefault.copyWith(
                              fontSize: 14,
                              height: 20 / 14,
                              fontWeight: FontWeight.w400,
                              color: vColors.textMuted, // t7.css:620
                            ),
                          )
                        : Text(
                            thresholdLabel,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontFamily: VTypography.monoFontFamily,
                              fontFeatures: const [FontFeature.tabularFigures()],
                              fontSize: 14,
                              height: 20 / 14,
                              fontWeight: FontWeight.w400,
                              color: vColors.textPrimary,
                            ),
                          ),
                  ),
                ),
                // Lô gần hạn nhất
                SizedBox(
                  width: 152,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: lot == null
                        ? Text(
                            '—',
                            style: VTypography.bodyDefault.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: vColors.textMuted, // t7.css:620
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                lot.expiry?.format() ?? '—',
                                style: TextStyle(
                                  fontFamily: VTypography.monoFontFamily,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                  fontSize: 14, // t7.css:622
                                  height: 18 / 14,
                                  fontWeight: FontWeight.w500, // t7.css:622
                                  color: lot.isExpired
                                      ? vColors
                                            .danger // t7.css:623
                                      : lot.isNearExpiry
                                      ? vColors
                                            .warning // t7.css:624
                                      : vColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Lô ${lot.code}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: VTypography.caption.copyWith(
                                  fontSize: 12, // t7.css:616
                                  height: 16 / 12, // t7.css:616
                                  fontWeight: FontWeight.w400, // t7.css:616
                                  color: vColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                // Chỉ báo
                Expanded(
                  flex: _kIndicatorFlex,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: StockIndicatorBadge(
                        indicators: item.indicators,
                        filter: widget.filter.indicator,
                      ),
                    ),
                  ),
                ),
                // ›
                SizedBox(
                  width: 32, // t7.css:625
                  child: Center(
                    child: VIcon(
                      icon: VIcons.chevronRight,
                      size: 18, // t7.css:625
                      color: vColors.textMuted, // t7.css:625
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

class _StaleStrip extends StatelessWidget {
  const _StaleStrip({required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 12, 10), // t7.css:633
      decoration: BoxDecoration(
        color: vColors.warningBg, // t7.css:633
        border: Border.all(color: vColors.warning), // t7.css:633
        borderRadius: BorderRadius.circular(12), // t7.css:633
      ),
      child: Row(
        children: [
          VIcon(
            icon: VIcons.warning,
            size: 18, // t7.css:634
            color: vColors.warning,
          ),
          const SizedBox(width: 10), // t7.css:633
          Expanded(
            child: RichText(
              text: TextSpan(
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 14, // t7.css:633 --sh-fs-md
                  height: 20 / 14,
                  fontWeight: FontWeight.w400,
                  color: vColors.textPrimary, // t7.css:635
                ),
                children: const [
                  TextSpan(
                    text: 'Dữ liệu có thể đã cũ.',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: ' Hãy làm mới trước khi sử dụng.'),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          VButton(
            label: 'Làm mới',
            variant: VButtonVariant.secondary,
            size: VButtonSize.small,
            onPressed: onRefresh,
          ),
        ],
      ),
    );
  }
}

class _NoResultBlock extends StatelessWidget {
  const _NoResultBlock({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 48), // t7.css:630
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: vColors.borderDefault), // t7.css:630
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Không có kết quả phù hợp',
            style: VTypography.bodyDefault.copyWith(
              fontSize: 16, // t7.css:631
              height: 24 / 16, // t7.css:631
              fontWeight: FontWeight.w700, // t7.css:631
              color: vColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4), // t7.css:630
          Padding(
            padding: const EdgeInsets.only(bottom: 12), // t7.css:632
            child: Text(
              'Thử tên, mã sản phẩm hoặc chọn bộ lọc khác.',
              textAlign: TextAlign.center,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14, // t7.css:632 --sh-fs-md
                height: 20 / 14,
                fontWeight: FontWeight.w400, // t7.css:632
                color: vColors.textSecondary,
              ),
            ),
          ),
          VButton(
            label: 'Xóa tìm kiếm và bộ lọc',
            variant: VButtonVariant.secondary,
            onPressed: onReset,
          ),
        ],
      ),
    );
  }
}

class _StartCard extends StatelessWidget {
  const _StartCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.actionVariant,
    required this.onAction,
  });

  final VIcons icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String description;
  final String actionLabel;
  final VButtonVariant actionVariant;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final vColors = context.vColors;
    final card = _WebCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20), // t7.css:573
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36, // t7.css:546
              height: 36, // t7.css:546
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(8), // t7.css:546
              ),
              child: VIcon(icon: icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 12), // t7.css:573
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 16, // t7.css:574
                      height: 24 / 16, // t7.css:574
                      fontWeight: FontWeight.w600, // t7.css:574
                      color: vColors.textPrimary,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 12), // t7.css:575
                    child: Text(
                      description,
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 14, // t7.css:575 --sh-fs-md
                        height: 20 / 14, // t7.css:575
                        fontWeight: FontWeight.w400, // t7.css:575
                        color: vColors.textSecondary,
                      ),
                    ),
                  ),
                  VButton(
                    label: actionLabel,
                    variant: actionVariant,
                    onPressed: onAction,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return SingleChildScrollView(child: card);
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({required this.vColors});

  final VColorScheme vColors;

  @override
  Widget build(BuildContext context) {
    Widget bar(double width) => Container(
      width: width,
      height: 14, // stock-web.js:32
      decoration: BoxDecoration(
        color: VColors.neutral200,
        borderRadius: BorderRadius.circular(4),
      ),
    );

    return Container(
      height: 56, // t7.css:610
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: vColors.borderDefault),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: _kProductFlex,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Align(alignment: Alignment.centerLeft, child: bar(180)),
            ),
          ),
          SizedBox(
            width: 120,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Align(alignment: Alignment.centerRight, child: bar(60)),
            ),
          ),
          SizedBox(
            width: 104,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Align(alignment: Alignment.centerRight, child: bar(60)),
            ),
          ),
          SizedBox(
            width: 176,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Align(alignment: Alignment.centerRight, child: bar(70)),
            ),
          ),
          SizedBox(
            width: 152,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Align(alignment: Alignment.centerLeft, child: bar(90)),
            ),
          ),
          Expanded(
            flex: _kIndicatorFlex,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Align(alignment: Alignment.centerLeft, child: bar(100)),
            ),
          ),
          const SizedBox(width: 32),
        ],
      ),
    );
  }
}
