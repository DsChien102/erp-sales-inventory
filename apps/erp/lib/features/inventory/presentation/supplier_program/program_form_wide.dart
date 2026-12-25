import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_form_state.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_view.dart';
import 'package:erp/features/inventory/logic/supplier_program/supplier_program_rules.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_center_card.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_filter_dropdown.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_flow_page.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_icon_box.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_text_link.dart';
import 'package:erp/features/inventory/presentation/supplier_program/widgets/program_form_section.dart';
import 'package:erp/features/inventory/presentation/supplier_program/widgets/program_product_dropdown.dart';
import 'package:flutter/material.dart';
import '../patterns/inventory_meta_text.dart';

/// P2 Tạo / sửa chương trình — web (≥ 1024) (Q8, D1, D6 — `program-form-web.js`, `t7.css:1444-1473`).
class ProgramFormWide extends StatefulWidget {
  const ProgramFormWide({
    super.key,
    required this.state,
    required this.isEdit,
    required this.nameController,
    required this.noteController,
    required this.buyQtyController,
    required this.freeQtyController,
    required this.targetQtyController,
    required this.rebatePctController,
    required this.onCrumb,
    required this.onCancel,
    required this.onSave,
    required this.onRetry,
    required this.onSupplierChanged,
    required this.onViewOverlapProgram,
    required this.onKindChanged,
    required this.onNameChanged,
    required this.onProductsChanged,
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
    this.initialOpenMenu,
  });

  final ProgramFormState state;
  final bool isEdit;
  final TextEditingController nameController;
  final TextEditingController noteController;
  final TextEditingController buyQtyController;
  final TextEditingController freeQtyController;
  final TextEditingController targetQtyController;
  final TextEditingController rebatePctController;
  final VoidCallback onCrumb;
  final VoidCallback onCancel;
  final VoidCallback onSave;
  final VoidCallback onRetry;
  final ValueChanged<String?> onSupplierChanged;
  final ValueChanged<String> onViewOverlapProgram;
  final ValueChanged<ProgramKind> onKindChanged;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<List<String>> onProductsChanged;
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
  final String? initialOpenMenu; // 'supplier' | 'product' | 'product-bxgy'

  @override
  State<ProgramFormWide> createState() => _ProgramFormWideState();
}

class _ProgramFormWideState extends State<ProgramFormWide> {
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
    final s = widget.state;
    final title = widget.isEdit ? 'Sửa chương trình' : 'Tạo chương trình';
    _syncTierControllers(s.draft.tiers);

