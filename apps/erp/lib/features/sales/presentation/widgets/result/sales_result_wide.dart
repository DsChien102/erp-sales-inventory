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

import '../sales_result_failure_view.dart';
import '../sales_result_loading_view.dart';
import '../web/sales_web_panel.dart';
import 'package:erp/core/widgets/web_list/web_list.dart';
import 'sales_receipt_dialog.dart';
import 'sales_result_einvoice_slot.dart';
import 'sales_result_receipt_actions.dart';

/// SG-07 Kết quả bán hàng — bố cục web (≥ 1024), theo `result-web.js` + `t5.css:1190-1237`.
class SalesResultWide extends StatelessWidget {
  const SalesResultWide({
    super.key,
    required this.state,
    required this.cubit,
    required this.onViewOrderDetail,
    this.onGoHome,
    this.onCreateNewOrder,
    this.eInvoiceRepository,
    this.eInvoiceConfigurationRepository,
    this.viewerLauncher,
    this.documentExporter,
    this.receiptPreview,
  });

  final SalesTransactionResultState state;
  final SalesTransactionResultCubit cubit;
  final VoidCallback onViewOrderDetail;
  final VoidCallback? onGoHome;
  final VoidCallback? onCreateNewOrder;
  final EInvoiceRepository? eInvoiceRepository;
  final EInvoiceConfigurationRepository? eInvoiceConfigurationRepository;
  final IInvoiceViewerLauncher? viewerLauncher;
  final IInvoiceDocumentExporter? documentExporter;
  final WidgetBuilder? receiptPreview;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isLoading = state.status == SalesTransactionResultStatus.initial ||
        state.status == SalesTransactionResultStatus.loading ||
        state.status == SalesTransactionResultStatus.uncertain;
    final isFailure = state.status == SalesTransactionResultStatus.failure;

