import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:erp/features/catalog/presentation.dart';
import 'package:c45_design_system/design_system.dart';

import '../../../../core/di/injection.dart';
import '../../data/models/catalog_enums.dart';
import '../../data/product_repository.dart';
import '../widgets/product_form_bottom_bar.dart';

class ProductProfileMaintenancePage extends StatelessWidget {
  const ProductProfileMaintenancePage({
    super.key,
    required this.product,
  });

  final ProductListItemModel product;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductProfileMaintenanceCubit(
        productRepository: getIt<ProductRepository>(),
        productId: product.id,
        initialName: product.name,
        initialTradeName: product.tradeName,
        initialSku: product.sku,
        initialBarcode: product.barcode,
        initialTrackingMode: product.trackingMode,
        initialExpiryRequired: product.expiryRequired,
        trackingLocked: product.hasInventoryMovements,
      ),
      child: const _ProductProfileMaintenanceView(),
    );
  }
}

class _ProductProfileMaintenanceView extends StatefulWidget {
  const _ProductProfileMaintenanceView();

  @override
  State<_ProductProfileMaintenanceView> createState() => _ProductProfileMaintenanceViewState();
}

class _ProductProfileMaintenanceViewState extends State<_ProductProfileMaintenanceView> {
  late final TextEditingController _nameController;
  late final TextEditingController _tradeNameController;
  late final TextEditingController _skuController;
  late final TextEditingController _barcodeController;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ProductProfileMaintenanceCubit>();
    _nameController = TextEditingController(text: cubit.state.name);
    _tradeNameController = TextEditingController(text: cubit.state.tradeName);
    _skuController = TextEditingController(text: cubit.state.sku);
    _barcodeController = TextEditingController(text: cubit.state.barcode);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _tradeNameController.dispose();
    _skuController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dynamicColors = context.vColors;

    return BlocListener<ProductProfileMaintenanceCubit, ProductProfileMaintenanceState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == ProductProfileMaintenanceStatus.success) {
          VToast.show(
            context,
            title: 'Thành công',
            message: 'Đã cập nhật hồ sơ sản phẩm',
            type: VToastType.success,
          );
          context.pop();
        } else if (state.status == ProductProfileMaintenanceStatus.failure &&
            state.errorMessage != null) {
          VToast.show(
            context,
            title: 'Lỗi',
            message: state.errorMessage!,
            type: VToastType.danger,
          );
        }
      },
      child: VPageScaffold(
        key: const Key('wgt_e07_u01_fr01_01'),
        title: 'Hồ sơ sản phẩm',
        leading: IconButton(
          icon: VIcon(icon: VIcons.arrowBack, color: dynamicColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(VSpacing.space4),
          child: BlocBuilder<ProductProfileMaintenanceCubit, ProductProfileMaintenanceState>(
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  VField(
                    invalid: state.nameError != null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const VFieldLabel('Tên nội bộ', isRequired: true),
                        VTextField(
                          key: const Key('input_profile_name'),
                          controller: _nameController,
                          hintText: 'Tên nội bộ',
                          onChanged: (value) =>
                              context.read<ProductProfileMaintenanceCubit>().nameChanged(value),
                        ),
                        if (state.nameError != null) VFieldError(state.nameError!),
                      ],
                    ),
                  ),
                  const SizedBox(height: VSpacing.space4),
                  VField(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const VFieldLabel('Tên thương mại'),
                        VTextField(
                          controller: _tradeNameController,
                          hintText: 'Tên hiển thị cho khách',
                          onChanged: (value) =>
                              context.read<ProductProfileMaintenanceCubit>().tradeNameChanged(value),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: VSpacing.space4),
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
                                key: const Key('input_profile_sku'),
                                controller: _skuController,
                                hintText: 'Mã SKU',
                                onChanged: (value) =>
                                    context.read<ProductProfileMaintenanceCubit>().skuChanged(value),
                              ),
                              if (state.skuError != null) VFieldError(state.skuError!),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: VSpacing.space4),
                      Expanded(
                        child: VField(
                          invalid: state.barcodeError != null,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const VFieldLabel('Barcode'),
                              VTextField(
                                key: const Key('input_profile_barcode'),
                                controller: _barcodeController,
                                hintText: 'Mã vạch',
                                onChanged: (value) =>
                                    context.read<ProductProfileMaintenanceCubit>().barcodeChanged(value),
                              ),
                              if (state.barcodeError != null) VFieldError(state.barcodeError!),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: VSpacing.space4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      VText(
                        'Quản lý theo lô',
                        variant: VTextVariant.bodyDefault,
                        color: dynamicColors.textPrimary,
                      ),
                      VSwitch(
                        key: const Key('switch_profile_tracking_mode'),
                        value: state.trackingMode == ProductTrackingMode.lot,
                        enabled: !state.trackingLocked,
                        onChanged: state.trackingLocked
                            ? null
                            : (val) => context.read<ProductProfileMaintenanceCubit>().trackingModeChanged(
                                  val ? ProductTrackingMode.lot : ProductTrackingMode.none,
                                ),
                      ),
                    ],
                  ),
                  const SizedBox(height: VSpacing.space3),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      VText(
                        'Bắt buộc hạn dùng',
                        variant: VTextVariant.bodyDefault,
                        color: (!state.trackingLocked && state.trackingMode == ProductTrackingMode.lot)
                            ? dynamicColors.textPrimary
                            : dynamicColors.textSecondary,
                      ),
                      VSwitch(
                        key: const Key('switch_profile_expiry_required'),
                        value: state.expiryRequired,
                        enabled: !state.trackingLocked && state.trackingMode == ProductTrackingMode.lot,
                        onChanged: (!state.trackingLocked && state.trackingMode == ProductTrackingMode.lot)
                            ? (val) => context.read<ProductProfileMaintenanceCubit>().expiryRequiredChanged(val)
                            : null,
                      ),
                    ],
                  ),
                  if (state.trackingLocked) ...[
                    const SizedBox(height: VSpacing.space2),
                    VText(
                      'Đã có biến động kho, không đổi được.',
                      key: const Key('text_profile_tracking_locked'),
                      variant: VTextVariant.bodySmall,
                      color: dynamicColors.warning,
                    ),
                  ],
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: VSpacing.space2),
                    VText(
                      state.errorMessage!,
                      key: const Key('text_profile_form_error'),
                      variant: VTextVariant.bodySmall,
                      color: dynamicColors.danger,
                    ),
                  ],
                ],
              );
            },
          ),
        ),
        bottomBar: BlocBuilder<ProductProfileMaintenanceCubit, ProductProfileMaintenanceState>(
          builder: (context, state) {
            return ProductFormBottomBar(
              onCancel: () => context.pop(),
              saveKey: const Key('btn_profile_maintenance_save'),
              isLoading: state.status == ProductProfileMaintenanceStatus.submitting,
              saveEnabled: context.read<ProductProfileMaintenanceCubit>().hasChanges,
              onSave: () => context.read<ProductProfileMaintenanceCubit>().submit(),
            );
          },
        ),
      ),
    );
  }
}
