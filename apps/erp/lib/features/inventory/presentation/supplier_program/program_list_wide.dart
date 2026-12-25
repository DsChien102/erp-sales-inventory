import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_list_state.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_view.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_segmented.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_blocks.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_search_field.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_center_card.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_filter_dropdown.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_flow_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_icon_box.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_text_link.dart';
import 'package:erp/features/inventory/presentation/patterns/program_progress_cell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../patterns/inventory_meta_text.dart';

/// P1 Chương trình NCC — web (≥ 1024) (Q5 — `programs-web.js`, `t7.css:1433-1442`).
class ProgramListWide extends StatefulWidget {
  const ProgramListWide({
    super.key,
    required this.state,
    required this.onCrumb,
    required this.onCreate,
    required this.onRetry,
    required this.onQueryChanged,
    required this.onSupplierChanged,
    required this.onProductChanged,
    required this.onStatusChanged,
    required this.onClearFilters,
    required this.onOpenDetail,
    required this.onOpenRebate,
    this.initialOpenDropdown,
  });

  final ProgramListState state;
  final VoidCallback onCrumb;
  final VoidCallback onCreate;
  final VoidCallback onRetry;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String?> onSupplierChanged;
  final ValueChanged<String?> onProductChanged;
  final ValueChanged<ProgramStatus?> onStatusChanged;
  final VoidCallback onClearFilters;
  final ValueChanged<ProgramRow> onOpenDetail;
  final ValueChanged<ProgramRow> onOpenRebate;

  /// Phục vụ golden test mở sẵn menu (`'supplier'` | `'product'`).
  final String? initialOpenDropdown;

  @override
  State<ProgramListWide> createState() => _ProgramListWideState();
}

