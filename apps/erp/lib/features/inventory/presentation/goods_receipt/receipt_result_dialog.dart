import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_detail_state.dart';
import 'package:erp/features/inventory/logic/goods_receipt/receipt_view.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_paper.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Hộp kết quả nhận hàng 960 trên web (Q12 — `webReceiptResult`, `receipt-view-web.js:42-53`).
class ReceiptResultDialog extends StatelessWidget {
  const ReceiptResultDialog({
    super.key,
    required this.result,
    required this.detailState,
    required this.onRetry,
    required this.onClose,
    this.onPrint,
  });

  final RecordReceiptResult result;
  final ReceiptDetailState detailState;
  final VoidCallback onRetry;
  final VoidCallback onClose;
  final VoidCallback? onPrint;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isReady =
        detailState.status == ReceiptDetailStatus.ready &&
        detailState.receipt != null;

    final title = Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'Phiếu nhận '),
          TextSpan(
            text: result.receiptNo,
            style: const TextStyle(
              fontFamily: VTypography.monoFontFamily,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );

    final subtitle = [
      result.supplierName,
      if (result.supplierDocNo != null && result.supplierDocNo!.isNotEmpty)
        result.supplierDocNo!,
      receiptDateLabel(result.businessDate),
    ].join(' · ');

    final body = <Widget>[
      for (final program in result.reachedPrograms)
        _ReachedProgramBanner(program: program),
    ];

    switch (detailState.status) {
      case ReceiptDetailStatus.loading:
        final skelColor = colors.borderDefault.withValues(alpha: 0.5);
        body.addAll([
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: skelColor,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: skelColor,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ]);
      case ReceiptDetailStatus.notFound:
        body.add(
          const ReceiptCenterMessage(
            icon: VIcons.inbox,
            danger: false,
            title: 'Không tìm thấy phiếu nhận hàng.',
            message: 'Phiếu có thể đã bị xoá hoặc đường dẫn không đúng.',
          ),
        );
      case ReceiptDetailStatus.loadError:
        body.add(
          ReceiptCenterMessage(
            icon: VIcons.error,
            danger: true,
            title: 'Đã có lỗi xảy ra khi tải phiếu nhận.',
            message: 'Kiểm tra kết nối rồi thử lại.',
            action: VButton(
              label: 'Thử lại',
              variant: VButtonVariant.secondary,
              onPressed: onRetry,
            ),
          ),
        );
      case ReceiptDetailStatus.ready:
        body.add(ReceiptPaper(detail: detailState.receipt!));
    }

    return ReceiptDialogFrame(
      title: title,
      subtitle: subtitle,
      body: body,
      onClose: onClose,
      footer: Row(
        children: [
          VButton(
            label: 'In phiếu',
            variant: VButtonVariant.tertiary,
            onPressed: isReady ? onPrint : null,
          ),
          const Spacer(),
          VButton(
            label: 'Xem tồn kho',
            variant: VButtonVariant.secondary,
            onPressed: () => context.go('/warehouse/stock'),
          ),
          const SizedBox(width: 8),
          VButton(
            label: 'Nhận tiếp',
            variant: VButtonVariant.primary,
            onPressed: () => context.go('/warehouse/receipts/new'),
          ),
        ],
      ),
    );
  }
}

class _ReachedProgramBanner extends StatelessWidget {
  const _ReachedProgramBanner({required this.program});

  final ReceiptReachedProgram program;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ), // t7.css:1306
      decoration: BoxDecoration(
        color: colors.warningBg,
        border: Border.all(color: colors.warning),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          VIcon(
            icon: VIcons.warning,
            size: 20, // t7.css:1307
            color: colors.warning,
          ),
          const SizedBox(width: 12), // t7.css:1306
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chương trình đạt mốc',
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 18 / 13, // t7.css:1308-1309
                    fontWeight: FontWeight.w700,
                    color: colors.warning,
                  ),
                ),
                Text(
                  '${program.name} — có thể ghi nhận chiết khấu.',
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 18 / 13,
                    fontWeight: FontWeight.w400,
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          VButton(
            label: 'Xem chương trình',
            variant: VButtonVariant.secondary,
            size: VButtonSize.small,
            onPressed: () => context.push(
              '/warehouse/supplier-programs/${Uri.encodeComponent(program.programId)}',
            ),
          ),
        ],
      ),
    );
  }
}
