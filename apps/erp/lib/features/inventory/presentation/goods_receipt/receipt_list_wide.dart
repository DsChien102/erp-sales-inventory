import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_list_cubit.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_list_state.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_view.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_blocks.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Tab "Nhận hàng" trên web >= 1024 (Q11, Q17 — `webReceiptListPage`, `receipt-web.js:11-43`).
class ReceiptListWide extends StatelessWidget {
  const ReceiptListWide({
    super.key,
    required this.searchController,
    required this.searchFocusNode,
  });

  final TextEditingController searchController;
  final FocusNode searchFocusNode;

  static final _openReceiptRegex = RegExp(
    r'^/warehouse/receipts/([^/]+)(?:/result)?$',
  );

  String? _openReceiptId(BuildContext context) {
    final delegate = GoRouter.of(context).routerDelegate;
    final location = delegate.currentConfiguration.last.matchedLocation;
    final match = _openReceiptRegex.firstMatch(location);
    if (match == null) return null;
    final id = match.group(1);
    if (id == null || id == 'new') return null;
    return Uri.decodeComponent(id);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return CallbackShortcuts(
      bindings: {
        const CharacterActivator('/'): () {
          final focus = FocusManager.instance.primaryFocus;
          if (focus?.context?.widget is EditableText) return;
          searchFocusNode.requestFocus();
        },
      },
      child: Focus(
        child: BlocBuilder<ReceiptListCubit, ReceiptListState>(
          builder: (context, state) {
            final cubit = context.read<ReceiptListCubit>();

            if (state.status == ReceiptListStatus.empty) {
              return WarehouseStartCard(
                icon: VIcons.inbox,
                iconBg: colors.surfaceBrand,
                iconColor: colors.primary,
                title: 'Chưa có phiếu nhận hàng nào.',
                description: '',
                actionLabel: 'Lập phiếu nhận',
                actionIcon: VIcons.add,
                actionVariant: VButtonVariant.primary,
                onAction: () => context.push('/warehouse/receipts/new'),
              );
            }

            if (state.status == ReceiptListStatus.loadError) {
              return WarehouseStartCard(
                icon: VIcons.error,
                iconBg: colors.dangerBg,
                iconColor: colors.danger,
                title: 'Không tải được danh sách phiếu nhận.',
                description: state.errorMessage ??
                    'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.',
                actionLabel: 'Thử lại',
                actionVariant: VButtonVariant.secondary,
                onAction: cubit.load,
              );
            }

            if (state.status == ReceiptListStatus.loading) {
              return WarehouseWebCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ToolRow(
                      searchController: searchController,
                      searchFocusNode: searchFocusNode,
                      onChanged: cubit.setQuery,
                      onNewReceipt: () =>
                          context.push('/warehouse/receipts/new'),
                    ),
                    _TableOrScroll(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _TableHeader(),
                          for (var i = 0; i < 5; i++)
                            _SkeletonRow(index: i),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            final visible = state.visible;
            final delegate = GoRouter.of(context).routerDelegate;

            return WarehouseWebCard(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final mainWidth = constraints.maxWidth - 240;
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SupplierSidebar(
                          totalCount: state.openCount,
                          suppliers: state.suppliers,
                          selectedId: state.supplierId,
                          onSelect: cubit.setSupplier,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _ToolRow(
                                maxWidth: mainWidth,
                                searchController: searchController,
                                searchFocusNode: searchFocusNode,
                                onChanged: cubit.setQuery,
                                onNewReceipt: () =>
                                    context.push('/warehouse/receipts/new'),
                              ),
                              if (visible.isEmpty)
                                WarehouseNoResult(
                                  title: 'Không tìm thấy phiếu nhận phù hợp.',
                                  description: '',
                                  actionLabel: 'Xóa tìm kiếm và bộ lọc',
                                  onReset: () {
                                    searchController.clear();
                                    cubit.clearFilters();
                                  },
                                )
                              else ...[
                                _TableOrScroll(
                                  maxWidth: mainWidth,
                                  child: ListenableBuilder(
                                    listenable: delegate,
                                    builder: (context, _) {
                                      final openId = _openReceiptId(context);
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          const _TableHeader(),
                                          for (final row in visible)
                                            _ReceiptRow(
                                              row: row,
                                              isOpen: row.receiptId == openId,
                                              onTap: () => context.push(
                                                '/warehouse/receipts/${Uri.encodeComponent(row.receiptId)}',
                                                extra: row.receiptNo,
                                              ),
                                            ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ), // t7.css:626
                                  child: Text(
                                    'Hiển thị ${visible.length} / ${state.openCount} phiếu nhận',
                                    style: VTypography.bodySmall.copyWith(
                                      fontSize: 13,
                                      height: 18 / 13, // t7.css:626
                                      fontWeight: FontWeight.w400,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SupplierSidebar extends StatelessWidget {
  const _SupplierSidebar({
    required this.totalCount,
    required this.suppliers,
    required this.selectedId,
    required this.onSelect,
  });

  final int totalCount;
  final List<({String id, String name, int count})> suppliers;
  final String? selectedId;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      width: 240, // t7.css:1075-1076
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 12,
      ), // t7.css:1076
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(color: colors.borderDefault), // t7.css:1076
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 8), // t7.css:1077
            child: Text(
              'Nhà cung cấp',
              style: VTypography.caption.copyWith(
                fontSize: 12,
                height: 18 / 12, // t7.css:1077
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
              ),
            ),
          ),
          _SupplierItem(
            itemKey: const Key('receipt_supplier_all'),
            bgKey: const Key('receipt_supplier_bg_all'),
            label: 'Tất cả NCC',
            count: totalCount,
            selected: selectedId == null,
            onTap: () => onSelect(null),
          ),
          for (final s in suppliers) ...[
            const SizedBox(height: 2), // t7.css:1076
            _SupplierItem(
              itemKey: Key('receipt_supplier_${s.id}'),
              bgKey: Key('receipt_supplier_bg_${s.id}'),
              label: s.name,
              count: s.count,
              selected: selectedId == s.id,
              onTap: () => onSelect(s.id),
            ),
          ],
        ],
      ),
    );
  }
}

class _SupplierItem extends StatefulWidget {
  const _SupplierItem({
    required this.itemKey,
    required this.bgKey,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final Key itemKey;
  final Key bgKey;
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_SupplierItem> createState() => _SupplierItemState();
}

class _SupplierItemState extends State<_SupplierItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final bg = widget.selected
        ? colors.surfaceBrand
        : (_hovered ? colors.background : Colors.transparent);
    final labelColor = widget.selected
        ? colors.textBrand
        : (_hovered ? colors.textPrimary : colors.textSecondary);
    final countColor = widget.selected ? colors.textBrand : colors.textMuted;

    return Semantics(
      selected: widget.selected,
      button: true,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: InkWell(
          key: widget.itemKey,
          borderRadius: BorderRadius.circular(8),
          onTap: widget.onTap,
          child: Container(
            key: widget.bgKey,
            constraints: const BoxConstraints(minHeight: 40), // t7.css:1078
            padding: const EdgeInsets.all(8), // t7.css:1078
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.label,
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 18 / 13, // t7.css:1078
                      fontWeight: FontWeight.w600,
                      color: labelColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${widget.count}',
                  style: VTypography.caption.copyWith(
                    fontSize: 12,
                    height: 16 / 12, // t7.css:1080
                    fontWeight: FontWeight.w400,
                    color: countColor,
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

class _ToolRow extends StatelessWidget {
  const _ToolRow({
    this.maxWidth,
    required this.searchController,
    required this.searchFocusNode,
    required this.onChanged,
    required this.onNewReceipt,
  });

  final double? maxWidth;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onNewReceipt;

  @override
  Widget build(BuildContext context) {
    Widget buildRow(double available) {
      final searchWidth = available > 600
          ? 380.0
          : (available - 220).clamp(160.0, 380.0);
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          WarehouseWebSearchField(
            controller: searchController,
            focusNode: searchFocusNode,
            width: searchWidth, // t7.css:1070
            hint: 'Tìm theo số phiếu, chứng từ, NCC...',
            onChanged: onChanged,
          ),
          const SizedBox(width: 16), // t7.css:1058
          VButton(
            label: 'Lập phiếu nhận',
            leading: VIcons.add,
            variant: VButtonVariant.primary,
            onPressed: onNewReceipt,
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ), // t7.css:1058
      child: maxWidth != null
          ? buildRow(maxWidth!)
          : LayoutBuilder(
              builder: (context, constraints) => buildRow(constraints.maxWidth),
            ),
    );
  }
}

class _TableOrScroll extends StatelessWidget {
  const _TableOrScroll({this.maxWidth, required this.child});

  final double? maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    Widget wrap(double available) {
      if (available >= 660) return child;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(width: 660, child: child),
      );
    }

    if (maxWidth != null) return wrap(maxWidth!);
    return LayoutBuilder(
      builder: (context, constraints) => wrap(constraints.maxWidth),
    );
  }
}

class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final style = VTypography.caption.copyWith(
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
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 16, right: 12), // t7.css:1071
              child: Text('Số phiếu', style: style),
            ),
          ),
          SizedBox(
            width: 125,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Ngày nhận', style: style),
            ),
          ),
          SizedBox(
            width: 100,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Dòng / Lô', style: style, textAlign: TextAlign.right),
            ),
          ),
          SizedBox(
            width: 140,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Người nhận', style: style),
            ),
          ),
          SizedBox(
            width: 132,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'Tổng giá gốc',
                style: style,
                textAlign: TextAlign.right,
              ),
            ),
          ),
          const SizedBox(width: 38),
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatefulWidget {
  const _ReceiptRow({
    required this.row,
    required this.isOpen,
    required this.onTap,
  });

  final ReceiptListRow row;
  final bool isOpen;
  final VoidCallback onTap;

  @override
  State<_ReceiptRow> createState() => _ReceiptRowState();
}

class _ReceiptRowState extends State<_ReceiptRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final r = widget.row;
    final bg = widget.isOpen
        ? colors.surfaceBrand // t7.css:1303
        : (_hovered ? colors.background : colors.surface);

    final mono14 = VTypography.bodyDefault.copyWith(
      fontFamily: VTypography.monoFontFamily,
      fontFeatures: const [FontFeature.tabularFigures()],
      fontSize: 14,
      height: 20 / 14, // t7.css:610
      fontWeight: FontWeight.w400,
      color: colors.textPrimary,
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter): widget.onTap,
        const SingleActivator(LogicalKeyboardKey.space): widget.onTap,
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: InkWell(
          key: Key('receipt_row_${r.receiptId}'),
          onTap: widget.onTap,
          child: ColoredBox(
            key: Key('receipt_row_bg_${r.receiptId}'),
            color: bg,
            child: Container(
              height: 56, // t7.css:610
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: colors.borderDefault),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        left: 16,
                        right: 12,
                      ), // t7.css:1071
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.receiptNo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: mono14.copyWith(
                              fontWeight: FontWeight.w600, // t7.css:1073
                            ),
                          ),
                          Text(
                            r.supplierName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VTypography.caption.copyWith(
                              fontSize: 12,
                              height: 16 / 12, // t7.css:1074
                              fontWeight: FontWeight.w400,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 125,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        receiptDateLabel(r.businessDate),
                        style: mono14,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 100,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '${r.lineCount} / ${r.lotCount}',
                        style: mono14,
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 140,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        r.createdByName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 14,
                          height: 20 / 14,
                          fontWeight: FontWeight.w400,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 132,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '${MoneyFormatter.formatMinorPlain(r.landedTotalVnd)} đ',
                        style: mono14.copyWith(fontWeight: FontWeight.w700),
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 38,
                    child: Center(
                      child: VIcon(
                        icon: VIcons.chevronRight,
                        size: 18,
                        color: colors.textMuted, // t7.css:625
                      ),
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
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final skelColor = colors.borderDefault.withValues(alpha: 0.5);

    Widget bar(double width) => Container(
          width: width,
          height: 14,
          decoration: BoxDecoration(
            color: skelColor,
            borderRadius: BorderRadius.circular(4),
          ),
        );

    return Container(
      key: Key('receipt_loading_row_$index'),
      height: 56,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 16, right: 12),
              child: Align(alignment: Alignment.centerLeft, child: bar(120)),
            ),
          ),
          SizedBox(
            width: 125,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Align(alignment: Alignment.centerLeft, child: bar(80)),
            ),
          ),
          SizedBox(
            width: 100,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Align(alignment: Alignment.centerRight, child: bar(50)),
            ),
          ),
          SizedBox(
            width: 140,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Align(alignment: Alignment.centerLeft, child: bar(100)),
            ),
          ),
          SizedBox(
            width: 132,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Align(alignment: Alignment.centerRight, child: bar(90)),
            ),
          ),
          const SizedBox(width: 38),
        ],
      ),
    );
  }
}
