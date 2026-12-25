import 'dart:math' as math;

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_state.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_view.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_line_rules.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_view.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_cost_table.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_product_dropdown.dart';
import 'package:flutter/material.dart';

/// Tờ phiếu sửa được ở bước 2 web (Q8 — `.t7ln4-paper`, `receipt-lines-web.js:18-37`).
class ReceiptDraftPaper extends StatelessWidget {
  const ReceiptDraftPaper({
    super.key,
    required this.state,
    required this.addSearchFocus,
    required this.onSelectLine,
    required this.onPickProduct,
  });

  final ReceiptDraftState state;
  final FocusNode addSearchFocus;
  final ValueChanged<String> onSelectLine;
  final ValueChanged<ReceiptProductOption> onPickProduct;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final draft = state.draft;
    final options = state.options;
    final knownLots = options?.lots ?? const [];
    final doc = draft.docNo.trim();

    final thStyle = VTypography.caption.copyWith(
      fontSize: 12,
      height: 18 / 12, // t7.css:1240
      fontWeight: FontWeight.w700,
      color: colors.textSecondary,
    );
    final label13 = VTypography.bodySmall.copyWith(
      fontSize: 13,
      height: 20 / 13,
      color: colors.textSecondary,
    );
    final monoValue13 = VTypography.bodySmall.copyWith(
      fontFamily: VTypography.monoFontFamily,
      fontFeatures: const [FontFeature.tabularFigures()],
      fontSize: 13,
      height: 20 / 13,
      fontWeight: FontWeight.w600,
      color: colors.textPrimary,
    );

    final goodsTotal = draft.lines.fold<int>(0, (s, l) => s + draftGross(l));
    final purchaseTotal = draft.lines.fold<int>(
      0,
      (s, l) => s + draftPurchase(l),
    );

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(12), // t7.css:1232
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 28,
        vertical: 24,
      ), // t7.css:1232
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReceiptPaperHead(
            supplierName: draft.supplier?.name ?? '',
            columns: 2,
            facts: [
              ('Số chứng từ', doc.isEmpty ? '—' : doc, true),
              ('Ngày nhập', receiptDateLabel(options?.today ?? ''), true),
              ('Kho', options?.warehouseName ?? '', false),
            ],
          ),
          const SizedBox(height: 8), // t7.css:1239
          // Bảng: HTML không ngắt giữa từ — tờ phiếu hẹp (cửa sổ 1024) thì bảng tràn, cuộn ngang.
          _MinWidthTable(
            builder: (tableWidth) {
              final lotWidth = _lotColumnWidth(context, tableWidth);
              return [
                // Table header
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: colors.borderStrong), // t7.css:1240
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10), // t7.css:1240
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text('Hàng hoá', style: thStyle),
                        ),
                      ),
                      SizedBox(
                        width: lotWidth,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text('Lô · Hạn dùng · SL', style: thStyle),
                        ),
                      ),
                      _th('SL', _qtyWidth, thStyle),
                      _th('Đơn giá', _priceWidth, thStyle),
                      _th('Thành tiền', _amountWidth, thStyle),
                    ],
                  ),
                ),
                if (draft.lines.isEmpty)
                  CustomPaint(
                    painter: ReceiptDashedDividerPainter(color: colors.borderDefault),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 28,
                      ), // t7.css:1261
                      child: Text(
                        'Chưa có mặt hàng nào. Tìm sản phẩm ở dưới để thêm.',
                        textAlign: TextAlign.center,
                        style: label13,
                      ),
                    ),
                  )
                else
                  for (final line in draft.lines)
                    _DraftLineRow(
                      line: line,
                      lotWidth: lotWidth,
                      isBad: state.abandonedLineKeys.contains(line.key) &&
                          lineInvalidReason(line, knownLots: knownLots) != null,
                      isSelected: line.key == state.selectedLineKey,
                      onTap: () => onSelectLine(line.key),
                    ),
              ];
            },
          ),
          // Add row (.t7ln4-addrow)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 16, 8, 0), // t7.css:1247
            child: ReceiptProductDropdown(
              products: options?.products ?? const [],
              existingLines: draft.lines,
              focusNode: addSearchFocus,
              onPickProduct: onPickProduct,
            ),
          ),
          // Totals (.t7ln4-tot)
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: 300, // t7.css:1248
              margin: const EdgeInsets.only(top: 12), // t7.css:1248
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _totRow(
                    'Tiền hàng',
                    '${MoneyFormatter.formatMinorPlain(goodsTotal)} đ',
                    label13,
                    monoValue13,
                  ),
                  if (goodsTotal != purchaseTotal) ...[
                    const SizedBox(height: 6), // t7.css:1248
                    _totRow(
                      'Giảm theo bậc',
                      '−${MoneyFormatter.formatMinorPlain(goodsTotal - purchaseTotal)} đ',
                      label13,
                      monoValue13,
                    ),
                  ],
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.only(top: 8), // t7.css:1250
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          width: 2, // t7.css:1250
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            'Thành tiền',
                            style: label13.copyWith(color: colors.textPrimary),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${MoneyFormatter.formatMinorPlain(purchaseTotal)} đ',
                              style: VTypography.headingH3.copyWith(
                                fontFamily: VTypography.monoFontFamily,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                                fontSize: 18,
                                height: 24 / 18, // t7.css:1251
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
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
          ),
        ],
      ),
    );
  }

  /// Bề rộng cột Lô: đủ để mỗi lô nằm một dòng, lấy từ chỗ trống của cột Hàng hoá
  /// (cột Lô chiếm 2/5 tới 3/5 phần của hai cột; mã lô quá dài thì mới xuống dòng).
  double _lotColumnWidth(BuildContext context, double tableWidth) {
    final shared = tableWidth - _qtyWidth - _priceWidth - _amountWidth;
    var needed = 0.0;
    for (final line in state.draft.lines) {
      if (!line.product.isLotTracked) continue;
      for (final lot in line.lots) {
        final painter = TextPainter(
          text: TextSpan(
            style: DefaultTextStyle.of(context).style,
            children: [_lotSpan(context.vColors, line, lot, isBad: true)],
          ),
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        needed = math.max(needed, painter.width.ceilToDouble() + 1);
        painter.dispose();
      }
    }
    return (needed + 16).clamp(shared * 0.4, shared * 0.6); // 16 = lề hai bên ô
  }

  Widget _th(String label, double width, TextStyle style) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(label, style: style, textAlign: TextAlign.right),
      ),
    );
  }

  Widget _totRow(
    String label,
    String value,
    TextStyle labelStyle,
    TextStyle valueStyle,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: labelStyle),
        Text(value, style: valueStyle),
      ],
    );
  }
}

