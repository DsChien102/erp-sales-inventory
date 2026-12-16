import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:flutter/material.dart';

import '../../logic/sales_compose_view.dart';
import '../models/shared/sales_sellable_product_vm.dart';
import 'web/sales_confirm_dialog_frame.dart';

/// O-01 — Select Sheet / hộp chọn đơn vị bán khi sản phẩm có nhiều unit.
///
/// Mặc định chọn đơn vị cơ sở; xác nhận mới trả unit về caller.
abstract final class SalesProductUnitSheet {
  static Future<SalesProductUnitVm?> show(
    BuildContext context, {
    required SalesSellableProductVm product,
    String? initialUnitId,
  }) {
    if (composeUsesWebLayout(MediaQuery.sizeOf(context))) {
      return showSalesConfirmDialog<SalesProductUnitVm>(
        context,
        semanticLabel: 'Chọn đơn vị bán',
        builder: (_) => _SalesProductUnitWebDialog(
          product: product,
          initialUnitId: initialUnitId,
        ),
      );
    }
    // TODO(design-system): showVBottomSheet chưa hỗ trợ heightFraction / snap
    // (vd. initialChildSize: 2/3, snap sizes). Khi DS thêm API, thay SizedBox
    // height thủ công bằng param chính thức.
    return showVBottomSheet<SalesProductUnitVm>(
      context: context,
      child: _SalesProductUnitSheetBody(
        product: product,
        initialUnitId: initialUnitId,
      ),
    );
  }
}

SalesProductUnitVm _resolveInitialUnit(
  SalesSellableProductVm product,
  List<SalesProductUnitVm> units,
  String? initialUnitId,
) {
  final preferredId = initialUnitId?.trim();
  if (preferredId != null && preferredId.isNotEmpty) {
    for (final unit in units) {
      if (unit.productUnitId == preferredId) return unit;
    }
  }
  return product.defaultUnit ?? units.first;
}

class _SalesProductUnitSheetBody extends StatefulWidget {
  const _SalesProductUnitSheetBody({
    required this.product,
    this.initialUnitId,
  });

  final SalesSellableProductVm product;
  final String? initialUnitId;

  @override
  State<_SalesProductUnitSheetBody> createState() =>
      _SalesProductUnitSheetBodyState();
}

class _SalesProductUnitSheetBodyState extends State<_SalesProductUnitSheetBody> {
  late String _selectedUnitId;

  List<SalesProductUnitVm> get _units => widget.product.selectableUnits;

  @override
  void initState() {
    super.initState();
    _selectedUnitId = _resolveInitialUnit(
      widget.product,
      _units,
      widget.initialUnitId,
    ).productUnitId;
  }

  SalesProductUnitVm get _selectedUnit =>
      _units.firstWhere((unit) => unit.productUnitId == _selectedUnitId);

