import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/einvoice/data/einvoice_configuration_repository.dart';
import 'package:erp/features/einvoice/data/einvoice_repository.dart';
import 'package:erp/features/einvoice/data/i_invoice_document_exporter.dart';
import 'package:erp/features/einvoice/data/i_invoice_viewer_launcher.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:erp/features/einvoice/presentation/widgets/order_einvoice_section.dart';
import 'package:erp/features/sales/logic/sales_transaction_result_state.dart';
import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';

import '../../support/order_einvoice_payable.dart';
import '../web/sales_web_doc_row.dart';
import 'sales_result_link_row.dart';

/// Slot dựng `OrderEInvoiceSection` (HD-06) và hàng dự phòng theo đúng khung khổ (T5-F9 Q2, Q3, Q26).
class SalesResultEInvoiceSlot extends StatelessWidget {
  const SalesResultEInvoiceSlot({
    super.key,
    required this.state,
    required this.wide,
    this.eInvoiceRepository,
    this.eInvoiceConfigurationRepository,
    this.viewerLauncher,
    this.documentExporter,
  });

  final SalesTransactionResultState state;
  final bool wide;
  final EInvoiceRepository? eInvoiceRepository;
  final EInvoiceConfigurationRepository? eInvoiceConfigurationRepository;
  final IInvoiceViewerLauncher? viewerLauncher;
  final IInvoiceDocumentExporter? documentExporter;

  Widget _buildRow(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool subtitleWarn,
    required String badgeLabel,
    required VComponentTone badgeTone,
    required VoidCallback? onTap,
  }) {
    final colors = context.vColors;
    if (wide) {
      return SalesWebDocRow(
        icon: VIcons.fileCheck,
        title: title,
        subtitle: subtitle,
        subtitleColor: subtitleWarn ? colors.warning : null,
        trailing: VBadge(label: badgeLabel, tone: badgeTone, isSmall: true),
        onTap: onTap,
      );
    }
    return SalesResultLinkRow(
      icon: VIcons.fileCheck,
      title: title,
      subtitle: subtitle,
      subtitleWarn: subtitleWarn,
      badgeLabel: badgeLabel,
      badgeTone: badgeTone,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = state.order?.order;
    final salesOrderId = order?.salesOrderId ?? state.checkout?.salesOrderId;
    final orderVersion = order?.version ?? state.checkout?.salesOrderVersion;
    final orderCode = order?.orderNumber;
    final customerLabel = state.order?.customer?.displayName;
    final originalTotalMinor = order?.total.amountMinor;
    final totalMinor = originalTotalMinor == null && state.payment?.orderTotal == null
        ? null
        : OrderEInvoicePayable.minor(
            originalTotalMinor: originalTotalMinor ?? 0,
            currentPayableMinor: state.payment?.orderTotal.amountMinor,
          );

    final resolvedRepository = eInvoiceRepository ??
        (GetIt.instance.isRegistered<EInvoiceRepository>()
            ? GetIt.instance<EInvoiceRepository>()
            : null);
    final resolvedConfigurationRepository = eInvoiceConfigurationRepository ??
        (GetIt.instance.isRegistered<EInvoiceConfigurationRepository>()
            ? GetIt.instance<EInvoiceConfigurationRepository>()
            : null);

    if (salesOrderId != null &&
        salesOrderId.isNotEmpty &&
        orderVersion != null &&
        orderCode != null &&
        orderCode.isNotEmpty &&
        resolvedRepository != null &&
        resolvedConfigurationRepository != null) {
      return OrderEInvoiceSection(
        key: const Key('sales_result_einvoice_section'),
        salesOrderId: salesOrderId,
        orderVersion: orderVersion,
        orderCode: orderCode,
        orderTotalFormatted:
            totalMinor == null ? null : MoneyFormatter.formatMinor(totalMinor),
        customerLabel: customerLabel,
        initialProjection: OrderInvoiceProjectionDto(
          salesOrderId: salesOrderId,
          issuanceDisplayState: IssuanceDisplayState.notIssued,
          actions: const [OrderInvoiceAction.issue],
        ),
        hasLoadedInitialProjection: false,
        repository: resolvedRepository,
        configurationRepository: resolvedConfigurationRepository,
        viewerLauncher: viewerLauncher,
        documentExporter: documentExporter,
        rowBuilder: (ctx, view, onTap) => _buildRow(
          ctx,
          title: view.title,
          subtitle: view.subtitle,
          subtitleWarn: view.subtitleWarn,
          badgeLabel: view.badgeLabel,
          badgeTone: view.badgeTone,
          onTap: onTap,
        ),
      );
    }

    return _buildRow(
      context,
      title: 'Hóa đơn điện tử',
      subtitle: 'Quản lý hóa đơn',
      subtitleWarn: false,
      badgeLabel: 'Chưa tải được',
      badgeTone: VComponentTone.warning,
      onTap: null,
    );
  }
}
