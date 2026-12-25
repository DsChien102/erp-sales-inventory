import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/stock/stock_indicator_rules.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_cubit.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_state.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_view.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_segmented.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_search_field.dart';
import 'package:erp/features/inventory/presentation/stock/stock_indicator_badge.dart';
import 'package:erp/features/inventory/presentation/stock_policy/expiry_days_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// Tab Chính sách tồn trên web (>= 1024), đặt trong `WarehouseWebFrame` (Q11, Q12, Q14, Q17, Q28).
/// Chiếm hết chiều cao khung cho: chỉ các dòng sản phẩm cuộn.
class StockPolicyWide extends StatefulWidget {
  const StockPolicyWide({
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
  State<StockPolicyWide> createState() => _StockPolicyWideState();
}

class _StockPolicyWideState extends State<StockPolicyWide> {
  ExpiryFilter _expiryFilter = ExpiryFilter.all;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  String? _openThresholdId;
  bool _openDefaultExpiry = false;
  String? _openExpiryProductId;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleGlobalKey);
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleGlobalKey);
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  bool _handleGlobalKey(KeyEvent event) {
    if (!mounted || widget.tabIndex != 1) return false;
    if (ModalRoute.of(context)?.isCurrent == false) return false;
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.slash &&
        !HardwareKeyboard.instance.isControlPressed &&
        !HardwareKeyboard.instance.isMetaPressed &&
        !HardwareKeyboard.instance.isAltPressed) {
      final focusContext = FocusManager.instance.primaryFocus?.context;
      final inEditable = focusContext != null &&
          (focusContext.widget is EditableText ||
              focusContext.findAncestorWidgetOfExactType<EditableText>() !=
                  null);
      if (!inEditable) {
        _searchFocusNode.requestFocus();
        return true;
      }
    }
    return false;
  }

  String? _selectedThresholdIdFromRoute() {
    if (_openThresholdId != null) return _openThresholdId;
    final router = GoRouter.maybeOf(context);
    if (router == null) return null;
    final segments = router.routerDelegate.currentConfiguration.uri.pathSegments;
    // /warehouse/stock-policy/product/<id>
    if (segments.length >= 4 &&
        segments[0] == 'warehouse' &&
        segments[1] == 'stock-policy' &&
        segments[2] == 'product') {
      return segments[3];
    }
    return null;
  }

  Future<void> _openThresholdDialog(StockPolicyProduct p) async {
    setState(() => _openThresholdId = p.productId);
    final saved = await context.push<bool>(
      '/warehouse/stock-policy/product/${Uri.encodeComponent(p.productId)}',
      extra: p.name,
    );
    if (!mounted) return;
    setState(() => _openThresholdId = null);
    if (saved == true) {
      await widget.cubit.reloadKeepingView();
      if (!mounted) return;
      final rev = widget.cubit.state.snapshot?.revision;
      if (rev != null) {
        VToast.show(
          context,
          title: 'Đã lưu chính sách · Lần $rev',
          message: '',
          type: VToastType.success,
        );
      }
    }
  }

  Future<void> _openDefaultExpiryDialog() async {
    setState(() => _openDefaultExpiry = true);
    final saved = await showExpiryDaysDialog(
      context,
      cubit: widget.cubit,
    );
    if (!mounted) return;
    setState(() => _openDefaultExpiry = false);
    if (saved == true) {
      final rev = widget.cubit.state.savedRevision ??
          widget.cubit.state.snapshot?.revision;
      if (rev != null) {
        VToast.show(
          context,
          title: 'Đã lưu chính sách · Lần $rev',
          message: '',
          type: VToastType.success,
        );
        widget.cubit.consumeSavedRevision();
      }
    } else {
      widget.cubit.clearSaveError();
    }
  }

  Future<void> _openProductExpiryDialog(StockPolicyProduct p) async {
    setState(() => _openExpiryProductId = p.productId);
    final saved = await showExpiryDaysDialog(
      context,
      cubit: widget.cubit,
      product: p,
    );
    if (!mounted) return;
    setState(() => _openExpiryProductId = null);
    if (saved == true) {
      final rev = widget.cubit.state.savedRevision ??
          widget.cubit.state.snapshot?.revision;
      if (rev != null) {
        VToast.show(
          context,
          title: 'Đã lưu chính sách · Lần $rev',
          message: '',
          type: VToastType.success,
        );
        widget.cubit.consumeSavedRevision();
      }
    } else {
      widget.cubit.clearSaveError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final state = widget.state;

    if (state.status == StockPolicyStatus.loading && state.snapshot == null) {
      return _PolicyCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  WarehouseSegmented(
                    items: const [
                      WarehouseSegment(label: 'Ngưỡng tồn'),
                      WarehouseSegment(label: 'Cận hạn'),
                    ],
                    selected: widget.tabIndex,
                    onSelected: widget.onTabChanged,
                  ),
                  _buildHint(c),
                ],
              ),
            ),
            const Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16), // t7.css:576
                child: Column(
                  children: [
                    VSkeleton(height: 48, borderRadius: 8),
                    SizedBox(height: 12),
                    VSkeleton(height: 48, borderRadius: 8),
                    SizedBox(height: 12),
                    VSkeleton(height: 48, borderRadius: 8),
                    SizedBox(height: 12),
                    VSkeleton(height: 48, borderRadius: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (state.status == StockPolicyStatus.loadError) {
      return SingleChildScrollView(
        child: _PolicyCard(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
            child: Column(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: c.dangerBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: VIcon(
                      icon: VIcons.error,
                      size: 20,
                      color: c.danger,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Không thể tải chính sách',
                  textAlign: TextAlign.center,
                  style: VTypography.headingH3.copyWith(
                    fontSize: 16,
                    height: 24 / 16,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  state.saveError?.userMessage() ??
                      'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.',
                  textAlign: TextAlign.center,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14,
                    height: 20 / 14,
                    fontWeight: FontWeight.w400,
                    color: c.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                VButton(
                  variant: VButtonVariant.secondary,
                  label: 'Thử lại',
                  onPressed: widget.cubit.reload,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final snapshot = state.snapshot!;
    return _PolicyCard(
      child: widget.tabIndex == 0
          ? _buildThresholdTab(c, snapshot, state)
          : _buildExpiryTab(c, snapshot),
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
    final selectedId = _selectedThresholdIdFromRoute();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // t7.css:1058
          child: Row(
            children: [
              WarehouseSegmented(
                items: const [
                  WarehouseSegment(label: 'Ngưỡng tồn'),
                  WarehouseSegment(label: 'Cận hạn'),
                ],
                selected: 0,
                onSelected: widget.onTabChanged,
              ),
              const SizedBox(width: 12), // t7.css:713
              Container(
                width: 1,
                height: 24,
                color: c.borderDefault, // t7.css:714
              ),
              const SizedBox(width: 12),
              WarehouseSegmented(
                items: [
                  WarehouseSegment(label: 'Tất cả', count: all.length),
                  WarehouseSegment(
                    label: 'Chưa có ngưỡng',
                    count: unsetCount,
                  ),
                ],
                selected: state.filter == ThresholdFilter.all ? 0 : 1,
                onSelected: (i) => widget.cubit.setFilter(
                  i == 0 ? ThresholdFilter.all : ThresholdFilter.unset,
                ),
              ),
            ],
          ),
        ),
        if (visible.isEmpty)
          Expanded(
            child: SingleChildScrollView(
              child: _EmptyBlock(
                title: 'Không còn sản phẩm nào chưa có ngưỡng',
                description: 'Mọi sản phẩm đã có ngưỡng cảnh báo.',
                actionLabel: 'Xem tất cả',
                onAction: () => widget.cubit.setFilter(ThresholdFilter.all),
              ),
            ),
          )
        else
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Q12: thẻ đủ rộng (1280) dùng độ rộng cố định; hẹp (1024) co theo tỉ lệ để không tràn.
                final fixedCols = constraints.maxWidth >= 960;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    Container(
                      height: 40, // t7.css:609
                      decoration: BoxDecoration(
                        color: c.background,
                        border: Border(
                          top: BorderSide(color: c.borderDefault),
                          bottom: BorderSide(color: c.borderDefault),
                        ),
                      ),
                      child: Row(
                        children: [
                          if (fixedCols) ...[
                            Expanded(child: _th(c, 'Sản phẩm', leftPad: 16)),
                            SizedBox(
                              width: 140,
                              child: _th(c, 'Khả dụng', rightAlign: true),
                            ),
                            SizedBox(
                              width: 182,
                              child: _th(c, 'Ngưỡng cảnh báo', rightAlign: true),
                            ),
                            SizedBox(
                              width: 179,
                              child: _th(c, 'Mức tồn mục tiêu', rightAlign: true),
                            ),
                            SizedBox(width: 242, child: _th(c, 'Chỉ báo')),
                          ] else ...[
                            Expanded(
                              flex: 32,
                              child: _th(c, 'Sản phẩm', leftPad: 16),
                            ),
                            Expanded(
                              flex: 14,
                              child: _th(c, 'Khả dụng', rightAlign: true),
                            ),
                            Expanded(
                              flex: 18,
                              child: _th(c, 'Ngưỡng cảnh báo', rightAlign: true),
                            ),
                            Expanded(
                              flex: 18,
                              child: _th(c, 'Mức tồn mục tiêu', rightAlign: true),
                            ),
                            Expanded(flex: 24, child: _th(c, 'Chỉ báo')),
                          ],
                          const SizedBox(width: 40),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        // Đổi bộ lọc thì danh sách về lại đầu.
                        key: ValueKey(state.filter),
                        padding: EdgeInsets.zero,
                        itemCount: visible.length,
                        itemBuilder: (_, i) {
                          final p = visible[i];
                          return _ThresholdRow(
                            key: Key('policy_row_${p.productId}'),
                            product: p,
                            selected: p.productId == selectedId,
                            fixedCols: fixedCols,
                            divider: i < visible.length - 1,
                            onTap: () => _openThresholdDialog(p),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // t7.css:626
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.borderDefault)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildHint(c),
              Text(
                'Bấm một dòng để sửa ngưỡng',
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13,
                  height: 20 / 13,
                  fontWeight: FontWeight.w400,
                  color: c.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExpiryTab(
    VColorScheme c,
    StockPolicySnapshot snapshot,
  ) {
    final tracked = snapshot.products.where((p) => p.isLotTracked).toList();
    final allRows = tracked
        .map(
          (p) => expiryRowView(p, defaultDays: snapshot.nearExpiryDays),
        )
        .toList();
    final counts = expiryFilterCounts(allRows);
    final visible = filterExpiryRows(
      allRows,
      _expiryFilter,
      _searchController.text,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // t7.css:1058
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    WarehouseSegmented(
                      items: const [
                        WarehouseSegment(label: 'Ngưỡng tồn'),
                        WarehouseSegment(label: 'Cận hạn'),
                      ],
                      selected: 1,
                      onSelected: widget.onTabChanged,
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 1,
                      height: 24,
                      color: c.borderDefault,
                    ),
                    const SizedBox(width: 12),
                    WarehouseSegmented(
                      items: [
                        WarehouseSegment(
                          label: 'Tất cả',
                          count: counts[ExpiryFilter.all],
                        ),
                        WarehouseSegment(
                          label: 'Số ngày riêng',
                          count: counts[ExpiryFilter.own],
                        ),
                        WarehouseSegment(
                          label: 'Có lô cận hạn / hết hạn',
                          count: counts[ExpiryFilter.alert],
                        ),
                      ],
                      selected: _expiryFilter.index,
                      onSelected: (i) => setState(
                        () => _expiryFilter = ExpiryFilter.values[i],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: WarehouseWebSearchField(
                  fieldKey: const Key('expiry_search_field'),
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  hint: 'Tên, mã sản phẩm hoặc mã lô',
                  width: 320, // t7.css:1598
                  onChanged: (_) => setState(() {}),
                  onClear: () {
                    _searchController.clear();
                    setState(() {});
                  },
                ),
              ),
            ],
          ),
        ),
        // .t7pe-def (t7.css:1587-1592)
        Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: _openDefaultExpiry ? c.surfaceBrand : c.surface,
            border: Border.all(
              color: _openDefaultExpiry ? c.borderBrand : c.borderDefault,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Số ngày cận hạn mặc định',
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 14,
                        height: 20 / 14,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      'Áp cho mọi sản phẩm không có số ngày riêng.',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 18 / 13,
                        fontWeight: FontWeight.w400,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              if (snapshot.nearExpiryDays != null)
                Text(
                  '${snapshot.nearExpiryDays} ngày',
                  style: TextStyle(
                    fontFamily: VTypography.monoFontFamily,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    fontSize: 20, // t7.css:1592
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                )
              else
                Text(
                  'Chưa đặt',
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: c.textMuted,
                  ),
                ),
              const SizedBox(width: 16),
              VButton(
                key: const Key('expiry_default_edit'),
                variant: VButtonVariant.secondary,
                size: VButtonSize.small,
                label: 'Sửa',
                onPressed: _openDefaultExpiryDialog,
              ),
            ],
          ),
        ),
        if (allRows.isEmpty)
          const Expanded(
            child: SingleChildScrollView(
              child: _EmptyBlock(
                title: 'Chưa có sản phẩm quản lý theo lô',
                description: 'Số ngày cận hạn chỉ áp cho sản phẩm quản lý theo lô.',
              ),
            ),
          )
        else if (visible.isEmpty)
          Expanded(
            child: SingleChildScrollView(
              child: _EmptyBlock(
                title: 'Không có kết quả phù hợp',
                description: 'Thử tên, mã sản phẩm, mã lô hoặc chọn bộ lọc khác.',
                actionLabel: 'Xóa tìm kiếm và bộ lọc',
                onAction: () {
                  _searchController.clear();
                  setState(() => _expiryFilter = ExpiryFilter.all);
                },
              ),
            ),
          )
        else ...[
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: c.background,
              border: Border(
                top: BorderSide(color: c.borderDefault),
                bottom: BorderSide(color: c.borderDefault),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _th(c, 'Sản phẩm theo lô', leftPad: 16),
                ),
                SizedBox(
                  width: 234,
                  child: _th(c, 'Số ngày cận hạn'),
                ),
                SizedBox(
                  width: 200,
                  child: _th(c, 'Lô gần hạn nhất'),
                ),
                SizedBox(
                  width: 115,
                  child: _th(c, 'Còn', rightAlign: true),
                ),
                SizedBox(
                  width: 185,
                  child: _th(c, 'Trạng thái'),
                ),
                const SizedBox(width: 40),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              // Đổi bộ lọc / từ khoá thì danh sách về lại đầu.
              key: ValueKey((_expiryFilter, _searchController.text)),
              padding: EdgeInsets.zero,
              itemCount: visible.length,
              itemBuilder: (_, i) {
                final row = visible[i];
                return _ExpiryRow(
                  key: Key('expiry_row_${row.product.productId}'),
                  row: row,
                  selected: row.product.productId == _openExpiryProductId,
                  divider: i < visible.length - 1,
                  onTap: () => _openProductExpiryDialog(row.product),
                );
              },
            ),
          ),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.borderDefault)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildHint(c),
              Text(
                'Bấm một dòng để đặt số ngày riêng cho sản phẩm',
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13,
                  height: 20 / 13,
                  fontWeight: FontWeight.w400,
                  color: c.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _th(
    VColorScheme c,
    String label, {
    double leftPad = 12,
    bool rightAlign = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(left: leftPad, right: 12),
      child: Text(
        label,
        textAlign: rightAlign ? TextAlign.right : TextAlign.left,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: VTypography.caption.copyWith(
          fontSize: 12, // t7.css:609
          height: 18 / 12,
          fontWeight: FontWeight.w700,
          color: c.textSecondary,
        ),
      ),
    );
  }

  Widget _buildHint(VColorScheme c) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        VIcon(icon: VIcons.info, size: 16, color: c.textSecondary),
        const SizedBox(width: 6), // t7.css:706
        Text(
          'Thay đổi chính sách không làm đổi số tồn.',
          style: VTypography.bodySmall.copyWith(
            fontSize: 13,
            height: 20 / 13,
            fontWeight: FontWeight.w400,
            color: c.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _PolicyCard extends StatelessWidget {
  const _PolicyCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.borderDefault),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _EmptyBlock extends StatelessWidget {
  const _EmptyBlock({
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16), // t7.css:630
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.borderDefault)),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: VTypography.headingH3.copyWith(
              fontSize: 16, // t7.css:631
              height: 24 / 16,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(bottom: 12), // t7.css:632
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                height: 20 / 14,
                fontWeight: FontWeight.w400,
                color: c.textSecondary,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null)
            VButton(
              variant: VButtonVariant.secondary,
              label: actionLabel!,
              onPressed: onAction,
            ),
        ],
      ),
    );
  }
}

class _ThresholdRow extends StatefulWidget {
  const _ThresholdRow({
    super.key,
    required this.product,
    required this.selected,
    required this.fixedCols,
    required this.divider,
    required this.onTap,
  });

  final StockPolicyProduct product;
  final bool selected;
  final bool fixedCols;
  final bool divider;
  final VoidCallback onTap;

  @override
  State<_ThresholdRow> createState() => _ThresholdRowState();
}

class _ThresholdRowState extends State<_ThresholdRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final p = widget.product;
    final bg = widget.selected
        ? c.surfaceBrand
        : _hovered
            ? c.background
            : c.surface;

    final indicators = stockIndicators(
      available: p.available,
      threshold: p.threshold,
      hasExpired: p.hasExpired,
      hasNearExpiry: p.hasNearExpiry,
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Focus(
        onKeyEvent: (_, event) {
          if (event is KeyDownEvent &&
              (event.logicalKey == LogicalKeyboardKey.enter ||
                  event.logicalKey == LogicalKeyboardKey.space)) {
            widget.onTap();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Container(
            height: 56, // t7.css:733
            decoration: BoxDecoration(
              color: bg,
              border: widget.divider
                  ? Border(bottom: BorderSide(color: c.borderDefault))
                  : null,
            ),
            child: Row(
              children: [
                if (widget.fixedCols) ...[
                  Expanded(child: _productCell(c, p)),
                  SizedBox(
                    width: 140,
                    child: _numCell(
                      c,
                      '${formatQuantity(p.available.toDouble())} ${p.uom}',
                    ),
                  ),
                  SizedBox(
                    width: 182,
                    child: p.threshold == null
                        ? _unsetCell(c)
                        : _numCell(
                            c,
                            '${formatQuantity(p.threshold!.toDouble())} ${p.uom}',
                          ),
                  ),
                  SizedBox(
                    width: 179,
                    child: p.target == null
                        ? _unsetCell(c)
                        : _numCell(
                            c,
                            '${formatQuantity(p.target!.toDouble())} ${p.uom}',
                          ),
                  ),
                  SizedBox(
                    width: 242,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: StockIndicatorBadge(indicators: indicators),
                      ),
                    ),
                  ),
                ] else ...[
                  Expanded(flex: 32, child: _productCell(c, p)),
                  Expanded(
                    flex: 14,
                    child: _numCell(
                      c,
                      '${formatQuantity(p.available.toDouble())} ${p.uom}',
                    ),
                  ),
                  Expanded(
                    flex: 18,
                    child: p.threshold == null
                        ? _unsetCell(c)
                        : _numCell(
                            c,
                            '${formatQuantity(p.threshold!.toDouble())} ${p.uom}',
                          ),
                  ),
                  Expanded(
                    flex: 18,
                    child: p.target == null
                        ? _unsetCell(c)
                        : _numCell(
                            c,
                            '${formatQuantity(p.target!.toDouble())} ${p.uom}',
                          ),
                  ),
                  Expanded(
                    flex: 24,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: StockIndicatorBadge(indicators: indicators),
                      ),
                    ),
                  ),
                ],
                SizedBox(
                  width: 40, // t7.css:736
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: VIcon(
                        icon: VIcons.chevronRight,
                        size: 20, // t7.css:736
                        color: c.textMuted,
                      ),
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

  Widget _productCell(VColorScheme c, StockPolicyProduct p) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            p.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: VTypography.bodyDefault.copyWith(
              fontSize: 14, // t7.css:692
              height: 20 / 14,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
          if (p.code.isNotEmpty)
            Text(
              p.code,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: VTypography.caption.copyWith(
                fontSize: 12, // t7.css:693
                height: 16 / 12,
                fontWeight: FontWeight.w400,
                color: c.textSecondary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _numCell(VColorScheme c, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text(
        text,
        textAlign: TextAlign.right,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: VTypography.monoFontFamily,
          fontFeatures: const [FontFeature.tabularFigures()],
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: c.textPrimary,
        ),
      ),
    );
  }

  Widget _unsetCell(VColorScheme c) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Text(
        'Chưa đặt',
        textAlign: TextAlign.right,
        style: VTypography.bodySmall.copyWith(
          fontSize: 13, // t7.css:735
          fontWeight: FontWeight.w400,
          color: c.textMuted,
        ),
      ),
    );
  }
}

class _ExpiryRow extends StatefulWidget {
  const _ExpiryRow({
    super.key,
    required this.row,
    required this.selected,
    required this.divider,
    required this.onTap,
  });

  final ExpiryRowView row;
  final bool selected;
  final bool divider;
  final VoidCallback onTap;

  @override
  State<_ExpiryRow> createState() => _ExpiryRowState();
}

class _ExpiryRowState extends State<_ExpiryRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.vColors;
    final r = widget.row;
    final p = r.product;
    final bg = widget.selected
        ? c.surfaceBrand
        : _hovered
            ? c.background
            : c.surface;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: bg,
            border: widget.divider
                ? Border(bottom: BorderSide(color: c.borderDefault))
                : null,
          ),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16, right: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 14,
                          height: 20 / 14,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      if (p.code.isNotEmpty)
                        Text(
                          p.code,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
              ),
              SizedBox(
                width: 234,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: r.isOwn
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${r.appliedDays} ngày',
                              style: TextStyle(
                                fontFamily: VTypography.monoFontFamily,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                                fontSize: 14, // t7.css:1594
                                fontWeight: FontWeight.w700,
                                color: c.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const VBadge(
                              label: 'Riêng',
                              tone: VComponentTone.info,
                              isSmall: true,
                            ),
                          ],
                        )
                      : Text(
                          r.appliedDays != null
                              ? '${r.appliedDays} ngày · mặc định'
                              : 'Chưa đặt · mặc định',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: VTypography.monoFontFamily,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: c.textSecondary, // t7.css:1595
                          ),
                        ),
                ),
              ),
              SizedBox(
                width: 200,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: r.lot == null
                      ? Text(
                          'Chưa có lô',
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: c.textMuted,
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r.lot!.code,
                              style: TextStyle(
                                fontFamily: VTypography.monoFontFamily,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                                fontSize: 14, // t7.css:1596
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                            Text(
                              'HSD ${r.lot!.expiry?.format() ?? '—'}',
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
              ),
              SizedBox(
                width: 115,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    r.leftText,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontFamily: VTypography.monoFontFamily,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      fontSize: 13, // t7.css:1593
                      fontWeight: FontWeight.w400,
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 185,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      if (r.status == ExpiryRowStatus.near)
                        const VBadge(
                          label: 'Cận hạn',
                          tone: VComponentTone.warning,
                          isSmall: true,
                        )
                      else if (r.status == ExpiryRowStatus.expired)
                        const VBadge(
                          label: 'Đã hết hạn',
                          tone: VComponentTone.danger,
                          isSmall: true,
                        )
                      else if (r.status == ExpiryRowStatus.ok)
                        Theme(
                          data: Theme.of(context).copyWith(
                            extensions: [
                              c.copyWith(surfaceAlt: c.background),
                            ],
                          ),
                          child: const VBadge(
                            label: 'Còn xa',
                            tone: VComponentTone.neutral,
                            isSmall: true,
                          ),
                        ),
                      if (r.moreLots > 0) ...[
                        const SizedBox(width: 8), // t7.css:1597
                        Text(
                          '+${r.moreLots} lô',
                          style: VTypography.caption.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: 40,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: VIcon(
                      icon: VIcons.chevronRight,
                      size: 20,
                      color: c.textMuted,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
