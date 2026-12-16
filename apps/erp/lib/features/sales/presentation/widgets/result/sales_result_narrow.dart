import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/einvoice/data/einvoice_configuration_repository.dart';
import 'package:erp/features/einvoice/data/einvoice_repository.dart';
import 'package:erp/features/einvoice/data/i_invoice_document_exporter.dart';
import 'package:erp/features/einvoice/data/i_invoice_viewer_launcher.dart';
import 'package:erp/features/sales/logic/sales_draft_list_view.dart';
import 'package:erp/features/sales/logic/sales_result_view.dart';
import 'package:erp/features/sales/logic/sales_transaction_result_cubit.dart';
import 'package:erp/features/sales/logic/sales_transaction_result_state.dart';
import 'package:flutter/material.dart';

import '../../navigation/sales_typed_routes.dart';
import 'sales_result_einvoice_slot.dart';
import 'sales_result_receipt_actions.dart';

/// SG-07 Kết quả bán hàng — bố cục iPhone (< 1024), theo `result.js` + `t5.css:1821-1859`.
class SalesResultNarrow extends StatelessWidget {
  const SalesResultNarrow({
    super.key,
    required this.state,
    required this.cubit,
    required this.onViewOrderDetail,
    this.eInvoiceRepository,
    this.eInvoiceConfigurationRepository,
    this.viewerLauncher,
    this.documentExporter,
  });

