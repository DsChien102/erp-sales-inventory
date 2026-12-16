import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/logic/sales_order_detail_view.dart';
import 'package:erp/features/sales/logic/sales_order_list_view.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_order_detail_vm.dart';
import 'package:erp/features/sales/presentation/models/sales_order/sales_order_history_vm.dart';
import 'package:flutter/material.dart';

import '../web/sales_form_dialog_frame.dart';
import 'sales_order_detail_parts.dart';

/// Mở SG-09c Lịch sử (Q27, Q28).
Future<void> openSalesOrderHistory(
  BuildContext context, {
  required String orderNumber,
  required String customerName,
  required SalesOrderHistoryVm history,
  String? fallbackActorName,
  VoidCallback? onCloseDetail,
}) {
  final wide = ordersUseWebLayout(MediaQuery.sizeOf(context));
  if (wide) {
    return showDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierColor: VColors.neutral900.withValues(alpha: 0.48),
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.all(16),
        child: SalesOrderHistoryWide(
          orderNumber: orderNumber,
          customerName: customerName,
          history: history,
          fallbackActorName: fallbackActorName,
          onBack: () => Navigator.of(dialogCtx).pop(),
          onClose: () {
            Navigator.of(dialogCtx).pop();
            onCloseDetail?.call();
          },
        ),
      ),
    );
  }

  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SalesOrderHistoryNarrow(
        orderNumber: orderNumber,
        customerName: customerName,
        history: history,
        fallbackActorName: fallbackActorName,
      ),
    ),
  );
}

VIcons _narrowIcon(SalesTimelineKind kind) => switch (kind) {
  SalesTimelineKind.finalized => VIcons.check,
  SalesTimelineKind.payment => VIcons.coins,
  SalesTimelineKind.returnExchange => VIcons.history,
  SalesTimelineKind.refund => VIcons.banknoteArrowDown,
  SalesTimelineKind.cancelled => VIcons.error,
  SalesTimelineKind.other => VIcons.history,
};

VIcons _wideIcon(SalesTimelineKind kind) => switch (kind) {
  SalesTimelineKind.finalized => VIcons.success,
  SalesTimelineKind.payment => VIcons.coins,
  SalesTimelineKind.returnExchange => VIcons.history,
  SalesTimelineKind.refund => VIcons.restore,
  SalesTimelineKind.cancelled => VIcons.error,
  SalesTimelineKind.other => VIcons.info,
};

/// SG-09c iPhone (← `historyPage`, `t5.css:1449-1470`).
class SalesOrderHistoryNarrow extends StatelessWidget {
  const SalesOrderHistoryNarrow({
    super.key,
    required this.orderNumber,
    required this.customerName,
    required this.history,
    this.fallbackActorName,
  });

  final String orderNumber;
  final String customerName;
  final SalesOrderHistoryVm history;
  final String? fallbackActorName;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final rows = orderTimelineRows(
      history.timeline,
      fallbackActorName: fallbackActorName,
    );

    return Scaffold(
      key: const Key('wgt_sg08_history_page'),
      backgroundColor: colors.background,
      appBar: salesDetailNarrowAppBar(
        context,
        title: 'Lịch sử',
        onBack: () => Navigator.of(context).pop(),
        backKey: const Key('btn_sg08_history_back'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16), // t5.css:1452
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              key: const Key('wgt_sg08_history_context'),
              padding: const EdgeInsets.fromLTRB(2, 2, 2, 10), // t5.css:1454
              child: Text.rich(
                TextSpan(
                  style: VTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                  children: [
                    TextSpan(
                      text: orderNumber,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    TextSpan(text: ' · $customerName'),
                  ],
                ),
              ),
            ),
            Container(
              key: const Key('wgt_sg08_history_timeline'),
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ), // t5.css:1456
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(VRadius.card),
                border: Border.all(color: colors.borderDefault),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < rows.length; i++)
                    _NarrowTimelineEvent(
                      row: rows[i],
                      isLast: i == rows.length - 1,
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0), // t5.css:1469
              child: Text(
                'Mới nhất ở trên.',
                style: VTypography.caption.copyWith(
                  fontWeight: FontWeight.w400,
                  color: colors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NarrowTimelineEvent extends StatelessWidget {
  const _NarrowTimelineEvent({required this.row, required this.isLast});
  final SalesTimelineRowVm row;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isDanger = row.kind == SalesTimelineKind.cancelled;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28, // t5.css:1458
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isDanger ? colors.dangerBg : colors.surfaceBrand,
                    shape: BoxShape.circle,
                  ),
                  child: VIcon(
                    icon: _narrowIcon(row.kind),
                    size: 15,
                    color: isDanger ? colors.danger : colors.textBrand,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2, // t5.css:1461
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
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 4, bottom: isLast ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          row.title,
                          style: VTypography.bodySmall.copyWith(
                            height: 18 / 13,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      if (row.amountMinor != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          MoneyFormatter.formatMinor(row.amountMinor!),
                          style: VTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    row.actorLine,
                    style: VTypography.caption.copyWith(
                      fontWeight: FontWeight.w400,
                      height: 16 / 12,
                      color: colors.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (row.description != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      row.description!,
                      style: VTypography.caption.copyWith(
                        fontWeight: FontWeight.w400,
                        height: 16 / 12,
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// SG-09c Web — hộp 600 (← `webHistoryDialog`, `t5.css:1275-1285`).
class SalesOrderHistoryWide extends StatelessWidget {
  const SalesOrderHistoryWide({
    super.key,
    required this.orderNumber,
    required this.customerName,
    required this.history,
    this.fallbackActorName,
    required this.onBack,
    required this.onClose,
  });

  final String orderNumber;
  final String customerName;
  final SalesOrderHistoryVm history;
  final String? fallbackActorName;
  final VoidCallback onBack;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final rows = orderTimelineRows(
      history.timeline,
      fallbackActorName: fallbackActorName,
    );

    return SalesFormDialogFrame(
      key: const Key('wgt_sg08_history_page'),
      width: 600, // t5.css:1275
      title: 'Lịch sử',
      subtitle: '#$orderNumber · $customerName',
      monoSubtitle: true,
      headerDivider: true,
      onBack: onBack,
      backKey: const Key('btn_sg09_sub_back'),
      onClose: onClose,
      closeKey: const Key('btn_sg09_sub_close'),
      body: Padding(
        key: const Key('wgt_sg08_history_timeline'),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24), // t5.css:1276
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < rows.length; i++)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 36, // t5.css:1279
                      child: Column(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: i == 0 ? colors.surfaceBrand : VColors.neutral150,
                              shape: BoxShape.circle,
                            ),
                            child: VIcon(
                              icon: _wideIcon(rows[i].kind),
                              size: 18,
                              color: i == 0 ? colors.textBrand : colors.textSecondary,
                            ),
                          ),
                          if (i != rows.length - 1)
                            Expanded(
                              child: Container(
                                width: 2,
                                color: colors.borderDefault,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14), // t5.css:1277
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: 6,
                          bottom: i == rows.length - 1 ? 0 : 18,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 10,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  rows[i].title,
                                  style: VTypography.bodyDefault.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                if (rows[i].amountMinor != null)
                                  Text(
                                    MoneyFormatter.formatMinor(
                                      rows[i].amountMinor!,
                                    ),
                                    style: VTypography.bodyDefaultMono.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              rows[i].actorLine,
                              style: VTypography.bodySmall.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
