import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models.dart';
import '../../../logic/product_guided_create_cubit.dart';
import '../../../logic/product_guided_create_state.dart';
import '../../utils/catalog_currency_formatters.dart';
import '../../utils/product_create_view.dart';
import '../custom_fields/product_custom_field_input_widget.dart';
import '../price/product_segmented_choice.dart';
import '../product_guided_fields.dart';
import '../product_image_picker_panel.dart';
import '../tenant_measurement_unit_search_field.dart';
import 'product_create_controllers.dart';
import 'product_create_custom_field_rows.dart';

/// 24px circular badge used in both the web nav rail and web section header (Q4).
class CreateSectionMark extends StatelessWidget {
  const CreateSectionMark({
    super.key,
    required this.index,
    required this.tone,
    this.selected = false,
  });

  final int index;
  final CreateSectionTone tone;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    final Color bg;
    final Color border;
    final Widget content;

    switch (tone) {
      case CreateSectionTone.done:
        bg = colors.successBg;
        border = colors.success;
        content = Icon(Icons.check, size: 14, color: colors.success);
      case CreateSectionTone.error:
        bg = colors.dangerBg;
        border = colors.danger;
        content = Text(
          '!',
          style: VTypography.caption.copyWith(
            height: 1,
            fontWeight: FontWeight.w700,
            color: colors.danger,
          ),
        );
      case CreateSectionTone.none:
        bg = selected ? colors.primary : colors.surface;
        border = selected ? colors.primary : colors.borderStrong;
        content = Text(
          '${index + 1}',
          style: VTypography.caption.copyWith(
            height: 1,
            fontWeight: FontWeight.w700,
            color: selected ? colors.textInverse : colors.textSecondary,
          ),
        );
    }

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: border),
      ),
      alignment: Alignment.center,
      child: content,
    );
  }
}

/// Warning banner box (`.t2-warnbox`, Q24 / Q31 / Q32).
class CreateWarnBox extends StatelessWidget {
  const CreateWarnBox({
    super.key,
    required this.text,
    this.onTap,
    this.small = false,
  });

  final String text;
  final VoidCallback? onTap;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final box = Container(
      padding: const EdgeInsets.all(VSpacing.space3),
      decoration: BoxDecoration(
        color: colors.warningBg,
        borderRadius: BorderRadius.circular(VRadius.input),
        border: Border.all(color: colors.warning.withValues(alpha: 0.3)),
      ),
      child: VText(
        text,
        variant: small ? VTextVariant.bodySmall : VTextVariant.bodyDefault,
        color: colors.warning,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
    );
    if (onTap == null) return box;
    return GestureDetector(onTap: onTap, child: box);
  }
}

/// Step 0: Nhận diện (Q15).
class ProductCreateIdentificationSection extends StatelessWidget {
  const ProductCreateIdentificationSection({
    super.key,
    required this.state,
    required this.controllers,
    this.onOpenDuplicateProduct,
  });

