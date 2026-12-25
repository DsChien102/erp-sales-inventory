import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_draft_view.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_meta_text.dart';
import 'package:flutter/material.dart';

/// Sheet chi tiết dòng hàng ở bước 3 iPhone (Q15 — `reviewLineSheet`, `receipt.js:281-290`).
class ReceiptLineSheet extends StatelessWidget {
  const ReceiptLineSheet({super.key, required this.line});

  final ReceiptLineDraft line;

  static Future<void> show(BuildContext context, ReceiptLineDraft line) {
    return showVAdaptiveSheet<void>(
      context: context,
      title: 'Chi tiết dòng hàng',
      child: ReceiptLineSheet(line: line),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final gross = draftGross(line);
    final purchase = draftPurchase(line);
    final tierDiscount = gross - purchase;
    final hasTier = line.hint?.kind == ProgramKind.tierDiscount &&
        (line.tierPercent ?? 0) > 0;

    return Padding(
      padding: const EdgeInsets.all(16), // t7.css:184
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              line.product.name,
              style: VTypography.headingH3.copyWith(
                fontSize: 18,
                height: 26 / 18,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              joinMeta([
                if (line.product.code.isNotEmpty) 'Mã: ${line.product.code}',
                'ĐVT: ${line.unit.name}',
              ]),
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            VCard(
              child: Column(
                children: [
                  VKeyValueRow(
                    label: 'Đơn giá mua',
                    value: '${MoneyFormatter.formatMinorPlain(line.unitPriceVnd)} đ',
                  ),
                  VKeyValueRow(
                    label: 'SL thanh toán',
                    value:
                        '${formatQuantity(line.paidQuantity.toDouble())} ${line.unit.name}',
                  ),
                  VKeyValueRow(
                    label: 'Tổng nhận',
                    value:
                        '${formatQuantity(line.totalQuantity.toDouble())} ${line.unit.name}',
                  ),
                  if (hasTier)
                    VKeyValueRow(
                      label: 'Giảm bậc (${formatQuantity(line.tierPercent!)}%)',
                      value: '-${MoneyFormatter.formatMinorPlain(tierDiscount)} đ',
                    ),
                  VKeyValueRow(
                    label: 'Thành tiền mua',
                    value: '${MoneyFormatter.formatMinorPlain(purchase)} đ',
                  ),
                ],
              ),
            ),
            if (line.product.isLotTracked) ...[
              const SizedBox(height: 12),
              Text(
                'Chi tiết lô (${line.lots.length})',
                style: VTypography.headingH3.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < line.lots.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                VCard(
                  child: Column(
                    children: [
                      VKeyValueRow(
                        label: 'Mã lô',
                        value: line.lots[i].code,
                      ),
                      VKeyValueRow(
                        label: 'Số lượng',
                        value:
                            '${formatQuantity(line.lots[i].quantity.toDouble())} ${line.unit.name}',
                      ),
                      VKeyValueRow(
                        label: 'Hạn sử dụng',
                        value: line.lots[i].expiryText.trim().isEmpty
                            ? '—'
                            : line.lots[i].expiryText.trim(),
                      ),
                    ],
                  ),
                ),
              ],
            ],
            const SizedBox(height: 16),
            VButton(
              label: 'Đóng',
              variant: VButtonVariant.secondary,
              fullWidth: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