class _ProgramListWideState extends State<ProgramListWide> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();

  static const _statusOrder = <ProgramStatus?>[
    null,
    ProgramStatus.active,
    ProgramStatus.reached,
    ProgramStatus.recorded,
    ProgramStatus.ended,
  ];

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.state.query;
  }

  @override
  void didUpdateWidget(covariant ProgramListWide oldWidget) {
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
    _searchFocus.dispose();
    super.dispose();
  }

  KeyEventResult _handleShortcut(FocusNode _, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.slash &&
        !_searchFocus.hasFocus) {
      final primary = FocusManager.instance.primaryFocus;
      final inTextInput = primary?.context?.widget is EditableText;
      if (!inTextInput) {
        _searchFocus.requestFocus();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final isLoading = s.status == ProgramListStatus.loading;
    final isError = s.status == ProgramListStatus.loadError;
    final isEmpty = s.status == ProgramListStatus.empty;
    final showHeadExtras = !isLoading && !isError && !isEmpty;

    Widget body;
    if (isEmpty) {
      body = WarehouseWebCard(
        child: InventoryCenterCard(
          icon: VIcons.coins,
          title: 'Chưa có chương trình nhà cung cấp',
          description:
              'Tạo chương trình để theo dõi chiết khấu, giảm giá theo bậc hoặc mua X tặng Y.',
          action: VButton(
            label: 'Tạo chương trình',
            leading: VIcons.add,
            onPressed: widget.onCreate,
          ),
        ),
      );
    } else if (isError) {
      body = WarehouseWebCard(
        child: InventoryCenterCard(
          icon: VIcons.error,
          tone: InventoryIconTone.danger,
          title: 'Không tải được danh sách',
          description: 'Kiểm tra kết nối rồi thử lại.',
          action: VButton(
            label: 'Thử lại',
            variant: VButtonVariant.secondary,
            onPressed: widget.onRetry,
          ),
        ),
      );
    } else {
      body = _buildTableCard(context, s, isLoading: isLoading);
    }

    return Focus(
      autofocus: true,
      onKeyEvent: _handleShortcut,
      child: InventoryFlowPage(
        crumb: 'Kho · Giá trị kho',
        onCrumb: widget.onCrumb,
        title: 'Chương trình nhà cung cấp',
        subtitle: showHeadExtras ? programListSubtitle(s.countAll) : null,
        headTrailing: showHeadExtras
            ? VButton(
                label: 'Tạo chương trình',
                leading: VIcons.add,
                onPressed: widget.onCreate,
              )
            : null,
        width: null,
        body: body,
      ),
    );
  }

  Widget _buildTableCard(
    BuildContext context,
    ProgramListState s, {
    required bool isLoading,
  }) {
    final supplierName = s.supplierId == null
        ? null
        : s.supplierOptions
              .where((o) => o.partnerId == s.supplierId)
              .map((o) => o.displayName)
              .firstOrNull;
    final productName = s.productId == null
        ? null
        : s.productOptions.where((o) => o.productId == s.productId).map((o) => o.name).firstOrNull;

    final selectedSegIdx = _statusOrder.indexOf(s.statusFilter);
    final rows = s.visibleFor(narrow: false);

    return WarehouseWebCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ), // t7.css:1058
            child: Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Opacity(
                        opacity: isLoading ? 0.6 : 1,
                        child: IgnorePointer(
                          ignoring: isLoading,
                          child: WarehouseWebSearchField(
                            fieldKey: const Key('program_search_field'),
                            controller: _searchController,
                            focusNode: _searchFocus,
                            hint: 'Tìm tên chương trình',
                            width: 360, // t7.css:1088
                            onChanged: widget.onQueryChanged,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Opacity(
                        opacity: isLoading ? 0.6 : 1,
                        child: IgnorePointer(
                          ignoring: isLoading,
                          child: InventoryFilterDropdownButton<String>(
                            buttonKey: const Key('program_filter_supplier'),
                            label: supplierName != null ? 'NCC: $supplierName' : 'NCC: Tất cả',
                            active: s.supplierId != null,
                            searchHint: 'Tìm nhà cung cấp',
                            selected: s.supplierId,
                            initiallyOpen: widget.initialOpenDropdown == 'supplier',
                            options: [
                              const InventoryFilterOption(
                                title: 'Tất cả',
                                value: null,
                              ),
                              for (final opt in s.supplierOptions)
                                InventoryFilterOption(
                                  title: opt.displayName,
                                  value: opt.partnerId,
                                ),
                            ],
                            onSelected: widget.onSupplierChanged,
                          ),
                        ),
                      ),
                      Opacity(
                        opacity: isLoading ? 0.6 : 1,
                        child: IgnorePointer(
                          ignoring: isLoading,
                          child: InventoryFilterDropdownButton<String>(
                            buttonKey: const Key('program_filter_product'),
                            label: productName != null
                                ? 'Sản phẩm: $productName'
                                : 'Sản phẩm: Tất cả',
                            active: s.productId != null,
                            searchHint: 'Tìm sản phẩm',
                            selected: s.productId,
                            initiallyOpen: widget.initialOpenDropdown == 'product',
                            options: [
                              const InventoryFilterOption(
                                title: 'Tất cả',
                                value: null,
                              ),
                              for (final opt in s.productOptions)
                                InventoryFilterOption(
                                  title: opt.name,
                                  subtitle: joinMeta([opt.code, opt.baseUom]),
                                  value: opt.productId,
                                ),
                            ],
                            onSelected: widget.onProductChanged,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isLoading && s.hasFilters) ...[
                  const SizedBox(width: 16), // t7.css:1058
                  InventoryTextLink(
                    label: 'Xóa bộ lọc',
                    onTap: widget.onClearFilters,
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), // t7.css:1438
            child: Align(
              alignment: Alignment.centerLeft,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: WarehouseSegmented(
                  showCounts: !isLoading,
                  selected: selectedSegIdx >= 0 ? selectedSegIdx : 0,
                  onSelected: (i) {
                    if (!isLoading) {
                      widget.onStatusChanged(_statusOrder[i]);
                    }
                  },
                  items: [
                    WarehouseSegment(
                      label: 'Tất cả',
                      count: isLoading ? null : s.countAll,
                    ),
                    WarehouseSegment(
                      label: 'Đang chạy',
                      count: isLoading ? null : s.count(ProgramStatus.active),
                    ),
                    WarehouseSegment(
                      label: 'Đạt mốc',
                      count: isLoading ? null : s.count(ProgramStatus.reached),
                    ),
                    WarehouseSegment(
                      label: 'Đã ghi nhận',
                      count: isLoading ? null : s.count(ProgramStatus.recorded),
                    ),
                    WarehouseSegment(
                      label: 'Kết thúc',
                      count: isLoading ? null : s.count(ProgramStatus.ended),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isLoading)
            const _ProgramTableSkeleton()
          else if (rows.isEmpty)
            WarehouseNoResult(
              title: 'Không có chương trình phù hợp',
              description: 'Thử bộ lọc khác.',
              actionLabel: 'Xóa bộ lọc',
              onReset: widget.onClearFilters,
            )
          else
            _ProgramTable(
              rows: rows,
              onOpenDetail: widget.onOpenDetail,
              onOpenRebate: widget.onOpenRebate,
            ),
        ],
      ),
    );
  }
}

class _ProgramTableHeader extends StatelessWidget {
  const _ProgramTableHeader();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final style = VTypography.caption.copyWith(
      fontSize: 12, // t7.css:609
      height: 18 / 12,
      fontWeight: FontWeight.w700,
      color: colors.textSecondary,
    );
    return Container(
      height: 40, // t7.css:609
      decoration: BoxDecoration(
        color: colors.background, // t7.css:609
        border: Border.symmetric(
          horizontal: BorderSide(color: colors.borderDefault),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          return Row(
            children: [
              Expanded(
                flex: 30,
                child: Padding(
                  padding: const EdgeInsets.only(left: 16, right: 12), // t7.css:1103
                  child: Text('Chương trình', style: style),
                ),
              ),
              Expanded(
                flex: 15,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('Loại', style: style),
                ),
              ),
              Expanded(
                flex: 21,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('Ưu đãi / tiến độ', style: style),
                ),
              ),
              SizedBox(
                width: _programTimeColWidth(w),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('Thời gian', style: style),
                ),
              ),
              SizedBox(
                width: _programStatusColWidth(w),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('Trạng thái', style: style),
                ),
              ),
              SizedBox(width: _programActionColWidth(w)),
            ],
          );
        },
      ),
    );
  }
}

