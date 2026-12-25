import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_cubit.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_state.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_line_rules.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/supplier_program/receipt_hint_rules.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_cost_table.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/dot_money_input_formatter.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_inline_field.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_meta_text.dart';
import 'package:erp/features/inventory/presentation/patterns/lot_date_input_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Bóng e2 cho ngăn sửa web (`tokens.css` --c45-v2-elevation-e2).
const List<BoxShadow> _kDrawerShadowE2 = [
  BoxShadow(
    color: Color(0x0D000000),
    blurRadius: 8,
    offset: Offset(0, 2),
  ),
];

/// Ngăn sửa dòng 360 bên phải bước 2 web (Q9 — `drawer()` + `idle`, `receipt-lines-web.js:40-57`).
class ReceiptLineDrawer extends StatefulWidget {
  const ReceiptLineDrawer({super.key, required this.state});

  final ReceiptDraftState state;

  @override
  State<ReceiptLineDrawer> createState() => _ReceiptLineDrawerState();
}

class _ReceiptLineDrawerState extends State<ReceiptLineDrawer> {
  final Map<String, TextEditingController> _controllers = {};

  /// Ô người dùng đã gõ rồi rời đi; chỉ các ô này mới báo đỏ khi sai.
  final Set<String> _checked = {};

  @override
  void didUpdateWidget(ReceiptLineDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.selectedLineKey != widget.state.selectedLineKey) {
      _disposeControllers();
      _checked.clear();
    } else if (widget.state.editingLine case final line?) {
      _syncAutoFilled(line);
    }
  }

  void _disposeControllers() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _controllers.clear();
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  TextEditingController _ctrl(String id, String initial) {
    return _controllers.putIfAbsent(
      id,
      () => TextEditingController(text: initial),
    );
  }

  String _freeText(ReceiptLineDraft line) =>
      line.freeQty > 0 ? formatQuantity(line.freeQty.toDouble()) : '';

  String _tierText(ReceiptLineDraft line) =>
      line.tierPercent != null ? formatQuantity(line.tierPercent!) : '';

  /// Ưu đãi NCC tự điền hàng tặng / % giảm: đưa số mới vào ô đang mở,
  /// trừ khi người dùng đã tự sửa ô đó.
  void _syncAutoFilled(ReceiptLineDraft line) {
    if (!line.freeEdited) _setText('${line.key}_free', _freeText(line));
    if (!line.tierEdited) _setText('${line.key}_tier', _tierText(line));
  }

  void _setText(String id, String text) {
    final c = _controllers[id];
    if (c != null && c.text != text) c.text = text;
  }

  void _check(String id) => setState(() => _checked.add(id));

  /// Các ô đang sai được phép báo đỏ: mọi ô nếu dòng từng bị bỏ dở, không thì chỉ ô đã gõ.
  Set<String> _flaggedFields(ReceiptLineDraft line, ReceiptLineIssues issues) {
    final k = line.key;
    final bad = <String>{
      if (issues.priceBad) '${k}_price',
      if (issues.free != null) '${k}_free',
      if (issues.tier != null) '${k}_tier',
      if (line.product.isLotTracked)
        for (final (i, lot) in issues.lots.indexed) ...{
          if (lot.code != null) '${k}_${line.lots[i].key}_code',
          if (lot.expiry != null) '${k}_${line.lots[i].key}_exp',
          if (lot.qtyBad) '${k}_${line.lots[i].key}_qty',
        }
      else if (issues.lots.any((l) => l.qtyBad))
        '${k}_untracked_qty',
    };
    return widget.state.abandonedLineKeys.contains(k)
        ? bad
        : bad.intersection(_checked);
  }

  @override
  Widget build(BuildContext context) {
    final line = widget.state.editingLine;
    if (line == null) {
      return const _IdleDrawer();
    }

    final colors = context.vColors;
    final cubit = context.read<ReceiptDraftCubit>();
    final knownLots = widget.state.options?.lots ?? const [];
    final reason = lineInvalidReason(line, knownLots: knownLots);
    final issues = lineFieldIssues(line, knownLots: knownLots);
    final flagged = _flaggedFields(line, issues);
    // Đã có câu báo lỗi ngay dưới ô thì chân ngăn không nhắc lại
    // (ô số lượng, đơn giá chỉ viền đỏ, không có câu).
    final hasFieldMessage = flagged.any(
      (id) => !id.endsWith('_qty') && !id.endsWith('_price'),
    );
    final otherUsedUnits = widget.state.draft.lines
        .where((l) => l.key != line.key && l.product.id == line.product.id)
        .map((l) => l.unit.id)
        .toSet();

    final p = line.product;
    final metaParts = <String>[
      p.code,
      line.unit.name,
      if (p.isLotTracked)
        p.expiryRequired ? 'theo lô, bắt buộc hạn dùng' : 'theo lô',
    ];

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(12), // t7.css:1252
        boxShadow: _kDrawerShadowE2,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 12), // t7.css:1253
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.borderDefault)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 14,
                          height: 20 / 14, // t7.css:1254
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text.rich(
                        TextSpan(
                          style: VTypography.caption.copyWith(
                            fontSize: 12,
                            height: 18 / 12, // t7.css:1254
                            color: colors.textSecondary,
                          ),
                          children: [
                            TextSpan(text: '${joinMeta(metaParts)} · '),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.baseline,
                              baseline: TextBaseline.alphabetic,
                              child: InkWell(
                                onTap: () => context.push(
                                  '/warehouse/stock/${p.id}/suppliers',
                                ),
                                mouseCursor: SystemMouseCursors.click,
                                child: Text(
                                  'So sánh NCC',
                                  style: VTypography.bodySmall.copyWith(
                                    fontSize: 13,
                                    height: 18 / 13, // t7.css:544
                                    fontWeight: FontWeight.w600,
                                    color: colors.textBrand,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Đóng',
                  onPressed: () => cubit.selectLine(null),
                  icon: VIcon(
                    icon: VIcons.close,
                    size: 18,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Body
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ), // t7.css:1255
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (p.units.length > 1) ...[
                    ReceiptFieldBlock(
                      label: 'Đơn vị nhập',
                      child: Row(
                        children: [
                          for (var i = 0; i < p.units.length; i++) ...[
                            if (i > 0) const SizedBox(width: 8), // t7.css:1279
                            Expanded(
                              child: _UnitChip(
                                unit: p.units[i],
                                baseUom: p.baseUom,
                                selected: p.units[i].id == line.unit.id,
                                disabled: otherUsedUnits.contains(p.units[i].id),
                                onTap: () {
                                  cubit.changeUnit(line.key, p.units[i].id);
                                  _controllers.remove('${line.key}_price');
                                  _controllers.remove('${line.key}_free');
                                  _checked
                                    ..remove('${line.key}_price')
                                    ..remove('${line.key}_free');
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12), // t7.css:1255
                  ],
                  if (p.isLotTracked) ...[
                    for (var i = 0; i < line.lots.length; i++) ...[
                      _buildLotBlock(
                        context,
                        colors,
                        cubit,
                        line,
                        line.lots[i],
                        i,
                        i < issues.lots.length
                            ? issues.lots[i]
                            : const ReceiptLotIssues(),
                        flagged,
                      ),
                      const SizedBox(height: 12),
                    ],
                    InkWell(
                      onTap: () => cubit.addLot(line.key),
                      mouseCursor: SystemMouseCursors.click,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            VIcon(
                              icon: VIcons.add,
                              size: 16,
                              color: colors.textBrand,
                            ),
                            const SizedBox(width: 4), // t7.css:1269
                            Text(
                              'Thêm lô khác',
                              style: VTypography.bodySmall.copyWith(
                                fontSize: 13,
                                height: 18 / 13, // t7.css:1269
                                fontWeight: FontWeight.w600,
                                color: colors.textBrand,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ] else ...[
                    ReceiptFieldBlock(
                      label: 'SL nhận',
                      required: true,
                      child: ReceiptInlineField(
                        fieldKey: Key('drawer_untracked_qty_${line.key}'),
                        controller: _ctrl(
                          '${line.key}_untracked_qty',
                          line.lots.isNotEmpty && line.lots.first.quantity > 0
                              ? formatQuantity(
                                  line.lots.first.quantity.toDouble(),
                                )
                              : '',
                        ),
                        suffix: line.unit.name,
                        isBad: flagged.contains('${line.key}_untracked_qty'),
                        onEditDone: () => _check('${line.key}_untracked_qty'),
                        keyboardType: TextInputType.number,
                        inputFormatters: const [DotMoneyInputFormatter()],
                        onChanged: (v) {
                          if (line.lots.isEmpty) return;
                          final parsed = _parseInt(v);
                          cubit.updateLot(
                            line.key,
                            line.lots.first.key,
                            (lot) => lot.copyWith(quantity: parsed),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  // Giá & SL tặng
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ReceiptFieldBlock(
                          label: 'Đơn giá / ${line.unit.name}',
                          required: true,
                          description: 'Theo hoá đơn, gồm VAT.',
                          child: ReceiptInlineField(
                            fieldKey: Key('drawer_price_${line.key}'),
                            controller: _ctrl(
                              '${line.key}_price',
                              line.unitPriceVnd > 0
                                  ? MoneyFormatter.formatMinorPlain(
                                      line.unitPriceVnd,
                                    )
                                  : '',
                            ),
                            suffix: 'đ',
                            isBad: flagged.contains('${line.key}_price'),
                            onEditDone: () => _check('${line.key}_price'),
                            keyboardType: TextInputType.number,
                            inputFormatters: const [DotMoneyInputFormatter()],
                            onChanged: (v) {
                              cubit.updateLine(
                                line.key,
                                (l) => l.copyWith(unitPriceVnd: _parseInt(v)),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 12), // t7.css:1256
                      Expanded(
                        child: ReceiptFieldBlock(
                          label: 'Trong đó hàng tặng',
                          errorText: flagged.contains('${line.key}_free')
                              ? issues.free
                              : null,
                          description: 'Không tính tiền. Không có thì bỏ trống.',
                          child: ReceiptInlineField(
                            fieldKey: Key('drawer_free_${line.key}'),
                            controller: _ctrl(
                              '${line.key}_free',
                              _freeText(line),
                            ),
                            hintText: '0',
                            suffix: line.unit.name,
                            isBad: flagged.contains('${line.key}_free'),
                            onEditDone: () => _check('${line.key}_free'),
                            keyboardType: TextInputType.number,
                            inputFormatters: const [DotMoneyInputFormatter()],
                            onChanged: (v) {
                              cubit.updateLine(
                                line.key,
                                (l) => l.copyWith(
                                  freeQty: _parseInt(v),
                                  freeEdited: true,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (line.hint?.kind == ProgramKind.tierDiscount) ...[
                    const SizedBox(height: 12),
                    ReceiptFieldBlock(
                      label: '% giảm theo bậc',
                      errorText: flagged.contains('${line.key}_tier')
                          ? issues.tier
                          : null,
                      child: ReceiptInlineField(
                        fieldKey: Key('drawer_tier_${line.key}'),
                        controller: _ctrl(
                          '${line.key}_tier',
                          _tierText(line),
                        ),
                        suffix: '%',
                        isBad: flagged.contains('${line.key}_tier'),
                        onEditDone: () => _check('${line.key}_tier'),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (v) {
                          final trimmed = v.trim();
                          final parsed = double.tryParse(trimmed.replaceAll(',', '.'));
                          cubit.updateLine(
                            line.key,
                            (l) => trimmed.isEmpty
                                ? l.copyWith(
                                    clearTierPercent: true,
                                    tierEdited: true,
                                  )
                                : l.copyWith(
                                    tierPercent: parsed,
                                    tierEdited: true,
                                  ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  ReceiptFieldBlock(
                    label: 'Ưu đãi nhà cung cấp',
                    child: _buildOfferSection(colors, line),
                  ),
                ],
              ),
            ),
          ),
          // Footer
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ), // t7.css:1257
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: colors.borderDefault)),
            ),
            child: Row(
              children: [
                InkWell(
                  onTap: () {
                    cubit.removeLine(line.key);
                    cubit.selectLine(null);
                  },
                  mouseCursor: SystemMouseCursors.click,
                  child: Text(
                    'Xoá dòng',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 18 / 13, // t7.css:1226
                      fontWeight: FontWeight.w600,
                      color: colors.danger,
                    ),
                  ),
                ),
                if (reason != null && !hasFieldMessage)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        reason,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                        textAlign: TextAlign.right,
                        style: VTypography.caption.copyWith(
                          fontSize: 12,
                          height: 16 / 12, // t7.css:1275
                          color: flagged.isEmpty
                              ? colors.textSecondary
                              : colors.danger,
                        ),
                      ),
                    ),
                  )
                else
                  const Spacer(),
                VButton(
                  label: 'Lưu dòng',
                  variant: VButtonVariant.primary,
                  onPressed: reason == null ? cubit.saveLineAndNext : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLotBlock(
    BuildContext context,
    VColorScheme colors,
    ReceiptDraftCubit cubit,
    ReceiptLineDraft line,
    ReceiptLotEntry lot,
    int index,
    ReceiptLotIssues lotIssues,
    Set<String> flagged,
  ) {
    final id = '${line.key}_${lot.key}';
    return CustomPaint(
      painter: ReceiptDashedDividerPainter(color: colors.borderDefault),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12), // t7.css:1267
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (line.lots.length > 1) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Lô ${index + 1}',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 18 / 13, // t7.css:1268
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  InkWell(
                    onTap: () => cubit.removeLot(line.key, lot.key),
                    mouseCursor: SystemMouseCursors.click,
                    child: Text(
                      'Xoá lô',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 18 / 13, // t7.css:1226
                        fontWeight: FontWeight.w600,
                        color: colors.danger,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10), // t7.css:1267
            ],
            ReceiptFieldBlock(
              label: 'Mã lô',
              required: true,
              errorText: flagged.contains('${id}_code') ? lotIssues.code : null,
              child: ReceiptInlineField(
                fieldKey: Key('drawer_lot_code_${lot.key}'),
                controller: _ctrl('${id}_code', lot.code),
                hintText: 'Mã trên bao bì',
                isBad: flagged.contains('${id}_code'),
                onEditDone: () => _check('${id}_code'),
                onChanged: (v) => cubit.updateLot(
                  line.key,
                  lot.key,
                  (e) => e.copyWith(code: v),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ReceiptFieldBlock(
                    label: 'Hạn dùng',
                    required: line.product.expiryRequired,
                    errorText:
                        flagged.contains('${id}_exp') ? lotIssues.expiry : null,
                    child: ReceiptInlineField(
                      fieldKey: Key('drawer_lot_expiry_${lot.key}'),
                      controller: _ctrl(
                        '${id}_exp',
                        lot.expiryText,
                      ),
                      hintText: 'dd/mm/yyyy',
                      keyboardType: TextInputType.number,
                      inputFormatters: const [LotDateInputFormatter()],
                      isBad: flagged.contains('${id}_exp'),
                      onEditDone: () => _check('${id}_exp'),
                      onChanged: (v) => cubit.updateLot(
                        line.key,
                        lot.key,
                        (e) => e.copyWith(expiryText: v),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12), // t7.css:1256
                Expanded(
                  child: ReceiptFieldBlock(
                    label: 'SL nhận',
                    required: true,
                    child: ReceiptInlineField(
                      fieldKey: Key('drawer_lot_qty_${lot.key}'),
                      controller: _ctrl(
                        '${id}_qty',
                        lot.quantity > 0
                            ? formatQuantity(lot.quantity.toDouble())
                            : '',
                      ),
                      suffix: line.unit.name,
                      isBad: flagged.contains('${id}_qty'),
                      onEditDone: () => _check('${id}_qty'),
                      keyboardType: TextInputType.number,
                      inputFormatters: const [DotMoneyInputFormatter()],
                      onChanged: (v) => cubit.updateLot(
                        line.key,
                        lot.key,
                        (e) => e.copyWith(quantity: _parseInt(v)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfferSection(VColorScheme colors, ReceiptLineDraft line) {
    if (widget.state.hintsLoading) {
      return const VSkeleton(height: 56, borderRadius: 10);
    }
    final supplier = widget.state.draft.supplier;
    final hint = line.hint;
    if (supplier == null || supplier.isSystem || hint == null) {
      return Text(
        'Nhà cung cấp chưa có ưu đãi cho sản phẩm này.',
        style: VTypography.bodySmall.copyWith(
          fontSize: 13,
          height: 18 / 13, // t7.css:1274
          color: colors.textSecondary,
        ),
      );
    }

    final lines = <String>[
      ...hintLines(
        hint,
        line.unit.name,
        paidQty: line.paidQuantity,
        entitledFree: entitledFreeBase(line),
      ),
      ?missingFreeHint(line),
      if (hint.kind == ProgramKind.volumeRebate)
        ...rebateEstimateLines(
          hint,
          line.rebatePercent,
          line.product.baseUom,
          paidQty: line.paidQuantity * line.unit.rate,
          unitPrice: line.unit.rate > 0
              ? line.unitPriceVnd / line.unit.rate
              : line.unitPriceVnd,
        ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // t7.css:1272
      decoration: BoxDecoration(
        color: colors.infoBg, // t7.css:1272
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2), // t7.css:1272
            child: VIcon(
              icon: VIcons.info,
              size: 16,
              color: colors.info,
            ),
          ),
          const SizedBox(width: 8), // t7.css:1272
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hint.programName,
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 18 / 13, // t7.css:1273
                    fontWeight: FontWeight.w700,
                    color: colors.info,
                  ),
                ),
                for (final t in lines) ...[
                  const SizedBox(height: 2),
                  Text(
                    t,
                    style: VTypography.caption.copyWith(
                      fontSize: 12,
                      height: 18 / 12, // t7.css:1273
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _parseInt(String s) {
    final digits = s.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 0;
    return int.tryParse(digits) ?? 0;
  }
}

class _UnitChip extends StatelessWidget {
  const _UnitChip({
    required this.unit,
    required this.baseUom,
    required this.selected,
    required this.disabled,
    required this.onTap,
  });

  final ReceiptUnitOption unit;
  final String baseUom;
  final bool selected;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final sub = unit.isBase
        ? 'đơn vị cơ sở'
        : '= ${formatQuantity(unit.rate)} $baseUom';

    return Opacity(
      opacity: disabled ? 0.45 : 1,
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(8), // t7.css:1279
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ), // t7.css:1279
          decoration: BoxDecoration(
            color: selected ? colors.surfaceBrand : colors.surface,
            border: Border.all(
              color: selected ? colors.primary : colors.borderDefault,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                unit.name,
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13,
                  height: 18 / 13,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              Text(
                sub,
                style: VTypography.caption.copyWith(
                  fontSize: 12,
                  height: 16 / 12, // t7.css:1279
                  fontWeight: FontWeight.w400,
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

class _IdleDrawer extends StatelessWidget {
  const _IdleDrawer();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return CustomPaint(
      painter: _DashedBorderPainter(
        color: colors.borderDefault,
        radius: 12, // t7.css:1277
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 40,
        ), // t7.css:1277
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            VIcon(
              icon: VIcons.inventory,
              size: 28, // t7.css:1278
              color: colors.textMuted,
            ),
            const SizedBox(height: 6), // t7.css:1277
            Text(
              'Bấm một dòng để sửa',
              textAlign: TextAlign.center,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                height: 20 / 14, // t7.css:1278
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Hoặc tìm sản phẩm ở cuối phiếu để thêm dòng mới.',
              textAlign: TextAlign.center,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                height: 18 / 13,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final next = (dist + 5).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(dist, next), paint);
        dist = next + 4;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