  final ProductGuidedCreateState state;
  final ProductCreateControllers controllers;
  final void Function(String productId, String productName)? onOpenDuplicateProduct;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final cubit = context.read<ProductGuidedCreateCubit>();
    final hasLot = state.trackingMode == ProductTrackingMode.lot;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VField(
          invalid: state.showValidationErrors && !state.isStep1Valid,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const VFieldLabel('Tên nội bộ', isRequired: true),
              VTextField(
                key: const Key('input_guided_name'),
                controller: controllers.name,
                hintText: 'Ví dụ: Amoxicillin 500mg',
                textStyle: VTypography.bodyDefault.copyWith(color: colors.textPrimary),
                onChanged: cubit.updateName,
              ),
              if (state.showValidationErrors && !state.isStep1Valid)
                const VFieldError('Tên nội bộ không được bỏ trống'),
            ],
          ),
        ),
        const SizedBox(height: VSpacing.space3),
        VField(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const VFieldLabel('Tên thương mại'),
              VTextField(
                controller: controllers.tradeName,
                hintText: 'Tên hiển thị cho khách',
                textStyle: VTypography.bodyDefault.copyWith(color: colors.textPrimary),
                onChanged: cubit.updateTradeName,
              ),
            ],
          ),
        ),
        const SizedBox(height: VSpacing.space3),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: VField(
                invalid: state.skuError != null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const VFieldLabel('SKU'),
                    VTextField(
                      key: const Key('input_guided_sku'),
                      controller: controllers.sku,
                      focusNode: controllers.skuFocus,
                      hintText: 'Nhập mã SKU',
                      textStyle: VTypography.bodyDefault.copyWith(color: colors.textPrimary),
                      onChanged: cubit.updateSku,
                      onSubmitted: (_) => cubit.checkDuplicateCodes(),
                    ),
                    if (state.skuError != null) VFieldError(state.skuError!),
                  ],
                ),
              ),
            ),
            const SizedBox(width: VSpacing.space3),
            Expanded(
              child: VField(
                invalid: state.barcodeError != null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const VFieldLabel('Barcode'),
                    VTextField(
                      key: const Key('input_guided_barcode'),
                      controller: controllers.barcode,
                      focusNode: controllers.barcodeFocus,
                      hintText: 'Quét hoặc nhập',
                      suffixIcon: IconButton(
                        icon: Icon(Icons.qr_code_scanner, color: colors.primary),
                        onPressed: () {},
                      ),
                      textStyle: VTypography.bodyDefault.copyWith(color: colors.textPrimary),
                      onChanged: cubit.updateBarcode,
                      onSubmitted: (_) => cubit.checkDuplicateCodes(),
                    ),
                    if (state.barcodeError != null) VFieldError(state.barcodeError!),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (state.duplicateProductId != null && state.duplicateProductName != null) ...[
          const SizedBox(height: VSpacing.space2),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const Key('btn_open_duplicate_product'),
              onPressed: onOpenDuplicateProduct == null
                  ? null
                  : () => onOpenDuplicateProduct!(
                        state.duplicateProductId!,
                        state.duplicateProductName!,
                      ),
              icon: Icon(Icons.open_in_new, size: 16, color: colors.primary),
              label: VText(
                'Mở sản phẩm "${state.duplicateProductName}"',
                variant: VTextVariant.bodySmall,
                color: colors.primary,
              ),
            ),
          ),
        ],
        const SizedBox(height: VSpacing.space3),
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: VText(
                      'Quản lý theo lô',
                      variant: VTextVariant.bodyDefault,
                      color: colors.textPrimary,
                    ),
                  ),
                  VSwitch(
                    key: const Key('switch_guided_tracking_mode'),
                    value: hasLot,
                    enabled: true,
                    onChanged: (val) => cubit.setTrackingMode(
                      val ? ProductTrackingMode.lot : ProductTrackingMode.none,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: VSpacing.space4),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: VText(
                      'Bắt buộc hạn dùng',
                      variant: VTextVariant.bodyDefault,
                      color: hasLot ? colors.textPrimary : colors.textSecondary,
                    ),
                  ),
                  VSwitch(
                    key: const Key('switch_guided_expiry_required'),
                    value: state.expiryRequired,
                    enabled: hasLot,
                    onChanged: hasLot ? cubit.setExpiryRequired : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Step 1: Ảnh (Q16).
class ProductCreateImagesSection extends StatelessWidget {
  const ProductCreateImagesSection({
    super.key,
    required this.state,
    required this.compact,
  });

  final ProductGuidedCreateState state;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final cubit = context.read<ProductGuidedCreateCubit>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProductImagePickerPanel(
          drafts: state.imageDrafts,
          coverImageIndex: state.coverImageIndex,
          maxImages: ProductGuidedCreateState.maxImages,
          onPickImage: cubit.pickImages,
          onDropFiles: cubit.addDroppedImages,
          onSetCover: cubit.setCoverImageIndex,
          onRemoveAt: cubit.removeImageAt,
        ),
        if (!compact && state.imageDrafts.isEmpty) ...[
          const SizedBox(height: VSpacing.space2),
          VText(
            'Chưa có ảnh',
            variant: VTextVariant.caption,
            color: colors.textSecondary,
          ),
        ],
        if (state.hasUploadFailures) ...[
          const SizedBox(height: VSpacing.space2),
          VText(
            'Một số ảnh tải lên thất bại — bạn vẫn có thể lưu sản phẩm với ảnh đã tải thành công.',
            variant: VTextVariant.caption,
            color: colors.textSecondary,
          ),
        ],
      ],
    );
  }
}

