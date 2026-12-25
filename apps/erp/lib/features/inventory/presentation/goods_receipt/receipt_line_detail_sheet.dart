import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_view.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:flutter/material.dart';
import '../patterns/inventory_meta_text.dart';

/// Sheet "Chi tiết dòng hàng" trên iPhone khi xem phiếu đã ghi (Q15, D2).
class ReceiptLineDetailSheet extends StatelessWidget {
  const ReceiptLineDetailSheet({super.key, required this.line});

  final ReceiptDetailLine line;

  static Future<void> show(BuildContext context, ReceiptDetailLine line) {
    final colors = context.vColors;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: colors.background,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(VRadius.sheet)),
      ),
      builder: (_) => ReceiptLineDetailSheet(line: line),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final offer = receiptOfferText(line);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final mono15W600 = VTypography.bodyDefault.copyWith(
      fontFamily: VTypography.monoFontFamily,
      fontFeatures: const [FontFeature.tabularFigures()],
      fontSize: 15,
      height: 20 / 15,
      fontWeight: FontWeight.w600,
      color: colors.textPrimary,
    );
    final mono15W700 = mono15W600.copyWith(fontWeight: FontWeight.w700);
    final kvLabel = VTypography.bodyDefault.copyWith(
      fontSize: 14,
      height: 20 / 14, // t7.css:1801
      fontWeight: FontWeight.w400,
      color: colors.textSecondary,
    );
    final kvValue = VTypography.bodyDefault.copyWith(
      fontFamily: VTypography.monoFontFamily,
      fontFeatures: const [FontFeature.tabularFigures()],
      fontSize: 14,
      height: 20 / 14, // t7.css:1803
      fontWeight: FontWeight.w600,
      color: colors.textPrimary,
    );

    final kvRows = <({String label, String value, bool bold})>[
      (
        label: 'Đơn giá mua',
        value: '${MoneyFormatter.formatMinorPlain(line.unitPriceVnd)} đ/${line.unitName}',
        bold: false,
      ),
      (
        label: 'SL mua',
        value: '${formatQuantity(line.paidQty)} ${line.unitName}',
        bold: false,
      ),
      if (line.freeQty > 0)
        (
          label: 'SL tặng',
          value: '${formatQuantity(line.freeQty)} ${line.unitName}',
          bold: false,
        ),
      if ((line.tierDiscountPercent ?? 0) > 0)
        (
          label: 'Giảm bậc (${formatQuantity(line.tierDiscountPercent!)}%)',
          value: '−${MoneyFormatter.formatMinorPlain(line.tierDiscountVnd)} đ',
          bold: false,
        ),
      (
        label: 'Thành tiền mua',
        value: '${MoneyFormatter.formatMinorPlain(line.purchaseAmountVnd)} đ',
        bold: false,
      ),
      (
        label: 'Chi phí phân bổ',
        value: '${signedAmount(line.allocatedFreightVnd, '+')} đ',
        bold: false,
      ),
      (
        label: 'Chiết khấu phân bổ',
        value: '${signedAmount(line.allocatedDiscountVnd, '−')} đ',
        bold: false,
      ),
      (
        label: 'Giá gốc',
        value: '${MoneyFormatter.formatMinorPlain(line.landedAmountVnd)} đ',
        bold: true,
      ),
      (
        label: 'Đơn giá gốc',
        value: '${MoneyFormatter.formatMinorPlain(line.landedUnitCost.round())} đ/${line.baseUom}',
        bold: false,
      ),
    ];

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.9,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12), // t7.css:2658
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.productName,
                        style: VTypography.headingH3.copyWith(
                          fontSize: 20,
                          height: 26 / 20, // t7.css:2659
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        joinMeta([line.productCode, '${formatQuantity(line.receivedQty)} ${line.unitName}']),
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 18 / 13, // t7.css:2660
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: VColors.neutral200,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: Tooltip(
                      message: 'Đóng',
                      child: SizedBox.square(
                        dimension: 36,
                        child: Center(
                          child: VIcon(
                            icon: VIcons.close,
                            size: 18,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottomInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SheetGroup(
                    children: [
                      for (final row in kvRows)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            16,
                            10,
                            16,
                            10,
                          ), // t7.css:1791, 1801
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(row.label, style: kvLabel),
                              const SizedBox(width: 12),
                              Text(
                                row.value,
                                style: row.bold
                                    ? kvValue.copyWith(fontWeight: FontWeight.w700)
                                    : kvValue,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  if (offer != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                      child: Text(
                        offer,
                        style: VTypography.caption.copyWith(
                          fontSize: 12,
                          height: 16 / 12, // t7.css:1858
                          fontWeight: FontWeight.w600,
                          color: colors.textBrand,
                        ),
                      ),
                    ),
                  if (line.isLotTracked) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8), // t7.css:1783
                      child: Text(
                        'Các lô (${line.lots.length})',
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 18 / 13,
                          fontWeight: FontWeight.w600,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    _SheetGroup(
                      children: [
                        for (final lot in line.lots)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lot.lotCode ?? '',
                                        style: mono15W600,
                                      ),
                                      if (lot.expiryLabel != null) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          'HSD ${lot.expiryLabel}',
                                          style: VTypography.bodySmall.copyWith(
                                            fontSize: 13,
                                            height: 18 / 13,
                                            fontWeight: FontWeight.w400,
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${formatQuantity(lot.quantity)} ${line.unitName}',
                                      style: mono15W700,
                                    ),
                                    if (lot.allocatedLandedCostVnd != null) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        '${MoneyFormatter.formatMinorPlain(lot.allocatedLandedCostVnd!)} đ',
                                        style: VTypography.caption.copyWith(
                                          fontFamily: VTypography.monoFontFamily,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                          fontSize: 12,
                                          height: 16 / 12,
                                          fontWeight: FontWeight.w400,
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetGroup extends StatelessWidget {
  const _SheetGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12), // t7.css:1789
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.only(left: 16), // t7.css:1792
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: colors.borderDefault,
                ),
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}
