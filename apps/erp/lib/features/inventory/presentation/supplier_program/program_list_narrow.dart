import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_list_state.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_view.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_mobile_blocks.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_mobile_switch.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_inset_group.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/supplier_program/widgets/program_status_pills.dart';
import 'package:flutter/material.dart';

/// P1 Chương trình NCC — iPhone (< 1024) (Q6, D2 — `supplier.js:86-146`, `t7.css:2262-2295`).
class ProgramListNarrow extends StatefulWidget {
  const ProgramListNarrow({
    super.key,
    required this.state,
    required this.onBack,
    required this.onSwitchToCost,
    required this.onCreate,
    required this.onRetry,
    required this.onQueryChanged,
    required this.onOpenSupplierFilter,
    required this.onOpenProductFilter,
    required this.onClearSupplier,
    required this.onClearProduct,
    required this.onClearFilters,
    required this.onStatusChanged,
    required this.onOpenDetail,
  });

  final ProgramListState state;
  final VoidCallback onBack;
  final VoidCallback onSwitchToCost;
  final VoidCallback onCreate;
  final VoidCallback onRetry;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onOpenSupplierFilter;
  final VoidCallback onOpenProductFilter;
  final VoidCallback onClearSupplier;
  final VoidCallback onClearProduct;
  final VoidCallback onClearFilters;
  final ValueChanged<ProgramStatus> onStatusChanged;
  final ValueChanged<ProgramRow> onOpenDetail;

  @override
  State<ProgramListNarrow> createState() => _ProgramListNarrowState();
}

