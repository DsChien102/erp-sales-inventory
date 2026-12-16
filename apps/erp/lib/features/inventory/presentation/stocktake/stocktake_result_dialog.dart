import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_result_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_result_view.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_rules.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/stocktake/stocktake_report_paper.dart';
import 'package:flutter/material.dart';

/// Hộp 960 "Biên bản kiểm kê" trên web (Q12 — `webStocktakeResult`, `stocktake-result-web.js`).
class StocktakeResultDialog extends StatelessWidget {
  const StocktakeResultDialog({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onClose,
    required this.onViewStock,
    this.onPrint,
  });

  final StocktakeResultState state;
  final VoidCallback onRetry;
  final VoidCallback onClose;
  final VoidCallback onViewStock;
  final VoidCallback? onPrint;

  @override
  Widget build(BuildContext context) {
    final session = state.session;

    if (state.status == StocktakeResultLoadStatus.loading) {
      return ReceiptDialogFrame(
        title: const Text('Kết quả kiểm kê'),
        body: const [
          VSkeleton(width: double.infinity, height: 220, borderRadius: 12),
        ],
        footer: Row(
          children: [
            const Spacer(),
            VButton(label: 'Đóng', onPressed: onClose),
          ],
        ),
        onClose: onClose,
      );
    }

    if (state.status == StocktakeResultLoadStatus.error || session == null) {
      final desc = state.errorIsNetwork
          ? 'Kiểm tra kết nối rồi thử lại.'
          : (state.errorMessage ?? 'Kiểm tra kết nối rồi thử lại.');
      return ReceiptDialogFrame(
        title: const Text('Kết quả kiểm kê'),
        body: [
          Container(
            decoration: BoxDecoration(
              color: context.vColors.surface,
              border: Border.all(color: context.vColors.borderDefault),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ReceiptCenterMessage(
              icon: VIcons.error,
              danger: true,
              title: 'Không tải được kết quả kiểm kê',
              message: desc,
              action: VButton(
                label: 'Thử lại',
                variant: VButtonVariant.secondary,
                onPressed: onRetry,
              ),
            ),
          ),
        ],
        footer: Row(
          children: [
            const Spacer(),
            VButton(label: 'Đóng', onPressed: onClose),
          ],
        ),
        onClose: onClose,
      );
    }

    final (badgeLabel, badgeTone) = stocktakeStatusBadge(session.status);
    final outcome = stocktakeOutcome(session);

    return ReceiptDialogFrame(
      title: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          const Text('Phiên '),
          Text(
            session.code,
            style: TextStyle(
              fontFamily: VTypography.monoFontFamily,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 6), // t7.css:1352
          VBadge(label: badgeLabel, tone: badgeTone),
        ],
      ),
      subtitle: stocktakeDialogSubtitle(session),
      body: [
        StocktakeReportPaper(session: session),
      ],
      footer: Row(
        children: [
          VButton(
            label: 'In biên bản',
            variant: VButtonVariant.tertiary,
            onPressed: onPrint,
          ),
          const Spacer(),
          if (outcome != StocktakeOutcome.cancelled) ...[
            VButton(
              label: 'Xem tồn kho',
              variant: VButtonVariant.secondary,
              onPressed: onViewStock,
            ),
            const SizedBox(width: 8),
          ],
          VButton(
            label: 'Đóng',
            onPressed: onClose,
          ),
        ],
      ),
      onClose: onClose,
    );
  }
}