    if (s.status == ProgramFormStatus.loading) {
      return InventoryFlowPage(
        crumb: 'Kho · Giá trị kho',
        onCrumb: widget.onCrumb,
        title: title,
        width: 720,
        body: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _FormSkeletonCard(),
            SizedBox(height: 12),
            _FormSkeletonCard(),
            SizedBox(height: 12),
            _FormSkeletonCard(),
          ],
        ),
      );
    }

    if (s.status == ProgramFormStatus.loadError) {
      return InventoryFlowPage(
        crumb: 'Kho · Giá trị kho',
        onCrumb: widget.onCrumb,
        title: title,
        width: 720,
        body: Container(
          decoration: BoxDecoration(
            color: context.vColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.vColors.borderDefault),
          ),
          child: InventoryCenterCard(
            icon: VIcons.error,
            tone: InventoryIconTone.danger,
            title: 'Không tải được chương trình',
            description: 'Kiểm tra kết nối rồi thử lại.',
            action: VButton(
              label: 'Thử lại',
              variant: VButtonVariant.secondary,
              onPressed: widget.onRetry,
            ),
          ),
        ),
      );
    }

    if (s.status == ProgramFormStatus.locked && s.editingDetail != null) {
      return _buildLocked(context, s, title);
    }

    return _buildEditing(context, s, title);
  }

  Widget _buildLocked(BuildContext context, ProgramFormState s, String title) {
    final colors = context.vColors;
    final d = s.editingDetail!;
    final r = d.row;
    return InventoryFlowPage(
      crumb: 'Kho · Giá trị kho',
      onCrumb: widget.onCrumb,
      title: title,
      width: 720,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const VBanner(
            tone: VComponentTone.info,
            title: 'Chương trình đã có phiếu nhận gắn nên không sửa được tham số.',
          ),
          if (s.endError != null) ...[
            const SizedBox(height: 12),
            VBanner(
              tone: VComponentTone.danger,
              title: s.endError!,
            ),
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
          ProgramFormSection(
            title: r.name,
            subtitle: r.supplierName,
            child: _ReadOnlyDl(
              rows: [
                ('Loại ưu đãi', programKindLong(r.kind)),
                ('Sản phẩm', d.products.map((p) => p.name).join(', ')),
                ('Tham số', programSummary(r)),
                ('Ngày bắt đầu', formatDateDdMmYyyy(r.startedOn)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16), // t7.css:1464
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.borderDefault),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Kết thúc chương trình',
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 14,
                          height: 1.55,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        'Phiếu nhận sau sẽ không áp ưu đãi này nữa. Không mở lại được.',
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 1.55,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.danger,
                    side: BorderSide(color: colors.danger),
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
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
          ),
        ],
      ),
    );
  }

  Widget _buildEditing(BuildContext context, ProgramFormState s, String title) {
    final colors = context.vColors;
    final d = s.draft;
    final errs = s.showErrors ? s.errors : const <String, String>{};
    final uom = _selectedUom(s);
    final isBx = d.kind == ProgramKind.buyXGetY;
    final suppliers = s.options?.suppliers ?? const [];
    final products = s.options?.products ?? const [];
    final prodById = {for (final p in products) p.productId: p};
    final selectedSupplier = d.supplierId == null
        ? null
        : suppliers.where((x) => x.partnerId == d.supplierId).firstOrNull;
    final overlap = s.overlapping;

    // 1. NCC & loại
    Widget s1;
    if (widget.isEdit) {
      final detail = s.editingDetail;
      s1 = _ReadOnlyDl(
        rows: [
          ('Nhà cung cấp', detail?.row.supplierName ?? ''),
          ('Loại ưu đãi', programKindLong(d.kind)),
        ],
      );
    } else {
      final supErr = errs['supplier'];
      s1 = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _Field(
            label: 'Nhà cung cấp',
            required: true,
            error: supErr,
            child: InventoryFilterDropdownButton<String>(
              label: selectedSupplier?.displayName ?? 'Chọn nhà cung cấp',
              searchHint: 'Tìm nhà cung cấp',
              selected: d.supplierId,
              matchTriggerWidth: true,
              initiallyOpen: widget.initialOpenMenu == 'supplier',
              options: [
                for (final opt in suppliers)
                  InventoryFilterOption(
                    title: opt.displayName,
                    value: opt.partnerId,
                  ),
              ],
              onSelected: widget.onSupplierChanged,
              customTrigger: (_, _, toggle) => InkWell(
                key: const Key('form_supplier_select'),
                onTap: toggle,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 44, // t7.css:94
                  padding: const EdgeInsets.only(left: 16), // t7.css:94
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: supErr != null ? colors.danger : colors.borderInput,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          selectedSupplier?.displayName ?? 'Chọn nhà cung cấp',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 14,
                            height: 22 / 14,
                            fontWeight: FontWeight.w500,
                            color: selectedSupplier != null
                                ? colors.textPrimary
                                : colors.textMuted,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 40, // t7.css:97
                        height: 40,
                        child: Center(
                          child: VIcon(
                            icon: VIcons.chevronDown,
                            size: 20, // t7.css:97
                            color: colors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (overlap != null && overlap.activeProgram != null) ...[
            const SizedBox(height: 14),
            VBanner(
              tone: VComponentTone.warning,
              title:
                  'NCC này đang có chương trình "${overlap.activeProgram!.name}".',
              description:
                  'Kết thúc chương trình đó trước khi tạo chương trình mới.',
              footer: VButton(
                label: 'Xem chương trình',
                variant: VButtonVariant.secondary,
                size: VButtonSize.small,
                onPressed: () =>
                    widget.onViewOverlapProgram(overlap.activeProgram!.id),
              ),
            ),
          ],
          const SizedBox(height: 14),
          _Field(
            label: 'Loại ưu đãi',
            required: true,
            child: Semantics(
              inMutuallyExclusiveGroup: true,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < ProgramKind.values.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8), // t7.css:1451
                      Expanded(
                        child: _KindTile(
                          kind: ProgramKind.values[i],
                          selected: d.kind == ProgramKind.values[i],
                          onTap: () =>
                              widget.onKindChanged(ProgramKind.values[i]),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    // 2. Tên & sản phẩm
    final chosenProducts = d.productIds
        .map((id) => prodById[id])
        .whereType<ProductOption>()
        .toList();
    final s2 = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Field(
          label: 'Tên chương trình',
          required: true,
          error: errs['name'],
          child: _WebTextInput(
            fieldKey: const Key('form_name_input'),
            controller: widget.nameController,
            hint: 'VD: Giảm theo bậc Amox · Minh Dũng',
            invalid: errs['name'] != null,
            onChanged: widget.onNameChanged,
          ),
        ),
        const SizedBox(height: 14),
        _Field(
          label: 'Sản phẩm',
          required: true,
          hint: isBx ? 'Một sản phẩm' : null,
          error: errs['products'],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (chosenProducts.isNotEmpty) ...[
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8), // t7.css:1456
                    border: Border.all(color: colors.borderDefault),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < chosenProducts.length; i++) ...[
                        if (i > 0)
                          Divider(
                            height: 1,
                            thickness: 1,
                            color: colors.borderDefault,
                          ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 6, 6, 6), // t7.css:1456
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      chosenProducts[i].name,
                                      style: VTypography.bodySmall.copyWith(
                                        fontSize: 13,
                                        height: 1.55,
                                        fontWeight: FontWeight.w600,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      joinMeta([chosenProducts[i].code, chosenProducts[i].baseUom]),
                                      style: VTypography.caption.copyWith(
                                        fontSize: 12,
                                        height: 1.55,
                                        fontWeight: FontWeight.w400, // t7.css:1457
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                width: 32, // t7.css:1470
                                height: 32,
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  tooltip: 'Bỏ sản phẩm',
                                  onPressed: () {
                                    final next = List<String>.from(d.productIds)
                                      ..remove(chosenProducts[i].productId);
                                    widget.onProductsChanged(next);
                                  },
                                  icon: VIcon(
                                    icon: VIcons.close,
                                    size: 18, // t7.css:1470
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
              ProgramProductDropdown(
                fieldKey: const Key('form_product_search'),
                products: products,
                selectedIds: d.productIds,
                multiple: !isBx,
                initiallyOpen: widget.initialOpenMenu == 'product' ||
                    widget.initialOpenMenu == 'product-bxgy',
                onChanged: widget.onProductsChanged,
              ),
            ],
          ),
        ),
      ],
    );

    // 3. Tham số
    Widget s3;
    if (d.kind == ProgramKind.tierDiscount) {
      s3 = _buildTierParams(context, s, errs, uom);
    } else if (isBx) {
      s3 = Row(
        children: [
          _inlineLabel(context, 'Mua'),
          const SizedBox(width: 10),
          Expanded(
            child: _WebTextInput(
              controller: widget.buyQtyController,
              hint: '0',
              invalid: errs['buyQty'] != null,
              mono: true,
              onChanged: widget.onBuyQtyChanged,
            ),
          ),
          const SizedBox(width: 10),
          _inlineLabel(context, 'tặng'),
          const SizedBox(width: 10),
          Expanded(
            child: _WebTextInput(
              controller: widget.freeQtyController,
              hint: '0',
              suffix: uom,
              invalid: errs['freeQty'] != null,
              mono: true,
              onChanged: widget.onFreeQtyChanged,
            ),
          ),
        ],
      );
    } else {
      s3 = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _inlineLabel(context, 'Mốc'),
              const SizedBox(width: 10),
              Expanded(
                child: _WebTextInput(
                  controller: widget.targetQtyController,
                  hint: '0',
                  suffix: uom,
                  invalid: errs['targetQty'] != null,
                  mono: true,
                  onChanged: widget.onTargetQtyChanged,
                ),
              ),
              const SizedBox(width: 10),
              _inlineLabel(context, 'Chiết khấu'),
              const SizedBox(width: 10),
              Expanded(
                child: _WebTextInput(
                  controller: widget.rebatePctController,
                  hint: '0',
                  suffix: '%',
                  invalid: errs['rebatePercent'] != null,
                  mono: true,
                  onChanged: widget.onRebatePctChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Số lượng vượt mốc vẫn tính vào căn cứ chiết khấu.',
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:1461
              height: 1.55,
              fontWeight: FontWeight.w400, // t7.css:1461
              color: colors.textSecondary,
            ),
          ),
        ],
      );
    }

    // 4. Thời gian và ghi chú
    final s4 = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 220, // t7.css:1462
          child: _Field(
            label: 'Ngày bắt đầu',
            required: true,
            error: errs['startedOn'],
            child: InkWell(
              onTap: widget.onPickDate,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: errs['startedOn'] != null
                        ? colors.danger
                        : colors.borderInput,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        formatDateDdMmYyyy(d.startedOn),
                        style: VTypography.monoNumeric.copyWith(
                          fontSize: 14,
                          height: 22 / 14,
                          fontWeight: FontWeight.w500,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    VIcon(
                      icon: VIcons.calendar,
                      size: 18,
                      color: colors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _Field(
            label: 'Ghi chú',
            required: false,
            child: _WebTextInput(
              controller: widget.noteController,
              hint: 'Không bắt buộc',
              onChanged: widget.onNoteChanged,
            ),
          ),
        ),
      ],
    );

    final footer = InventoryFlowFooter(
      leading: InventoryTextLink(
        label: 'Hủy',
        onTap: widget.onCancel,
      ),
      reason: s.reason ?? '',
      actions: [
        VButton(
          label: widget.isEdit ? 'Lưu thay đổi' : 'Lưu chương trình',
          isLoading: s.status == ProgramFormStatus.saving,
          onPressed: s.canSave ? widget.onSave : null,
        ),
      ],
    );

    return InventoryFlowPage(
      crumb: 'Kho · Giá trị kho',
      onCrumb: widget.onCrumb,
      title: title,
      width: 720,
      footer: footer,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (s.versionConflict) ...[
            InventoryStale(
              title: 'Dữ liệu đã thay đổi ở nơi khác.',
              description: 'Tải lại để xem bản mới nhất.',
              onAction: widget.onRetry,
            ),
            const SizedBox(height: 12),
          ],
          if (s.submitError != null && !s.versionConflict) ...[
            VBanner(tone: VComponentTone.danger, title: s.submitError!),
            const SizedBox(height: 12),
          ],
          ProgramFormSection(
            number: 1,
            title: 'Nhà cung cấp và loại ưu đãi',
            subtitle: widget.isEdit ? 'Không đổi được sau khi tạo' : null,
            child: s1,
          ),
          const SizedBox(height: 12), // t7.css:1444
          ProgramFormSection(
            number: 2,
            title: 'Tên và sản phẩm áp dụng',
            subtitle: 'Các sản phẩm phải cùng đơn vị tính',
            child: s2,
          ),
          const SizedBox(height: 12),
          ProgramFormSection(
            number: 3,
            title: 'Tham số',
            subtitle: programKindLong(d.kind),
            child: s3,
          ),
          const SizedBox(height: 12),
          ProgramFormSection(
            number: 4,
            title: 'Thời gian và ghi chú',
            child: s4,
          ),
        ],
      ),
    );
  }

  Widget _buildTierParams(
    BuildContext context,
    ProgramFormState s,
    Map<String, String> errs,
    String uom,
  ) {
    final colors = context.vColors;
    final tiers = s.draft.tiers;
    final headStyle = VTypography.caption.copyWith(
      fontSize: 12, // t7.css:1459
      height: 1.55,
      fontWeight: FontWeight.w600,
      color: colors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              SizedBox(width: 40, child: Text('Bậc', style: headStyle)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text('Mua từ', style: headStyle),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text('Giảm', style: headStyle),
                ),
              ),
              const SizedBox(width: 40),
            ],
          ),
        ),
        for (var i = 0; i < tiers.length; i++) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 40,
                  child: Text(
                    '${i + 1}',
                    style: VTypography.monoNumeric.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w400, // t7.css:1459
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _WebTextInput(
                      controller: _tierQtyCtrls[i],
                      hint: '0',
                      suffix: uom,
                      mono: true,
                      invalid: errs['tier.$i'] != null,
                      onChanged: (v) =>
                          widget.onTierChanged(i, v, tiers[i].percent),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _WebTextInput(
                      controller: _tierPctCtrls[i],
                      hint: '0',
                      suffix: '%',
                      mono: true,
                      invalid: errs['tier.$i'] != null,
                      onChanged: (v) =>
                          widget.onTierChanged(i, tiers[i].minQty, v),
                    ),
                  ),
                ),
                SizedBox(
                  width: 40,
                  child: tiers.length > 1
                      ? IconButton(
                          padding: EdgeInsets.zero,
                          tooltip: 'Xoá bậc',
                          onPressed: () => widget.onRemoveTier(i),
                          icon: VIcon(
                            icon: VIcons.close,
                            size: 18,
                            color: colors.textSecondary,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          if (errs['tier.$i'] != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(40, 0, 0, 8),
              child: Text(
                errs['tier.$i']!,
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13,
                  height: 20 / 13,
                  fontWeight: FontWeight.w500,
                  color: colors.danger,
                ),
              ),
            ),
        ],
        if (tiers.length < 5)
          Align(
            alignment: Alignment.centerLeft,
            child: VButton(
              label: 'Thêm bậc',
              variant: VButtonVariant.tertiary,
              leading: VIcons.add,
              onPressed: widget.onAddTier,
            ),
          ),
      ],
    );
  }

  Widget _inlineLabel(BuildContext context, String text) => Text(
        text,
        style: VTypography.bodySmall.copyWith(
          fontSize: 13, // t7.css:1461
          height: 1.55,
          fontWeight: FontWeight.w400, // t7.css:1461
          color: context.vColors.textSecondary,
        ),
      );
}