class _DraftLineRow extends StatelessWidget {
  const _DraftLineRow({
    required this.line,
    required this.lotWidth,
    required this.isBad,
    required this.isSelected,
    required this.onTap,
  });

  final ReceiptLineDraft line;
  final double lotWidth;
  final bool isBad;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final offer = draftOfferText(line);
    final sub12 = VTypography.caption.copyWith(
      fontSize: 12,
      height: 18 / 12, // t7.css:1243
      color: colors.textSecondary,
    );
    final sub13 = VTypography.bodySmall.copyWith(
      fontSize: 13,
      height: 20 / 13, // t7.css:1241
      color: colors.textSecondary,
    );
    final mono13 = VTypography.bodySmall.copyWith(
      fontFamily: VTypography.monoFontFamily,
      fontFeatures: const [FontFeature.tabularFigures()],
      fontSize: 13,
      height: 20 / 13, // t7.css:1241
      color: colors.textPrimary,
    );

    final Color? bg;
    final Border? solidBorder;
    if (isSelected && isBad) {
      bg = colors.dangerBg; // t7.css:1260
      solidBorder = Border.symmetric(
        horizontal: BorderSide(color: colors.danger),
      );
    } else if (isSelected) {
      bg = colors.surfaceBrand; // t7.css:1259
      solidBorder = Border.symmetric(
        horizontal: BorderSide(color: colors.borderBrand),
      );
    } else if (isBad) {
      bg = colors.dangerBg; // t7.css:1258
      solidBorder = null;
    } else {
      bg = null;
      solidBorder = null;
    }

    final totalQty = line.totalQuantity;
    final purchase = draftPurchase(line);
    final hasAmount = line.unitPriceVnd > 0 && totalQty > 0;

