import 'package:erp/features/einvoice/data/einvoice_configuration_repository.dart';
import 'package:erp/features/einvoice/data/einvoice_repository.dart';
import 'package:erp/features/einvoice/data/i_invoice_document_exporter.dart';
import 'package:erp/features/einvoice/data/i_invoice_viewer_launcher.dart';
import 'package:erp/features/sales/logic/sales_compose_view.dart';
import 'package:erp/features/sales/logic/sales_transaction_result_cubit.dart';
import 'package:erp/features/sales/logic/sales_transaction_result_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'result/sales_result_narrow.dart';
import 'result/sales_result_wide.dart';
import 'sales_result_failure_view.dart';
import 'sales_result_loading_view.dart';

class SalesTransactionResultBody extends StatelessWidget {
  const SalesTransactionResultBody({
    super.key,
    required this.onViewOrderDetail,
    this.onGoHome,
    this.onCreateNewOrder,
    this.eInvoiceRepository,
    this.eInvoiceConfigurationRepository,
    this.viewerLauncher,
    this.documentExporter,
    this.receiptPreview,
  });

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
    final wide = composeUsesWebLayout(MediaQuery.sizeOf(context));
    return BlocBuilder<SalesTransactionResultCubit, SalesTransactionResultState>(
      builder: (context, state) {
        final cubit = context.read<SalesTransactionResultCubit>();
        if (wide) {
          return SalesResultWide(
            state: state,
            cubit: cubit,
            onViewOrderDetail: onViewOrderDetail,
            onGoHome: onGoHome,
            onCreateNewOrder: onCreateNewOrder,
            eInvoiceRepository: eInvoiceRepository,
            eInvoiceConfigurationRepository: eInvoiceConfigurationRepository,
            viewerLauncher: viewerLauncher,
            documentExporter: documentExporter,
            receiptPreview: receiptPreview,
          );
        }

        // Q13: uncertain hiện khung đang tải thay vì phiếu rỗng.
        if (state.status == SalesTransactionResultStatus.loading ||
            state.status == SalesTransactionResultStatus.initial ||
            state.status == SalesTransactionResultStatus.uncertain) {
          return const SalesResultLoadingView();
        }
        if (state.status == SalesTransactionResultStatus.failure) {
          return SalesResultFailureView(
            message: 'Đơn đã được tạo. Thử tải lại và không thanh toán lại.',
            onRetry: cubit.retryLoad,
          );
        }

        return SalesResultNarrow(
          state: state,
          cubit: cubit,
          onViewOrderDetail: onViewOrderDetail,
          eInvoiceRepository: eInvoiceRepository,
          eInvoiceConfigurationRepository: eInvoiceConfigurationRepository,
          viewerLauncher: viewerLauncher,
          documentExporter: documentExporter,
        );
      },
    );
  }
}