    return ColoredBox(
      color: colors.background,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24), // t5.css:1213
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const WebListPageHead(
              dense: true,
              title: 'Kết quả bán hàng',
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32), // t5.css:1213
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600), // t5.css:1214
                  child: SalesWebPanel(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(VRadius.card),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (isLoading)
                            const SizedBox(
                              height: 360, // t5.css:1229
                              child: SalesResultLoadingView(),
                            )
                          else if (isFailure)
                            Padding(
                              padding: const EdgeInsets.all(32), // t5.css:1229
                              child: SalesResultFailureView(
                                message:
                                    'Đơn đã được tạo. Thử tải lại và không thanh toán lại.',
                                onRetry: cubit.retryLoad,
                              ),
                            )
                          else
                            _WideSlipBody(
                              state: state,
                              cubit: cubit,
                              onViewOrderDetail: onViewOrderDetail,
                              eInvoiceRepository: eInvoiceRepository,
                              eInvoiceConfigurationRepository:
                                  eInvoiceConfigurationRepository,
                              viewerLauncher: viewerLauncher,
                              documentExporter: documentExporter,
                              receiptPreview: receiptPreview,
                            ),
                          _WideFoot(
                            isFailure: isFailure,
                            onGoHome: onGoHome,
                            onCreateNewOrder: onCreateNewOrder,
                            onRetryLoad: cubit.retryLoad,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WideSlipBody extends StatelessWidget {
  const _WideSlipBody({
    required this.state,
    required this.cubit,
    required this.onViewOrderDetail,
    this.eInvoiceRepository,
    this.eInvoiceConfigurationRepository,
    this.viewerLauncher,
    this.documentExporter,
    this.receiptPreview,
  });

  final SalesTransactionResultState state;
  final SalesTransactionResultCubit cubit;
  final VoidCallback onViewOrderDetail;
  final EInvoiceRepository? eInvoiceRepository;
  final EInvoiceConfigurationRepository? eInvoiceConfigurationRepository;
  final IInvoiceViewerLauncher? viewerLauncher;
  final IInvoiceDocumentExporter? documentExporter;
  final WidgetBuilder? receiptPreview;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final order = state.order?.order;
    final orderNumber = order?.orderNumber ?? state.checkout?.salesOrderId ?? '-';
    final meta = resultMetaText(
      committedAt: state.order?.committedAt,
      payment: state.payment,
    );
    final customer = state.order?.customer;
    final isWalkIn = customer == null;
    final phone = (customer?.phoneNumber ?? '').trim();
    final payment = state.payment;
    final totalMinor = payment?.orderTotal.amountMinor ??
        order?.total.amountMinor ??
        0;
    final paidMinor = payment?.paidTotal.amountMinor ?? 0;
    final outstandingMinor = payment?.outstandingTotal.amountMinor ?? 0;
    final receiptStatus = state.receipt.status;
    final receiptError = receiptStatus == SalesReceiptOperationStatus.error;
    final linesSum = state.lines.fold<int>(
      0,
      (sum, line) => sum + line.lineTotal.amountMinor,
    );
    final showLines = state.lines.isNotEmpty && linesSum == totalMinor;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top green banner
        Container(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 18), // t5.css:1215
          color: colors.successBg,
          child: Column(
            children: [
              Container(
                width: 56, // t5.css:1192
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                ),
                child: const VIcon(
                  icon: VIcons.success,
                  size: 30, // t5.css:1193
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10), // t5.css:1216
              Text(
                'Đã hoàn tất đơn',
                style: VTypography.headingH2.copyWith(
                  fontSize: 22, // t5.css:1216
                  height: 30 / 22,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 2), // t5.css:1217
              Text(
                'Đơn $orderNumber',
                style: VTypography.headingH4Mono.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 2), // t5.css:1218
              Text(
                meta,
                style: VTypography.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        // Customer + Xem chi tiết đơn
        _WideSection(
          child: Row(
            children: [
              if (isWalkIn)
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.primary),
                  ),
                  child: VIcon(icon: VIcons.person, size: 18, color: colors.textBrand),
                )
              else
                WebListAvatar(initials: draftInitials(customer.displayName)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isWalkIn ? 'Khách lẻ' : customer.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodyDefault.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      phone.isEmpty ? 'Không có số điện thoại' : phone,
                      style: VTypography.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                key: const Key('btn_sg06_view_detail'),
                onPressed: onViewOrderDetail,
                iconAlignment: IconAlignment.end,
                icon: VIcon(
                  icon: VIcons.chevronRight,
                  size: 16, // t5.css:1328
                  color: colors.textBrand,
                ),
                label: Text(
                  'Xem chi tiết đơn',
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textBrand,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (state.status == SalesTransactionResultStatus.partial || receiptError)
          _WideSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.status == SalesTransactionResultStatus.partial)
                  const VBanner(
                    status: VBannerStatus.warning,
                    title:
                        'Một số dữ liệu liên quan đang chờ đồng bộ. Đơn hàng vẫn đã hoàn tất.',
                  ),
                if (state.status == SalesTransactionResultStatus.partial && receiptError)
                  const SizedBox(height: 8), // t5.css:1225
                if (receiptError)
                  const VBanner(
                    status: VBannerStatus.warning,
                    title:
                        'Đơn hàng đã hoàn tất. Chưa thể tạo phiếu bán hàng. Không thanh toán hoặc tạo lại đơn.',
                  ),
              ],
            ),
          ),
        // Lines + sums
        _WideSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showLines) ...[
                for (var i = 0; i < state.lines.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8), // t5.css:1234
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.lines[i].product.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: VTypography.bodyDefault.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colors.textPrimary,
                              ),
                            ),
                            Text(
                              '${_qtyLabel(state.lines[i].quantity.quantityMicros)} × ${MoneyFormatter.formatMinor(state.lines[i].unitPrice.amountMinor)}',
                              style: VTypography.bodySmallMono.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        MoneyFormatter.formatMinor(state.lines[i].lineTotal.amountMinor),
                        style: VTypography.bodyDefaultMono.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12), // t5.css:1157
                  child: Divider(height: 1, thickness: 1, color: colors.borderDefault),
                ),
              ],
              SalesWebKvRow(
                label: 'Tổng đơn',
                value: MoneyFormatter.formatMinor(totalMinor),
                emphasized: true,
                valueColor: context.vColors.textBrand, // t5.css:1222
                labelColor: context.vColors.textBrand,
              ),
              if (payment != null) ...[
                SalesWebKvRow(
                  label: 'Đã thanh toán',
                  value: MoneyFormatter.formatMinor(paidMinor),
                ),
                if (outstandingMinor > 0)
                  SalesWebKvRow(
                    label: 'Còn phải thu',
                    value: MoneyFormatter.formatMinor(outstandingMinor),
                    valueColor: colors.warning,
                    emphasized: true,
                  ),
              ],
            ],
          ),
        ),
        // Documents section
        _WideSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Chứng từ & hóa đơn',
                style: VTypography.bodyDefault.copyWith(
                  fontWeight: FontWeight.w700, // t5.css:1226
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              _WideReceiptRow(
                state: state,
                cubit: cubit,
                preview: receiptPreview,
              ),
              const SizedBox(height: 8),
              SalesResultEInvoiceSlot(
                state: state,
                wide: true,
                eInvoiceRepository: eInvoiceRepository,
                eInvoiceConfigurationRepository: eInvoiceConfigurationRepository,
                viewerLauncher: viewerLauncher,
                documentExporter: documentExporter,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _qtyLabel(int quantityMicros) {
    final whole = quantityMicros ~/ 1000000;
    if (quantityMicros % 1000000 == 0) return '$whole';
    return (quantityMicros / 1000000).toString();
  }
}

class _WideSection extends StatelessWidget {
  const _WideSection({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14), // t5.css:1219
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: child,
    );
  }
}

