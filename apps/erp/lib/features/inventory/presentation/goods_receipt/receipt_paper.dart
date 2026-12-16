import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_view.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_view.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_cost_table.dart';
import 'package:flutter/material.dart';

/// Tờ phiếu nhận hàng chỉ đọc (Q9 — `.t7ln4-paper.t7rd-paper`, `t7.css:1232, 1301`).
class ReceiptPaper extends StatelessWidget {
  const ReceiptPaper({super.key, required this.detail});

  final ReceiptDetail detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final h = detail.header;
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

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(12), // t7.css:1232
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 20,
      ), // t7.css:1301
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReceiptPaperHead(
            supplierName: h.supplierName,
            columns: 4,
            facts: [
              ('Số phiếu', h.receiptNo, true),
              ('Số chứng từ', h.supplierDocNo ?? '—', true),
              ('Ngày nhập', receiptDateLabel(h.businessDate), true),
              ('Kho', h.warehouseName, false),
              ('Người nhận', h.createdByName, false),
            ],
          ),
          const SizedBox(height: 8), // t7.css:1239
          ReceiptCostTable(rows: rowsFromDetail(detail)),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: 320, // t7.css:1302
              margin: const EdgeInsets.only(top: 12), // t7.css:1248
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _totalRow(
                    label: 'Giá mua',
                    value: '${MoneyFormatter.formatMinorPlain(h.purchaseTotalVnd)} đ',
                    labelStyle: label13,
                    valueStyle: monoValue13,
                  ),
                  const SizedBox(height: 6), // t7.css:1248
                  _totalRow(
                    label: 'Chi phí thu mua',
                    value: '${signedAmount(h.freightCostVnd, '+')} đ',
                    labelStyle: label13,
                    valueStyle: monoValue13,
                  ),
                  const SizedBox(height: 6),
                  _totalRow(
                    label: 'Chiết khấu thương mại',
                    value: '${signedAmount(h.tradeDiscountVnd, '−')} đ',
                    labelStyle: label13,
                    valueStyle: monoValue13,
                  ),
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
                            'Tổng giá gốc',
                            style: VTypography.bodySmall.copyWith(
                              fontSize: 13,
                              height: 20 / 13, // t7.css:1249
                              fontWeight: FontWeight.w400,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${MoneyFormatter.formatMinorPlain(h.landedTotalVnd)} đ',
                          style: VTypography.headingH3.copyWith(
                            fontFamily: VTypography.monoFontFamily,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            fontSize: 18,
                            height: 24 / 18, // t7.css:1251
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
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

  Widget _totalRow({
    required String label,
    required String value,
    required TextStyle labelStyle,
    required TextStyle valueStyle,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: Text(label, style: labelStyle)),
        const SizedBox(width: 8),
        Text(value, style: valueStyle),
      ],
    );
  }
}
