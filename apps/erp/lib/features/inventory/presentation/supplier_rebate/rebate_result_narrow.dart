import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_detail_state.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_rules.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_view.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_slip.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_states.dart';
import 'package:flutter/material.dart';

/// Màn kết quả ghi nhận chiết khấu iPhone — kiểu "Biên lai" (Q8b — `supplier.js:438-458`, `t7.css:2253-2257, 2437`).
class RebateResultNarrow extends StatelessWidget {
  const RebateResultNarrow({
    super.key,
    required this.state,
    this.previewInventoryTotal,
    required this.onClose,
    required this.onGoWarehouse,
    required this.onViewProgram,
    required this.onRetry,
  });

  final ProgramDetailState state;
  final int? previewInventoryTotal;
  final VoidCallback onClose;
  final VoidCallback onGoWarehouse;
  final VoidCallback onViewProgram;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    if (state.status == ProgramDetailStatus.loading) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: const VAppBar(
          title: 'Kết quả',
          showBackButton: false,
        ),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: InventoryLoading(
            blocks: [
              InventorySkeletonBlock.text,
              InventorySkeletonBlock.card,
              InventorySkeletonBlock.row,
            ],
          ),
        ),
      );
    }

    final detail = state.data;
    final rebate = detail?.rebate;
    if (state.status != ProgramDetailStatus.ready ||
        detail == null ||
        rebate == null) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: VAppBar(
          title: 'Kết quả',
          leading: IconButton(
            tooltip: 'Đóng',
            icon: VIcon(
              icon: VIcons.close,
              size: 22,
              color: colors.textPrimary,
            ),
            onPressed: onClose,
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: InventoryEmpty(
              title: 'Không tải được kết quả chiết khấu',
              description: 'Kiểm tra kết nối rồi thử lại.',
              actionLabel: 'Thử lại',
              onAction: onRetry,
            ),
          ),
        ),
      );
    }

    final stockChanged = rebate.inventoryPartVnd != null &&
        stockChangedSincePreview(
          previewInventoryTotal,
          rebate.inventoryPartVnd!,
        );

    final amountWidget = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InventorySlipAmount(
          label: 'Số tiền ghi nhận',
          value: formatVnd(rebate.rebateAmountVnd),
          caption: '',
        ),
        const SizedBox(height: 16), // t7.css:2254
        InventorySlipStatPair(
          leftLabel: 'Giảm giá trị tồn',
          leftValue: formatVnd(rebate.inventoryPartVnd),
          rightLabel: 'Giảm giá vốn đã bán',
          rightValue: formatVnd(rebate.cogsPartVnd),
        ),
      ],
    );

    final middleWidget = Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Giá vốn đã đổi',
            style: VTypography.caption.copyWith(
              fontSize: 12,
              height: 1.55,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < rebate.allocations.length; i++) ...[
            if (i > 0)
              Divider(height: 1, thickness: 1, color: colors.borderDefault),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rebate.allocations[i].name,
                          style: VTypography.bodySmall.copyWith(
                            fontSize: 13,
                            height: 1.55,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          'Bình quân · ${rebate.allocations[i].uom}',
                          style: VTypography.caption.copyWith(
                            fontSize: 12,
                            height: 1.55,
                            fontWeight: FontWeight.w400,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        groupPlain(rebate.allocations[i].avgCostBefore),
                        style: VTypography.monoNumeric.copyWith(
                          fontSize: 13,
                          height: 1.55,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(width: 4),
                      VIcon(
                        icon: VIcons.arrowRight,
                        size: 14,
                        color: colors.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        groupPlain(rebate.allocations[i].avgCostAfter),
                        style: VTypography.monoNumeric.copyWith(
                          fontSize: 13,
                          height: 1.55,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );

    final metaFooter = stockChanged
        ? Padding(
            padding: const EdgeInsets.only(top: 8), // t7.css:2437 (.t7kgm-chg)
            child: Text(
              'Tồn đã đổi từ lúc xem trước, số đã tính lại theo tồn hiện tại.',
              style: VTypography.caption.copyWith(
                fontSize: 12,
                height: 16 / 12,
                fontWeight: FontWeight.w400,
                color: colors.textSecondary,
              ),
            ),
          )
        : null;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: VAppBar(
        title: 'Kết quả',
        leading: IconButton(
          tooltip: 'Đóng',
          icon: VIcon(
            icon: VIcons.close,
            size: 22,
            color: colors.textPrimary,
          ),
          onPressed: onClose,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: InventorySlip(
          icon: VIcons.check,
          title: 'Đã ghi nhận chiết khấu',
          desc: '${detail.row.supplierName} · ${detail.row.name}',
          amount: amountWidget,
          middle: middleWidget,
          meta: [
            ('Chứng từ', rebate.documentNo, true),
            ('Ngày chứng từ', formatDateDdMmYyyy(rebate.documentDate), true),
          ],
          metaFooter: metaFooter,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.borderDefault)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: VButton(
                  label: 'Về Kho',
                  variant: VButtonVariant.secondary,
                  fullWidth: true,
                  onPressed: onGoWarehouse,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: VButton(
                  label: 'Xem chương trình',
                  variant: VButtonVariant.primary,
                  fullWidth: true,
                  onPressed: onViewProgram,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
