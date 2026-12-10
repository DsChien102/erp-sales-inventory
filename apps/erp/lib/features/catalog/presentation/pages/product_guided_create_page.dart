import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/config/wide_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:erp/features/catalog/data/custom_field_repository.dart';
import 'package:erp/features/catalog/data/measurement_unit_repository.dart';
import 'package:erp/features/catalog/data/product_price_repository.dart';
import 'package:erp/features/catalog/data/product_repository.dart';
import 'package:erp/features/catalog/presentation.dart';

import 'product_control_center_page.dart';

class ProductGuidedCreatePage extends StatelessWidget {
  const ProductGuidedCreatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductGuidedCreateCubit(
        productRepository: GetIt.instance<ProductRepository>(),
        productPriceRepository: GetIt.instance<ProductPriceRepository>(),
        customFieldRepository: GetIt.instance<CustomFieldRepository>(),
        measurementUnitRepository: GetIt.instance<MeasurementUnitRepository>(),
      ),
      child: const _ProductGuidedCreateView(),
    );
  }
}

class _ProductGuidedCreateView extends StatefulWidget {
  const _ProductGuidedCreateView();

  @override
  State<_ProductGuidedCreateView> createState() => _ProductGuidedCreateViewState();
}

class _ProductGuidedCreateViewState extends State<_ProductGuidedCreateView> {
  late final ProductCreateControllers _controllers;
  bool _skuHadFocus = false;
  bool _barcodeHadFocus = false;

  @override
  void initState() {
    super.initState();
    _controllers = ProductCreateControllers(context.read<ProductGuidedCreateCubit>().state);
    _controllers.skuFocus.addListener(_onCodeFocusChanged);
    _controllers.barcodeFocus.addListener(_onCodeFocusChanged);
    _controllers.unitFocus.addListener(_onUnitFocusChanged);
  }

  @override
  void dispose() {
    _controllers.skuFocus.removeListener(_onCodeFocusChanged);
    _controllers.barcodeFocus.removeListener(_onCodeFocusChanged);
    _controllers.unitFocus.removeListener(_onUnitFocusChanged);
    _controllers.dispose();
    super.dispose();
  }

  void _onCodeFocusChanged() {
    final skuHas = _controllers.skuFocus.hasFocus;
    final barcodeHas = _controllers.barcodeFocus.hasFocus;
    final lostSku = _skuHadFocus && !skuHas && _controllers.sku.text.trim().isNotEmpty;
    final lostBarcode =
        _barcodeHadFocus && !barcodeHas && _controllers.barcode.text.trim().isNotEmpty;
    _skuHadFocus = skuHas;
    _barcodeHadFocus = barcodeHas;

    if (!mounted) return;
    if (!lostSku && !lostBarcode) return;
    final cubit = context.read<ProductGuidedCreateCubit>();
    if (cubit.isClosed) return;
    cubit.checkDuplicateCodes();
  }