  void _select(String unitId) {
    if (unitId == _selectedUnitId) return;
    setState(() => _selectedUnitId = unitId);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final sheetHeight = MediaQuery.sizeOf(context).height / 3;

    return SizedBox(
      height: sheetHeight,
      child: VPagePadding(
        child: Column(
          key: const Key('wgt_sg03_unit_sheet'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VText(
              'Chọn đơn vị bán',
              variant: VTextVariant.headingH4,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const VGap.md(),
            Expanded(
              child: RadioGroup<String>(
                groupValue: _selectedUnitId,
                onChanged: (value) {
                  if (value != null) _select(value);
                },
                child: ListView.separated(
                  itemCount: _units.length,
                  separatorBuilder: (_, _) => const VGap.sm(),
                  itemBuilder: (context, index) {
                    final unit = _units[index];
                    final selected = unit.productUnitId == _selectedUnitId;
                    return VCard(
                      key: Key('action_sg03_unit_${unit.productUnitId}'),
                      tone: selected ? VComponentTone.primary : null,
                      onTap: () => _select(unit.productUnitId),
                      child: Row(
                        children: [
                          VIconBox(
                            icon: VIcons.inventory,
                            size: 36,
                            iconSize: 20,
                            backgroundColor: selected
                                ? colors.successBgPressed
                                : colors.surfaceAlt,
                            iconColor: selected
                                ? colors.textBrand
                                : colors.textSecondary,
                            borderRadius: VRadius.card,
                          ),
                          const VGap.horizontalSm(),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                VText(
                                  unit.unitName,
                                  variant: VTextVariant.bodyDefault,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const VGap.xs(),
                                VText(
                                  _subtitle(unit),
                                  variant: VTextVariant.bodySmall,
                                  color: colors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                          const VGap.horizontalSm(),
                          IgnorePointer(
                            child: VRadio<String>(
                              value: unit.productUnitId,
                              onChanged: null,
                              semanticLabel: unit.unitName,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            const VGap.md(),
            Row(
              children: [
                Expanded(
                  child: VButton(
                    key: const Key('btn_sg03_unit_cancel'),
                    label: 'Hủy',
                    variant: VButtonVariant.secondary,
                    fullWidth: true,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const VGap.horizontalSm(),
                Expanded(
                  child: VButton(
                    key: const Key('btn_sg03_unit_confirm'),
                    label: 'Xác nhận',
                    variant: VButtonVariant.primary,
                    fullWidth: true,
                    onPressed: () => Navigator.of(context).pop(_selectedUnit),
                  ),
                ),
              ],
            ),
            const VGap.sm(),
          ],
        ),
      ),
    );
  }

  static String _subtitle(SalesProductUnitVm unit) {
    final price = MoneyFormatter.format(
      amountMinor: unit.unitPrice.amountMinor,
      currencyCode: unit.unitPrice.currencyCode,
    );
    final stock = unit.stockQuantity;
    if (stock == null) return price;
    return '$price · Tồn $stock';
  }
}

class _SalesProductUnitWebDialog extends StatefulWidget {
  const _SalesProductUnitWebDialog({
    required this.product,
    this.initialUnitId,
  });

  final SalesSellableProductVm product;
  final String? initialUnitId;

  @override
  State<_SalesProductUnitWebDialog> createState() =>
      _SalesProductUnitWebDialogState();
}

class _SalesProductUnitWebDialogState extends State<_SalesProductUnitWebDialog> {
  late String _selectedUnitId;

  List<SalesProductUnitVm> get _units => widget.product.selectableUnits;

  @override
  void initState() {
    super.initState();
    _selectedUnitId = _resolveInitialUnit(
      widget.product,
      _units,
      widget.initialUnitId,
    ).productUnitId;
  }

  SalesProductUnitVm get _selectedUnit =>
      _units.firstWhere((unit) => unit.productUnitId == _selectedUnitId);

  void _select(String unitId) {
    if (unitId == _selectedUnitId) return;
    setState(() => _selectedUnitId = unitId);
  }

  @override
  Widget build(BuildContext context) {
    final maxListHeight = MediaQuery.sizeOf(context).height * 0.6;
    return SalesConfirmDialogFrame(
      key: const Key('wgt_sg03_unit_sheet'),
      width: 440, // t5.css:702
      title: 'Chọn đơn vị bán',
      subtitle: widget.product.displayName,
      onClose: () => Navigator.of(context).pop(),
      closeKey: const Key('btn_sg03_unit_close'),
      bodyPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12), // t5.css:715
      body: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxListHeight),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final unit in _units)
                _WebUnitRow(
                  key: Key('action_sg03_unit_${unit.productUnitId}'),
                  unit: unit,
                  selected: unit.productUnitId == _selectedUnitId,
                  onTap: () => _select(unit.productUnitId),
                ),
            ],
          ),
        ),
      ),
      actions: [
        SizedBox(
          height: 40, // t5.css:713
          child: VButton(
            key: const Key('btn_sg03_unit_cancel'),
            label: 'Hủy',
            variant: VButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        SizedBox(
          height: 40, // t5.css:713
          child: VButton(
            key: const Key('btn_sg03_unit_confirm'),
            label: 'Xác nhận',
            variant: VButtonVariant.primary,
            onPressed: () => Navigator.of(context).pop(_selectedUnit),
          ),
        ),
      ],
    );
  }
}

class _WebUnitRow extends StatelessWidget {
  const _WebUnitRow({
    super.key,
    required this.unit,
    required this.selected,
    required this.onTap,
  });

  final SalesProductUnitVm unit;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final price = MoneyFormatter.format(
      amountMinor: unit.unitPrice.amountMinor,
      currencyCode: unit.unitPrice.currencyCode,
    );

    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Material(
        color: selected ? colors.surfaceBrand : Colors.transparent,
        borderRadius: BorderRadius.circular(VRadius.r8), // t5.css:716
        child: InkWell(
          onTap: onTap,
          hoverColor: selected ? colors.surfaceBrand : VColors.neutral50,
          borderRadius: BorderRadius.circular(VRadius.r8),
          child: Container(
            padding: const EdgeInsets.all(12), // t5.css:716
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(VRadius.r8),
              border: selected
                  ? Border.all(color: colors.borderBrand) // t5.css:718
                  : null,
            ),
            child: Row(
              children: [
                _WebRadioDot(selected: selected),
                const SizedBox(width: 12), // t5.css:716
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        unit.unitName,
                        style: VTypography.bodyDefault.copyWith(
                          height: 22 / 14, // t5.css:721
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      if (unit.stockQuantity != null)
                        Text(
                          'Tồn ${unit.stockQuantity}',
                          style: VTypography.bodySmall.copyWith(
                            height: 20 / 13, // t5.css:722
                            color: colors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12), // t5.css:716
                Text(
                  price,
                  style: VTypography.bodyDefaultMono.copyWith(
                    fontWeight: FontWeight.w600, // t5.css:723
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WebRadioDot extends StatelessWidget {
  const _WebRadioDot({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      width: 20, // t5.css:719
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? colors.primary : Colors.transparent,
        border: Border.all(
          color: selected ? colors.primary : colors.borderInput,
          width: 2, // t5.css:719
        ),
      ),
      child: selected
          ? Center(
              child: Container(
                width: 8, // t5.css:720 inset 4px
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.surface,
                ),
              ),
            )
          : null,
    );
  }
}
