import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_view.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_view.dart';
import 'package:flutter/material.dart';

/// Đầu tờ phiếu dùng chung F4 (4 cột) + F5 (2 cột) (`t7.css:1233-1238`).
class ReceiptPaperHead extends StatelessWidget {
  const ReceiptPaperHead({
    super.key,
    required this.supplierName,
    this.caption,
    required this.facts,
    this.columns = 4,
  });

  final String supplierName;
  final String? caption;

  /// Mỗi phần tử: `(label, value, isMono)`.
  final List<(String, String, bool)> facts;

  /// `4` (F4: 2 cặp mỗi hàng) hoặc `2` (F5: 1 cặp mỗi hàng).
  final int columns;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final label13 = VTypography.bodySmall.copyWith(
      fontSize: 13,
      height: 20 / 13, // t7.css:1237
      fontWeight: FontWeight.w400,
      color: colors.textSecondary,
    );
    final value13 = VTypography.bodySmall.copyWith(
      fontSize: 13,
      height: 20 / 13, // t7.css:1238
      fontWeight: FontWeight.w600,
      color: colors.textPrimary,
    );
    final monoValue13 = value13.copyWith(
      fontFamily: VTypography.monoFontFamily,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final rows = <TableRow>[];
    if (columns == 2) {
      for (var i = 0; i < facts.length; i++) {
        final (label, value, mono) = facts[i];
        final last = i == facts.length - 1;
        final bottomPad = last ? 0.0 : 2.0; // t7.css:1237
        rows.add(
          TableRow(
            children: [
              Padding(
                padding: EdgeInsets.only(right: 16, bottom: bottomPad),
                child: Text(label, style: label13),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: bottomPad),
                child: Text(
                  value,
                  style: mono ? monoValue13 : value13,
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        );
      }
    } else {
      for (var i = 0; i < facts.length; i += 2) {
        final (l1, v1, m1) = facts[i];
        final hasSecond = i + 1 < facts.length;
        final (l2, v2, m2) = hasSecond ? facts[i + 1] : ('', '', false);
        final last = i + 2 >= facts.length;
        final bottomPad = last ? 0.0 : 2.0; // t7.css:1237
        rows.add(
          TableRow(
            children: [
              Padding(
                padding: EdgeInsets.only(right: 16, bottom: bottomPad),
                child: Text(l1, style: label13),
              ),
              Padding(
                padding: EdgeInsets.only(right: 16, bottom: bottomPad),
                child: Text(
                  v1,
                  style: m1 ? monoValue13 : value13,
                  textAlign: TextAlign.right,
                ),
              ),
              Padding(
                padding: EdgeInsets.only(right: 16, bottom: bottomPad),
                child: l2.isEmpty
                    ? const SizedBox.shrink()
                    : Text(l2, style: label13),
              ),
              Padding(
                padding: EdgeInsets.only(bottom: bottomPad),
                child: v2.isEmpty
                    ? const SizedBox.shrink()
                    : Text(
                        v2,
                        style: m2 ? monoValue13 : value13,
                        textAlign: TextAlign.right,
                      ),
              ),
            ],
          ),
        );
      }
    }

    return Container(
      key: const Key('receipt_paper_top'),
      padding: const EdgeInsets.only(bottom: 16), // t7.css:1233
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            width: 2, // t7.css:1233
            color: colors.textPrimary,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  supplierName,
                  style: VTypography.headingH3.copyWith(
                    fontSize: 18,
                    height: 26 / 18, // t7.css:1235
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                if (caption != null && caption!.isNotEmpty)
                  Text(
                    caption!,
                    style: VTypography.caption.copyWith(
                      fontSize: 12,
                      height: 18 / 12, // t7.css:1236
                      fontWeight: FontWeight.w400,
                      fontFamily: VTypography.monoFontFamily,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: colors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 24), // t7.css:1233
          Table(
            defaultColumnWidth: const IntrinsicColumnWidth(),
            children: rows,
          ),
        ],
      ),
    );
  }
}

/// Độ rộng các cột số của [ReceiptCostTable].
class ReceiptCostColumnWidths {
  const ReceiptCostColumnWidths({
    this.sl = 66,
    this.purchase = 96,
    this.freight = 80,
    this.discount = 82,
    this.landed = 96,
    this.unitCost = 89,
  });

  final double sl;
  final double purchase;
  final double freight;
  final double discount;
  final double landed;
  final double unitCost;
}

/// Bảng 7 cột dùng chung cho F4 (phiếu đã ghi) và F5 (rà soát) (`t7.css:1239-1243, 1286-1288`).
class ReceiptCostTable extends StatelessWidget {
  const ReceiptCostTable({
    super.key,
    required this.rows,
    this.columnWidths = const ReceiptCostColumnWidths(),
  });

  final List<ReceiptCostRowView> rows;
  final ReceiptCostColumnWidths columnWidths;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final thStyle = VTypography.caption.copyWith(
      fontSize: 12,
      height: 18 / 12, // t7.css:1240
      fontWeight: FontWeight.w700,
      color: colors.textSecondary,
    );
    final mono13 = VTypography.bodySmall.copyWith(
      fontFamily: VTypography.monoFontFamily,
      fontFeatures: const [FontFeature.tabularFigures()],
      fontSize: 13,
      height: 20 / 13, // t7.css:1237, 1241
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
                  child: Text('Hàng hoá · Lô', style: thStyle),
                ),
              ),
              _th('SL nhận', columnWidths.sl, thStyle),
              _th('Giá mua', columnWidths.purchase, thStyle),
              _th('Chi phí', columnWidths.freight, thStyle),
              _th('Chiết khấu', columnWidths.discount, thStyle),
              _th('Giá gốc', columnWidths.landed, thStyle),
              _th('Đơn giá gốc', columnWidths.unitCost, thStyle),
            ],
          ),
        ),
        for (final row in rows)
          _ReceiptCostRow(
            row: row,
            mono13: mono13,
            columnWidths: columnWidths,
          ),
      ],
    );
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
}

