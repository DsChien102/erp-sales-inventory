import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models.dart';
import '../../logic/invoice_delivery_history_vm.dart';
import '../../logic/order_einvoice_view.dart';
import '../../logic/order_invoice_delivery_cubit.dart';
import '../../logic/order_invoice_delivery_state.dart';
import '../support/order_invoice_delivery_copy.dart';
import 'einvoice_inline_error.dart';
import 'web/einvoice_dialog_frame.dart';
import 'web/einvoice_recipient_radio.dart';

/// Opens HD-12 resend invoice sheet (narrow) or 600px dialog (wide).
Future<bool?> showOrderInvoiceResendSheet(
  BuildContext context, {
  required OrderInvoiceDeliveryCubit cubit,
  required SendInvoiceSheetContextDto sheetContext,
  required void Function(BuildContext sheetContext) onViewHistory,
  String orderCode = '',
  String? invoiceNumber,
  String? customerLabel,
}) {
  final wide = einvoiceUsesWebLayout(MediaQuery.sizeOf(context));
  Widget buildBody(BuildContext _) => BlocProvider.value(
    value: cubit,
    child: OrderInvoiceResendSheet(
      sheetContext: sheetContext,
      wide: wide,
      onViewHistory: onViewHistory,
      orderCode: orderCode,
      invoiceNumber: invoiceNumber,
      customerLabel: customerLabel,
    ),
  );

  if (wide) {
    return showEInvoiceDialog<bool>(
      context,
      maxWidth: 600, // einvoice.css:109
      builder: buildBody,
    );
  }
  return showVBottomSheet<bool>(
    context: context,
    semanticLabel: OrderInvoiceDeliveryCopy.resendTitle,
    child: buildBody(context),
  );
}

/// HD-12 resend invoice body: narrow (`.t5fn.t5sd` + latest tile) and wide (600px + table).
class OrderInvoiceResendSheet extends StatefulWidget {
  const OrderInvoiceResendSheet({
    super.key,
    required this.sheetContext,
    required this.onViewHistory,
    this.wide = false,
    this.orderCode = '',
    this.invoiceNumber,
    this.customerLabel,
  });

  final SendInvoiceSheetContextDto sheetContext;
  final void Function(BuildContext sheetContext) onViewHistory;
  final bool wide;
  final String orderCode;
  final String? invoiceNumber;
  final String? customerLabel;

  @override
  State<OrderInvoiceResendSheet> createState() => _OrderInvoiceResendSheetState();
}

