import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../logic/order_einvoice_view.dart';
import '../support/order_einvoice_post_issue_copy.dart';
import 'einvoice_action_item.dart';
import 'einvoice_inline_error.dart';
import 'web/einvoice_dialog_frame.dart';
import 'web/einvoice_steps.dart';

export '../../logic/order_einvoice_view.dart' show PostIssueSheetState;

/// Actions returned by [showPostIssueEInvoiceActionSheet].
enum PostIssueAction { viewOfficial, documents, send }

/// Shows the post-issue E-Invoice sheet (narrow) or 600px dialog (wide, with HD-10 merged).
Future<PostIssueAction?> showPostIssueEInvoiceActionSheet(
  BuildContext context, {
  PostIssueSheetState state = const PostIssueSheetState(),
  Stream<PostIssueSheetState>? states,
  VoidCallback? onViewOfficial,
  String orderCode = '',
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
}) {
  final wide = einvoiceUsesWebLayout(MediaQuery.sizeOf(context));
  Widget buildBody(BuildContext ctx) => StreamBuilder<PostIssueSheetState>(
        initialData: state,
        stream: states,
        builder: (context, postSnap) {
          final currentPost = postSnap.data ?? state;
          return StreamBuilder<String?>(
            initialData: inlineError,
            stream: inlineErrors,
            builder: (context, errSnap) {
              final currentErr = errSnap.data;
              if (!wide) {
                return PostIssueEInvoiceActionSheet(
                  state: currentPost,
                  inlineError: currentErr,
                  onViewOfficial: onViewOfficial,
                );
              }
              return StreamBuilder<InvoiceDocumentsSheetState>(
                initialData: documentsState,
                stream: documentsStates,
                builder: (context, docSnap) => PostIssueEInvoiceDialogBody(
                  state: currentPost,
                  documentsState: docSnap.data ?? documentsState,
                  orderCode: orderCode,
                  orderTotalFormatted: orderTotalFormatted,
                  customerLabel: customerLabel,
                  invoiceNumber: invoiceNumber,
                  invoiceSeries: invoiceSeries,
                  issuedAt: issuedAt,
                  inlineError: currentErr,
                  onViewOfficial: onViewOfficial,
                  onDownloadPdf: onDownloadPdf,
                  onDownloadXml: onDownloadXml,
                ),
              );
            },
          );
        },
      );

  if (wide) {
    return showEInvoiceDialog<PostIssueAction>(
      context,
      maxWidth: 600, // einvoice.css:76
      builder: buildBody,
    );
  }
  return showVBottomSheet<PostIssueAction>(
    context: context,
    title: OrderEInvoicePostIssueCopy.sheetTitle,
    semanticLabel: OrderEInvoicePostIssueCopy.sheetTitle,
    child: buildBody(context),
  );
}

/// Narrow HD-09 post-issue sheet keeping legacy card layout with updated copy (Q12).
class PostIssueEInvoiceActionSheet extends StatelessWidget {
  const PostIssueEInvoiceActionSheet({
    super.key,
    this.state = const PostIssueSheetState(),
    this.inlineError,
    this.onViewOfficial,
    this.onSelectAction,
  });

  final PostIssueSheetState state;
  final String? inlineError;
  final VoidCallback? onViewOfficial;
  final ValueChanged<PostIssueAction>? onSelectAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final sendView = postIssueSendView(state, wide: false);

    void select(PostIssueAction action) {
      if (onSelectAction != null) {
        onSelectAction!(action);
      } else {
        Navigator.of(context).pop(action);
      }
    }

    final isActionsEnabled = !state.isOfficialViewLoading;
    final hasError = inlineError != null && inlineError!.trim().isNotEmpty;

    return Material(
      key: const Key('wgt_einvoice_post_issue'),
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
              key: const Key('action_view_official'),
              icon: VIcons.visibility,
              title: OrderEInvoicePostIssueCopy.viewOfficialTitle,
              supportingText: OrderEInvoicePostIssueCopy.viewOfficialSupporting,
              enabled: true,
              loading: state.isOfficialViewLoading,
              onTap: state.isOfficialViewLoading ? null : onViewOfficial,
            ),
            EInvoiceActionItem(
              key: const Key('action_documents'),
              icon: VIcons.fileCheck,
              title: OrderEInvoicePostIssueCopy.documentsTitle,
              supportingText: OrderEInvoicePostIssueCopy.documentsSupporting,
              enabled: isActionsEnabled,
              onTap: isActionsEnabled
                  ? () => select(PostIssueAction.documents)
                  : null,
            ),
            EInvoiceActionItem(
              key: const Key('action_send'),
              icon: VIcons.send,
              title: OrderEInvoicePostIssueCopy.sendTitle,
              supportingText: sendView.subtitle,
              badge: VBadge(
                label: sendView.badgeLabel,
                tone: sendView.badgeTone,
              ),
              enabled: sendView.interactive,
              onTap: sendView.interactive
                  ? () => select(PostIssueAction.send)
                  : null,
            ),
            const VGap.sm(),
          ],
        ),
      ),
    );
  }
}

