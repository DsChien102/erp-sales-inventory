import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_form_state.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_view.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_mobile_blocks.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_inset_group.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:flutter/material.dart';
import '../patterns/inventory_meta_text.dart';

/// P2 Tạo / sửa chương trình — iPhone (< 1024) (Q9 — `supplier.js:160-209`, `t7.css:2296-2338`).
class ProgramFormNarrow extends StatefulWidget {
  const ProgramFormNarrow({
    super.key,
    required this.state,
    required this.isEdit,
    required this.nameController,
    required this.noteController,
    required this.buyQtyController,
    required this.freeQtyController,
    required this.targetQtyController,
    required this.rebatePctController,
    required this.onBack,
    required this.onSave,
    required this.onRetry,
    required this.onPickSupplier,
    required this.onViewOverlapProgram,
    required this.onKindChanged,
    required this.onNameChanged,
    required this.onPickProducts,
    required this.onRemoveProduct,
    required this.onTierChanged,
    required this.onAddTier,
    required this.onRemoveTier,
    required this.onBuyQtyChanged,
    required this.onFreeQtyChanged,
    required this.onTargetQtyChanged,
    required this.onRebatePctChanged,
    required this.onPickDate,
    required this.onNoteChanged,
    required this.onEndProgram,
  });

  final ProgramFormState state;
  final bool isEdit;
  final TextEditingController nameController;
  final TextEditingController noteController;
  final TextEditingController buyQtyController;
  final TextEditingController freeQtyController;
  final TextEditingController targetQtyController;
  final TextEditingController rebatePctController;
  final VoidCallback onBack;
  final VoidCallback onSave;
  final VoidCallback onRetry;
  final VoidCallback onPickSupplier;
  final ValueChanged<String> onViewOverlapProgram;
  final ValueChanged<ProgramKind> onKindChanged;
  final ValueChanged<String> onNameChanged;
  final VoidCallback onPickProducts;
  final ValueChanged<String> onRemoveProduct;
  final void Function(int index, String minQty, String percent) onTierChanged;
  final VoidCallback onAddTier;
  final ValueChanged<int> onRemoveTier;
  final ValueChanged<String> onBuyQtyChanged;
  final ValueChanged<String> onFreeQtyChanged;
  final ValueChanged<String> onTargetQtyChanged;
  final ValueChanged<String> onRebatePctChanged;
  final VoidCallback onPickDate;
  final ValueChanged<String> onNoteChanged;
  final VoidCallback onEndProgram;

  @override
  State<ProgramFormNarrow> createState() => _ProgramFormNarrowState();
}

class _ProgramFormNarrowState extends State<ProgramFormNarrow> {
  final _tierQtyCtrls = <TextEditingController>[];
  final _tierPctCtrls = <TextEditingController>[];