class _OrderInvoiceResendSheetState extends State<OrderInvoiceResendSheet> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  late final RecipientSuggestion? _suggestion;
  late bool _pickOther;
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    // Q17: chỉ dùng gợi ý máy chủ trả về; không tự chọn history.last.
    _suggestion = recipientSuggestion(widget.sheetContext);
    _pickOther = _suggestion == null;
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String get _selectedEmail => _pickOther ? _controller.text : (_suggestion?.email ?? '');

  bool get _showInvalidError =>
      _pickOther &&
      _controller.text.trim().isNotEmpty &&
      !OrderInvoiceDeliveryCopy.isValidEmail(_controller.text);

  void _pickSuggested() {
    setState(() {
      _pickOther = false;
      _inlineError = null;
    });
  }

  void _pickOtherOption() {
    setState(() {
      _pickOther = true;
      _inlineError = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final ctxText = invoiceContextLine(
      number: widget.invoiceNumber,
      orderCode: widget.orderCode,
      customerLabel: widget.customerLabel,
      wide: widget.wide,
    );
    final latest = latestDeliveryView(widget.sheetContext.history);

    return BlocConsumer<OrderInvoiceDeliveryCubit, OrderInvoiceDeliveryState>(
      listener: (context, state) {
        if (state.status == OrderInvoiceDeliveryStatus.accepted) {
          Navigator.of(context).pop(true);
        } else if (state.status == OrderInvoiceDeliveryStatus.failure) {
          final msg = state.errorMessage?.trim();
          if (msg != null && msg.isNotEmpty) {
            setState(() => _inlineError = msg);
          }
        }
      },
      builder: (context, state) {
        final isSubmitting = state.isSubmitting;
        final isLocked = widget.sheetContext.operationLocked || isSubmitting;
        final canSubmit = !isLocked && OrderInvoiceDeliveryCopy.isValidEmail(_selectedEmail);

        Future<void> submit() async {
          setState(() => _inlineError = null);
          await context.read<OrderInvoiceDeliveryCubit>().submit(_selectedEmail);
        }

        void cancel() => Navigator.of(context).pop(false);

        if (widget.wide) {
          return _buildWide(
            colors: colors,
            isSubmitting: isSubmitting,
            isLocked: isLocked,
            canSubmit: canSubmit,
            submit: submit,
            cancel: cancel,
          );
        }

        return Material(
          key: const Key('wgt_einvoice_resend'),
          color: colors.surface,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), // t5.css:1813
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    OrderInvoiceDeliveryCopy.resendTitle,
                    style: VTypography.headingH2.copyWith(
                      fontSize: 20,
                      height: 26 / 20,
                      fontWeight: FontWeight.w700, // t5.css:1815
                      color: colors.textPrimary,
                    ),
                  ),
                  if (ctxText.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      ctxText,
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        height: 18 / 13,
                        fontWeight: FontWeight.w400, // t5.css:2275
                        color: colors.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                  if (_inlineError != null) ...[
                    const SizedBox(height: 12),
                    EInvoiceInlineError(wide: false, message: _inlineError!),
                  ],
                  EInvoiceRecipientRadio(
                    wide: false,
                    suggestion: _suggestion,
                    pickOther: _pickOther,
                    controller: _controller,
                    focusNode: _focusNode,
                    locked: isLocked,
                    showInvalidError: _showInvalidError,
                    onPickSuggested: _pickSuggested,
                    onPickOther: _pickOtherOption,
                    onEmailChanged: (_) => setState(() => _inlineError = null),
                  ),
                  if (widget.sheetContext.operationLocked) ...[
                    const SizedBox(height: 8),
                    Text(
                      OrderInvoiceDeliveryCopy.operationLocked,
                      key: const Key('wgt_einvoice_send_locked'),
                      style: VTypography.caption.copyWith(
                        fontSize: 12,
                        height: 16 / 12,
                        fontWeight: FontWeight.w400,
                        color: colors.warning,
                      ),
                    ),
                  ],
                  if (latest != null) ...[
                    const SizedBox(height: 10), // t5.css:2302
                    _LatestDeliveryTile(
                      view: latest,
                      enabled: !isSubmitting,
                      onTap: () => widget.onViewHistory(context),
                    ),
                  ],
                  const SizedBox(height: 20), // t5.css:1817
                  Row(
                    children: [
                      Expanded(
                        flex: 10,
                        child: SizedBox(
                          height: 48,
                          child: VButton(
                            key: const Key('action_cancel_send'),
                            label: OrderInvoiceDeliveryCopy.cancelAction,
                            variant: VButtonVariant.secondary,
                            onPressed: isSubmitting ? null : cancel,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 16,
                        child: SizedBox(
                          height: 48,
                          child: VButton(
                            key: const Key('action_send_invoice'),
                            label: isSubmitting
                                ? 'Đang gửi'
                                : OrderInvoiceDeliveryCopy.resendAction,
                            variant: VButtonVariant.primary,
                            leading: isSubmitting ? null : VIcons.send,
                            isLoading: isSubmitting,
                            onPressed: canSubmit ? submit : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWide({
    required VColorScheme colors,
    required bool isSubmitting,
    required bool isLocked,
    required bool canSubmit,
    required VoidCallback submit,
    required VoidCallback cancel,
  }) {
    final cleanNum = widget.invoiceNumber?.trim();
    final hasNum = cleanNum != null && cleanNum.isNotEmpty;
    final cleanCustomer = (widget.customerLabel ?? '').trim().isEmpty
        ? 'Khách lẻ'
        : widget.customerLabel!.trim();
    final ref = widget.orderCode.trim().isEmpty ? '' : orderRef(widget.orderCode);

    return KeyedSubtree(
      key: const Key('wgt_einvoice_resend'),
      child: EInvoiceDialogFrame(
        title: OrderInvoiceDeliveryCopy.resendTitle,
        maxWidth: 600, // einvoice.css:109
        onClose: isSubmitting ? null : cancel,
        subtitle: EInvoiceDialogContextText(
          parts: [
            if (hasNum) (text: 'Hóa đơn ', mono: false),
            if (hasNum) (text: cleanNum, mono: true),
            if (hasNum && ref.isNotEmpty) (text: ' · ', mono: false),
            if (ref.isNotEmpty) (text: ref, mono: true),
            (text: ' · $cleanCustomer', mono: false),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 20,
          ), // einvoice.css:68
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_inlineError != null) ...[
                EInvoiceInlineError(
                  wide: true,
                  title: 'Không gửi được hóa đơn',
                  message: _inlineError!,
                ),
                const SizedBox(height: 14),
              ],
              EInvoiceRecipientRadio(
                wide: true,
                suggestion: _suggestion,
                pickOther: _pickOther,
                controller: _controller,
                focusNode: _focusNode,
                locked: isLocked,
                showInvalidError: _showInvalidError,
                onPickSuggested: _pickSuggested,
                onPickOther: _pickOtherOption,
                onEmailChanged: (_) => setState(() => _inlineError = null),
              ),
              if (widget.sheetContext.operationLocked) ...[
                const SizedBox(height: 14),
                Text(
                  OrderInvoiceDeliveryCopy.operationLocked,
                  key: const Key('wgt_einvoice_send_locked'),
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 20 / 13,
                    fontWeight: FontWeight.w400,
                    color: colors.warning,
                  ),
                ),
              ],
              const SizedBox(height: 20), // einvoice.css:110 (14 + 6)
              Text(
                OrderInvoiceDeliveryCopy.historySectionTitle,
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: FontWeight.w600, // einvoice.css:92
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              _WebDeliveryTable(history: widget.sheetContext.history),
            ],
          ),
        ),
        footer: Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: [
            EInvoiceWebButton(
              key: const Key('action_cancel_send'),
              label: OrderInvoiceDeliveryCopy.cancelAction,
              variant: VButtonVariant.secondary,
              onPressed: isSubmitting ? null : cancel,
            ),
            EInvoiceWebButton(
              key: const Key('action_send_invoice'),
              label: isSubmitting ? 'Đang gửi' : OrderInvoiceDeliveryCopy.resendAction,
              variant: VButtonVariant.primary,
              icon: isSubmitting ? null : VIcons.send,
              isLoading: isSubmitting,
              onPressed: canSubmit ? submit : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _LatestDeliveryTile extends StatelessWidget {
  const _LatestDeliveryTile({
    required this.view,
    required this.enabled,
    required this.onTap,
  });

  final LatestDeliveryView view;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Opacity(
      opacity: enabled ? 1 : 0.5, // t5.css:2303
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(VRadius.card),
        child: InkWell(
          key: const Key('action_view_delivery_history'),
          borderRadius: BorderRadius.circular(VRadius.card),
          onTap: enabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 10), // t5.css:2302
            decoration: BoxDecoration(
              border: Border.all(color: colors.borderDefault),
              borderRadius: BorderRadius.circular(VRadius.card),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        view.caption,
                        style: VTypography.caption.copyWith(
                          fontSize: 12,
                          height: 16 / 12,
                          fontWeight: FontWeight.w400, // t5.css:2291
                          color: colors.textSecondary,
                        ),
                      ),
                      Text(
                        view.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VTypography.bodySmall.copyWith(
                          fontSize: 13,
                          height: 18 / 13,
                          fontWeight: FontWeight.w600, // t5.css:2304
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        view.subtitle,
                        style: VTypography.caption.copyWith(
                          fontSize: 12,
                          height: 16 / 12,
                          fontWeight: FontWeight.w400, // t5.css:2291
                          color: colors.textSecondary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10), // t5.css:2302
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lịch sử',
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600, // t5.css:2306
                        color: colors.textBrand,
                      ),
                    ),
                    const SizedBox(width: 2), // t5.css:2306
                    VIcon(
                      icon: VIcons.chevronRight,
                      size: 16, // t5.css:2307
                      color: colors.textBrand,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WebDeliveryTable extends StatelessWidget {
  const _WebDeliveryTable({required this.history});

  final List<InvoiceDeliveryItemDto> history;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final sorted = [...history]..sort((a, b) => b.deliveryNo.compareTo(a.deliveryNo));

    return DecoratedBox(
      key: const Key('wgt_einvoice_delivery_table'),
      decoration: BoxDecoration(
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(VRadius.card),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < sorted.length; i++) ...[
              if (i > 0) Divider(height: 1, thickness: 1, color: colors.borderDefault),
              _WebDeliveryRow(item: sorted[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class _WebDeliveryRow extends StatelessWidget {
  const _WebDeliveryRow({required this.item});

  final InvoiceDeliveryItemDto item;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final ts = item.completedAt ?? item.startedAt;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 9,
      ), // einvoice.css:112
      child: Row(
        children: [
          SizedBox(
            width: 130, // einvoice.css:112
            child: Align(
              alignment: Alignment.centerLeft,
              child: VBadge(
                label: deliveryStatusShortLabel(item.status, wide: true),
                tone: deliveryStatusTone(item.status),
                isSmall: true,
              ),
            ),
          ),
          const SizedBox(width: 12), // einvoice.css:112
          Expanded(
            child: Text(
              item.recipientEmail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                height: 20 / 13,
                fontWeight: FontWeight.w500, // einvoice.css:115
                color: colors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            deliveryStamp(ts),
            style: VTypography.bodySmallMono.copyWith(
              fontSize: 13,
              height: 20 / 13,
              fontWeight: FontWeight.w400, // einvoice.css:112
              color: colors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
