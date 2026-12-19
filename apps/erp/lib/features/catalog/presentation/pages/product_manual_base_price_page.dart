import 'package:erp/core/config/wide_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/data/product_price_repository.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/catalog/presentation.dart';

import '../routing/product_subroute_page.dart';
import '../utils/product_subroute_toast.dart';
import '../widgets/pcc/product_form_dialog.dart';
import '../widgets/price/base_price_narrow_body.dart';
import '../widgets/price/base_price_web_body.dart';
import '../widgets/price/base_unit_required_box.dart';
import '../widgets/product_form_bottom_bar.dart';

class ProductManualBasePriceRouteArgs {
  final ProductListItemModel product;
  final ProductBasePriceCardDto basePriceCard;
  const ProductManualBasePriceRouteArgs({
    required this.product,
    required this.basePriceCard,
  });
}

class ProductManualBasePricePage extends StatelessWidget {
  const ProductManualBasePricePage({
    super.key,
    required this.product,
    required this.basePriceCard,
  });

  final ProductListItemModel product;
  final ProductBasePriceCardDto basePriceCard;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductManualBasePriceCubit(
        productPriceRepository: GetIt.instance<ProductPriceRepository>(),
      ),
      child: _ProductManualBasePriceView(
        product: product,
        basePriceCard: basePriceCard,
      ),
    );
  }
}

class _ProductManualBasePriceView extends StatefulWidget {
  const _ProductManualBasePriceView({
    required this.product,
    required this.basePriceCard,
  });

  final ProductListItemModel product;
  final ProductBasePriceCardDto basePriceCard;

  @override
  State<_ProductManualBasePriceView> createState() => _ProductManualBasePriceViewState();
}

class _ProductManualBasePriceViewState extends State<_ProductManualBasePriceView> {
  late final TextEditingController _priceController;
  late final int? _initialAmount;

  @override
  void initState() {
    super.initState();
    final amount = widget.basePriceCard.amount;
    _initialAmount = amount?.round();
    _priceController = TextEditingController(
      text: amount == null ? '' : VMoneyValidator.format(amount.round()),
    );
    _priceController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  bool get _hasPriceChanges {
    final parsed = VMoneyValidator.parse(_priceController.text);
    return parsed != _initialAmount;
  }

  void _onSave(BuildContext context) {
    final priceStr = _priceController.text.trim();
    if (priceStr.isEmpty) {
      VToast.show(
        context,
        title: 'Lỗi',
        message: 'Vui lòng nhập giá cơ sở mới',
        type: VToastType.danger,
      );
      return;
    }

    final price = VMoneyValidator.parse(priceStr);
    if (price == null || price < 0) {
      VToast.show(
        context,
        title: 'Lỗi',
        message: 'Giá cơ sở không hợp lệ',
        type: VToastType.danger,
      );
      return;
    }

    context.read<ProductManualBasePriceCubit>().submitManualBasePrice(
      productId: widget.product.id,
      basePrice: price.toDouble(),
      currency: widget.basePriceCard.currency,
    );
  }

  String? _resolveBaseUnitName() {
    final fromCard = widget.basePriceCard.baseUnitName?.trim();
    if (fromCard != null && fromCard.isNotEmpty) {
      return fromCard;
    }
    final fromProduct = widget.product.baseUnit?.trim();
    if (fromProduct != null && fromProduct.isNotEmpty) {
      return fromProduct;
    }
    return null;
  }

  void _close() {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.pop();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dynamicColors = context.vColors;
    final isDialog = ProductSubrouteScope.maybeOf(context)?.isDialog ?? false;
    final resolvedBaseUnit = _resolveBaseUnitName();
    final hasBaseUnit = resolvedBaseUnit != null;
    final baseUnitName = resolvedBaseUnit ?? 'đơn vị cơ sở';
    final card = widget.basePriceCard;
    final currencySymbol = card.currency == 'VND' ? 'đ' : card.currency;
    final currentText = card.isMissing || card.amount == null
        ? null
        : formatCatalogCurrency(card.amount);

    return BlocConsumer<ProductManualBasePriceCubit, ProductManualBasePriceState>(
      listener: (context, state) {
        if (state.status == ProductManualBasePriceStatus.success) {
          popWithSuccessToast(context, 'Đã lưu giá cơ sở');
        } else if (state.status == ProductManualBasePriceStatus.failure) {
          VToast.show(
            context,
            title: 'Lỗi',
            message: state.errorMessage ?? 'Có lỗi xảy ra',
            type: VToastType.danger,
          );
        }
      },
      builder: (context, state) {
        final loading = state.status == ProductManualBasePriceStatus.loading;
        final saveEnabled = hasBaseUnit && _hasPriceChanges;

        if (isDialog) {
          return KeyedSubtree(
            key: const Key('wgt_e06_u01_fr01_01'),
            child: ProductFormDialog(
              title: 'Giá cơ sở',
              subtitle: widget.product.name,
              groups: [
                hasBaseUnit
                    ? BasePriceWebBody(
                        currentText: currentText,
                        unit: baseUnitName,
                        controller: _priceController,
                        currencySymbol: currencySymbol,
                      )
                    : const BaseUnitRequiredBox(kind: BaseUnitRequiredKind.basePrice),
              ],
              footer: ProductFormDialogFooter(
                onCancel: _close,
                saveKey: const Key('btn_manual_base_price_save'),
                isLoading: loading,
                saveEnabled: saveEnabled,
                onSave: () => _onSave(context),
              ),
            ),
          );
        }

        return VPageScaffold(
          key: const Key('wgt_e06_u01_fr01_01'),
          title: 'Giá cơ sở',
          titleStyle: VTypography.headingH3.copyWith(
            color: dynamicColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
          subtitle: widget.product.name,
          leading: hidesBackButton(context) ? null : IconButton(
            icon: VIcon(icon: VIcons.arrowBack, color: dynamicColors.textPrimary),
            onPressed: _close,
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(VSpacing.space4),
                    child: hasBaseUnit
                        ? BasePriceNarrowBody(
                            currentText: currentText,
                            unit: baseUnitName,
                            controller: _priceController,
                            current: card.isMissing ? null : card.amount,
                            currencySymbol: currencySymbol,
                          )
                        : const BaseUnitRequiredBox(kind: BaseUnitRequiredKind.basePrice),
                  ),
                ),
              ),
              ProductFormBottomBar(
                onCancel: _close,
                saveKey: const Key('btn_manual_base_price_save'),
                isLoading: loading,
                saveEnabled: saveEnabled,
                onSave: () => _onSave(context),
              ),
            ],
          ),
        );
      },
    );
  }
}