  final SalesTransactionResultState state;
  final SalesTransactionResultCubit cubit;
  final VoidCallback onViewOrderDetail;
  final EInvoiceRepository? eInvoiceRepository;
  final EInvoiceConfigurationRepository? eInvoiceConfigurationRepository;
  final IInvoiceViewerLauncher? viewerLauncher;
  final IInvoiceDocumentExporter? documentExporter;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final order = state.order?.order;
    final orderNumber = order?.orderNumber ?? state.checkout?.salesOrderId ?? '-';
    // result.js:771: dải xanh iPhone chỉ hiện "<số đơn> · <ngày giờ>" (không kèm phương thức).
    final meta = resultMetaText(
      committedAt: state.order?.committedAt,
      payment: null,
    );
    final receiptStatus = state.receipt.status;
    final receiptBusy = receiptStatus == SalesReceiptOperationStatus.generating ||
        receiptStatus == SalesReceiptOperationStatus.printing ||
        receiptStatus == SalesReceiptOperationStatus.sharing;
    final receiptError = receiptStatus == SalesReceiptOperationStatus.error;
    final orderId = order?.salesOrderId ?? state.checkout?.salesOrderId;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20), // t5.css:1825
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OkStrip(
            meta: '$orderNumber · $meta',
            onViewOrderDetail: onViewOrderDetail,
          ),
          if (state.status == SalesTransactionResultStatus.partial) ...[
            const SizedBox(height: 12),
            const VBanner(
              status: VBannerStatus.warning,
              title: 'Một số dữ liệu liên quan đang chờ đồng bộ. Đơn hàng vẫn đã hoàn tất.',
            ),
          ],
          if (receiptError) ...[
            const SizedBox(height: 12),
            const VBanner(
              status: VBannerStatus.warning,
              title:
                  'Đơn hàng đã hoàn tất. Chưa thể tạo phiếu bán hàng. Không thanh toán hoặc tạo lại đơn.',
            ),
          ],
          const SizedBox(height: 12),
          _NarrowResultReceiptCard(state: state),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 4), // t5.css:1844
                  child: Text(
                    'Chứng từ & hóa đơn',
                    style: VTypography.caption.copyWith(
                      height: 16 / 12, // t5.css:1844
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
              if (!receiptError)
                GestureDetector(
                  key: const Key('btn_sg06_view_receipt'),
                  behavior: HitTestBehavior.opaque,
                  onTap: receiptBusy
                      ? null
                      : () => viewSalesReceipt(
                          context,
                          cubit,
                          open: (receipt) {
                            if (orderId == null) return;
                            SalesOrderPreviewRoute(
                              orderId: orderId,
                              $extra: receipt,
                            ).push(context);
                          },
                        ),
                  child: Opacity(
                    opacity: receiptBusy ? 0.45 : 1.0, // t5.css:2352
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        'Xem phiếu',
                        style: VTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.textBrand, // t5.css:1845
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (receiptError)
            _RegenerateReceiptRow(
              onTap: () => cubit.ensureReceipt(),
            )
          else
            Row(
              children: [
                Expanded(
                  child: _ReceiptActionTile(
                    tileKey: const Key('btn_sg06_print_receipt'),
                    icon: VIcons.printer,
                    title: 'In phiếu',
                    subtitle: _receiptSubtitle(receiptStatus, 'Phiếu bán hàng'),
                    busy: receiptBusy,
                    onTap: receiptBusy ? null : () => printSalesReceipt(context, cubit),
                  ),
                ),
                const SizedBox(width: 8), // t5.css:1846
                Expanded(
                  child: _ReceiptActionTile(
                    tileKey: const Key('btn_sg06_share_receipt'),
                    icon: VIcons.share2,
                    title: 'Gửi phiếu',
                    subtitle: _receiptSubtitle(receiptStatus, 'Qua ứng dụng khác'),
                    busy: receiptBusy,
                    onTap: receiptBusy ? null : () => shareSalesReceipt(context, cubit),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 12),
          SalesResultEInvoiceSlot(
            state: state,
            wide: false,
            eInvoiceRepository: eInvoiceRepository,
            eInvoiceConfigurationRepository: eInvoiceConfigurationRepository,
            viewerLauncher: viewerLauncher,
            documentExporter: documentExporter,
          ),
        ],
      ),
    );
  }

  String _receiptSubtitle(SalesReceiptOperationStatus status, String idleText) {
    return switch (status) {
      SalesReceiptOperationStatus.generating => 'Đang tạo phiếu…',
      SalesReceiptOperationStatus.printing => 'Đang in phiếu bán hàng',
      SalesReceiptOperationStatus.sharing => 'Đang chia sẻ phiếu bán hàng',
      SalesReceiptOperationStatus.activityWarning =>
        'Đã xử lý trên thiết bị, cần đồng bộ hoạt động',
      _ => idleText,
    };
  }
}

class _OkStrip extends StatelessWidget {
  const _OkStrip({
    required this.meta,
    required this.onViewOrderDetail,
  });

  final String meta;
  final VoidCallback onViewOrderDetail;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12), // t5.css:1831
      decoration: BoxDecoration(
        color: colors.successBg,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.primary), // t5.css:1831
      ),
      child: Row(
        children: [
          Container(
            width: 36, // t5.css:1832
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.primary,
              shape: BoxShape.circle,
            ),
            child: const VIcon(icon: VIcons.check, size: 20, color: Colors.white),
          ),
          const SizedBox(width: 12), // t5.css:1831
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Đã hoàn tất đơn',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.headingH4.copyWith(
                    fontSize: 17, // t5.css:1833
                    height: 22 / 17,
                    fontWeight: FontWeight.w700,
                    color: colors.textBrand,
                  ),
                ),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.caption.copyWith(
                    height: 16 / 12, // t5.css:1830
                    color: colors.textSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            key: const Key('btn_sg06_view_detail'),
            behavior: HitTestBehavior.opaque,
            onTap: onViewOrderDetail,
            child: Container(
              height: 32, // t5.css:1834
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: colors.primary),
              ),
              child: Text(
                'Chi tiết',
                style: VTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.textBrand,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NarrowResultReceiptCard extends StatelessWidget {
  const _NarrowResultReceiptCard({required this.state});

  final SalesTransactionResultState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final customer = state.order?.customer;
    final isWalkIn = customer == null;
    final phone = (customer?.phoneNumber ?? '').trim();
    final payment = state.payment;
    final totalMinor = payment?.orderTotal.amountMinor ??
        state.order?.order.total.amountMinor ??
        0;
    final cashMinor = payment?.originalOrder?.paidCash.amountMinor ?? 0;
    final bankMinor = payment?.originalOrder?.paidBank.amountMinor ?? 0;
    final paidMinor = payment?.paidTotal.amountMinor ?? 0;
    final outstandingMinor = payment?.outstandingTotal.amountMinor ?? 0;
    final dueAt = payment?.dueAt;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 12), // t5.css:1835
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 56, // t5.css:1836
            child: Row(
              children: [
                Container(
                  width: 40, // t5.css:1837
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isWalkIn ? colors.surface : colors.successBg,
                    shape: BoxShape.circle,
                    border: isWalkIn
                        ? Border.all(color: colors.primary) // t5.css:1838
                        : null,
                  ),
                  child: isWalkIn
                      ? VIcon(icon: VIcons.person, size: 20, color: colors.textBrand)
                      : Text(
                          draftInitials(customer.displayName),
                          style: VTypography.bodyDefault.copyWith(
                            fontSize: 14, // t5.css:1837
                            fontWeight: FontWeight.w700,
                            color: colors.textBrand,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isWalkIn ? 'Khách lẻ' : customer.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodyDefault.copyWith(
                          fontSize: 15, // t5.css:1829
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        phone.isEmpty ? 'Không có số điện thoại' : phone,
                        style: VTypography.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8), // t5.css:1839
            child: _DashedDivider(color: colors.borderStrong),
          ),
          _ResultLine(
            label: 'Tổng đơn',
            value: MoneyFormatter.formatMinor(totalMinor),
            isTotal: true,
          ),
          if (payment != null) ...[
            if (cashMinor > 0)
              _ResultLine(
                label: 'Tiền mặt',
                value: MoneyFormatter.formatMinor(cashMinor),
              ),
            if (bankMinor > 0)
              _ResultLine(
                label: 'Chuyển khoản',
                value: MoneyFormatter.formatMinor(bankMinor),
              ),
            _ResultLine(
              label: 'Đã thanh toán',
              value: MoneyFormatter.formatMinor(paidMinor),
            ),
            if (outstandingMinor > 0)
              _ResultLine(
                label: 'Còn phải thu',
                value: MoneyFormatter.formatMinor(outstandingMinor),
                isWarning: true,
              ),
            if (dueAt != null)
              _ResultLine(
                label: 'Hẹn thanh toán',
                value: VDateTime.date(dueAt),
              ),
          ],
        ],
      ),
    );
  }
}

