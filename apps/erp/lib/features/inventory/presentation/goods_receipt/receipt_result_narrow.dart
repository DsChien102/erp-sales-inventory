import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_view.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Màn "Đã nhận hàng" trên iPhone (Q16 — `mReceiptResult`, `receipt-mobile.js:124-136`).
class ReceiptResultNarrow extends StatelessWidget {
  const ReceiptResultNarrow({
    super.key,
    required this.result,
  });

  final RecordReceiptResult result;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final linesLabel = result.lotCount > 0
        ? '${result.lineCount} dòng (${result.lotCount} lô)'
        : '${result.lineCount} dòng (không theo lô)';

    return Scaffold(
      backgroundColor: colors.background,
      appBar: VAppBar(
        title: 'Đã nhận hàng',
        leading: IconButton(
          tooltip: 'Đóng',
          onPressed: () => context.go('/warehouse/receipts'),
          icon: VIcon(
            icon: VIcons.close,
            size: 20,
            color: colors.textPrimary,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), // t7.css:1777
              children: [
                // .t7rf-res
                Padding(
                  padding: const EdgeInsets.only(top: 8), // t7.css:1845
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: colors.successBg, // t7.css:1846
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: VIcon(
                          icon: VIcons.success,
                          size: 34, // t7.css:1846
                          color: colors.success,
                        ),
                      ),
                      const SizedBox(height: 12), // t7.css:1847
                      Text.rich(
                        TextSpan(
                          style: VTypography.headingH3.copyWith(
                            fontSize: 20,
                            height: 26 / 20, // t7.css:1847
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                          children: [
                            const TextSpan(text: 'Đã ghi nhận '),
                            TextSpan(
                              text: result.receiptNo,
                              style: const TextStyle(
                                fontFamily: VTypography.monoFontFamily,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4), // t7.css:1847
                      Text(
                        '${result.supplierName} · giá gốc ${MoneyFormatter.formatMinorPlain(result.landedTotalVnd)} đ',
                        textAlign: TextAlign.center,
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 18 / 13, // t7.css:1848
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                for (final program in result.reachedPrograms) ...[
                  const SizedBox(height: 16), // t7.css:1849
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ), // t7.css:1849
                    decoration: BoxDecoration(
                      color: colors.warningBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ), // t7.css:122
                          decoration: BoxDecoration(
                            color: colors.warning.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Đạt mốc',
                            style: VTypography.caption.copyWith(
                              fontSize: 12,
                              height: 18 / 12,
                              fontWeight: FontWeight.w600,
                              color: colors.warning,
                            ),
                          ),
                        ),
                        Text(
                          program.name,
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13,
                            height: 18 / 13, // t7.css:1850
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        InkWell(
                          onTap: () => context.push(
                            '/warehouse/supplier-programs/${Uri.encodeComponent(program.programId)}',
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minWidth: 44,
                              minHeight: 44, // t7.css:477
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              widthFactor: 1,
                              child: Text(
                                'Xem chương trình',
                                style: VTypography.bodySmall.copyWith(
                                  fontSize: 13,
                                  height: 20 / 13, // t7.css:477
                                  fontWeight: FontWeight.w600,
                                  color: colors.textBrand,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (result.stockChanges.isNotEmpty) ...[
                  _secHeader(context, 'Tồn kho đã tăng'),
                  _Group(
                    children: [
                      for (final c in result.stockChanges)
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 52),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              16,
                              10,
                              16,
                              10,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    c.productName,
                                    style: VTypography.bodyDefault.copyWith(
                                      fontSize: 15,
                                      height: 20 / 15, // t7.css:1797
                                      fontWeight: FontWeight.w600,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  '${formatQuantity(c.before)} → ${formatQuantity(c.after)} ${c.baseUom}',
                                  style: VTypography.bodyDefault.copyWith(
                                    fontFamily: VTypography.monoFontFamily,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                    fontSize: 15,
                                    height: 20 / 15, // t7.css:1795
                                    fontWeight: FontWeight.w700,
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],

                _secHeader(context, 'Phiếu'),
                _Group(
                  children: [
                    _kv(context, 'Số chứng từ', result.supplierDocNo ?? '—'),
                    _kv(context, 'Người nhận', result.createdByName),
                    _kv(
                      context,
                      'Ngày nhập',
                      receiptDateLabel(result.businessDate),
                    ),
                    _kv(context, 'Số dòng hàng', linesLabel),
                    InkWell(
                      onTap: () => context.push(
                        '/warehouse/receipts/${Uri.encodeComponent(result.receiptId)}',
                        extra: result.receiptNo,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 52),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Xem phiếu ${result.receiptNo}',
                                  style: VTypography.bodyDefault.copyWith(
                                    fontSize: 15,
                                    height: 20 / 15, // t7.css:1797, 1804
                                    fontWeight: FontWeight.w600,
                                    color: colors.textBrand,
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
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              12 + bottomInset,
            ), // t7.css:1778
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(top: BorderSide(color: colors.borderDefault)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: VButton(
                    label: 'Xem tồn kho',
                    variant: VButtonVariant.secondary,
                    fullWidth: true,
                    onPressed: () => context.go('/warehouse/stock'),
                  ),
                ),
                const SizedBox(width: 8), // t7.css:1782
                Expanded(
                  child: VButton(
                    label: 'Nhận tiếp',
                    variant: VButtonVariant.primary,
                    fullWidth: true,
                    onPressed: () => context.go('/warehouse/receipts/new'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _secHeader(BuildContext context, String title) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8), // t7.css:1783
      child: Text(
        title,
        style: VTypography.bodySmall.copyWith(
          fontSize: 13,
          height: 18 / 13,
          fontWeight: FontWeight.w600,
          color: colors.textSecondary,
        ),
      ),
    );
  }

  Widget _kv(BuildContext context, String label, String value) {
    final colors = context.vColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10), // t7.css:1801
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                height: 20 / 14, // t7.css:1801
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              value,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                height: 20 / 14, // t7.css:1803
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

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