class _ProgramListNarrowState extends State<ProgramListNarrow> {
  final _searchController = TextEditingController();
  final _filterKey = GlobalKey();
  static const _primary100 = Color(0xFFE8F6EC); // Global Constraints

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.state.query;
  }

  @override
  void didUpdateWidget(covariant ProgramListNarrow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.query != _searchController.text) {
      _searchController.text = widget.state.query;
      _searchController.selection = TextSelection.collapsed(
        offset: widget.state.query.length,
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openFilterMenu() async {
    final box = _filterKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final pos = box.localToGlobal(Offset.zero, ancestor: overlay);
    final chosen = await showMenu<String>(
      context: context,
      color: context.vColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: context.vColors.borderDefault),
      ),
      position: RelativeRect.fromLTRB(
        pos.dx - 180,
        pos.dy + box.size.height + 4,
        overlay.size.width - (pos.dx + box.size.width),
        0,
      ),
      items: const [
        PopupMenuItem<String>(
          value: 'supplier',
          child: Text('Lọc theo nhà cung cấp'),
        ),
        PopupMenuItem<String>(
          value: 'product',
          child: Text('Lọc theo sản phẩm'),
        ),
      ],
    );
    if (!mounted || chosen == null) return;
    if (chosen == 'supplier') {
      widget.onOpenSupplierFilter();
    } else if (chosen == 'product') {
      widget.onOpenProductFilter();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final s = widget.state;

    Widget body;
    Widget? bottom;

    if (s.status == ProgramListStatus.loading) {
      body = const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: InventoryLoading(
          blocks: [
            InventorySkeletonBlock.search,
            InventorySkeletonBlock.row,
            InventorySkeletonBlock.row,
            InventorySkeletonBlock.row,
          ],
        ),
      );
    } else if (s.status == ProgramListStatus.loadError) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: InventoryEmpty(
            title: 'Không tải được danh sách',
            description: 'Kiểm tra kết nối rồi thử lại.',
            actionLabel: 'Thử lại',
            onAction: widget.onRetry,
          ),
        ),
      );
    } else if (s.status == ProgramListStatus.empty) {
      body = const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: InventoryEmpty(
            title: 'Chưa có chương trình nhà cung cấp',
            description: 'Khai báo ưu đãi của nhà cung cấp để áp khi nhận hàng.',
          ),
        ),
      );
      bottom = ReceiptBottomBar(
        children: [
          VButton(
            label: 'Tạo chương trình',
            fullWidth: true,
            onPressed: widget.onCreate,
          ),
        ],
      );
    } else {
      body = _buildReadyBody(context, s);
      bottom = ReceiptBottomBar(
        children: [
          VButton(
            label: 'Tạo chương trình',
            fullWidth: true,
            onPressed: widget.onCreate,
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: colors.background,
      appBar: VAppBar(
        title: 'Giá trị kho',
        leading: IconButton(
          icon: VIcon(
            icon: VIcons.arrowLeft,
            size: 22,
            color: colors.textPrimary,
          ),
          tooltip: 'Quay về Kho',
          onPressed: widget.onBack,
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WarehouseMobileSwitch(
            items: const ['Giá vốn', 'Chương trình NCC'],
            selected: 1,
            onSelected: (i) {
              if (i == 0) widget.onSwitchToCost();
            },
          ),
          Expanded(child: body),
          ?bottom,
        ],
      ),
    );
  }

  Widget _buildReadyBody(BuildContext context, ProgramListState s) {
    final colors = context.vColors;
    final hasDimFilter = s.supplierId != null || s.productId != null;
    final effStatus = s.effectiveStatus(narrow: true);
    final rows = s.visibleFor(narrow: true);

    final supplierName = s.supplierId == null
        ? null
        : s.supplierOptions
            .where((o) => o.partnerId == s.supplierId)
            .map((o) => o.displayName)
            .firstOrNull;
    final productName = s.productId == null
        ? null
        : s.productOptions
            .where((o) => o.productId == s.productId)
            .map((o) => o.name)
            .firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), // t7.css:2263
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(
              bottom: BorderSide(color: colors.borderDefault),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 40, // t7.css:2265
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: VColors.neutral150, // t7.css:2265
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          VIcon(
                            icon: VIcons.search,
                            size: 18, // t7.css:2266
                            color: colors.textMuted,
                          ),
                          const SizedBox(width: 8), // t7.css:2265
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: widget.onQueryChanged,
                              style: VTypography.bodyDefault.copyWith(
                                fontSize: 14, // t7.css:2265
                                height: 1.55,
                                fontWeight: FontWeight.w400, // t7.css:2265
                                color: colors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                isCollapsed: true,
                                filled: false,
                                contentPadding: EdgeInsets.zero,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                hintText: 'Tìm tên chương trình',
                                hintStyle: VTypography.bodyDefault.copyWith(
                                  fontSize: 14,
                                  height: 1.55,
                                  fontWeight: FontWeight.w400, // t7.css:2265
                                  color: colors.textMuted,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8), // t7.css:2264
                  Semantics(
                    button: true,
                    label: 'Lọc theo NCC, sản phẩm',
                    child: InkWell(
                      key: _filterKey,
                      onTap: _openFilterMenu,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 40, // t7.css:2289
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: hasDimFilter
                              ? _primary100 // t7.css:2291
                              : VColors.neutral150,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: VIcon(
                          icon: VIcons.listFilter,
                          size: 20, // t7.css:2290
                          color: hasDimFilter
                              ? colors.textBrand
                              : colors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (hasDimFilter) ...[
                const SizedBox(height: 10), // t7.css:2263
                Wrap(
                  spacing: 6, // t7.css:2292
                  runSpacing: 6,
                  children: [
                    if (supplierName != null)
                      _ActiveFilterChip(
                        label: 'NCC: $supplierName',
                        onRemove: widget.onClearSupplier,
                      ),
                    if (productName != null)
                      _ActiveFilterChip(
                        label: 'Sản phẩm: $productName',
                        onRemove: widget.onClearProduct,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 10), // t7.css:2263
              ProgramStatusPills(
                selected: effStatus,
                countOf: s.count,
                onSelected: widget.onStatusChanged,
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), // t7.css:2272
            child: rows.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 24,
                    ), // t7.css:2295
                    child: InventoryEmpty(
                      title: 'Không có chương trình phù hợp',
                      description: 'Thử bộ lọc khác.',
                      actionLabel: 'Xóa bộ lọc',
                      onAction: widget.onClearFilters,
                    ),
                  )
                : InventoryInsetGroup(
                    dividerIndent: 60, // t7.css:2276
                    rows: [
                      for (final p in rows)
                        _NarrowProgramRow(
                          program: p,
                          onTap: () => widget.onOpenDetail(p),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _ActiveFilterChip extends StatelessWidget {
  const _ActiveFilterChip({
    required this.label,
    required this.onRemove,
  });

  final String label;
  final VoidCallback onRemove;

  static const _primary100 = Color(0xFFE8F6EC);

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return InkWell(
      onTap: onRemove,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 28, // t7.css:2293
        padding: const EdgeInsets.fromLTRB(10, 0, 8, 0),
        decoration: BoxDecoration(
          color: _primary100,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.caption.copyWith(
                  fontSize: 12, // t7.css:2293
                  height: 1.55,
                  fontWeight: FontWeight.w600,
                  color: colors.textBrand,
                ),
              ),
            ),
            const SizedBox(width: 4), // t7.css:2293
            VIcon(
              icon: VIcons.close,
              size: 14, // t7.css:2294
              color: colors.textBrand,
            ),
          ],
        ),
      ),
    );
  }
}

class _NarrowProgramRow extends StatelessWidget {
  const _NarrowProgramRow({
    required this.program,
    required this.onTap,
  });

  final ProgramRow program;
  final VoidCallback onTap;

  static const _primary100 = Color(0xFFE8F6EC);

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final p = program;
    final isRebate = p.kind == ProgramKind.volumeRebate;
    final target = p.targetQty ?? 0;
    final fraction = target <= 0
        ? 0.0
        : (p.progressQty / target).clamp(0.0, 1.0).toDouble();
    final uom = (p.commonUom != null && p.commonUom!.trim().isNotEmpty)
        ? ' ${p.commonUom!.trim()}'
        : '';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12), // t7.css:2275
        child: Row(
          children: [
            Container(
              width: 34, // t7.css:2278
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _primary100,
                borderRadius: BorderRadius.circular(9), // t7.css:2278
              ),
              child: VIcon(
                icon: programKindIconMobile(p.kind),
                size: 18, // t7.css:2279
                color: colors.textBrand,
              ),
            ),
            const SizedBox(width: 12), // t7.css:2275
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    p.name,
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 15, // t7.css:2282
                      height: 20 / 15,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2), // t7.css:2281
                  Text(
                    '${p.supplierName} · ${programKindShort(p.kind)}',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13, // t7.css:2283
                      height: 18 / 13,
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                  if (isRebate) ...[
                    const SizedBox(height: 6), // t7.css:2285
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 6, // t7.css:2286
                            decoration: BoxDecoration(
                              color: VColors.neutral200,
                              borderRadius: BorderRadius.circular(3),
                            ),
                            clipBehavior: Clip.antiAlias,
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: fraction,
                              child: Container(
                                height: 6,
                                color: colors.primary, // t7.css:2287
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8), // t7.css:2285
                        Text(
                          '${formatProgramQuantity(p.progressQty)} / ${formatProgramQuantity(target)}$uom',
                          style: VTypography.monoNumeric.copyWith(
                            fontSize: 12, // t7.css:2288
                            height: 1.55,
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    const SizedBox(height: 4), // t7.css:2284
                    Text(
                      programSummary(p),
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13, // t7.css:2284
                        height: 18 / 13,
                        fontWeight: FontWeight.w600,
                        color: colors.textBrand,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12), // t7.css:2275
            VIcon(
              icon: VIcons.chevronRight,
              size: 18, // t7.css:2277
              color: colors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