class _ReceiptCostRow extends StatelessWidget {
  const _ReceiptCostRow({
    required this.row,
    required this.mono13,
    required this.columnWidths,
  });

  final ReceiptCostRowView row;
  final TextStyle mono13;
  final ReceiptCostColumnWidths columnWidths;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final sub12 = VTypography.caption.copyWith(
      fontSize: 12,
      height: 18 / 12, // t7.css:1243, 1287
      fontWeight: FontWeight.w400,
      color: colors.textSecondary,
    );
    final mono12 = sub12.copyWith(
      fontFamily: VTypography.monoFontFamily,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final cell13 = mono13.copyWith(
      fontWeight: FontWeight.w400,
      color: colors.textPrimary,
    );

    return CustomPaint(
      painter: ReceiptDashedDividerPainter(color: colors.borderDefault),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12), // t7.css:1241
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.name,
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 20 / 13, // t7.css:1243
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    if (row.code.isNotEmpty || row.offer != null)
                      Text.rich(
                        TextSpan(
                          style: sub12,
                          children: [
                            if (row.code.isNotEmpty) TextSpan(text: row.code),
                            if (row.offer != null) ...[
                              if (row.code.isNotEmpty) const TextSpan(text: ' · '),
                              TextSpan(
                                text: row.offer!,
                                style: sub12.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colors.info, // t7.css:1224
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    if (row.lotLines.isNotEmpty)
                      for (final lotLine in row.lotLines)
                        Padding(
                          padding: const EdgeInsets.only(top: 2), // t7.css:1287
                          child: _LotLineText(
                            lotLine: lotLine,
                            sub12: sub12,
                            mono12: mono12,
                          ),
                        )
                    else
                      Padding(
                        padding: const EdgeInsets.only(top: 2), // t7.css:1287
                        child: Text('Không theo lô', style: sub12),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: columnWidths.sl,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      row.qtyLabel,
                      style: cell13,
                      textAlign: TextAlign.right,
                    ),
                    if (row.freeNote != null)
                      Text(
                        row.freeNote!,
                        style: sub12,
                        textAlign: TextAlign.right,
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: columnWidths.purchase,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      MoneyFormatter.formatMinorPlain(row.purchase),
                      style: cell13,
                      textAlign: TextAlign.right,
                    ),
                    if (row.tierNote != null)
                      Text(
                        row.tierNote!,
                        style: sub12,
                        textAlign: TextAlign.right,
                      ),
                  ],
                ),
              ),
            ),
            _numCell(
              width: columnWidths.freight,
              text: signedAmount(row.freight, '+'),
              style: cell13,
            ),
            _numCell(
              width: columnWidths.discount,
              text: signedAmount(row.discount, '−'),
              style: cell13.copyWith(color: colors.success), // t7.css:1288
            ),
            _numCell(
              width: columnWidths.landed,
              text: row.landed == null
                  ? '—'
                  : MoneyFormatter.formatMinorPlain(row.landed!),
              style: cell13.copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(
              width: columnWidths.unitCost,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: row.unitCost == null
                    ? Text('—', style: cell13, textAlign: TextAlign.right)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            MoneyFormatter.formatMinorPlain(row.unitCost!),
                            style: cell13,
                            textAlign: TextAlign.right,
                          ),
                          Text(
                            '/ ${row.baseUom}',
                            style: sub12,
                            textAlign: TextAlign.right,
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _numCell({
    required double width,
    required String text,
    required TextStyle style,
  }) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(text, style: style, textAlign: TextAlign.right),
      ),
    );
  }
}

class _LotLineText extends StatelessWidget {
  const _LotLineText({
    required this.lotLine,
    required this.sub12,
    required this.mono12,
  });

  final String lotLine;
  final TextStyle sub12;
  final TextStyle mono12;

  @override
  Widget build(BuildContext context) {
    final parts = lotLine.split(' · ');
    final spans = <InlineSpan>[];
    for (var i = 0; i < parts.length; i++) {
      if (i > 0) spans.add(const TextSpan(text: ' · '));
      final p = parts[i];
      if (p.startsWith('HSD ')) {
        spans.add(const TextSpan(text: 'HSD '));
        spans.add(TextSpan(text: p.substring(4), style: mono12));
      } else if (i == parts.length - 1 && p.contains(' ')) {
        final sp = p.indexOf(' ');
        spans.add(TextSpan(text: p.substring(0, sp), style: mono12));
        spans.add(TextSpan(text: p.substring(sp)));
      } else {
        spans.add(TextSpan(text: p, style: mono12));
      }
    }
    return Text.rich(TextSpan(style: sub12, children: spans));
  }
}

class ReceiptDashedDividerPainter extends CustomPainter {
  const ReceiptDashedDividerPainter({
    required this.color,
    this.drawTop = false,
    this.drawBottom = true,
  });

  final Color color;
  final bool drawTop;
  final bool drawBottom;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dashWidth = 3.0;
    const dashSpace = 3.0;

    void drawLineAt(double y) {
      var x = 0.0;
      while (x < size.width) {
        final end = (x + dashWidth).clamp(0.0, size.width);
        canvas.drawLine(Offset(x, y), Offset(end, y), paint);
        x += dashWidth + dashSpace;
      }
    }

    if (drawTop) drawLineAt(0.5);
    if (drawBottom) drawLineAt(size.height - 0.5);
  }

  @override
  bool shouldRepaint(ReceiptDashedDividerPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.drawTop != drawTop ||
      oldDelegate.drawBottom != drawBottom;
}