class _ProgramTableSkeleton extends StatelessWidget {
  const _ProgramTableSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _ProgramTableHeader(),
        for (var i = 0; i < 5; i++)
          Container(
            height: 56, // t7.css:610
            decoration: BoxDecoration(
              border: Border(
                bottom: i == 4 ? BorderSide.none : BorderSide(color: colors.borderDefault),
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                return Row(
                  children: [
                    Expanded(
                      flex: 30,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 16, right: 12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _skelBar(context, 220),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 15,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _skelBar(context, 90),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 21,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _skelBar(context, 140),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: _programTimeColWidth(w),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _skelBar(context, 90),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: _programStatusColWidth(w),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _skelBar(context, 80),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: _programActionColWidth(w),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12, right: 16),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: _skelBar(context, 60),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
      ],
    );
  }

  static Widget _skelBar(BuildContext context, double width) => Container(
    width: width,
    height: 14,
    decoration: BoxDecoration(
      color: context.vColors.borderDefault,
      borderRadius: BorderRadius.circular(4),
    ),
  );
}

class _ProgramTable extends StatelessWidget {
  const _ProgramTable({
    required this.rows,
    required this.onOpenDetail,
    required this.onOpenRebate,
  });

  final List<ProgramRow> rows;
  final ValueChanged<ProgramRow> onOpenDetail;
  final ValueChanged<ProgramRow> onOpenRebate;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _ProgramTableHeader(),
        for (var i = 0; i < rows.length; i++)
          _ProgramTableRow(
            program: rows[i],
            isLast: i == rows.length - 1,
            onOpenDetail: () => onOpenDetail(rows[i]),
            onOpenRebate: () => onOpenRebate(rows[i]),
          ),
      ],
    );
  }
}

class _ProgramTableRow extends StatefulWidget {
  const _ProgramTableRow({
    required this.program,
    required this.isLast,
    required this.onOpenDetail,
    required this.onOpenRebate,
  });

  final ProgramRow program;
  final bool isLast;
  final VoidCallback onOpenDetail;
  final VoidCallback onOpenRebate;

  @override
  State<_ProgramTableRow> createState() => _ProgramTableRowState();
}

class _ProgramTableRowState extends State<_ProgramTableRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final p = widget.program;
    final time = programTimeCell(p);
    final action = programRowAction(p);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onOpenDetail,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56), // t7.css:610
          decoration: BoxDecoration(
            color: _hovered ? colors.background : colors.surface,
            border: Border(
              bottom: widget.isLast ? BorderSide.none : BorderSide(color: colors.borderDefault),
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 8), // t7.css:610
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              return Row(
                children: [
                  Expanded(
                    flex: 30,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16, right: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            p.name,
                            style: VTypography.bodyDefault.copyWith(
                              fontSize: 13, // t7.css:1103
                              height: 20 / 13,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                          Text(
                            p.supplierName,
                            style: VTypography.caption.copyWith(
                              fontSize: 12, // t7.css:1104
                              height: 16 / 12,
                              fontWeight: FontWeight.w400,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 15,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        programKindShort(p.kind),
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13, // t7.css:1105
                          height: 1.55,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 21,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: ProgramProgressCell(program: p),
                    ),
                  ),
                  SizedBox(
                    width: _programTimeColWidth(w),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            time.start,
                            style: VTypography.monoNumeric.copyWith(
                              fontSize: 13, // t7.css:610
                              height: 1.55,
                              fontWeight: FontWeight.w400,
                              color: colors.textPrimary,
                            ),
                          ),
                          Text(
                            time.end,
                            style: VTypography.caption.copyWith(
                              fontSize: 12, // t7.css:1104
                              height: 16 / 12,
                              fontWeight: FontWeight.w400,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: _programStatusColWidth(w),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: VBadge(
                          label: programStatusLabel(p.status),
                          tone: programStatusTone(p.status),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: _programActionColWidth(w),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12, right: 16),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: VButton(
                          label: action.label,
                          variant: action.variant,
                          size: VButtonSize.small,
                          onPressed: action.target == ProgramRowActionTarget.rebate
                              ? widget.onOpenRebate
                              : widget.onOpenDetail,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// `.t7pg-card td:first-child { width: 30% }` (t7.css:1441): bảng HTML chỉ cố
// định cột đầu, cột Trạng thái / nút co theo nội dung — không cắt badge
// "Đã ghi nhận" hay nút "Ghi nhận" ở khổ 1024 (ở 1280 giữ đúng tỉ lệ cũ).
double _programTimeColWidth(double w) => w * 0.13 < 120 ? 120 : w * 0.13;
double _programStatusColWidth(double w) => w * 0.11 < 124 ? 124 : w * 0.11;
double _programActionColWidth(double w) => w * 0.10 < 112 ? 112 : w * 0.10;
