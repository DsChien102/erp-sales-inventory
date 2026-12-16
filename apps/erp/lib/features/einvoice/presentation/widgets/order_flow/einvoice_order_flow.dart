import 'package:flutter/material.dart';

import '../../../data/models.dart';
import '../../../logic/order_einvoice_view.dart';
import '../../../logic/order_invoice_delivery_cubit.dart';
import '../invoice_documents_action_sheet.dart';
import '../issue_invoice_confirmation_sheet.dart';
import '../post_issue_einvoice_action_sheet.dart';
import '../pre_issue_einvoice_action_sheet.dart';
import '../resend_invoice_sheet.dart';
import '../send_invoice_sheet.dart';

/// Unified narrow/wide launchers for HD-07 … HD-12 (Q4).
abstract final class EInvoiceOrderFlow {
  static Future<PreIssueAction?> showPreIssue(
    BuildContext context, {
    required PreIssueSheetState state,
    Stream<PreIssueSheetState>? states,
    VoidCallback? onPreview,
    required String orderCode,
    String? orderTotalFormatted,
    String? customerLabel,
  }) =>
      showPreIssueEInvoiceActionSheet(
        context,
        state: state,
        states: states,
        onPreview: onPreview,
        orderCode: orderCode,
        orderTotalFormatted: orderTotalFormatted,
        customerLabel: customerLabel,
      );

  static Future<bool> showConfirm(
    BuildContext context, {
    required IssueInvoiceConfirmationSummary summary,
  }) =>
      showIssueInvoiceConfirmationSheet(context, summary: summary);

  static Future<PostIssueAction?> showPostIssue(
    BuildContext context, {
    required PostIssueSheetState state,
    Stream<PostIssueSheetState>? states,
    VoidCallback? onViewOfficial,
    required String orderCode,
    String? orderTotalFormatted,
    String? customerLabel,
    String? invoiceNumber,
    String? invoiceSeries,
    DateTime? issuedAt,
    InvoiceDocumentsSheetState documentsState = InvoiceDocumentsSheetState.idle,
    Stream<InvoiceDocumentsSheetState>? documentsStates,
    VoidCallback? onDownloadPdf,
    VoidCallback? onDownloadXml,
    String? inlineError,
    Stream<String?>? inlineErrors,
  }) =>
      showPostIssueEInvoiceActionSheet(
        context,
        state: state,
        states: states,
        onViewOfficial: onViewOfficial,
        orderCode: orderCode,
        orderTotalFormatted: orderTotalFormatted,
        customerLabel: customerLabel,
        invoiceNumber: invoiceNumber,
        invoiceSeries: invoiceSeries,
        issuedAt: issuedAt,
        documentsState: documentsState,
        documentsStates: documentsStates,
        onDownloadPdf: onDownloadPdf,
        onDownloadXml: onDownloadXml,
        inlineError: inlineError,
        inlineErrors: inlineErrors,
      );

  static Future<InvoiceDocumentsAction?> showDocuments(
    BuildContext context, {
    required InvoiceDocumentsSheetState state,
    Stream<InvoiceDocumentsSheetState>? states,
    InvoiceDocumentActionHandler? onSelectPdf,
    InvoiceDocumentActionHandler? onSelectXml,
    String? inlineError,
    Stream<String?>? inlineErrors,
  }) =>
      showInvoiceDocumentsActionSheet(
        context,
        state: state,
        states: states,
        onSelectPdf: onSelectPdf,
        onSelectXml: onSelectXml,
        inlineError: inlineError,
        inlineErrors: inlineErrors,
      );

  static Future<bool?> showSend(
    BuildContext context, {
    required OrderInvoiceDeliveryCubit cubit,
    required SendInvoiceSheetContextDto sheetContext,
    required String orderCode,
    String? invoiceNumber,
    String? customerLabel,
  }) =>
      showOrderInvoiceSendSheet(
        context,
        cubit: cubit,
        sheetContext: sheetContext,
        orderCode: orderCode,
        invoiceNumber: invoiceNumber,
        customerLabel: customerLabel,
      );

  static Future<bool?> showResend(
    BuildContext context, {
    required OrderInvoiceDeliveryCubit cubit,
    required SendInvoiceSheetContextDto sheetContext,
    required void Function(BuildContext sheetContext) onViewHistory,
    required String orderCode,
    String? invoiceNumber,
    String? customerLabel,
  }) =>
      showOrderInvoiceResendSheet(
        context,
        cubit: cubit,
        sheetContext: sheetContext,
        onViewHistory: onViewHistory,
        orderCode: orderCode,
        invoiceNumber: invoiceNumber,
        customerLabel: customerLabel,
      );
}
