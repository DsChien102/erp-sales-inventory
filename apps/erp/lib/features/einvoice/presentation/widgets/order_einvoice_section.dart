import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/einvoice/data/einvoice_configuration_repository.dart';
import 'package:erp/features/einvoice/data/einvoice_errors.dart';
import 'package:erp/features/einvoice/data/einvoice_repository.dart';
import 'package:erp/features/einvoice/data/i_invoice_document_exporter.dart';
import 'package:erp/features/einvoice/data/i_invoice_viewer_launcher.dart';
import 'package:erp/features/einvoice/data/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../logic/einvoice_error_messages.dart';
import '../../logic/order_einvoice_cubit.dart';
import '../../logic/order_einvoice_idempotency_key_factory.dart';
import '../../logic/order_einvoice_state.dart';
import '../../logic/order_einvoice_view.dart';
import '../../logic/order_invoice_delivery_cubit.dart';
import '../pages/invoice_delivery_history_page.dart';
import 'issue_invoice_confirmation_sheet.dart';
import 'order_einvoice_polling_host.dart';
import 'order_flow/einvoice_order_flow.dart';
import 'post_issue_einvoice_action_sheet.dart';
import 'pre_issue_einvoice_action_sheet.dart';

export '../../logic/order_einvoice_view.dart' show OrderEInvoiceRowView;

/// Callback used by host screens (`sales`) to render HD-06 inside their own frame (Q2).
typedef OrderEInvoiceRowBuilder = Widget Function(
  BuildContext context,
  OrderEInvoiceRowView view,
  VoidCallback? onTap,
);

class OrderEInvoiceSection extends StatelessWidget {
  const OrderEInvoiceSection({
    super.key,
    required this.salesOrderId,
    required this.orderVersion,
    required this.orderCode,
    this.orderTotalFormatted,
    this.customerLabel,
    required this.initialProjection,
    this.hasLoadedInitialProjection = true,
    this.initialReadiness,
    this.isBuyerNotReady = false,
    this.buyerPartnerId,
    required this.repository,
    required this.configurationRepository,
    this.viewerLauncher,
    this.documentExporter,
    this.idempotencyKeyFactory,
    this.onCubitCreated,
    this.cubit,
    this.rowBuilder,
  });

  /// Optional externally owned state, shared with page diagnostics.
  final OrderEInvoiceCubit? cubit;
  final String salesOrderId;
  final int orderVersion;
  final String orderCode;
  final String? orderTotalFormatted;

  /// Customer display label shown in web dialog subtitles (`null` → "Khách lẻ").
  final String? customerLabel;
  final OrderInvoiceProjectionDto initialProjection;

  /// False when host seeds a placeholder projection before the first read.
  final bool hasLoadedInitialProjection;
  final IssuanceReadinessDto? initialReadiness;
  final bool isBuyerNotReady;

  /// Partner to open when the buyer-correction link is tapped. Empty hides the link.
  final String? buyerPartnerId;
  final EInvoiceRepository repository;
  final EInvoiceConfigurationRepository configurationRepository;
  final IInvoiceViewerLauncher? viewerLauncher;
  final IInvoiceDocumentExporter? documentExporter;
  final OrderEInvoiceIdempotencyKeyFactory? idempotencyKeyFactory;
  final void Function(OrderEInvoiceCubit)? onCubitCreated;
  final OrderEInvoiceRowBuilder? rowBuilder;

  @override
  Widget build(BuildContext context) {
    final child = OrderEInvoicePollingHost(
      child: _OrderEInvoiceSectionView(
        orderCode: orderCode,
        orderTotalFormatted: orderTotalFormatted,
        customerLabel: customerLabel,
        buyerPartnerId: buyerPartnerId,
        repository: repository,
        idempotencyKeyFactory:
            idempotencyKeyFactory ?? const OrderEInvoiceIdempotencyKeyFactory(),
        rowBuilder: rowBuilder,
      ),
    );
    if (cubit != null) {
      return BlocProvider.value(value: cubit!, child: child);
    }
    return BlocProvider(
      create: (ctx) {
        final created = OrderEInvoiceCubit(
          salesOrderId: salesOrderId,
          orderVersion: orderVersion,
          initialProjection: initialProjection,
          hasLoadedInitialProjection: hasLoadedInitialProjection,
          initialReadiness: initialReadiness,
          isBuyerNotReady: isBuyerNotReady,
          repository: repository,
          configurationRepository: configurationRepository,
          viewerLauncher: viewerLauncher,
          documentExporter: documentExporter,
          idempotencyKeyFactory:
              idempotencyKeyFactory ?? const OrderEInvoiceIdempotencyKeyFactory(),
        );
        onCubitCreated?.call(created);
        return created;
      },
      child: child,
    );
  }
}

