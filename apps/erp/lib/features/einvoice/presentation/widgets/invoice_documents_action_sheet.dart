import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../logic/order_einvoice_view.dart';
import '../support/order_einvoice_post_issue_copy.dart';
import 'einvoice_action_item.dart';
import 'einvoice_inline_error.dart';

export '../../logic/order_einvoice_view.dart' show InvoiceDocumentsSheetState;

/// Document action selected from [InvoiceDocumentsActionSheet].
enum InvoiceDocumentsAction { pdf, xml }

/// Async handler for PDF/XML actions; `true` means native handoff completed.
typedef InvoiceDocumentActionHandler = Future<bool> Function();

/// Shows the SG-06 / HD-10 invoice documents action sheet (narrow only — Q13).
Future<InvoiceDocumentsAction?> showInvoiceDocumentsActionSheet(
  BuildContext context, {
  InvoiceDocumentsSheetState state = InvoiceDocumentsSheetState.idle,
  Stream<InvoiceDocumentsSheetState>? states,
  InvoiceDocumentActionHandler? onSelectPdf,
  InvoiceDocumentActionHandler? onSelectXml,
  String? inlineError,
  Stream<String?>? inlineErrors,
}) {
  return showVBottomSheet<InvoiceDocumentsAction>(
    context: context,
    title: OrderEInvoicePostIssueCopy.documentsSheetTitle,
    semanticLabel: OrderEInvoicePostIssueCopy.documentsSheetTitle,
    child: StreamBuilder<InvoiceDocumentsSheetState>(
      initialData: state,
      stream: states,
      builder: (context, snapshot) => StreamBuilder<String?>(
        initialData: inlineError,
        stream: inlineErrors,
        builder: (context, errSnap) => InvoiceDocumentsActionSheet(
          state: snapshot.data ?? state,
          inlineError: errSnap.data,
          onSelectPdf: onSelectPdf,
          onSelectXml: onSelectXml,
        ),
      ),
    ),
  );
}

/// Action sheet to choose PDF or XML document retrieval (SG06-O01/O02/O03).
class InvoiceDocumentsActionSheet extends StatelessWidget {
  const InvoiceDocumentsActionSheet({
    super.key,
    this.state = InvoiceDocumentsSheetState.idle,
    this.inlineError,
    this.onSelectPdf,
    this.onSelectXml,
  });

  final InvoiceDocumentsSheetState state;
  final String? inlineError;
  final InvoiceDocumentActionHandler? onSelectPdf;
  final InvoiceDocumentActionHandler? onSelectXml;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    final isPdfLoading = state == InvoiceDocumentsSheetState.loadingPdf;
    final isXmlLoading = state == InvoiceDocumentsSheetState.loadingXml;
    final isBusy = isPdfLoading || isXmlLoading;
    final hasError = inlineError != null && inlineError!.trim().isNotEmpty;

    Future<void> selectPdf() async {
      final handler = onSelectPdf;
      if (handler == null) {
        Navigator.of(context).pop(InvoiceDocumentsAction.pdf);
        return;
      }

      final handedOff = await handler();
      if (handedOff && context.mounted) {
        Navigator.of(context).pop(InvoiceDocumentsAction.pdf);
      }
    }

    Future<void> selectXml() async {
      final handler = onSelectXml;
      if (handler == null) {
        Navigator.of(context).pop(InvoiceDocumentsAction.xml);
        return;
      }

      final handedOff = await handler();
      if (handedOff && context.mounted) {
        Navigator.of(context).pop(InvoiceDocumentsAction.xml);
      }
    }

    return Material(
      key: const Key('wgt_einvoice_documents'),
      color: colors.surface.withValues(alpha: 0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasError)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: EInvoiceInlineError(
                  wide: false,
                  message: inlineError!.trim(),
                ),
              ),
            EInvoiceActionItem(
              key: const Key('action_save_pdf'),
              icon: VIcons.file,
              title: OrderEInvoicePostIssueCopy.savePdfTitle,
              supportingText: OrderEInvoicePostIssueCopy.savePdfSupporting,
              loading: isPdfLoading,
              enabled: !isXmlLoading,
              onTap: isBusy ? null : () => unawaited(selectPdf()),
            ),
            EInvoiceActionItem(
              key: const Key('action_save_xml'),
              icon: VIcons.fileText,
              title: OrderEInvoicePostIssueCopy.saveXmlTitle,
              supportingText: OrderEInvoicePostIssueCopy.saveXmlSupporting,
              loading: isXmlLoading,
              enabled: !isPdfLoading,
              onTap: isBusy ? null : () => unawaited(selectXml()),
            ),
            const VGap.sm(),
          ],
        ),
      ),
    );
  }
}