/// Step 2: Đơn vị cơ sở (Q17).
class ProductCreateBaseUnitSection extends StatelessWidget {
  const ProductCreateBaseUnitSection({
    super.key,
    required this.state,
    required this.controllers,
    required this.compact,
  });

  final ProductGuidedCreateState state;
  final ProductCreateControllers controllers;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final cubit = context.read<ProductGuidedCreateCubit>();

    if (compact) {
      return TenantMeasurementUnitSearchField(
        controller: controllers.baseUnit,
        focusNode: controllers.unitFocus,
        units: state.tenantUnits,
        isUnitsLoading: state.isTenantUnitsLoading,
        hintText: 'Ví dụ: Hộp, Viên, Chai...',
        useVTextField: true,
        inlineSuggestions: true,
        onChanged: cubit.updateBaseUnit,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VText(
          'Chọn đơn vị gốc để tính tồn kho và giá bán. Có thể bổ sung sau.',
          variant: VTextVariant.bodySmall,
          color: colors.textSecondary,
        ),
        const SizedBox(height: VSpacing.space3),
        ProductGuidedFields.buildLabel(context, 'Đơn vị cơ sở'),
        TenantMeasurementUnitSearchField(
          controller: controllers.baseUnit,
          focusNode: controllers.unitFocus,
          units: state.tenantUnits,
          isUnitsLoading: state.isTenantUnitsLoading,
          hintText: 'Ví dụ: Hộp, Viên, Chai...',
          inputDecoration: ProductGuidedFields.buildInputDecoration(
            context,
            'Ví dụ: Hộp, Viên, Chai...',
          ),
          textStyle: VTypography.bodyDefault.copyWith(color: colors.textPrimary),
          onChanged: cubit.updateBaseUnit,
        ),
      ],
    );
  }
}

/// Step 3: Giá cơ sở (Q24, Q31).
class ProductCreateBaseCostSection extends StatelessWidget {
  const ProductCreateBaseCostSection({
    super.key,
    required this.state,
    required this.controllers,
    required this.unitCommitted,
    required this.onNeedUnit,
  });

  final ProductGuidedCreateState state;
  final ProductCreateControllers controllers;
  final bool unitCommitted;
  final VoidCallback onNeedUnit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final cubit = context.read<ProductGuidedCreateCubit>();

    if (!unitCommitted) {
      return CreateWarnBox(
        text: 'Cần thiết lập đơn vị cơ sở ở bước trước rồi mới nhập được giá cơ sở.',
        onTap: onNeedUnit,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VText(
          'Giá cơ sở dùng để tính giá bán gợi ý.',
          variant: VTextVariant.bodySmall,
          color: colors.textSecondary,
        ),
        const SizedBox(height: VSpacing.space3),
        ProductGuidedFields.buildLabel(
          context,
          'Giá cơ sở (${state.baseUnit.trim()})',
        ),
        VField(
          invalid: state.showValidationErrors && state.baseCostError != null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              VMoneyField(
                key: const Key('input_guided_base_cost'),
                controller: controllers.baseCost,
                hintText: 'Nhập giá cơ sở',
                suffixText: 'đ',
                textStyle: VTypography.bodyDefault.copyWith(color: colors.textPrimary),
                min: 0,
                onChanged: (_) => cubit.updateBaseCost(controllers.baseCost.text),
              ),
              if (state.showValidationErrors && state.baseCostError != null)
                VFieldError(state.baseCostError!),
            ],
          ),
        ),
      ],
    );
  }
}

/// Step 4: Khung giá bán (Q24, Q28, Q32).
class ProductCreatePriceBandsSection extends StatelessWidget {
  const ProductCreatePriceBandsSection({
    super.key,
    required this.state,
    required this.controllers,
    required this.compact,
    required this.unitCommitted,
    required this.onNeedUnit,
  });

  final ProductGuidedCreateState state;
  final ProductCreateControllers controllers;
  final bool compact;
  final bool unitCommitted;
  final VoidCallback onNeedUnit;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final cubit = context.read<ProductGuidedCreateCubit>();
    final baseCost = (parseCatalogCurrencyAmount(state.baseCost) ?? 0).toDouble();

