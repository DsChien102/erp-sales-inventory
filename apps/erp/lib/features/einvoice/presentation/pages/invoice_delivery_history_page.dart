import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/einvoice/data/einvoice_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/invoice_delivery_history_cubit.dart';
import '../../logic/invoice_delivery_history_state.dart';
import '../support/order_invoice_delivery_copy.dart';
import '../widgets/invoice_delivery_history_view.dart';

/// Full-screen SG07-D01 / HD-13 delivery history host (authoritative query).
class InvoiceDeliveryHistoryPage extends StatelessWidget {
  const InvoiceDeliveryHistoryPage({
    super.key,
    required this.salesOrderId,
    required this.repository,
    this.orderCode,
    this.invoiceNumber,
  });

  final String salesOrderId;
  final EInvoiceRepository repository;
  final String? orderCode;
  final String? invoiceNumber;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InvoiceDeliveryHistoryCubit(
        salesOrderId: salesOrderId,
        repository: repository,
      )..load(),
      child: _InvoiceDeliveryHistoryPageBody(
        orderCode: orderCode,
        invoiceNumber: invoiceNumber,
      ),
    );
  }
}

class _InvoiceDeliveryHistoryPageBody extends StatelessWidget {
  const _InvoiceDeliveryHistoryPageBody({
    this.orderCode,
    this.invoiceNumber,
  });

  final String? orderCode;
  final String? invoiceNumber;

  @override
  Widget build(BuildContext context) {
    return VPageScaffold(
      title: OrderInvoiceDeliveryCopy.historyPageTitle,
      showBackButton: true,
      body: BlocBuilder<InvoiceDeliveryHistoryCubit, InvoiceDeliveryHistoryState>(
        builder: (context, state) {
          return InvoiceDeliveryHistoryView(
            state: state,
            orderCode: orderCode,
            invoiceNumber: invoiceNumber,
            onRetry: () => context.read<InvoiceDeliveryHistoryCubit>().load(),
          );
        },
      ),
    );
  }
}