class _OrderEInvoiceSectionView extends StatefulWidget {
  const _OrderEInvoiceSectionView({
    required this.orderCode,
    this.orderTotalFormatted,
    this.customerLabel,
    this.buyerPartnerId,
    required this.repository,
    required this.idempotencyKeyFactory,
    this.rowBuilder,
  });

  final String orderCode;
  final String? orderTotalFormatted;
  final String? customerLabel;
  final String? buyerPartnerId;
  final EInvoiceRepository repository;
  final OrderEInvoiceIdempotencyKeyFactory idempotencyKeyFactory;
  final OrderEInvoiceRowBuilder? rowBuilder;

  @override
  State<_OrderEInvoiceSectionView> createState() =>
      _OrderEInvoiceSectionViewState();
}

class _OrderEInvoiceSectionViewState extends State<_OrderEInvoiceSectionView> {
  int _overlayDepth = 0;

  void _showToast(BuildContext context, String message) {
    VToast.show(
      context,
      title: 'Hóa đơn điện tử',
      message: message,
      type: VToastType.danger,
    );
  }

  Future<T> _withOverlay<T>(Future<T> Function() run) async {
    _overlayDepth++;
    try {
      return await run();
    } finally {
      _overlayDepth--;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OrderEInvoiceCubit, OrderEInvoiceState>(
      listenWhen: (previous, current) =>
          current.errorMessage != null &&
          current.errorMessage != previous.errorMessage,
      listener: (context, state) {
        // Q7: suppress toast while an E-Invoice sheet/dialog is open (inline banner shows it).
        if (_overlayDepth > 0) return;
        final message = state.errorMessage;
        if (message == null || message.isEmpty) return;
        _showToast(context, message);
      },
      child: BlocBuilder<OrderEInvoiceCubit, OrderEInvoiceState>(
        builder: (context, state) {
          final view = orderEInvoiceRowView(state);
          final onTap = orderEInvoiceRowTappable(state)
              ? () => _handleRowTap(context, state)
              : null;
          if (widget.rowBuilder != null) {
            return widget.rowBuilder!(context, view, onTap);
          }
          return _DefaultEInvoiceRow(view: view, onTap: onTap);
        },
      ),
    );
  }

  Future<void> _handleRowTap(
    BuildContext context,
    OrderEInvoiceState state,
  ) async {
    final cubit = context.read<OrderEInvoiceCubit>();
    if (!orderEInvoiceRowTappable(state)) return;

    final issuanceState = state.projection.issuanceDisplayState;
    if (issuanceState == IssuanceDisplayState.issued) {
      await _openPostIssueFlow(context, cubit);
      return;
    }
    await _openPreIssueFlow(context, cubit);
  }

  Future<void> _openPostIssueFlow(
    BuildContext context,
    OrderEInvoiceCubit cubit,
  ) async {
    PostIssueSheetState sheetState(OrderEInvoiceState value) =>
        PostIssueSheetState(
          deliveryStatus:
              value.projection.deliveryDisplayState ??
              DeliveryDisplayState.notSent,
          isDeliveryPending: value.projection.deliveryPending,
          isOfficialViewLoading: value.isOpeningOfficialView,
          hasSecondaryAttention: value.projection.hasSecondaryAttention,
        );

    InvoiceDocumentsSheetState docsSheetState(OrderEInvoiceState value) {
      if (value.status != OrderEInvoiceStatus.downloading) {
        return InvoiceDocumentsSheetState.idle;
      }
      return value.downloadingDocumentType == InvoiceDocumentType.xml
          ? InvoiceDocumentsSheetState.loadingXml
          : InvoiceDocumentsSheetState.loadingPdf;
    }

    final errorStream = cubit.stream
        .where((s) => s.errorMessage != null && s.errorMessage!.isNotEmpty)
        .map((s) => s.errorMessage);

    final action = await _withOverlay(
      () => EInvoiceOrderFlow.showPostIssue(
        context,
        state: sheetState(cubit.state),
        states: cubit.stream.map(sheetState),
        documentsState: docsSheetState(cubit.state),
        documentsStates: cubit.stream.map(docsSheetState),
        orderCode: widget.orderCode,
        orderTotalFormatted: widget.orderTotalFormatted,
        customerLabel: widget.customerLabel,
        invoiceNumber: cubit.state.issuedInvoiceNumber,
        invoiceSeries: cubit.state.issuedInvoiceSeries,
        issuedAt: cubit.state.issuedAt,
        inlineErrors: errorStream,
        onViewOfficial: () {
          unawaited(cubit.openOfficialView());
        },
        onDownloadPdf: () {
          unawaited(cubit.downloadDocument(InvoiceDocumentType.pdf));
        },
        onDownloadXml: () {
          unawaited(cubit.downloadDocument(InvoiceDocumentType.xml));
        },
      ),
    );

    if (!context.mounted) return;

    if (action == PostIssueAction.documents) {
      await _withOverlay(
        () => EInvoiceOrderFlow.showDocuments(
          context,
          state: docsSheetState(cubit.state),
          states: cubit.stream.map(docsSheetState),
          inlineErrors: errorStream,
          onSelectPdf: () => cubit.downloadDocument(InvoiceDocumentType.pdf),
          onSelectXml: () => cubit.downloadDocument(InvoiceDocumentType.xml),
        ),
      );
    } else if (action == PostIssueAction.send) {
      await _openDeliveryFlow(context, cubit);
    }
  }

  Future<void> _openPreIssueFlow(
    BuildContext context,
    OrderEInvoiceCubit cubit,
  ) async {
    bool isPreviewSupported(OrderEInvoiceState value) =>
        !(value.readiness?.blockers.any(
              (b) => b.code == 'PREVIEW_UNSUPPORTED',
            ) ??
            false);

    bool providerConnected(OrderEInvoiceState value) {
      final blockers = value.readiness?.blockers;
      if (blockers == null) return true;
      return !blockers.any(
        (blocker) => blocker.code == EInvoiceErrorCodes.providerNotConnected,
      );
    }

    PreIssueSheetState preIssueSheetState(OrderEInvoiceState value) {
      final issuance = value.projection.issuanceDisplayState;
      final partnerId = widget.buyerPartnerId?.trim();
      return PreIssueSheetState(
        isPreviewLoading: value.status == OrderEInvoiceStatus.previewing,
        isBuyerNotReady: value.isBuyerNotReady,
        showBuyerCorrection: partnerId != null && partnerId.isNotEmpty,
        isPreviewSupported: isPreviewSupported(value),
        isProviderConnected: providerConnected(value),
        isFailed: issuance == IssuanceDisplayState.failed,
        failureCode: value.failureCode,
        lastFailureMessage: value.lastFailureMessage,
      );
    }

    final action = await _withOverlay(
      () => EInvoiceOrderFlow.showPreIssue(
        context,
        state: preIssueSheetState(cubit.state),
        states: cubit.stream.map(preIssueSheetState),
        orderCode: widget.orderCode,
        orderTotalFormatted: widget.orderTotalFormatted,
        customerLabel: widget.customerLabel,
        onPreview: () {
          unawaited(_previewAndDismissSheetOnError(context, cubit));
        },
      ),
    );

    if (action == null) {
      cubit.cancelPreview();
      return;
    }

    if (!context.mounted) return;

    if (action == PreIssueAction.correctBuyer) {
      final partnerId = widget.buyerPartnerId?.trim();
      if (partnerId != null && partnerId.isNotEmpty) {
        context.push('/partner/$partnerId/edit');
      }
      return;
    }

    if (action == PreIssueAction.issue) {
      final hasSavedTemplate = await cubit.ensureIssuanceTemplateDisplay();
      if (!context.mounted) return;
      if (!hasSavedTemplate) {
        _showToast(
          context,
          einvoiceErrorMessage(
            const AppException(EInvoiceErrorCodes.configNotReady),
          ),
        );
        return;
      }
      final display = cubit.state;
      final confirmed = await _withOverlay(
        () => EInvoiceOrderFlow.showConfirm(
          context,
          summary: IssueInvoiceConfirmationSummary(
            orderReference: widget.orderCode,
            orderTotal: widget.orderTotalFormatted ?? '—',
            templateNumber: display.templateNumber ?? '—',
            templateSymbol: display.templateSymbol ?? '—',
            authorityMode: display.authorityMode ?? '—',
          ),
        ),
      );

      if (confirmed) {
        await cubit.issueOrRetry();
      }
    }
  }

  Future<void> _previewAndDismissSheetOnError(
    BuildContext context,
    OrderEInvoiceCubit cubit,
  ) async {
    await cubit.requestPreview();
    if (!context.mounted) return;
    final message = cubit.state.errorMessage;
    if (message == null || message.isEmpty) return;
    Navigator.of(context, rootNavigator: true).pop();
    if (!context.mounted) return;
    _showToast(context, message);
  }

  Future<void> _openDeliveryFlow(
    BuildContext context,
    OrderEInvoiceCubit cubit,
  ) async {
    final deliveryCubit = OrderInvoiceDeliveryCubit(
      salesOrderId: cubit.state.salesOrderId,
      repository: widget.repository,
      idempotencyKeyFactory: widget.idempotencyKeyFactory,
    );
    try {
      final sheetContext = await deliveryCubit.loadContext();
      if (!context.mounted || sheetContext == null) {
        final message = deliveryCubit.state.errorMessage;
        if (message != null && context.mounted) {
          // Q21: lỗi đọc ngữ cảnh gửi hiện toast đỏ (HD-09 đã đóng).
          _showToast(context, message);
        }
        return;
      }

      final accepted = await _withOverlay(
        () => sheetContext.mode == SendInvoiceSheetMode.send
            ? EInvoiceOrderFlow.showSend(
                context,
                cubit: deliveryCubit,
                sheetContext: sheetContext,
                orderCode: widget.orderCode,
                invoiceNumber: cubit.state.issuedInvoiceNumber,
                customerLabel: widget.customerLabel,
              )
            : EInvoiceOrderFlow.showResend(
                context,
                cubit: deliveryCubit,
                sheetContext: sheetContext,
                orderCode: widget.orderCode,
                invoiceNumber: cubit.state.issuedInvoiceNumber,
                customerLabel: widget.customerLabel,
                onViewHistory: (sheetNavContext) =>
                    Navigator.of(sheetNavContext).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => InvoiceDeliveryHistoryPage(
                          salesOrderId: cubit.state.salesOrderId,
                          repository: widget.repository,
                          orderCode: widget.orderCode,
                          invoiceNumber: cubit.state.issuedInvoiceNumber,
                        ),
                      ),
                    ),
              ),
      );

      if (accepted == true && context.mounted) {
        await cubit.refresh();
      }
    } finally {
      await deliveryCubit.close();
    }
  }
}

/// Minimal fallback row when a host omits [OrderEInvoiceSection.rowBuilder].
class _DefaultEInvoiceRow extends StatelessWidget {
  const _DefaultEInvoiceRow({required this.view, this.onTap});

  final OrderEInvoiceRowView view;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return VCard(
      onTap: onTap,
      child: Row(
        children: [
          VIcon(icon: VIcons.fileCheck, size: 20, color: colors.textBrand),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  view.title,
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  view.subtitle,
                  style: VTypography.caption.copyWith(
                    fontWeight: FontWeight.w400,
                    color: view.subtitleWarn
                        ? colors.warning
                        : colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          VBadge(label: view.badgeLabel, tone: view.badgeTone),
          if (onTap != null) ...[
            const SizedBox(width: 8),
            VIcon(icon: VIcons.chevronRight, size: 18, color: colors.textMuted),
          ],
        ],
      ),
    );
  }
}
