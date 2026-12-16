import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../logic/invoice_delivery_history_state.dart';
import '../../logic/invoice_delivery_history_vm.dart';
import '../../logic/order_einvoice_view.dart';
import '../support/order_invoice_delivery_copy.dart';

/// HD-13 iPhone delivery history timeline view (`.t5hy-*`, t5.css:2042-2061, 2309-2320).
class InvoiceDeliveryHistoryView extends StatelessWidget {
  const InvoiceDeliveryHistoryView({
    super.key,
    required this.state,
    required this.onRetry,
    this.orderCode,
    this.invoiceNumber,
  });

  final InvoiceDeliveryHistoryState state;
  final VoidCallback onRetry;
  final String? orderCode;
  final String? invoiceNumber;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    if (state.isLoading || state.status == InvoiceDeliveryHistoryStatus.initial) {
      return const Center(child: VLoading());
    }

    final contextLine = _buildContextLine(colors);

    if (state.status == InvoiceDeliveryHistoryStatus.failure) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16), // t5.css:2044
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?contextLine,
            Expanded(
              child: VEmptyState(
                key: const Key('history_error_state'),
                tone: VComponentTone.danger,
                // Nằm thẳng trên nền canvas, không bọc thẻ (proto-hd-history__empty-390, einvoice.js:365-390).
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const VEmptyHeader(
                      children: [
                        VEmptyMedia(icon: VIcons.error),
                        VEmptyTitle(OrderInvoiceDeliveryCopy.historyLoadFailed),
                        VEmptyDescription(
                          OrderInvoiceDeliveryCopy.historyLoadFailedDescription,
                        ),
                      ],
                    ),
                    const VGap(VSpacing.space2),
                    VEmptyContent(
                      child: VButton(
                        key: const Key('action_retry_history'),
                        label: OrderInvoiceDeliveryCopy.historyRetry,
                        onPressed: onRetry,
                        variant: VButtonVariant.tertiary,
                        // Chữ xanh như proto (hd-history__error), không ăn tông danger của khung rỗng.
                        tone: VComponentTone.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (state.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16), // t5.css:2044
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?contextLine,
            Expanded(
              child: VEmptyState(
                key: const Key('history_empty_state'),
                // Nằm thẳng trên nền canvas, không bọc thẻ (proto-hd-history__empty-390, einvoice.js:365-390).
                child: const VEmptyHeader(
                  children: [
                    VEmptyMedia(icon: VIcons.inbox),
                    VEmptyTitle(OrderInvoiceDeliveryCopy.historyEmpty),
                    VEmptyDescription(
                      OrderInvoiceDeliveryCopy.historyEmptyDescription,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16), // t5.css:2044
      children: [
        ?contextLine,
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ), // t5.css:2048
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.borderDefault),
            borderRadius: BorderRadius.circular(VRadius.card),
          ),
          child: Column(
            children: [
              for (var i = 0; i < state.rows.length; i++)
                _TimelineRow(
                  row: state.rows[i],
                  isLast: i == state.rows.length - 1,
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0), // t5.css:2061
          child: Text(
            'Mới nhất ở trên.',
            style: VTypography.caption.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w400, // t5.css:2061
              color: colors.textMuted,
            ),
          ),
        ),
      ],
    );
  }

  Widget? _buildContextLine(VColorScheme colors) {
    final cleanNum = invoiceNumber?.trim();
    final hasNum = cleanNum != null && cleanNum.isNotEmpty;
    final cleanOrder = orderCode?.trim();
    final hasOrder = cleanOrder != null && cleanOrder.isNotEmpty;
    if (!hasNum && !hasOrder) return null;

    final baseStyle = VTypography.bodySmall.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w400, // t5.css:2046
      color: colors.textSecondary,
    );
    final boldStyle = baseStyle.copyWith(
      fontWeight: FontWeight.w700, // t5.css:2047
      color: colors.textPrimary,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 2, 2, 10), // t5.css:2046
      child: Text.rich(
        TextSpan(
          style: baseStyle,
          children: [
            if (hasNum) const TextSpan(text: 'Hóa đơn '),
            if (hasNum) TextSpan(text: cleanNum, style: boldStyle),
            if (hasNum && hasOrder) const TextSpan(text: ' · '),
            if (hasOrder) TextSpan(text: orderRef(cleanOrder)),
          ],
        ),
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.row,
    required this.isLast,
  });

  final InvoiceDeliveryHistoryRowVm row;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final (Color bg, Color fg, VIcons icon) = switch (row.tone) {
      VComponentTone.success => (colors.surfaceBrand, colors.textBrand, VIcons.check),
      VComponentTone.danger => (colors.dangerBg, colors.danger, VIcons.close),
      VComponentTone.warning => (VColors.yellow50, colors.warning, VIcons.warning),
      VComponentTone.primary || VComponentTone.info => (
          colors.infoBg,
          colors.info,
          VIcons.history,
        ),
      _ => (colors.surfaceBrand, colors.textBrand, VIcons.check),
    };

    return IntrinsicHeight(
      key: Key('history_row_${row.deliveryId}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28, // t5.css:2050
            child: Column(
              children: [
                Container(
                  width: 28, // t5.css:2051
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: bg,
                  ),
                  alignment: Alignment.center,
                  child: VIcon(icon: icon, size: 15, color: fg), // t5.css:2051
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2, // t5.css:2053
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: colors.borderDefault,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10), // t5.css:2049
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                top: 4,
                bottom: isLast ? 0 : 14,
              ), // t5.css:2054-2055
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    row.statusLabel,
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 18 / 13,
                      fontWeight: FontWeight.w600, // t5.css:2057
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    row.recipientEmail,
                    style: VTypography.caption.copyWith(
                      fontSize: 12,
                      height: 16 / 12,
                      fontWeight: FontWeight.w400, // t5.css:2059
                      color: colors.textPrimary, // t5.css:2312
                    ),
                  ),
                  const SizedBox(height: 2), // t5.css:2060
                  Text(
                    '${deliveryStamp(row.occurredAt)} · ${row.actorLabel}',
                    style: VTypography.caption.copyWith(
                      fontSize: 12,
                      height: 16 / 12,
                      fontWeight: FontWeight.w400, // t5.css:2059
                      color: colors.textMuted, // t5.css:2060
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