/// Web HD-09 dialog body (600px, HD-10 merged as icon buttons, einvoice-web.js:85-128).
class PostIssueEInvoiceDialogBody extends StatelessWidget {
  const PostIssueEInvoiceDialogBody({
    super.key,
    this.state = const PostIssueSheetState(),
    this.documentsState = InvoiceDocumentsSheetState.idle,
    this.orderCode = '',
    this.orderTotalFormatted,
    this.customerLabel,
    this.invoiceNumber,
    this.invoiceSeries,
    this.issuedAt,
    this.inlineError,
    this.onViewOfficial,
    this.onDownloadPdf,
    this.onDownloadXml,
    this.onSelectSend,
    this.onClose,
  });

  final PostIssueSheetState state;
  final InvoiceDocumentsSheetState documentsState;
  final String orderCode;
  final String? orderTotalFormatted;
  final String? customerLabel;
  final String? invoiceNumber;
  final String? invoiceSeries;
  final DateTime? issuedAt;
  final String? inlineError;
  final VoidCallback? onViewOfficial;
  final VoidCallback? onDownloadPdf;
  final VoidCallback? onDownloadXml;
  final VoidCallback? onSelectSend;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final sendView = postIssueSendView(state, wide: true);

    final isPdfLoading = documentsState == InvoiceDocumentsSheetState.loadingPdf;
    final isXmlLoading = documentsState == InvoiceDocumentsSheetState.loadingXml;
    final isDocsBusy = isPdfLoading || isXmlLoading;
    final isBusy = state.isOfficialViewLoading || isDocsBusy;

    final sendDone =
        state.deliveryStatus == DeliveryDisplayState.sent &&
        !state.isDeliveryPending;
    final isSending = state.deliveryStatus == DeliveryDisplayState.sending;

    final cleanCustomer = (customerLabel ?? '').trim().isEmpty
        ? 'Khách lẻ'
        : customerLabel!.trim();
    final ref = orderCode.trim().isEmpty ? '' : orderRef(orderCode);
    final total = (orderTotalFormatted ?? '').trim();

    final hasError = inlineError != null && inlineError!.trim().isNotEmpty;

    final metaParts = _buildMetaParts(
      colors,
      number: invoiceNumber,
      series: invoiceSeries,
      issuedAt: issuedAt,
    );

    final sendSubColor = switch (sendView.subtitleTone) {
      VComponentTone.danger => colors.danger, // einvoice.css:81
      VComponentTone.warning => colors.warning, // einvoice.css:56
      _ => colors.textSecondary,
    };