    if (!unitCommitted) {
      return CreateWarnBox(
        text: 'Cần thiết lập đơn vị cơ sở ở bước trước rồi mới nhập được khung giá bán.',
        onTap: onNeedUnit,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!compact) ...[
          VText(
            'Thiết lập giá bán của sản phẩm. Bạn có thể chọn cách định giá tự động hoặc nhập thủ công.',
            variant: VTextVariant.bodySmall,
            color: colors.textSecondary,
          ),
          const SizedBox(height: VSpacing.space3),
          Row(
            children: [
              Expanded(
                child: _buildPricingMethodCard(
                  context: context,
                  label: 'Giá cửa hàng',
                  isSelected: state.pricingMethod == 'storeRule',
                  onTap: () => cubit.updatePricingMethod('storeRule'),
                ),
              ),
              const SizedBox(width: VSpacing.space2),
              Expanded(
                child: _buildPricingMethodCard(
                  context: context,
                  label: 'Tự động riêng',
                  isSelected: state.pricingMethod == 'customAuto',
                  onTap: () => cubit.updatePricingMethod('customAuto'),
                ),
              ),
              const SizedBox(width: VSpacing.space2),
              Expanded(
                child: _buildPricingMethodCard(
                  context: context,
                  label: 'Thủ công',
                  isSelected: state.pricingMethod == 'manual',
                  onTap: () => cubit.updatePricingMethod('manual'),
                ),
              ),
            ],
          ),
          const SizedBox(height: VSpacing.space4),
        ] else ...[
          ProductSegmentedChoice<String>(
            style: ProductSegmentStyle.iphone,
            selected: state.pricingMethod,
            options: const [
              ('storeRule', 'Giá cửa hàng'),
              ('customAuto', 'Tự động riêng'),
              ('manual', 'Thủ công'),
            ],
            onChanged: cubit.updatePricingMethod,
          ),
        ],
        if (state.pricingMethod == 'storeRule') ...[
          if (state.isStorePriceRuleLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: VSpacing.space3),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (state.storePriceRuleUnavailableReason != null) ...[
            if (compact) const SizedBox(height: VSpacing.space4),
            CreateWarnBox(text: state.storePriceRuleUnavailableReason!, small: true),
          ] else ...[
            if (state.storePriceRuleName != null) ...[
              if (compact) const SizedBox(height: VSpacing.space4),
              Padding(
                padding: compact ? const EdgeInsets.symmetric(horizontal: 2) : EdgeInsets.zero,
                child: VText(
                  'Quy tắc: ${state.storePriceRuleName}',
                  variant: VTextVariant.bodySmall,
                  color: colors.textSecondary,
                ),
              ),
              SizedBox(height: compact ? VSpacing.space2 : VSpacing.space3),
            ] else if (compact)
              const SizedBox(height: VSpacing.space4),
            _buildPriceDisplay(
              context: context,
              baseCost: baseCost,
              markupPercent: (state.storeRuleListMarkupRatio ?? 0) * 100,
              floorPercent: (state.storeRuleFloorMarkupRatio ?? 0) * 100,
            ),
          ],
        ] else if (state.pricingMethod == 'customAuto') ...[
          if (compact) const SizedBox(height: VSpacing.space4),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProductGuidedFields.buildLabel(context, 'Lãi cơ sở'),
                    VNumberField(
                      controller: controllers.customAutoMarkup,
                      allowDecimal: true,
                      allowNegative: false,
                      suffixText: '%',
                      min: 0,
                      textStyle: VTypography.bodyDefault.copyWith(color: colors.textPrimary),
                      onChanged: (_) =>
                          cubit.updateCustomAutoMarkup(controllers.customAutoMarkup.text),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: VSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProductGuidedFields.buildLabel(context, 'Giá sàn'),
                    VNumberField(
                      controller: controllers.customAutoFloorMarkup,
                      allowDecimal: true,
                      allowNegative: false,
                      suffixText: '%',
                      min: 0,
                      textStyle: VTypography.bodyDefault.copyWith(color: colors.textPrimary),
                      onChanged: (_) => cubit.updateCustomAutoFloorMarkup(
                        controllers.customAutoFloorMarkup.text,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: VSpacing.space4),
          if (state.parsedCustomAutoMarkupPercent != null &&
              state.parsedCustomAutoFloorMarkupPercent != null)
            _buildPriceDisplay(
              context: context,
              baseCost: baseCost,
              markupPercent: state.parsedCustomAutoMarkupPercent!,
              floorPercent: state.parsedCustomAutoFloorMarkupPercent!,
            )
          else
            VText(
              'Nhập tỷ lệ % để xem gợi ý giá.',
              variant: VTextVariant.bodySmall,
              color: colors.textMuted,
            ),
        ] else if (state.pricingMethod == 'manual') ...[
          if (compact) const SizedBox(height: VSpacing.space4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProductGuidedFields.buildLabel(context, 'Giá niêm yết'),
                    VMoneyField(
                      key: const Key('input_guided_manual_list_price'),
                      controller: controllers.manualListPrice,
                      hintText: '0',
                      suffixText: 'đ',
                      min: 0,
                      textStyle: VTypography.bodyDefault.copyWith(color: colors.textPrimary),
                      onChanged: (_) =>
                          cubit.updateManualListPrice(controllers.manualListPrice.text),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: VSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProductGuidedFields.buildLabel(context, 'Giá bán sàn'),
                    VField(
                      invalid: state.manualPriceError != null,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          VMoneyField(
                            key: const Key('input_guided_manual_floor_price'),
                            controller: controllers.manualFloorPrice,
                            hintText: '0',
                            suffixText: 'đ',
                            min: 0,
                            textStyle: VTypography.bodyDefault.copyWith(color: colors.textPrimary),
                            onChanged: (_) =>
                                cubit.updateManualFloorPrice(controllers.manualFloorPrice.text),
                          ),
                          if (state.manualPriceError != null)
                            VFieldError(state.manualPriceError!),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: VSpacing.space3),
          Container(
            padding: const EdgeInsets.all(VSpacing.space2),
            decoration: BoxDecoration(
              color: colors.warningBg,
              borderRadius: BorderRadius.circular(VRadius.card),
              border: Border.all(color: colors.warning.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: colors.warning),
                const SizedBox(width: VSpacing.space2),
                Expanded(
                  child: VText(
                    'Giá nhập thủ công sẽ không tự động cập nhật khi giá cơ sở thay đổi.',
                    variant: VTextVariant.bodySmall,
                    color: colors.warning,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPricingMethodCard({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final colors = context.vColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(VRadius.card),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: VSpacing.space2),
        decoration: BoxDecoration(
          color: isSelected ? colors.primary.withValues(alpha: 0.08) : colors.surface,
          border: Border.all(
            color: isSelected ? colors.primary : colors.borderDefault,
            width: isSelected ? 1.5 : 1.0,
          ),
          borderRadius: BorderRadius.circular(VRadius.card),
        ),
        alignment: Alignment.center,
        child: VText(
          label,
          variant: VTextVariant.bodySmall,
          color: isSelected ? colors.primary : colors.textSecondary,
          style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
        ),
      ),
    );
  }

  Widget _buildPriceDisplay({
    required BuildContext context,
    required double baseCost,
    required double markupPercent,
    required double floorPercent,
  }) {
    final listBeforeVat = baseCost * (1 + markupPercent / 100);
    final floorBeforeVat = baseCost * (1 + floorPercent / 100);
    final listPct = '+${createPercentText(markupPercent)}%';
    final floorPct = '+${createPercentText(floorPercent)}%';

    if (compact) {
      return _CreatePriceCard(
        rows: [
          (
            title: 'Giá niêm yết gợi ý ',
            percent: listPct,
            subtitle: 'Giá bán chuẩn chưa chiết khấu',
            value: formatCatalogCurrency(listBeforeVat),
          ),
          (
            title: 'Giá bán sàn gợi ý ',
            percent: floorPct,
            subtitle: 'Giá tối thiểu nhân viên được phép bán',
            value: formatCatalogCurrency(floorBeforeVat),
          ),
        ],
      );
    }

    return Column(
      children: [
        _buildPricePreviewRow(
          context: context,
          title: 'Giá niêm yết gợi ý ($listPct)',
          value: formatCatalogCurrency(listBeforeVat),
          subtitle: 'Giá bán chuẩn chưa chiết khấu',
        ),
        const SizedBox(height: VSpacing.space2),
        _buildPricePreviewRow(
          context: context,
          title: 'Giá bán sàn gợi ý ($floorPct)',
          value: formatCatalogCurrency(floorBeforeVat),
          subtitle: 'Giá tối thiểu nhân viên được phép bán',
        ),
      ],
    );
  }

  Widget _buildPricePreviewRow({
    required BuildContext context,
    required String title,
    required String value,
    required String subtitle,
  }) {
    final colors = context.vColors;
    return Container(
      padding: const EdgeInsets.all(VSpacing.space3),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VText(
                  title,
                  variant: VTextVariant.bodySmall,
                  color: colors.textSecondary,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const VGap.xs(),
                VText(
                  subtitle,
                  variant: VTextVariant.bodySmall,
                  color: colors.textMuted,
                ),
              ],
            ),
          ),
          VText(
            value,
            variant: VTextVariant.headingH3,
            color: colors.primary,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _CreatePriceCard extends StatelessWidget {
  const _CreatePriceCard({required this.rows});

  final List<({String title, String percent, String subtitle, String value})> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.card),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: colors.borderDefault),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(
                            text: rows[i].title,
                            style: VTypography.bodyDefault.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                            children: [
                              TextSpan(
                                text: rows[i].percent,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: colors.textBrand,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),
                        VText(
                          rows[i].subtitle,
                          variant: VTextVariant.caption,
                          color: colors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // t2.css:1215
                  Text(
                    rows[i].value,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Step 5..5+N-1: Nhóm thông tin bổ sung (Q33).
class ProductCreateCustomFieldsSection extends StatelessWidget {
  const ProductCreateCustomFieldsSection({
    super.key,
    required this.group,
    required this.state,
    required this.compact,
  });

  final CustomFieldGroupConfigDto group;
  final ProductGuidedCreateState state;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductGuidedCreateCubit>();
    final fields = group.fields
        .map(
          (f) => ProductCustomFieldValueFieldDto(
            fieldId: f.fieldId,
            groupId: group.groupId,
            name: f.name,
            fieldType: f.fieldType.name,
            isRequired: f.isRequired,
            sortOrder: f.sortOrder,
            isActive: f.status == CustomFieldConfigStatus.active,
            options: f.options,
          ),
        )
        .toList(growable: false);

    if (compact) {
      return ProductCreateCustomFieldRows(
        fields: fields,
        values: state.customFieldValues,
        validationErrors: state.customFieldValidationErrors,
        onChanged: cubit.updateCustomFieldValue,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: fields.map((field) {
        final currentInput = state.customFieldValues[field.fieldId] ??
            ProductCustomFieldValueInput(fieldId: field.fieldId);
        final error = state.customFieldValidationErrors[field.fieldId];

        return ProductCustomFieldInputWidget(
          field: field,
          input: currentInput,
          errorText: error,
          onChanged: cubit.updateCustomFieldValue,
        );
      }).toList(growable: false),
    );
  }
}

/// Last step: Ghi chú (Q34).
class ProductCreateNoteSection extends StatelessWidget {
  const ProductCreateNoteSection({
    super.key,
    required this.controllers,
  });

  final ProductCreateControllers controllers;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final cubit = context.read<ProductGuidedCreateCubit>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProductGuidedFields.buildLabel(context, 'Nội dung ghi chú'),
        VTextArea(
          key: const Key('input_guided_note'),
          controller: controllers.note,
          maxLines: 4,
          maxLength: 500,
          hintText: 'Ví dụ: Hàng nhập từ NCC A, khách hay hỏi tên cũ ABC...',
          onChanged: cubit.updateNote,
        ),
        const VGap.sm(),
        VText(
          'Ghi chú riêng cho bạn. Không hiển thị cho khách hàng.',
          variant: VTextVariant.bodySmall,
          color: colors.textSecondary,
        ),
      ],
    );
  }
}
