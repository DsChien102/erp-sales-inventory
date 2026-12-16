import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/supplier_rebate/supplier_rebate_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';
import 'package:erp/features/inventory/logic/supplier_program/program_detail_state.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_rules.dart';
import 'package:erp/features/inventory/logic/supplier_rebate/rebate_view.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dialog_frame.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_icon_box.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_stat_pair.dart';
import 'package:flutter/material.dart';

/// Hộp kết quả ghi nhận chiết khấu web 600px (Q8a — `rebate-result-web.js`, `t7.css:1403-1405, 1506-1508`).
class RebateResultDialog extends StatelessWidget {
  const RebateResultDialog({
    super.key,
    required this.state,
    this.previewInventoryTotal,
    required this.onClose,
    required this.onGoWarehouse,
    required this.onRetry,
  });

  final ProgramDetailState state;
  final int? previewInventoryTotal;
  final VoidCallback onClose;
  final VoidCallback onGoWarehouse;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    if (state.status == ProgramDetailStatus.loading) {
      return InventoryDialogFrame(
        width: 600,
        leading: const InventoryIconBox(
          icon: VIcons.coins,
          tone: InventoryIconTone.neutral,
        ),
        title: 'Kết quả ghi nhận chiết khấu',
        onClose: onClose,
        body: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            VSkeleton(height: 76, borderRadius: 10),
            SizedBox(height: 12),
            VSkeleton(height: 96, borderRadius: 8),
          ],
        ),
        footer: [
          const Spacer(),
          VButton(
            label: 'Đóng',
            variant: VButtonVariant.primary,
            onPressed: onClose,
          ),
        ],
      );
    }

    final detail = state.data;
    final rebate = detail?.rebate;
    if (state.status != ProgramDetailStatus.ready ||
        detail == null ||
        rebate == null) {
      return InventoryDialogFrame(
        width: 600,
        leading: const InventoryIconBox(
          icon: VIcons.error,
          tone: InventoryIconTone.danger,
        ),
        title: 'Không tải được kết quả chiết khấu',
        subtitle: 'Kiểm tra kết nối rồi thử lại.',
        body: const SizedBox(height: 20),
        bodyPadding: EdgeInsets.zero,
        onClose: onClose,
        footer: [
          const Spacer(),
          VButton(
            label: 'Đóng',
            variant: VButtonVariant.secondary,
            onPressed: onClose,
          ),
          VButton(
            label: 'Thử lại',
            variant: VButtonVariant.primary,
            onPressed: onRetry,
          ),
        ],
      );
    }

    final stockChanged = rebate.inventoryPartVnd != null &&
        stockChangedSincePreview(
          previewInventoryTotal,
          rebate.inventoryPartVnd!,
        );
    final uom = detail.row.commonUom ??
        (rebate.allocations.isNotEmpty ? rebate.allocations.first.uom : '');

    return InventoryDialogFrame(
      width: 600,
      showClose: true,
      footerStart: true,
      leading: const InventoryIconBox(
        icon: VIcons.check,
        tone: InventoryIconTone.brand,
      ),
      title: 'Đã ghi nhận chiết khấu',
      subtitle: rebateResultSentence(
        detail.row.supplierName,
        detail.row.name,
        rebate.rebateAmountVnd,
      ),
      onClose: onClose,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          InventoryStatPair(
            leftLabel: 'Giảm giá trị tồn',
            leftValue: formatVnd(rebate.inventoryPartVnd),
            rightLabel: 'Giảm giá vốn hàng đã bán',
            rightValue: formatVnd(rebate.cogsPartVnd),
          ),
          if (stockChanged) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                VIcon(
                  icon: VIcons.info,
                  size: 16, // t7.css:1508
                  color: colors.textSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tồn đã đổi từ lúc xem trước, số đã tính lại theo tồn hiện tại.',
                    style: VTypography.caption.copyWith(
                      fontSize: 12, // t7.css:1508
                      height: 1.55,
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16), // margin-top 8 + cap
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'TỒN KHO ĐÃ ĐỔI',
              style: VTypography.caption.copyWith(
                fontSize: 12, // t7.css:1405 (.t7cp-cap)
                height: 1.55,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
              ),
            ),
          ),
          _ResultTable(
            allocations: rebate.allocations,
            uom: uom,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 9), // t7.css:1429 (.t7cs-dl)
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: colors.borderDefault),
                bottom: BorderSide(color: colors.borderDefault),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Chứng từ',
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 1.55,
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                Text(
                  '${rebate.documentNo} · ${formatDateDdMmYyyy(rebate.documentDate)}',
                  style: VTypography.monoNumeric.copyWith(
                    fontSize: 13,
                    height: 1.55,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      footer: [
        VButton(
          label: 'Về Kho',
          variant: VButtonVariant.tertiary,
          onPressed: onGoWarehouse,
        ),
        const Spacer(),
        VButton(
          label: 'Đóng',
          variant: VButtonVariant.primary,
          onPressed: onClose,
        ),
      ],
    );
  }
}