    return KeyedSubtree(
      key: const Key('wgt_einvoice_post_issue'),
      child: EInvoiceDialogFrame(
        title: OrderEInvoicePostIssueCopy.sheetTitle,
        maxWidth: 600, // einvoice.css:76
        onClose: onClose,
        subtitle: EInvoiceDialogContextText(
          parts: [
            if (ref.isNotEmpty) (text: ref, mono: true),
            if (ref.isNotEmpty && total.isNotEmpty) (text: ' · ', mono: false),
            if (total.isNotEmpty) (text: total, mono: true),
            if (ref.isNotEmpty || total.isNotEmpty) (text: ' · ', mono: false),
            (text: cleanCustomer, mono: false),
          ],
        ),
        badge: const VBadge(
          label: 'Đã phát hành',
          tone: VComponentTone.success,
        ),
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasError)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: EInvoiceInlineError(
                  wide: true,
                  title: 'Không thực hiện được',
                  message: inlineError!.trim(),
                ),
              ),
            EInvoiceStepList(
              steps: [
                EInvoiceStep(
                  dotState: EInvoiceStepDotState.done,
                  title: 'Đã phát hành',
                  subtitle: metaParts,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      EInvoiceWebButton(
                        key: const Key('action_view_official'),
                        label: state.isOfficialViewLoading
                            ? 'Đang mở'
                            : 'Xem hóa đơn',
                        variant: VButtonVariant.secondary,
                        icon: VIcons.visibility,
                        isLoading: state.isOfficialViewLoading,
                        onPressed: isBusy ? null : onViewOfficial,
                      ),
                      const SizedBox(width: 8), // einvoice.css:78
                      _DocIconButton(
                        key: const Key('action_save_pdf'),
                        label: 'Lưu bản PDF',
                        icon: VIcons.download,
                        loading: isPdfLoading,
                        enabled: !isBusy || isPdfLoading,
                        onPressed: isBusy ? null : onDownloadPdf,
                      ),
                      const SizedBox(width: 8), // einvoice.css:78
                      _DocIconButton(
                        key: const Key('action_save_xml'),
                        label: 'Lưu tệp XML',
                        icon: VIcons.fileText,
                        loading: isXmlLoading,
                        enabled: !isBusy || isXmlLoading,
                        onPressed: isBusy ? null : onDownloadXml,
                      ),
                    ],
                  ),
                ),
                EInvoiceStep(
                  dotState: sendDone
                      ? EInvoiceStepDotState.done
                      : EInvoiceStepDotState.current,
                  number: sendDone ? null : 2,
                  title: OrderEInvoicePostIssueCopy.sendTitle,
                  titleTrailing: VBadge(
                    label: sendView.badgeLabel,
                    tone: sendView.badgeTone,
                    isSmall: true,
                  ),
                  subtitle: Text(
                    sendView.subtitle,
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 20 / 13,
                      fontWeight: FontWeight.w400, // einvoice.css:55
                      color: sendSubColor,
                    ),
                  ),
                  trailing: EInvoiceWebButton(
                    key: const Key('action_send'),
                    label: isSending ? 'Đang gửi' : sendView.actionLabel,
                    height: 32, // einvoice.css:84
                    variant: (sendView.isResend &&
                            state.deliveryStatus == DeliveryDisplayState.sent)
                        ? VButtonVariant.secondary
                        : VButtonVariant.primary,
                    icon: VIcons.send,
                    isLoading: isSending,
                    onPressed: (isBusy || !sendView.interactive)
                        ? null
                        : (onSelectSend ??
                            () => Navigator.of(context).pop(PostIssueAction.send)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaParts(
    VColorScheme colors, {
    String? number,
    String? series,
    DateTime? issuedAt,
  }) {
    final baseStyle = VTypography.bodySmall.copyWith(
      fontSize: 13,
      height: 20 / 13,
      fontWeight: FontWeight.w400, // einvoice.css:55
      color: colors.textSecondary,
    );
    final monoStyle = baseStyle.copyWith(
      fontFamily: VTypography.bodySmallMono.fontFamily,
      fontFeatures: const [FontFeature.tabularFigures()], // einvoice.css:80
    );

    final meta = issuedInvoiceMeta(
      number: number,
      series: series,
      issuedAt: issuedAt,
    );
    if (meta == null) {
      return Text(
        OrderEInvoicePostIssueCopy.viewOfficialSupporting,
        style: baseStyle,
      );
    }

    final spans = <TextSpan>[];
    final cleanNum = number?.trim();
    if (cleanNum != null && cleanNum.isNotEmpty) {
      spans.add(const TextSpan(text: 'Số '));
      spans.add(TextSpan(text: cleanNum, style: monoStyle));
    }
    final cleanSeries = series?.trim();
    if (cleanSeries != null && cleanSeries.isNotEmpty) {
      if (spans.isNotEmpty) spans.add(const TextSpan(text: ' · '));
      spans.add(const TextSpan(text: 'Ký hiệu '));
      spans.add(TextSpan(text: cleanSeries, style: monoStyle));
    }
    if (issuedAt != null) {
      if (spans.isNotEmpty) spans.add(const TextSpan(text: ' · '));
      final local = issuedAt.toLocal();
      final d = local.day.toString().padLeft(2, '0');
      final m = local.month.toString().padLeft(2, '0');
      spans.add(TextSpan(text: '$d/$m/${local.year}'));
    }

    return Text.rich(TextSpan(style: baseStyle, children: spans));
  }
}

class _DocIconButton extends StatelessWidget {
  const _DocIconButton({
    super.key,
    required this.label,
    required this.icon,
    required this.loading,
    required this.enabled,
    this.onPressed,
  });

  final String label;
  final VIcons icon;
  final bool loading;
  final bool enabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        enabled: enabled && !loading,
        child: SizedBox.square(
          dimension: 40, // einvoice.css:79
          child: Opacity(
            opacity: (enabled || loading) ? 1 : VOpacity.disabled,
            child: OutlinedButton(
              onPressed: (enabled && !loading) ? onPressed : null,
              style: OutlinedButton.styleFrom(
                backgroundColor: colors.surface,
                side: BorderSide(color: colors.borderStrong),
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(VRadius.button),
                ),
              ),
              child: loading
                  ? SizedBox.square(
                      dimension: 20, // einvoice.css:10
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.primary,
                      ),
                    )
                  : VIcon(
                      icon: icon,
                      size: 18, // einvoice.css:43
                      color: colors.textPrimary,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