class _WideReceiptRow extends StatelessWidget {
  const _WideReceiptRow({
    required this.state,
    required this.cubit,
    this.preview,
  });

  final SalesTransactionResultState state;
  final SalesTransactionResultCubit cubit;
  final WidgetBuilder? preview;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final status = state.receipt.status;
    final busy = status == SalesReceiptOperationStatus.generating ||
        status == SalesReceiptOperationStatus.printing ||
        status == SalesReceiptOperationStatus.sharing;
    final isError = status == SalesReceiptOperationStatus.error;
    final subtitle = switch (status) {
      SalesReceiptOperationStatus.generating => 'Đang tạo phiếu bán hàng',
      SalesReceiptOperationStatus.printing => 'Đang in phiếu bán hàng',
      SalesReceiptOperationStatus.sharing => 'Đang chia sẻ phiếu bán hàng',
      SalesReceiptOperationStatus.activityWarning =>
        'Đã xử lý trên thiết bị, cần đồng bộ hoạt động',
      SalesReceiptOperationStatus.error => 'Không thể tạo phiếu, hãy thử lại',
      _ => 'Xem, in hoặc gửi phiếu cho khách',
    };

    final buttonsWidget = busy
        ? const SizedBox(
            width: 40, // t5.css:1228
            height: 34,
            child: Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
        : isError
        ? _MiniActionButton(
            buttonKey: const Key('btn_sg06_retry_receipt'),
            icon: VIcons.refresh,
            label: 'Thử lại',
            onTap: () => cubit.ensureReceipt(),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MiniActionButton(
                buttonKey: const Key('btn_sg06_view_receipt'),
                icon: VIcons.visibility,
                label: 'Xem phiếu',
                onTap: () => viewSalesReceipt(
                  context,
                  cubit,
                  open: (receipt) {
                    showSalesReceiptDialog(
                      context,
                      document: receipt.document,
                      onPrint: () => printSalesReceipt(context, cubit),
                      onShare: () => shareSalesReceipt(context, cubit),
                      preview: preview,
                    );
                  },
                ),
              ),
              const SizedBox(width: 6), // t5.css:1207
              _MiniActionButton(
                buttonKey: const Key('btn_sg06_print_receipt'),
                icon: VIcons.printer,
                label: 'In phiếu',
                onTap: () => printSalesReceipt(context, cubit),
              ),
              const SizedBox(width: 6),
              _MiniActionButton(
                buttonKey: const Key('btn_sg06_share_receipt'),
                icon: VIcons.share2,
                label: 'Chia sẻ phiếu',
                onTap: () => shareSalesReceipt(context, cubit),
              ),
            ],
          );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40, // t5.css:1200
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: VColors.neutral150,
              borderRadius: BorderRadius.circular(VRadius.input),
            ),
            child: VIcon(
              icon: VIcons.receiptText,
              size: 20, // t5.css:1201
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(width: 12), // t5.css:1197
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isError ? 'Tạo lại phiếu bán hàng' : 'Phiếu bán hàng',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: 0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: buttonsWidget,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniActionButton extends StatelessWidget {
  const _MiniActionButton({
    required this.buttonKey,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Key buttonKey;
  final VIcons icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return GestureDetector(
      key: buttonKey,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 34, // t5.css:1208
        padding: const EdgeInsets.symmetric(horizontal: 8), // t5.css:1208
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(VRadius.button),
          border: Border.all(color: colors.borderStrong),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            VIcon(icon: icon, size: 15, color: colors.textPrimary), // t5.css:1210
            const SizedBox(width: 4), // t5.css:1208
            Text(
              label,
              style: VTypography.bodySmall.copyWith(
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

class _WideFoot extends StatelessWidget {
  const _WideFoot({
    required this.isFailure,
    this.onGoHome,
    this.onCreateNewOrder,
    required this.onRetryLoad,
  });

  final bool isFailure;
  final VoidCallback? onGoHome;
  final VoidCallback? onCreateNewOrder;
  final VoidCallback onRetryLoad;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14), // t5.css:1223
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(
            height: 44, // t5.css:1211
            child: VButton(
              key: const Key('btn_sg06_home'),
              label: 'Về trang chủ',
              variant: VButtonVariant.secondary,
              tone: VComponentTone.success,
              onPressed: onGoHome,
            ),
          ),
          const SizedBox(width: 8), // t5.css:1223
          SizedBox(
            height: 44,
            child: isFailure
                ? VButton(
                    key: const Key('btn_sg06_new_order'),
                    label: 'Thử tải lại',
                    tone: VComponentTone.danger,
                    onPressed: onRetryLoad,
                  )
                : VButton(
                    key: const Key('btn_sg06_new_order'),
                    label: 'Tạo đơn mới',
                    leading: VIcons.add,
                    tone: VComponentTone.success,
                    onPressed: onCreateNewOrder,
                  ),
          ),
        ],
      ),
    );
  }
}