class _KindTile extends StatelessWidget {
  const _KindTile({
    required this.kind,
    required this.selected,
    required this.onTap,
  });

  final ProgramKind kind;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(12), // t7.css:1453
          decoration: BoxDecoration(
            color: selected ? colors.surfaceBrand : colors.surface,
            borderRadius: BorderRadius.circular(10), // t7.css:1453
            border: Border.all(
              color: selected ? colors.primary : colors.borderStrong,
              width: selected ? 2 : 1, // t7.css:1454
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              InventoryIconBox(
                icon: programKindIconWeb(kind),
                size: 32, // t7.css:1453
                iconSize: 20,
              ),
              const SizedBox(height: 8), // t7.css:1453 margin-bottom 6 + gap 2
              Text(
                programKindShort(kind),
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13, // t7.css:1453
                  height: 1.55,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Ví dụ: ${programKindExampleWeb(kind)}',
                style: VTypography.caption.copyWith(
                  fontSize: 12, // t7.css:1453
                  height: 1.55,
                  fontWeight: FontWeight.w400, // t7.css:1453
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.required,
    this.hint,
    this.error,
    required this.child,
  });

  final String label;
  final bool required;
  final String? hint;
  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            children: [
              if (required)
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: colors.danger),
                ),
            ],
          ),
          style: VTypography.bodyDefault.copyWith(
            fontSize: 14, // t7.css:78
            height: 20 / 14,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 14), // t7.css:78 (.t7-label margin-bottom 8) + t7.css:1448 (.t7pf-f gap 6)
        child,
        if (hint != null && hint!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            hint!,
            style: VTypography.caption.copyWith(
              fontSize: 12,
              height: 1.55,
              fontWeight: FontWeight.w400, // t7.css:1448
              color: colors.textSecondary,
            ),
          ),
        ],
        if (error != null && error!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            error!,
            style: VTypography.bodySmall.copyWith(
              fontSize: 13, // t7.css:81
              height: 20 / 13,
              fontWeight: FontWeight.w500,
              color: colors.danger,
            ),
          ),
        ],
      ],
    );
  }
}

