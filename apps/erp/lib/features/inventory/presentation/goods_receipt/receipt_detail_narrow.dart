import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_detail_state.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_view.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_line_detail_sheet.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/widgets/receipt_mobile_blocks.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Trang phiếu nhận đã ghi trên iPhone "Tóm tắt trước" (Q14 — `mReceiptDetail`, `receipt-mobile.js:138-160`).
class ReceiptDetailNarrow extends StatelessWidget {
  const ReceiptDetailNarrow({
    super.key,
    required this.state,
    this.initialNo,
    required this.onRetry,
    this.onPrint,
    this.onShare,
  });

  final ReceiptDetailState state;
  final String? initialNo;
  final VoidCallback onRetry;
  final VoidCallback? onPrint;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isReady =
        state.status == ReceiptDetailStatus.ready && state.receipt != null;
    final title = isReady
        ? state.receipt!.header.receiptNo
        : (initialNo ?? 'Phiếu nhận hàng');
    final subtitle = isReady ? state.receipt!.header.supplierName : null;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: VAppBar(
        title: title,
        subtitle: subtitle,
        leading: IconButton(
          tooltip: 'Quay lại',
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go('/warehouse/receipts');
            }
          },
          icon: VIcon(
            icon: VIcons.arrowLeft,
            size: 20,
            color: colors.textPrimary,
          ),
        ),
      ),
      body: switch (state.status) {
        ReceiptDetailStatus.loading => const Center(
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
        ReceiptDetailStatus.notFound => const Center(
            child: InventoryEmpty(
              title: 'Không tìm thấy phiếu nhận hàng.',
              description: 'Phiếu có thể đã bị xoá hoặc đường dẫn không đúng.',
            ),
          ),
        ReceiptDetailStatus.loadError => Center(
            child: InventoryEmpty(
              title: 'Đã có lỗi xảy ra khi tải phiếu nhận.',
              description: 'Vui lòng kiểm tra lại kết nối và thử lại.',
              actionLabel: 'Thử lại',
              onAction: onRetry,
            ),
          ),
        ReceiptDetailStatus.ready => _ReadyBody(
            detail: state.receipt!,
            onPrint: onPrint,
            onShare: onShare,
          ),
      },
    );
  }
}

class _ReadyBody extends StatelessWidget {
  const _ReadyBody({
    required this.detail,
    this.onPrint,
    this.onShare,
  });

  final ReceiptDetail detail;
  final VoidCallback? onPrint;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final h = detail.header;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), // t7.css:1777
            children: [
              // Hero card (.t7rf-hero)
              Container(
                padding: const EdgeInsets.all(16), // t7.css:1853
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border.all(color: colors.borderDefault),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(bottom: 10), // t7.css:1854
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ), // t7.css:122
                      decoration: BoxDecoration(
                        color: colors.successBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Đã ghi nhận · tồn đã tăng',
                        style: VTypography.caption.copyWith(
                          fontSize: 12,
                          height: 18 / 12, // t7.css:122
                          fontWeight: FontWeight.w600,
                          color: colors.success,
                        ),
                      ),
                    ),
                    Text(
                      'Tổng giá gốc',
                      style: VTypography.caption.copyWith(
                        fontSize: 12,
                        height: 16 / 12, // t7.css:1855
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${MoneyFormatter.formatMinorPlain(h.landedTotalVnd)} đ',
                      style: VTypography.headingH1.copyWith(
                        fontFamily: VTypography.monoFontFamily,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        fontSize: 28,
                        height: 34 / 28, // t7.css:1856
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${detail.lines.length} mặt hàng · ${detail.lotCount} lô · ${h.warehouseName}',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 18 / 13, // t7.css:1857
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              // Chi phí (.t7rf-sec + .t7rf-strip)
              const ReceiptSectionHeader(title: 'Chi phí'),
              Row(
                children: [
                  Expanded(
                    child: ReceiptStripTile(
                      label: 'Giá mua',
                      amount: h.purchaseTotalVnd,
                    ),
                  ),
                  const SizedBox(width: 8), // t7.css:1841
                  Expanded(
                    child: ReceiptStripTile(
                      label: 'Chi phí (+)',
                      amount: h.freightCostVnd,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ReceiptStripTile(
                      label: 'Chiết khấu (−)',
                      amount: h.tradeDiscountVnd,
                    ),
                  ),
                ],
              ),

              // Hàng nhận (.t7rf-sec + .t7rf-group)
              ReceiptSectionHeader(
                title: 'Hàng nhận',
                trailing: '${detail.lines.length} mặt hàng',
              ),
              ReceiptGroupedCard(
                children: [
                  for (final line in detail.lines)
                    _LineRow(
                      line: line,
                      onTap: () => ReceiptLineDetailSheet.show(context, line),
                    ),
                ],
              ),

              // Thông tin phiếu
              const ReceiptSectionHeader(title: 'Thông tin phiếu'),
              ReceiptGroupedCard(
                children: [
                  ReceiptKvRow(
                    label: 'Số chứng từ NCC',
                    value: h.supplierDocNo ?? '—',
                  ),
                  ReceiptKvRow(
                    label: 'Ngày nhập',
                    value: receiptDateLabel(h.businessDate),
                  ),
                  ReceiptKvRow(label: 'Người nhận', value: h.createdByName),
                  ReceiptKvRow(label: 'Kho nhập', value: h.warehouseName),
                ],
              ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomInset), // t7.css:1778
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(top: BorderSide(color: colors.borderDefault)),
          ),
          child: Row(
            children: [
              Expanded(
                child: VButton(
                  label: 'In phiếu',
                  variant: VButtonVariant.secondary,
                  fullWidth: true,
                  onPressed: onPrint,
                ),
              ),
              const SizedBox(width: 8), // t7.css:1782
              Expanded(
                child: VButton(
                  label: 'Chia sẻ',
                  variant: VButtonVariant.secondary,
                  fullWidth: true,
                  onPressed: onShare,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({required this.line, required this.onTap});

  final ReceiptDetailLine line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final offer = receiptOfferText(line);
    final lotLabel = line.isLotTracked ? '${line.lots.length} lô' : 'Không theo lô';

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52), // t7.css:1791
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10), // t7.css:1791
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.productName,
                      style: VTypography.bodyDefault.copyWith(
                        fontSize: 15,
                        height: 20 / 15, // t7.css:1797
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatQuantity(line.receivedQty)} ${line.unitName} · $lotLabel · ${MoneyFormatter.formatMinorPlain(line.landedUnitCost.round())} đ/${line.baseUom}',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 18 / 13, // t7.css:1798
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                    if (offer != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        offer,
                        style: VTypography.caption.copyWith(
                          fontSize: 12,
                          height: 16 / 12, // t7.css:1858
                          fontWeight: FontWeight.w600,
                          color: colors.textBrand,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${MoneyFormatter.formatMinorPlain(line.landedAmountVnd)} đ',
                style: VTypography.bodyDefault.copyWith(
                  fontFamily: VTypography.monoFontFamily,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  fontSize: 15,
                  height: 20 / 15, // t7.css:1795
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              VIcon(
                icon: VIcons.chevronRight,
                size: 18,
                color: colors.textMuted, // t7.css:1788
              ),
            ],
          ),
        ),
      ),
    );
  }
}
