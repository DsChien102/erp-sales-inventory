import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/inventory/data/reports/reports_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/reports/reports_rules.dart';
import 'package:erp/features/inventory/presentation/reports/reports_ui.dart';
import 'package:flutter/material.dart';

/// Q16: Sản phẩm đã nhập từ một nhà cung cấp trong kỳ (sheet iPhone — bỏ nhánh web).
Future<void> showSupplierPurchaseSheet(
  BuildContext context,
  SupplierPurchaseRow supplier,
) {
  return showVAdaptiveSheet<void>(
    context: context,
    title: supplier.name,
    child: SupplierPurchaseSheetBody(supplier: supplier),
  );
}

class SupplierPurchaseSheetBody extends StatelessWidget {
  const SupplierPurchaseSheetBody({super.key, required this.supplier});

  final SupplierPurchaseRow supplier;

  @override
  Widget build(BuildContext context) {
    final products = supplier.products;

    final Widget list = products.isEmpty
        ? const ReportNote('Không có sản phẩm nhập trong kỳ.')
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < products.length; i++) ...[
                _mobileRow(products[i]),
                if (i < products.length - 1)
                  const SizedBox(height: VSpacing.space2),
              ],
            ],
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (supplier.rebateVnd > 0) ...[
          VKeyValueRow(
            label: 'Chiết khấu đạt mốc',
            value: MoneyFormatter.formatMinor(supplier.rebateVnd),
            mono: true,
          ),
          const SizedBox(height: VSpacing.space2),
        ],
        Flexible(child: SingleChildScrollView(child: list)),
        const SizedBox(height: VSpacing.space4),
        VButton(
          label: 'Đóng',
          variant: VButtonVariant.secondary,
          fullWidth: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _mobileRow(SupplierPurchaseProduct p) {
    return Builder(
      builder: (context) {
        final colors = context.vColors;
        return VListRow(
          title: p.name,
          subtitle: 'Mua ${formatQuantity(p.paidQty.toDouble())} · '
              'Tặng ${formatQuantity(p.freeQty.toDouble())} ${p.uom}',
          type: VListRowType.plain,
          trailing: Text(
            MoneyFormatter.formatMinor(p.landedVnd),
            style: VTypography.monoNumeric.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          contentBelow: p.avgLandedUnitCost == null
              ? null
              : Text(
                  'Đơn giá gốc ${unitCostText(p.avgLandedUnitCost!)}/${p.uom}',
                  style: VTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
        );
      },
    );
  }
}