class _ResultLine extends StatelessWidget {
  const _ResultLine({
    required this.label,
    required this.value,
    this.isTotal = false,
    this.isWarning = false,
  });

  final String label;
  final String value;
  final bool isTotal;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final valueColor = isWarning ? colors.warning : colors.textPrimary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4), // t5.css:1840
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              label,
              style: VTypography.bodyDefault.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: VTypography.bodyDefault.copyWith(
              fontSize: isTotal ? 17 : 14, // t5.css:1842
              fontWeight: (isTotal || isWarning) ? FontWeight.w700 : FontWeight.w600,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptActionTile extends StatelessWidget {
  const _ReceiptActionTile({
    required this.tileKey,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.busy,
    this.onTap,
  });

  final Key tileKey;
  final VIcons icon;
  final String title;
  final String subtitle;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return GestureDetector(
      key: tileKey,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Opacity(
        opacity: busy ? 0.6 : 1.0, // t5.css:1850
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), // t5.css:1847
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(VRadius.card),
            border: Border.all(color: colors.borderDefault),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (busy)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 3), // t5.css:1851
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else
                VIcon(icon: icon, size: 22, color: colors.textBrand), // t5.css:1847
              const SizedBox(height: 8), // t5.css:1848
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 15, // t5.css:1848
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VTypography.caption.copyWith(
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

class _RegenerateReceiptRow extends StatelessWidget {
  const _RegenerateReceiptRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return GestureDetector(
      key: const Key('row_sg06_regenerate_receipt'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56), // t5.css:1853
        padding: const EdgeInsets.fromLTRB(14, 8, 12, 8),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(VRadius.card),
          border: Border.all(color: colors.borderDefault),
        ),
        child: Row(
          children: [
            Container(
              width: 32, // t5.css:1854
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.successBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: VIcon(icon: VIcons.receiptText, size: 18, color: colors.textBrand),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tạo lại phiếu bán hàng',
                    style: VTypography.bodyDefault.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    'Không thể tạo phiếu, hãy thử lại',
                    style: VTypography.caption.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            VIcon(icon: VIcons.chevronRight, size: 18, color: colors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 4.0;
        const dashGap = 4.0;
        final count = (constraints.maxWidth / (dashWidth + dashGap)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => SizedBox(
              width: dashWidth,
              height: 1,
              child: DecoratedBox(decoration: BoxDecoration(color: color)),
            ),
          ),
        );
      },
    );
  }
}