    return InkWell(
      key: Key('receipt_draft_row_${line.key}'),
      onTap: onTap,
      mouseCursor: SystemMouseCursors.click,
      child: CustomPaint(
        painter: solidBorder == null
            ? ReceiptDashedDividerPainter(color: colors.borderDefault)
            : null,
        child: Container(
          decoration: BoxDecoration(color: bg, border: solidBorder),
          padding: const EdgeInsets.symmetric(vertical: 12), // t7.css:1241
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Col 1: Hàng hoá
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.product.name,
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 20 / 13, // t7.css:1243
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      if (line.product.code.isNotEmpty || offer != null)
                        Text.rich(
                          TextSpan(
                            style: sub12,
                            children: [
                              if (line.product.code.isNotEmpty) TextSpan(text: line.product.code),
                              if (offer != null) ...[
                                if (line.product.code.isNotEmpty) const TextSpan(text: ' · '),
                                TextSpan(
                                  text: offer,
                                  style: sub12.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: colors.info, // t7.css:1224
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // Col 2: Lô · Hạn dùng · SL
              SizedBox(
                width: lotWidth,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: line.product.isLotTracked
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final lot in line.lots)
                              Text.rich(
                                _lotSpan(colors, line, lot, isBad: isBad),
                              ),
                          ],
                        )
                      : Text(
                          'Không theo lô',
                          style: sub13.copyWith(color: colors.textMuted),
                        ),
                ),
              ),
              // Col 3: SL
              SizedBox(
                width: _qtyWidth,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        totalQty > 0
                            ? '${formatQuantity(totalQty.toDouble())} ${line.unit.name}'
                            : '—',
                        style: mono13,
                        textAlign: TextAlign.right,
                      ),
                      if (line.freeQty > 0)
                        Text(
                          'gồm ${formatQuantity(line.freeQty.toDouble())} tặng',
                          style: sub12,
                          softWrap: false,
                          textAlign: TextAlign.right,
                        ),
                    ],
                  ),
                ),
              ),
              // Col 4: Đơn giá
              SizedBox(
                width: _priceWidth,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    line.unitPriceVnd > 0
                        ? MoneyFormatter.formatMinorPlain(line.unitPriceVnd)
                        : '—',
                    style: mono13,
                    textAlign: TextAlign.right,
                  ),
                ),
              ),
              // Col 5: Thành tiền
              SizedBox(
                width: _amountWidth,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    hasAmount ? MoneyFormatter.formatMinorPlain(purchase) : '—',
                    style: mono13.copyWith(fontWeight: FontWeight.w600),
                    textAlign: TextAlign.right,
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

const double _qtyWidth = 88;
const double _priceWidth = 72;
const double _amountWidth = 98;

/// `Mã lô · Hạn dùng · SL` của một lô; chỗ thiếu tô đỏ khi [isBad].
TextSpan _lotSpan(
  VColorScheme colors,
  ReceiptLineDraft line,
  ReceiptLotEntry lot, {
  required bool isBad,
}) {
  final sub = VTypography.bodySmall.copyWith(
    fontSize: 13,
    height: 20 / 13, // t7.css:1241
    color: colors.textSecondary,
  );
  final mono = VTypography.bodySmall.copyWith(
    fontFamily: VTypography.monoFontFamily,
    fontFeatures: const [FontFeature.tabularFigures()],
    fontSize: 13,
    height: 20 / 13, // t7.css:1241
    color: colors.textPrimary,
  );
  final muted = sub.copyWith(color: colors.textMuted);
  final missing = isBad
      ? sub.copyWith(
          fontWeight: FontWeight.w600,
          color: colors.danger, // t7.css:1246
        )
      : muted;

  return TextSpan(
    style: sub,
    children: [
      if (lot.code.trim().isNotEmpty)
        TextSpan(text: lot.code.trim(), style: mono)
      else
        TextSpan(text: 'Thiếu mã lô', style: missing),
      const TextSpan(text: ' · '),
      if (lot.expiryText.trim().isNotEmpty)
        TextSpan(text: lot.expiryText.trim(), style: mono)
      else if (line.product.expiryRequired)
        TextSpan(text: 'Thiếu hạn dùng', style: missing)
      else
        TextSpan(text: '—', style: muted),
      const TextSpan(text: ' · '),
      TextSpan(
        text: lot.quantity > 0 ? formatQuantity(lot.quantity.toDouble()) : '—',
        style: mono,
      ),
    ],
  );
}

/// Bảng tờ phiếu giữ bề rộng tối thiểu [minWidth] (≈ nội dung không gãy giữa từ
/// như `table-layout: auto`); hẹp hơn thì cuộn ngang thay vì ép cột.
class _MinWidthTable extends StatelessWidget {
  const _MinWidthTable({required this.builder});

  static const double minWidth = 560;

  /// Nhận bề rộng thật của bảng.
  final List<Widget> Function(double tableWidth) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final table = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: builder(math.max(constraints.maxWidth, minWidth)),
        );
        if (constraints.maxWidth >= minWidth) return table;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(width: minWidth, child: table),
        );
      },
    );
  }
}
