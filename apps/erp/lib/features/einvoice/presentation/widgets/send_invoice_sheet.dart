import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models.dart';
import '../../logic/order_einvoice_view.dart';
import '../../logic/order_invoice_delivery_cubit.dart';
import '../../logic/order_invoice_delivery_state.dart';
import '../support/order_invoice_delivery_copy.dart';
import 'einvoice_inline_error.dart';
import 'web/einvoice_dialog_frame.dart';
import 'web/einvoice_recipient_radio.dart';

/// Opens HD-11 send invoice sheet (narrow) or 520px dialog (wide).
Future<bool?> showOrderInvoiceSendSheet(
  BuildContext context, {
  required OrderInvoiceDeliveryCubit cubit,
  required SendInvoiceSheetContextDto sheetContext,
  String orderCode = '',
  String? invoiceNumber,
  String? customerLabel,
}) {
  final wide = einvoiceUsesWebLayout(MediaQuery.sizeOf(context));
  Widget buildBody(BuildContext _) => BlocProvider.value(
    value: cubit,
    child: OrderInvoiceSendSheet(
      sheetContext: sheetContext,
      wide: wide,
      orderCode: orderCode,
      invoiceNumber: invoiceNumber,
      customerLabel: customerLabel,
    ),
  );

  if (wide) {
    return showEInvoiceDialog<bool>(
      context,
      maxWidth: 520, // einvoice.css:88
      builder: buildBody,
    );
  }
  return showVBottomSheet<bool>(
    context: context,
    semanticLabel: OrderInvoiceDeliveryCopy.sendTitle,
    child: buildBody(context),
  );
}

/// HD-11 send invoice body for both narrow (`.t5fn.t5sd`) and wide (`.t5hdw--send`).
class OrderInvoiceSendSheet extends StatefulWidget {
  const OrderInvoiceSendSheet({
    super.key,
    required this.sheetContext,
    this.wide = false,
    this.orderCode = '',
    this.invoiceNumber,
    this.customerLabel,
  });

  final SendInvoiceSheetContextDto sheetContext;
  final bool wide;
  final String orderCode;
  final String? invoiceNumber;
  final String? customerLabel;

  @override
  State<OrderInvoiceSendSheet> createState() => _OrderInvoiceSendSheetState();
}

class _OrderInvoiceSendSheetState extends State<OrderInvoiceSendSheet> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  late final RecipientSuggestion? _suggestion;
  late bool _pickOther;
  String? _inlineError;

  @override
  void initState() {
    super.initState();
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
            state: state,
            isSubmitting: isSubmitting,
            isLocked: isLocked,
            canSubmit: canSubmit,
            submit: submit,
            cancel: cancel,
          );
        }

        return Material(
          key: const Key('wgt_einvoice_send'),
          color: colors.surface,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), // t5.css:1813
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    OrderInvoiceDeliveryCopy.sendTitle,
                    style: VTypography.headingH2.copyWith(
                      fontSize: 20,
                      height: 26 / 20,
                      fontWeight: FontWeight.w700, // t5.css:1815
                      color: colors.textPrimary,
                    ),
                  ),
                  if (ctxText.isNotEmpty) ...[
                    const SizedBox(height: 2), // t5.css:2275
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
                    const SizedBox(height: 12), // t5.css:2276
                    EInvoiceInlineError(
                      wide: false,
                      message: _inlineError!,
                    ),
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
                    const SizedBox(height: 8), // t5.css:2299
                    Text(
                      OrderInvoiceDeliveryCopy.operationLocked,
                      key: const Key('wgt_einvoice_send_locked'),
                      style: VTypography.caption.copyWith(
                        fontSize: 12,
                        height: 16 / 12,
                        fontWeight: FontWeight.w400, // t5.css:2299
                        color: colors.warning,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20), // t5.css:1817
                  Row(
                    children: [
                      Expanded(
                        flex: 10, // t5.css:1817 (1fr)
                        child: SizedBox(
                          height: 48, // t5.css:1818
                          child: VButton(
                            key: const Key('action_cancel_send'),
                            label: OrderInvoiceDeliveryCopy.cancelAction,
                            variant: VButtonVariant.secondary,
                            onPressed: isSubmitting ? null : cancel,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8), // t5.css:1817
                      Expanded(
                        flex: 16, // t5.css:1817 (1.6fr)
                        child: SizedBox(
                          height: 48, // t5.css:1818
                          child: VButton(
                            key: const Key('action_send_invoice'),
                            label: isSubmitting ? 'Đang gửi' : OrderInvoiceDeliveryCopy.sendAction,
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
    required OrderInvoiceDeliveryState state,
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
      key: const Key('wgt_einvoice_send'),
      child: EInvoiceDialogFrame(
        title: OrderInvoiceDeliveryCopy.sendTitle,
        maxWidth: 520, // einvoice.css:88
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
                const SizedBox(height: 14), // einvoice.css:68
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
                const SizedBox(height: 14), // einvoice.css:68
                Text(
                  OrderInvoiceDeliveryCopy.operationLocked,
                  key: const Key('wgt_einvoice_send_locked'),
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 20 / 13,
                    fontWeight: FontWeight.w400, // einvoice.css:90
                    color: colors.warning, // einvoice.css:107
                  ),
                ),
              ],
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
              label: isSubmitting ? 'Đang gửi' : OrderInvoiceDeliveryCopy.sendAction,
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
