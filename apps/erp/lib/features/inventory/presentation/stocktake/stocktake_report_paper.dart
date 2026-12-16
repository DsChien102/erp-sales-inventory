import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_result_view.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_rules.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_cost_table.dart';
import 'package:flutter/material.dart';

/// Tờ biên bản kiểm kê trong hộp 960 web (Q12 — `.t7ln4-paper.t7rd-paper`, `t7.css:1232-1251, 1301-1302, 1351-1356`).
class StocktakeReportPaper extends StatelessWidget {
  const StocktakeReportPaper({
    super.key,
    required this.session,
    this.now,
  });

  final StocktakeSession session;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final refNow = now ?? DateTime.now();
    final outcome = stocktakeOutcome(session);
    final adjustedLines = stocktakeAdjustedLines(session);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20), // t7.css:1301
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(12), // t7.css:1232
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReceiptPaperHead(
            supplierName: 'Biên bản kiểm kê',
            caption: session.code,
            columns: 4,
            facts: stocktakeWebFacts(session, now: refNow),
          ),
          if (outcome == StocktakeOutcome.cancelled)
            _buildEmptyBanner(
              colors,
              isOk: false,
              icon: VIcons.info,
              title: 'Phiên đã hủy, không tạo điều chỉnh.',
              desc:
                  'Toàn bộ lịch sử đếm (${stocktakeCountedAtCancel(session)}/${session.lines.length} mặt hàng) được giữ.',
            )
          else if (outcome == StocktakeOutcome.matched)
            _buildEmptyBanner(
              colors,
              isOk: true,
              icon: VIcons.check,
              title: 'Kết quả thực tế khớp số sổ.',
              desc:
                  'Không cần tạo điều chỉnh. ${session.lines.length} mặt hàng khớp.',
            )
          else ...[
            const SizedBox(height: 14), // t7.css:1351
            Text(
              'ĐIỀU CHỈNH VÀO TỒN KHO (${adjustedLines.length})',
              style: VTypography.caption.copyWith(
                fontSize: 12,
                height: 18 / 12, // t7.css:1351
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 8), // t7.css:1239
            _buildTableHeader(colors),
            for (final line in adjustedLines) _buildTableRow(colors, line),
            const SizedBox(height: 16), // t7.css:1290
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center, // t7.css:1353
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VIcon(
                      icon: VIcons.check,
                      size: 16,
                      color: colors.textSecondary,
                    ),
                    const SizedBox(width: 6), // t7.css:1222
                    Text(
                      '${session.lines.length - adjustedLines.length} mặt hàng khớp sổ, không điều chỉnh.',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 20 / 13, // t7.css:1222
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 24),
                Container(
                  width: 320, // t7.css:1302
                  margin: const EdgeInsets.only(top: 12), // t7.css:1248
                  padding: const EdgeInsets.only(top: 8), // t7.css:1251
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(width: 2, color: colors.textPrimary), // t7.css:1251
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Giá trị điều chỉnh',
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13,
                            height: 20 / 13, // t7.css:1249
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          stocktakeWebMoney(
                            session.adjustmentValueVnd,
                            unit: true,
                          ),
                          style: VTypography.headingH3.copyWith(
                            fontSize: 18,
                            height: 26 / 18, // t7.css:1251
                            fontWeight: FontWeight.w700,
                            fontFamily: VTypography.monoFontFamily,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyBanner(
    VColorScheme colors, {
    required bool isOk,
    required VIcons icon,
    required String title,
    required String desc,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 16), // t7.css:1354
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), // t7.css:1354
      decoration: BoxDecoration(
        color: isOk ? colors.successBg : colors.background, // t7.css:1354, 1356
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VIcon(
            icon: icon,
            size: 18, // t7.css:1355
            color: isOk ? colors.success : colors.textSecondary, // t7.css:1356
          ),
          const SizedBox(width: 10), // t7.css:1354
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 18 / 13, // t7.css:1355
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  desc,
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 18 / 13, // t7.css:1354
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(VColorScheme colors) {
    final thStyle = VTypography.caption.copyWith(
      fontSize: 12,
      height: 1.55, // shared/components.css:256
      fontWeight: FontWeight.w700,
      color: colors.textSecondary,
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10), // t7.css:1240
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: colors.borderStrong), // t7.css:1240
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Sản phẩm', style: thStyle),
            ),
          ),
          SizedBox(
            width: 141,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Lô', style: thStyle),
            ),
          ),
          SizedBox(
            width: 43,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Sổ', style: thStyle, textAlign: TextAlign.right),
            ),
          ),
          SizedBox(
            width: 98,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Đếm đầu', style: thStyle, textAlign: TextAlign.right),
            ),
          ),
          SizedBox(
            width: 79,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Đếm lại', style: thStyle, textAlign: TextAlign.right),
            ),
          ),
          SizedBox(
            width: 142,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Chênh lệch', style: thStyle),
            ),
          ),
          SizedBox(
            width: 136,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Lý do', style: thStyle),
            ),
          ),
          SizedBox(
            width: 98,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('Giá trị', style: thStyle, textAlign: TextAlign.right),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRow(VColorScheme colors, StocktakeLine line) {
    final cellStyle = VTypography.bodySmall.copyWith(
      fontSize: 13,
      height: 1.55, // shared/components.css:256
      fontWeight: FontWeight.w400,
      color: colors.textPrimary,
    );
    final monoStyle = cellStyle.copyWith(
      fontFamily: VTypography.monoFontFamily,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return CustomPaint(
      painter: ReceiptDashedDividerPainter(
        color: colors.borderDefault,
        drawBottom: true,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12), // t7.css:1241
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start, // t7.css:1241
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.productName,
                      style: cellStyle.copyWith(fontWeight: FontWeight.w600), // t7.css:1243
                    ),
                    Text(
                      line.productCode,
                      style: VTypography.caption.copyWith(
                        fontSize: 12,
                        height: 1.55, // shared/components.css:256
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 141,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: line.lotCode != null
                    ? Text(line.lotCode!, style: monoStyle)
                    : Text(
                        'Không theo lô',
                        style: cellStyle.copyWith(color: colors.textMuted),
                      ),
              ),
            ),
            SizedBox(
              width: 43,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  formatQuantity((line.bookQty ?? 0).toDouble()),
                  style: monoStyle,
                  textAlign: TextAlign.right,
                ),
              ),
            ),
            SizedBox(
              width: 98,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  formatQuantity((line.firstQty ?? 0).toDouble()),
                  style: monoStyle,
                  textAlign: TextAlign.right,
                ),
              ),
            ),
            SizedBox(
              width: 79,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  formatQuantity(
                    (line.recountQty ?? line.firstQty ?? 0).toDouble(),
                  ),
                  style: monoStyle,
                  textAlign: TextAlign.right,
                ),
              ),
            ),
            SizedBox(
              width: 142,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: VBadge(
                    label: varianceLabel(line.adjustQty ?? 0, line.uom),
                    tone: VComponentTone.warning,
                    isSmall: true,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 136,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  stocktakeLossReasonLabel(line.lossReason),
                  style: cellStyle,
                ),
              ),
            ),
            SizedBox(
              width: 98,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  stocktakeWebMoney(line.adjustValueVnd),
                  style: monoStyle,
                  textAlign: TextAlign.right,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
