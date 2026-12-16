import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../logic/order_einvoice_view.dart';
import '../support/order_einvoice_copy.dart';
import 'web/einvoice_dialog_frame.dart';

/// Summary fields shown on the issue confirmation sheet / dialog (HD-08).
class IssueInvoiceConfirmationSummary {
  const IssueInvoiceConfirmationSummary({
    required this.orderReference,
    required this.orderTotal,
    required this.templateNumber,
    required this.templateSymbol,
    required this.authorityMode,
  });

  final String orderReference;
  final String orderTotal;
  final String templateNumber;
  final String templateSymbol;
  final String authorityMode;
}

const _confirmSubtitle = 'Hóa đơn sẽ được gửi sang MISA để phát hành.';

/// Shows the SG-03 / HD-08 issue confirmation sheet (narrow) or 520px dialog (wide).
Future<bool> showIssueInvoiceConfirmationSheet(
  BuildContext context, {
  required IssueInvoiceConfirmationSummary summary,
}) async {
  final wide = einvoiceUsesWebLayout(MediaQuery.sizeOf(context));
  final result = wide
      ? await showEInvoiceDialog<bool>(
          context,
          maxWidth: 520, // einvoice.css:66
          builder: (_) => IssueInvoiceConfirmationDialogBody(summary: summary),
        )
      : await showVBottomSheet<bool>(
          context: context,
          semanticLabel: OrderEInvoiceCopy.issueConfirmationTitle,
          child: IssueInvoiceConfirmationSheet(summary: summary),
        );
  return result ?? false;
}

/// Narrow HD-08 "lưới 2×2" (`.t5fn.t5ic`, t5.css:1813-1818, 2266-2273).
class IssueInvoiceConfirmationSheet extends StatelessWidget {
  const IssueInvoiceConfirmationSheet({
    super.key,
    required this.summary,
    this.onConfirm,
    this.onCancel,
  });

  final IssueInvoiceConfirmationSummary summary;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    void confirm() =>
        onConfirm != null ? onConfirm!() : Navigator.of(context).pop(true);
    void cancel() =>
        onCancel != null ? onCancel!() : Navigator.of(context).pop(false);

    return Material(
      key: const Key('wgt_einvoice_confirm'),
      color: colors.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), // t5.css:1813
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              OrderEInvoiceCopy.issueConfirmationTitle,
              style: VTypography.headingH2.copyWith(
                fontSize: 20,
                height: 26 / 20,
                fontWeight: FontWeight.w700, // t5.css:1815
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 12), // t5.css:1816
            Text(
              _confirmSubtitle,
              style: VTypography.bodySmall.copyWith(
                fontSize: 13,
                height: 20 / 13,
                fontWeight: FontWeight.w400, // t5.css:1816
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 14), // t5.css:2267
            _ConfirmSummaryGrid(summary: summary, wide: false),
            const SizedBox(height: 20), // t5.css:2271
            SizedBox(
              height: 48, // t5.css:2272
              child: VButton(
                key: const Key('action_confirm_issue'),
                label: OrderEInvoiceCopy.issueConfirmationConfirm,
                variant: VButtonVariant.primary,
                onPressed: confirm,
              ),
            ),
            const SizedBox(height: 8), // t5.css:2271
            SizedBox(
              height: 48, // t5.css:2272
              child: VButton(
                key: const Key('action_cancel_issue'),
                label: OrderEInvoiceCopy.issueConfirmationCancel,
                variant: VButtonVariant.secondary,
                onPressed: cancel,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Web HD-08 dialog body (520px, `.t5hdw--confirm`, einvoice-web.js:71-78).
class IssueInvoiceConfirmationDialogBody extends StatelessWidget {
  const IssueInvoiceConfirmationDialogBody({
    super.key,
    required this.summary,
    this.onConfirm,
    this.onCancel,
  });

  final IssueInvoiceConfirmationSummary summary;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    void confirm() =>
        onConfirm != null ? onConfirm!() : Navigator.of(context).pop(true);
    void cancel() =>
        onCancel != null ? onCancel!() : Navigator.of(context).pop(false);

    return KeyedSubtree(
      key: const Key('wgt_einvoice_confirm'),
      child: EInvoiceDialogFrame(
        title: OrderEInvoiceCopy.issueConfirmationTitle,
        maxWidth: 520, // einvoice.css:66
        onClose: cancel,
        subtitle: Text(
          _confirmSubtitle,
          style: VTypography.bodySmall.copyWith(
            fontSize: 13,
            height: 20 / 13,
            fontWeight: FontWeight.w400, // einvoice.css:67
            color: colors.textSecondary,
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 20,
          ), // einvoice.css:68
          child: _ConfirmSummaryGrid(summary: summary, wide: true),
        ),
        footer: Wrap(
          alignment: WrapAlignment.end,
          spacing: 8, // einvoice.css:74
          runSpacing: 8,
          children: [
            EInvoiceWebButton(
              key: const Key('action_cancel_issue'),
              label: OrderEInvoiceCopy.issueConfirmationCancel,
              variant: VButtonVariant.secondary,
              onPressed: cancel,
            ),
            EInvoiceWebButton(
              key: const Key('action_confirm_issue'),
              label: OrderEInvoiceCopy.issueConfirmationConfirm,
              variant: VButtonVariant.primary,
              icon: VIcons.receipt,
              onPressed: confirm,
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfirmSummaryGrid extends StatelessWidget {
  const _ConfirmSummaryGrid({
    required this.summary,
    required this.wide,
  });

  final IssueInvoiceConfirmationSummary summary;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final ref = orderRef(summary.orderReference);
    final tpl = '${summary.templateNumber} · ${summary.templateSymbol}';

    Widget cell(String label, String value, {bool mono = false}) {
      return Container(
        color: colors.surface,
        padding: EdgeInsets.symmetric(
          horizontal: wide ? 14 : 12,
          vertical: wide ? 12 : 10,
        ), // einvoice.css:70 / t5.css:2268
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: VTypography.caption.copyWith(
                fontSize: 12,
                height: (wide ? 18 : 16) / 12,
                fontWeight: wide ? FontWeight.w600 : FontWeight.w400, // einvoice.css:71 / t5.css:2269
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: VTypography.bodyDefault.copyWith(
                fontSize: 14,
                height: (wide ? 22 : 20) / 14,
                fontWeight: FontWeight.w600, // einvoice.css:72 / t5.css:2270
                color: colors.textPrimary,
                fontFamily: (wide && mono)
                    ? VTypography.bodyDefaultMono.fontFamily
                    : null,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: colors.borderDefault,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(VRadius.card - 1),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: cell('Đơn hàng', ref, mono: true)),
                  const SizedBox(width: 1),
                  Expanded(child: cell('Tổng tiền', summary.orderTotal, mono: true)),
                ],
              ),
            ),
            const SizedBox(height: 1),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: cell('Mẫu · Ký hiệu', tpl, mono: true)),
                  const SizedBox(width: 1),
                  Expanded(child: cell('Hình thức', summary.authorityMode)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