  @override
  void dispose() {
    for (final c in _tierQtyCtrls) {
      c.dispose();
    }
    for (final c in _tierPctCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _syncTierControllers(List<({String minQty, String percent})> tiers) {
    while (_tierQtyCtrls.length < tiers.length) {
      _tierQtyCtrls.add(TextEditingController());
      _tierPctCtrls.add(TextEditingController());
    }
    while (_tierQtyCtrls.length > tiers.length) {
      _tierQtyCtrls.removeLast().dispose();
      _tierPctCtrls.removeLast().dispose();
    }
    for (var i = 0; i < tiers.length; i++) {
      if (_tierQtyCtrls[i].text != tiers[i].minQty) {
        _tierQtyCtrls[i].text = tiers[i].minQty;
      }
      if (_tierPctCtrls[i].text != tiers[i].percent) {
        _tierPctCtrls[i].text = tiers[i].percent;
      }
    }
  }

  String _selectedUom(ProgramFormState s) {
    final ids = s.draft.productIds;
    final products = s.options?.products;
    if (ids.isEmpty || products == null) return '';
    final byId = {for (final p in products) p.productId: p};
    final uoms = <String>{};
    for (final id in ids) {
      final p = byId[id];
      if (p != null && p.baseUom.isNotEmpty) uoms.add(p.baseUom);
    }
    return uoms.length == 1 ? uoms.first : '';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final s = widget.state;
    final title = widget.isEdit ? 'Sửa chương trình' : 'Tạo chương trình';
    _syncTierControllers(s.draft.tiers);

    Widget body;
    Widget? bottom;

    if (s.status == ProgramFormStatus.loading) {
      body = const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: InventoryLoading(
          blocks: [
            InventorySkeletonBlock.card,
            InventorySkeletonBlock.row,
            InventorySkeletonBlock.row,
          ],
        ),
      );
    } else if (s.status == ProgramFormStatus.loadError) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: InventoryEmpty(
            title: 'Không tải được chương trình',
            description: 'Kiểm tra kết nối rồi thử lại.',
            actionLabel: 'Thử lại',
            onAction: widget.onRetry,
          ),
        ),
      );
    } else if (s.status == ProgramFormStatus.locked) {
      body = SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const InventoryLocked(
              title: 'Chương trình đã có phiếu nhận gắn nên không sửa được tham số.',
              description: '',
            ),
            if (s.endError != null) ...[
              const SizedBox(height: 12),
              VBanner(tone: VComponentTone.danger, title: s.endError!),
            ],
            if (s.versionConflict) ...[
              const SizedBox(height: 12),
              InventoryStale(
                title: 'Dữ liệu đã thay đổi ở nơi khác.',
                description: 'Tải lại để xem bản mới nhất.',
                onAction: widget.onRetry,
              ),
            ],
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.danger,
                side: BorderSide(color: colors.danger),
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: VTypography.bodyDefault.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: s.ending ? null : widget.onEndProgram,
              child: const Text('Kết thúc chương trình'),
            ),
          ],
        ),
      );
    } else {
      body = _buildFormBody(context, s);
      bottom = ReceiptBottomBar(
        children: [
          VButton(
            label: 'Lưu',
            fullWidth: true,
            isLoading: s.status == ProgramFormStatus.saving,
            onPressed: s.canSave ? widget.onSave : null,
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: colors.background,
      appBar: VAppBar(
        title: title,
        leading: IconButton(
          icon: VIcon(
            icon: VIcons.arrowLeft,
            size: 22,
            color: colors.textPrimary,
          ),
          tooltip: 'Quay lại',
          onPressed: widget.onBack,
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: body),
          ?bottom,
        ],
      ),
    );
  }

  Widget _buildFormBody(BuildContext context, ProgramFormState s) {
    final colors = context.vColors;
    final d = s.draft;
    final errs = s.showErrors ? s.errors : const <String, String>{};
    final uom = _selectedUom(s);
    final suppliers = s.options?.suppliers ?? const [];
    final products = s.options?.products ?? const [];
    final prodById = {for (final p in products) p.productId: p};
    final selectedSupplier = d.supplierId == null
        ? null
        : suppliers.where((x) => x.partnerId == d.supplierId).firstOrNull;
    final overlap = s.overlapping;
    final chosenProducts = d.productIds
        .map((id) => prodById[id])
        .whereType<ProductOption>()
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), // t7.css:2297
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (s.versionConflict) ...[
            InventoryStale(
              title: 'Dữ liệu đã thay đổi ở nơi khác.',
              description: 'Tải lại để xem bản mới nhất.',
              onAction: widget.onRetry,
            ),
            const SizedBox(height: 8),
          ],
          if (s.submitError != null && !s.versionConflict) ...[
            VBanner(tone: VComponentTone.danger, title: s.submitError!),
            const SizedBox(height: 8),
          ],
          // Nhà cung cấp
          _SectionLabel('Nhà cung cấp', required: !widget.isEdit),
          InventoryInsetGroup(
            invalid: errs['supplier'] != null,
            rows: [
              widget.isEdit
                  ? _baseRow(
                      context,
                      Text(
                        s.editingDetail?.row.supplierName ??
                            selectedSupplier?.displayName ??
                            '',
                        style: _rowTextStyle(colors.textPrimary),
                      ),
                    )
                  : InkWell(
                      onTap: widget.onPickSupplier,
                      child: _baseRow(
                        context,
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                selectedSupplier?.displayName ??
                                    'Chọn nhà cung cấp',
                                style: _rowTextStyle(
                                  selectedSupplier != null
                                      ? colors.textPrimary
                                      : colors.textMuted,
                                ),
                              ),
                            ),
                            VIcon(
                              icon: VIcons.chevronRight,
                              size: 18,
                              color: colors.textMuted,
                            ),
                          ],
                        ),
                      ),
                    ),
            ],
          ),
          if (errs['supplier'] != null) _ErrorText(errs['supplier']!),
          if (overlap != null && overlap.activeProgram != null)
            Container(
              margin: const EdgeInsets.only(top: 8), // t7.css:2334
              padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
              decoration: BoxDecoration(
                color: colors.warningBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: VIcon(
                      icon: VIcons.warning,
                      size: 16,
                      color: colors.warning,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text:
                                'Đang có chương trình "${overlap.activeProgram!.name}".',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const TextSpan(
                            text: ' Kết thúc trước khi tạo mới.',
                          ),
                        ],
                      ),
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 18 / 13,
                        fontWeight: FontWeight.w400, // t7.css:2334
                        color: colors.warning,
                      ),
                    ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: colors.warning,
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onPressed: () =>
                        widget.onViewOverlapProgram(overlap.activeProgram!.id),
                    child: const Text(
                      'Xem',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Loại ưu đãi
          _SectionLabel('Loại ưu đãi', required: !widget.isEdit),
          InventoryInsetGroup(
            dividerIndent: 58, // t7.css:2305
            rows: [
              for (final k
                  in widget.isEdit ? [d.kind] : ProgramKind.values)
                _NarrowKindRow(
                  kind: k,
                  selected: k == d.kind,
                  readonly: widget.isEdit,
                  onTap: widget.isEdit ? null : () => widget.onKindChanged(k),
                ),
            ],
          ),

          // Tên chương trình
          const _SectionLabel('Tên chương trình', required: true),
          InventoryInsetGroup(
            invalid: errs['name'] != null,
            rows: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                child: TextField(
                  controller: widget.nameController,
                  onChanged: widget.onNameChanged,
                  style: _rowTextStyle(colors.textPrimary),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    hintText: 'VD: Giảm theo bậc Amox · Minh Dũng',
                    hintStyle: _rowTextStyle(colors.textMuted),
                  ),
                ),
              ),
            ],
          ),
          if (errs['name'] != null) _ErrorText(errs['name']!),

          // Sản phẩm
          const _SectionLabel('Sản phẩm', required: true),
          InventoryInsetGroup(
            invalid: errs['products'] != null,
            rows: [
              for (final p in chosenProducts)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              p.name,
                              style: VTypography.bodyDefault.copyWith(
                                fontSize: 15, // t7.css:2316
                                height: 20 / 15,
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              joinMeta([p.code, p.baseUom]),
                              style: VTypography.monoNumeric.copyWith(
                                fontSize: 12, // t7.css:2317
                                height: 16 / 12,
                                fontWeight: FontWeight.w400, // t7.css:2317
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          tooltip: 'Xoá sản phẩm',
                          onPressed: () => widget.onRemoveProduct(p.productId),
                          icon: VIcon(
                            icon: VIcons.close,
                            size: 18,
                            color: colors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              _AddRow(
                label: 'Chọn sản phẩm',
                onTap: widget.onPickProducts,
              ),
            ],
          ),
          if (errs['products'] != null) _ErrorText(errs['products']!),

          // Tham số theo loại
          if (d.kind == ProgramKind.tierDiscount) ...[
            const _SectionLabel('Bậc giảm giá', required: false),
            InventoryInsetGroup(
              rows: [
                for (var i = 0; i < d.tiers.length; i++)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Text('Từ', style: _paramLabelStyle(colors)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _NarrowNumBox(
                                controller: _tierQtyCtrls[i],
                                suffix: uom,
                                invalid: errs['tier.$i'] != null,
                                onChanged: (v) => widget.onTierChanged(
                                  i,
                                  v,
                                  d.tiers[i].percent,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text('giảm', style: _paramLabelStyle(colors)),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 76, // t7.css:2331
                              child: _NarrowNumBox(
                                controller: _tierPctCtrls[i],
                                suffix: '%',
                                invalid: errs['tier.$i'] != null,
                                onChanged: (v) => widget.onTierChanged(
                                  i,
                                  d.tiers[i].minQty,
                                  v,
                                ),
                              ),
                            ),
                            if (d.tiers.length > 1)
                              SizedBox(
                                width: 32,
                                height: 32,
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  tooltip: 'Xoá bậc',
                                  onPressed: () => widget.onRemoveTier(i),
                                  icon: VIcon(
                                    icon: VIcons.close,
                                    size: 18,
                                    color: colors.textMuted,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (errs['tier.$i'] != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            errs['tier.$i']!,
                            style: VTypography.caption.copyWith(
                              fontSize: 12,
                              height: 16 / 12,
                              fontWeight: FontWeight.w400, // t7.css:2307
                              color: colors.danger,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                if (d.tiers.length < 5)
                  _AddRow(label: 'Thêm bậc', onTap: widget.onAddTier),
              ],
            ),
          ] else if (d.kind == ProgramKind.buyXGetY) ...[
            const _SectionLabel('Mua X tặng Y', required: false),
            InventoryInsetGroup(
              rows: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                  child: Row(
                    children: [
                      Text('Mua', style: _paramLabelStyle(colors)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _NarrowNumBox(
                          controller: widget.buyQtyController,
                          suffix: '',
                          invalid: errs['buyQty'] != null,
                          onChanged: widget.onBuyQtyChanged,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('tặng', style: _paramLabelStyle(colors)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _NarrowNumBox(
                          controller: widget.freeQtyController,
                          suffix: uom,
                          invalid: errs['freeQty'] != null,
                          onChanged: widget.onFreeQtyChanged,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ] else ...[
            const _SectionLabel('Mốc chiết khấu', required: false),
            InventoryInsetGroup(
              rows: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                  child: Row(
                    children: [
                      Text('Mốc', style: _paramLabelStyle(colors)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _NarrowNumBox(
                          controller: widget.targetQtyController,
                          suffix: uom,
                          invalid: errs['targetQty'] != null,
                          onChanged: widget.onTargetQtyChanged,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('Chiết khấu', style: _paramLabelStyle(colors)),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 76, // t7.css:2331
                        child: _NarrowNumBox(
                          controller: widget.rebatePctController,
                          suffix: '%',
                          invalid: errs['rebatePercent'] != null,
                          onChanged: widget.onRebatePctChanged,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 0), // t7.css:2309
              child: Text(
                'Số lượng vượt mốc vẫn tính vào căn cứ chiết khấu.',
                style: VTypography.caption.copyWith(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w400, // t7.css:2309
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],

          // Khác
          const _SectionLabel('Khác', required: false),
          InventoryInsetGroup(
            rows: [
              InkWell(
                onTap: widget.onPickDate,
                child: _baseRow(
                  context,
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Ngày bắt đầu',
                          style: _rowTextStyle(colors.textPrimary),
                        ),
                      ),
                      Text(
                        formatDateDdMmYyyy(d.startedOn),
                        style: VTypography.monoNumeric.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      VIcon(
                        icon: VIcons.chevronRight,
                        size: 18,
                        color: colors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                constraints: const BoxConstraints(minHeight: 80), // t7.css:2328
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                child: TextField(
                  controller: widget.noteController,
                  onChanged: widget.onNoteChanged,
                  maxLines: null,
                  style: _rowTextStyle(colors.textPrimary),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    hintText: 'Ghi chú',
                    hintStyle: _rowTextStyle(colors.textMuted),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _baseRow(BuildContext context, Widget child) => Container(
        constraints: const BoxConstraints(minHeight: 48), // t7.css:2303
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
        alignment: Alignment.centerLeft,
        child: child,
      );

  TextStyle _rowTextStyle(Color color) => VTypography.bodyDefault.copyWith(
        fontSize: 14, // t7.css:2303
        height: 1.55,
        fontWeight: FontWeight.w400, // t7.css:2303
        color: color,
      );

  TextStyle _paramLabelStyle(VColorScheme colors) =>
      VTypography.bodySmall.copyWith(
        fontSize: 13, // t7.css:2329
        fontWeight: FontWeight.w400, // t7.css:2329
        color: colors.textSecondary,
      );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text, {required this.required});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 6), // t7.css:2300
      child: Text.rich(
        TextSpan(
          text: text,
          children: [
            if (required)
              TextSpan(
                text: ' *',
                style: TextStyle(color: colors.danger),
              ),
          ],
        ),
        style: VTypography.caption.copyWith(
          fontSize: 12, // t7.css:2300
          height: 16 / 12,
          fontWeight: FontWeight.w700,
          color: colors.textSecondary,
        ),
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 0), // t7.css:2307
        child: Text(
          text,
          style: VTypography.caption.copyWith(
            fontSize: 12,
            height: 16 / 12,
            fontWeight: FontWeight.w400, // t7.css:2307
            color: context.vColors.danger,
          ),
        ),
      );
}

class _NarrowKindRow extends StatelessWidget {
  const _NarrowKindRow({
    required this.kind,
    required this.selected,
    required this.readonly,
    required this.onTap,
  });

  final ProgramKind kind;
  final bool selected;
  final bool readonly;
  final VoidCallback? onTap;

  static const _primary100 = Color(0xFFE8F6EC);

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
        child: Row(
          children: [
            Container(
              width: 32, // t7.css:2318
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? _primary100 : VColors.neutral150,
                borderRadius: BorderRadius.circular(8),
              ),
              child: VIcon(
                icon: programKindIconMobile(kind),
                size: 18, // t7.css:2319
                color: selected ? colors.textBrand : colors.textSecondary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    programKindLong(kind),
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 15, // t7.css:2316
                      height: 20 / 15,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  if (!readonly) ...[
                    const SizedBox(height: 2),
                    Text(
                      programKindExampleMobile(kind),
                      style: VTypography.caption.copyWith(
                        fontSize: 12, // t7.css:2317
                        height: 16 / 12,
                        fontWeight: FontWeight.w400, // t7.css:2317
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (selected && !readonly)
              VIcon(
                icon: VIcons.check,
                size: 20, // t7.css:2322
                color: colors.textBrand,
              ),
          ],
        ),
      ),
    );
  }
}

class _AddRow extends StatelessWidget {
  const _AddRow({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
        child: Row(
          children: [
            VIcon(
              icon: VIcons.add,
              size: 18, // t7.css:2327
              color: colors.textBrand,
            ),
            const SizedBox(width: 8), // t7.css:2326
            Text(
              label,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.textBrand,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NarrowNumBox extends StatelessWidget {
  const _NarrowNumBox({
    required this.controller,
    required this.suffix,
    required this.invalid,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String suffix;
  final bool invalid;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      height: 40, // t7.css:2330
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: invalid ? colors.danger : colors.borderStrong,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: VTypography.monoNumeric.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w400, // t7.css:2330
                color: colors.textPrimary,
              ),
              decoration: InputDecoration(
                isCollapsed: true,
                filled: false,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: '0',
                hintStyle: VTypography.monoNumeric.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w400, // t7.css:2330
                  color: colors.textMuted,
                ),
              ),
            ),
          ),
          if (suffix.isNotEmpty) ...[
            const SizedBox(width: 6),
            Text(
              suffix,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13, // t7.css:2333
                fontWeight: FontWeight.w400, // t7.css:2333
                color: colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