  void _onUnitFocusChanged() {
    if (!mounted) return;
    setState(() {});
  }

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/products/items');
    }
  }

  void _openDuplicateProduct(String productId, String productName) {
    final product = CatalogUiMapper.minimalFromDuplicate(
      productId: productId,
      productName: productName,
    );
    context.push(
      '/products/items/$productId/view',
      extra: product,
    );
  }

  Widget _buildSection(
    BuildContext context,
    ProductGuidedCreateState state, {
    required bool compact,
    required bool unitCommitted,
  }) {
    final cubit = context.read<ProductGuidedCreateCubit>();
    final active = state.activeStepIndex.clamp(0, state.stepCount - 1);

    if (active == 0) {
      return ProductCreateIdentificationSection(
        state: state,
        controllers: _controllers,
        onOpenDuplicateProduct: _openDuplicateProduct,
      );
    }
    if (active == 1) {
      return ProductCreateImagesSection(
        state: state,
        compact: compact,
      );
    }
    if (active == 2) {
      return ProductCreateBaseUnitSection(
        state: state,
        controllers: _controllers,
        compact: compact,
      );
    }
    if (active == 3) {
      return ProductCreateBaseCostSection(
        state: state,
        controllers: _controllers,
        unitCommitted: unitCommitted,
        onNeedUnit: () => cubit.setStep(2),
      );
    }
    if (active == 4) {
      return ProductCreatePriceBandsSection(
        state: state,
        controllers: _controllers,
        compact: compact,
        unitCommitted: unitCommitted,
        onNeedUnit: () => cubit.setStep(2),
      );
    }
    final groupIndex = active - 5;
    if (groupIndex >= 0 && groupIndex < state.customFieldGroups.length) {
      return ProductCreateCustomFieldsSection(
        group: state.customFieldGroups[groupIndex],
        state: state,
        compact: compact,
      );
    }
    return ProductCreateNoteSection(controllers: _controllers);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ProductGuidedCreateCubit, ProductGuidedCreateState>(
          listenWhen: (prev, curr) =>
              prev.name != curr.name ||
              prev.tradeName != curr.tradeName ||
              prev.sku != curr.sku ||
              prev.barcode != curr.barcode ||
              prev.baseUnit != curr.baseUnit ||
              prev.baseCost != curr.baseCost ||
              prev.customAutoMarkup != curr.customAutoMarkup ||
              prev.customAutoFloorMarkup != curr.customAutoFloorMarkup ||
              prev.manualListPrice != curr.manualListPrice ||
              prev.manualFloorPrice != curr.manualFloorPrice ||
              prev.note != curr.note,
          listener: (_, curr) {
            _controllers.syncFromState(curr);
          },
        ),
        BlocListener<ProductGuidedCreateCubit, ProductGuidedCreateState>(
          listenWhen: (prev, curr) => prev.activeStepIndex != curr.activeStepIndex,
          listener: (_, _) {
            if (_controllers.webScroll.hasClients) {
              _controllers.webScroll.jumpTo(0);
            }
          },
        ),
        BlocListener<ProductGuidedCreateCubit, ProductGuidedCreateState>(
          listenWhen: (prev, curr) => prev.status != curr.status,
          listener: (context, state) {
            if (state.status == ProductGuidedCreateStatus.success &&
                state.createdProduct != null) {
              VToast.show(
                context,
                title: 'Thành công',
                message: 'Sản phẩm đã được khởi tạo!',
                type: VToastType.success,
              );
              final created = state.createdProduct!;
              if (context.canPop()) {
                context.pop(created);
              } else {
                context.go(
                  '/products/items/${created.id}',
                  extra: ProductControlCenterRouteArgs(product: created),
                );
              }
            } else if (state.status == ProductGuidedCreateStatus.error &&
                state.errorMessage != null &&
                !state.hasDuplicateError) {
              VToast.show(
                context,
                title: 'Lỗi',
                message: state.errorMessage!,
                type: VToastType.danger,
              );
            }
          },
        ),
      ],
      child: BlocBuilder<ProductGuidedCreateCubit, ProductGuidedCreateState>(
        builder: (context, state) {
          final cubit = context.read<ProductGuidedCreateCubit>();
          final unitCommitted = isUnitCommitted(
            state.baseUnit,
            editing: _controllers.unitFocus.hasFocus,
          );
          final wide = isWideLayout(context);
          final sectionBody = _buildSection(
            context,
            state,
            compact: !wide,
            unitCommitted: unitCommitted,
          );

          if (wide) {
            return ProductCreateWebLayout(
              state: state,
              unitCommitted: unitCommitted,
              scrollController: _controllers.webScroll,
              sectionBody: sectionBody,
              onSelectStep: (i) {
                FocusManager.instance.primaryFocus?.unfocus();
                cubit.setStep(i);
              },
              onLeave: _leave,
              onSubmit: cubit.submit,
            );
          }

          return ProductCreateStepperLayout(
            state: state,
            unitCommitted: unitCommitted,
            sectionBody: sectionBody,
            onLeave: _leave,
            onPrev: cubit.prevStep,
            onNext: () => state.activeStepIndex == 4
                ? cubit.confirmPriceBandStep()
                : cubit.nextStep(),
            onSubmit: cubit.submit,
          );
        },
      ),
    );
  }
}