class _ResultTable extends StatelessWidget {
  const _ResultTable({
    required this.allocations,
    required this.uom,
  });

  final List<RebateAllocation> allocations;
  final String uom;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final oldHeader = uom.isNotEmpty ? 'Bình quân cũ (đ/$uom)' : 'Bình quân cũ';

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8), // t7.css:1506 (.t7rx-t)
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        columnWidths: const {
          0: FlexColumnWidth(1.6),
          1: FlexColumnWidth(1.4),
          2: FlexColumnWidth(1.1),
          3: FlexColumnWidth(0.9),
        },
        children: [
          TableRow(
            decoration: BoxDecoration(
              color: colors.background,
              border: Border(
                bottom: BorderSide(color: colors.borderDefault),
              ),
            ),
            children: [
              _th(context, 'Sản phẩm'),
              _th(context, oldHeader, numeric: true),
              _th(context, 'Bình quân mới', numeric: true),
              _th(context, 'Giảm', numeric: true),
            ],
          ),
          for (var i = 0; i < allocations.length; i++)
            _buildRow(context, allocations[i], isLast: i == allocations.length - 1),
        ],
      ),
    );
  }

  TableRow _buildRow(
    BuildContext context,
    RebateAllocation a, {
    required bool isLast,
  }) {
    final colors = context.vColors;
    final diff = (a.avgCostBefore != null && a.avgCostAfter != null)
        ? a.avgCostBefore! - a.avgCostAfter!
        : null;
    final decreaseText =
        diff != null ? '\u2212${groupPlain(diff)}' : '—';

    return TableRow(
      decoration: BoxDecoration(
        border: isLast
            ? null // t7.css:1506 last-child no border
            : Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      children: [
        _td(context, a.name, bold: true),
        _td(context, groupPlain(a.avgCostBefore), numeric: true, mono: true),
        _td(
          context,
          groupPlain(a.avgCostAfter),
          numeric: true,
          mono: true,
          bold: true,
        ),
        _td(
          context,
          decreaseText,
          numeric: true,
          mono: true,
          weight: FontWeight.w600,
          color: colors.textBrand, // t7.css:1507 (.t7rx-dn)
        ),
      ],
    );
  }

  Widget _th(
    BuildContext context,
    String text, {
    bool numeric = false,
  }) {
    final colors = context.vColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40), // t7.css:609
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), // t7.css:609
        child: Align(
          alignment: numeric ? Alignment.centerRight : Alignment.centerLeft,
          child: Text(
            text,
            textAlign: numeric ? TextAlign.right : TextAlign.left,
            style: VTypography.caption.copyWith(
              fontSize: 12, // t7.css:611
              height: 18 / 12,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _td(
    BuildContext context,
    String text, {
    bool numeric = false,
    bool mono = false,
    bool bold = false,
    FontWeight? weight,
    Color? color,
  }) {
    final colors = context.vColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56), // t7.css:610
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), // t7.css:610
        child: Align(
          alignment: numeric ? Alignment.centerRight : Alignment.centerLeft,
          child: Text(
            text,
            textAlign: numeric ? TextAlign.right : TextAlign.left,
            style: (mono ? VTypography.monoNumeric : VTypography.bodyDefault)
                .copyWith(
              fontSize: 14, // t7.css:610 (--sh-fs-md đè .t7rx-t 13)
              height: 1.55,
              fontWeight: weight ?? (bold ? FontWeight.w700 : FontWeight.w400),
              color: color ?? colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