class _WebTextInput extends StatelessWidget {
  const _WebTextInput({
    this.fieldKey,
    required this.controller,
    required this.hint,
    this.suffix,
    this.invalid = false,
    this.mono = false,
    required this.onChanged,
  });

  final Key? fieldKey;
  final TextEditingController controller;
  final String hint;
  final String? suffix;
  final bool invalid;
  final bool mono;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final style = (mono ? VTypography.monoNumeric : VTypography.bodyDefault)
        .copyWith(
      fontSize: 14,
      height: 22 / 14,
      fontWeight: FontWeight.w500,
      color: invalid ? colors.danger : colors.textPrimary,
    );
    return Container(
      height: 44, // t7.css:82
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: invalid ? colors.danger : colors.borderInput,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: fieldKey,
              controller: controller,
              onChanged: onChanged,
              style: style,
              decoration: InputDecoration(
                isCollapsed: true,
                filled: false,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: hint,
                hintStyle: style.copyWith(color: colors.textMuted),
              ),
            ),
          ),
          if (suffix != null && suffix!.isNotEmpty) ...[
            const SizedBox(width: 4),
            Text(
              suffix!,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w400, // t7.css:82
                color: colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReadOnlyDl extends StatelessWidget {
  const _ReadOnlyDl({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rows.length; i++)
          CustomPaint(
            painter: i < rows.length - 1
                ? _DashedBottomPainter(colors.borderDefault)
                : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9), // t7.css:1430
              child: Row(
                children: [
                  Text(
                    rows[i].$1,
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 1.55,
                      fontWeight: FontWeight.w400, // t7.css:1430
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      rows[i].$2,
                      textAlign: TextAlign.right, // t7.css:1463
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 1.55,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _DashedBottomPainter extends CustomPainter {
  const _DashedBottomPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    var x = 0.0;
    final y = size.height - 0.5;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + 4).clamp(0.0, size.width), y),
        paint,
      );
      x += 7;
    }
  }

  @override
  bool shouldRepaint(_DashedBottomPainter old) => old.color != color;
}

class _FormSkeletonCard extends StatelessWidget {
  const _FormSkeletonCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    Widget bar(double height, double radius, {double? widthFactor}) {
      final box = Container(
        height: height,
        decoration: BoxDecoration(
          color: colors.borderDefault,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
      return widthFactor != null
          ? Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(widthFactor: widthFactor, child: box),
            )
          : box;
    }

    return Container(
      padding: const EdgeInsets.all(20), // t7.css:1465
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          bar(18, 4, widthFactor: 0.4),
          const SizedBox(height: 12),
          bar(40, 8),
          const SizedBox(height: 12),
          bar(40, 8),
        ],
      ),
    );
  }
}
