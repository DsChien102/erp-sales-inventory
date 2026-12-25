import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_cubit.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_state.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_view.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_line_rules.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/supplier_program/receipt_hint_rules.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/dot_money_input_formatter.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_mobile_blocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../patterns/inventory_meta_text.dart';
import '../patterns/lot_date_input_formatter.dart';

/// Bước 2a chi tiết dòng hàng trên iPhone < 1024 (Q14 — `mReceiptEditor`, `receipt-mobile.js:79-105`).
class ReceiptLineEditorNarrow extends StatefulWidget {
  const ReceiptLineEditorNarrow({
    super.key,
    required this.state,
    required this.line,
    required this.onDone,
  });

  final ReceiptDraftState state;
  final ReceiptLineDraft line;
  final VoidCallback onDone;

  @override
  State<ReceiptLineEditorNarrow> createState() =>
      _ReceiptLineEditorNarrowState();
}

class _ReceiptLineEditorNarrowState extends State<ReceiptLineEditorNarrow> {
  final Map<String, TextEditingController> _controllers = {};
  final Set<String> _showMfgForLot = {};

  @override
  void didUpdateWidget(ReceiptLineEditorNarrow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAutoFilled(widget.line);
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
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

  int _parseInt(String s) {
    final digits = s.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 0;
    return int.tryParse(digits) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final cubit = context.read<ReceiptDraftCubit>();
    final line = widget.line;
    final p = line.product;
    final knownLots = widget.state.options?.lots ?? const [];
    final reason = lineInvalidReason(line, knownLots: knownLots);
    final freeError = freeQtyExceeds(line)
        ? 'Hàng tặng phải nhỏ hơn số lượng nhận'
        : null;
    final hasAmount = line.unitPriceVnd > 0 && line.totalQuantity > 0;
    final purchaseStr = hasAmount
        ? '${MoneyFormatter.formatMinorPlain(draftPurchase(line))} đ'
        : '—';

    return ReceiptFlowScaffold(
      title: p.name,
      subtitle: joinMeta([p.code, line.unit.name]),
      leading: IconButton(
        tooltip: 'Quay lại',
        onPressed: widget.onDone,
        icon: VIcon(
          icon: VIcons.arrowBack,
          size: 20,
          color: colors.textPrimary,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), // t7.css:1777
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          // Nút so sánh NCC (.t7rf-cmp)
          InkWell(
            onTap: () => context.push('/warehouse/stock/${p.id}/suppliers'),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              constraints: const BoxConstraints(minHeight: 44), // t7.css:1822
              padding: const EdgeInsets.fromLTRB(12, 0, 8, 0), // t7.css:1822
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.borderDefault),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  VIcon(
                    icon: VIcons.store,
                    size: 18, // t7.css:1823
                    color: colors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'So sánh giá nhà cung cấp',
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600, // t7.css:1824
                        color: colors.textPrimary,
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
          if (p.isLotTracked) ...[
            ReceiptSectionHeader(
              title: 'Lô thực nhận',
              trailing: '${line.lots.length} lô',
            ),
            for (var i = 0; i < line.lots.length; i++) ...[
              if (i > 0) const SizedBox(height: 8), // t7.css:1825
              _buildLotCard(colors, cubit, line, line.lots[i], i),
            ],
            const SizedBox(height: 8),
            InkWell(
              onTap: () => cubit.addLot(line.key),
              borderRadius: BorderRadius.circular(12),
              child: CustomPaint(
                painter: _DashedAddPainter(color: colors.borderStrong),
                child: Container(
                  height: 44, // t7.css:1831
                  alignment: Alignment.center,
                  child: Text(
                    '+ Thêm lô khác',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600, // t7.css:1831
                      color: colors.textBrand,
                    ),
                  ),
                ),
              ),
            ),
          ] else ...[
            const ReceiptSectionHeader(title: 'Số lượng'),
            ReceiptFlowField(
              label: 'Số lượng nhận',
              required: true,
              isNumber: true,
              suffix: line.unit.name,
              controller: _ctrl(
                '${line.key}_untracked_qty',
                line.lots.isNotEmpty && line.lots.first.quantity > 0
                    ? formatQuantity(line.lots.first.quantity.toDouble())
                    : '',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: const [DotMoneyInputFormatter()],
              onChanged: (v) {
                if (line.lots.isEmpty) return;
                cubit.updateLot(
                  line.key,
                  line.lots.first.key,
                  (e) => e.copyWith(quantity: _parseInt(v)),
                );
              },
            ),
          ],
          const ReceiptSectionHeader(title: 'Giá & ưu đãi'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ReceiptFlowField(
                  label: 'Giá mua / ${line.unit.name}',
                  required: true,
                  isNumber: true,
                  suffix: 'đ',
                  description: 'Theo hoá đơn, đã gồm VAT.',
                  controller: _ctrl(
                    '${line.key}_price',
                    line.unitPriceVnd > 0
                        ? MoneyFormatter.formatMinorPlain(line.unitPriceVnd)
                        : '',
                  ),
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
              const SizedBox(width: 10), // t7.css:1819
              Expanded(
                child: ReceiptFlowField(
                  label: 'Trong đó hàng tặng',
                  isNumber: true,
                  suffix: line.unit.name,
                  description: 'Không tính tiền. Không có thì bỏ trống.',
                  errorText: freeError,
                  controller: _ctrl(
                    '${line.key}_free',
                    _freeText(line),
                  ),
                  hintText: '0',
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
            ],
          ),
          if (line.hint?.kind == ProgramKind.tierDiscount) ...[
            const SizedBox(height: 12), // t7.css:1820
            ReceiptFlowField(
              label: '% giảm theo bậc',
              isNumber: true,
              suffix: '%',
              controller: _ctrl(
                '${line.key}_tier',
                _tierText(line),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (v) {
                final trimmed = v.trim();
                final parsed = double.tryParse(trimmed.replaceAll(',', '.'));
                cubit.updateLine(
                  line.key,
                  (l) => trimmed.isEmpty
                      ? l.copyWith(clearTierPercent: true, tierEdited: true)
                      : l.copyWith(tierPercent: parsed, tierEdited: true),
                );
              },
            ),
          ],
          if (widget.state.hintsLoading) ...[
            const SizedBox(height: 12), // t7.css:1832
            const VSkeleton(height: 56, borderRadius: 10),
          ] else if (line.hint != null &&
              widget.state.draft.supplier?.isSystem == false) ...[
            const SizedBox(height: 12),
            _buildHintBanner(colors, line),
          ],
          // .t7rf-sum
          const SizedBox(height: 16), // t7.css:1836
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ), // t7.css:1836
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border.all(color: colors.borderDefault),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tổng nhận',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        color: colors.textSecondary,
                      ),
                    ),
                    Text(
                      '${formatQuantity(line.totalQuantity.toDouble())} ${line.unit.name}',
                      style: VTypography.bodyDefault.copyWith(
                        fontFamily: VTypography.monoFontFamily,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6), // t7.css:1836
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Thành tiền',
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          purchaseStr,
                          style: VTypography.headingH3.copyWith(
                            fontFamily: VTypography.monoFontFamily,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            fontSize: 18, // t7.css:1839
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // .t7rf-del
          const SizedBox(height: 16), // t7.css:1840
          Center(
            child: InkWell(
              onTap: () {
                widget.onDone();
                cubit.removeLine(line.key);
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44), // t7.css:1840
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                child: Text(
                  'Xoá khỏi lần nhận',
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600, // t7.css:1840
                    color: colors.danger,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      ),
      bottom: ReceiptBottomBar(
        children: [
          ReceiptWhy(reason),
          VButton(
            label: 'Xong',
            variant: VButtonVariant.primary,
            fullWidth: true,
            onPressed: reason == null ? widget.onDone : null,
          ),
        ],
      ),
    );
  }

  Widget _buildLotCard(
    VColorScheme colors,
    ReceiptDraftCubit cubit,
    ReceiptLineDraft line,
    ReceiptLotEntry lot,
    int index,
  ) {
    final showMfg =
        _showMfgForLot.contains(lot.key) || lot.manufactureText.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(12), // t7.css:1825
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Lô ${index + 1}',
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700, // t7.css:1826
                  color: colors.textPrimary,
                ),
              ),
              if (line.lots.length > 1)
                SizedBox(
                  width: 32, // t7.css:1828
                  height: 32,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    tooltip: 'Xoá lô',
                    onPressed: () => cubit.removeLot(line.key, lot.key),
                    icon: VIcon(
                      icon: VIcons.delete,
                      size: 18, // t7.css:1829
                      color: colors.danger,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10), // t7.css:1825
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ReceiptFlowField(
                  label: 'Mã lô',
                  required: true,
                  hintText: 'Mã trên bao bì',
                  controller: _ctrl('${line.key}_${lot.key}_code', lot.code),
                  onChanged: (v) => cubit.updateLot(
                    line.key,
                    lot.key,
                    (e) => e.copyWith(code: v),
                  ),
                ),
              ),
              const SizedBox(width: 10), // t7.css:1819
              Expanded(
                child: ReceiptFlowField(
                  label: 'Hạn dùng',
                  required: line.product.expiryRequired,
                  hintText: 'dd/mm/yyyy',
                  keyboardType: TextInputType.number,
                  inputFormatters: const [LotDateInputFormatter()],
                  controller: _ctrl(
                    '${line.key}_${lot.key}_exp',
                    lot.expiryText,
                  ),
                  onChanged: (v) => cubit.updateLot(
                    line.key,
                    lot.key,
                    (e) => e.copyWith(expiryText: v),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (showMfg) ...[
            ReceiptFlowField(
              label: 'Ngày sản xuất',
              hintText: 'dd/mm/yyyy',
              keyboardType: TextInputType.number,
              inputFormatters: const [LotDateInputFormatter()],
              controller: _ctrl(
                '${line.key}_${lot.key}_mfg',
                lot.manufactureText,
              ),
              onChanged: (v) => cubit.updateLot(
                line.key,
                lot.key,
                (e) => e.copyWith(manufactureText: v),
              ),
            ),
            const SizedBox(height: 10),
          ] else ...[
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: () => setState(() => _showMfgForLot.add(lot.key)),
                child: Container(
                  height: 32, // t7.css:1830
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '+ Ngày sản xuất',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.textBrand,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          ReceiptFlowField(
            label: 'Số lượng nhận',
            required: true,
            isNumber: true,
            suffix: line.unit.name,
            controller: _ctrl(
              '${line.key}_${lot.key}_qty',
              lot.quantity > 0 ? formatQuantity(lot.quantity.toDouble()) : '',
            ),
            keyboardType: TextInputType.number,
            inputFormatters: const [DotMoneyInputFormatter()],
            onChanged: (v) => cubit.updateLot(
              line.key,
              lot.key,
              (e) => e.copyWith(quantity: _parseInt(v)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHintBanner(VColorScheme colors, ReceiptLineDraft line) {
    final hint = line.hint!;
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // t7.css:1832
      decoration: BoxDecoration(
        color: colors.infoBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VIcon(icon: VIcons.info, size: 16, color: colors.info),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hint.programName,
                  style: VTypography.caption.copyWith(
                    fontSize: 12,
                    height: 16 / 12, // t7.css:1834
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
                      height: 16 / 12, // t7.css:1834
                      color: colors.info,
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
}

class _DashedAddPainter extends CustomPainter {
  const _DashedAddPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(12),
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
  bool shouldRepaint(_DashedAddPainter oldDelegate) =>
      oldDelegate.color != color;
}
