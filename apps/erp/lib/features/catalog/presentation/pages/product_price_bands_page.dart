import 'package:erp/core/config/wide_layout.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../data/models.dart';
import '../../data/product_price_repository.dart';
import '../../logic/product_price_bands_cubit.dart';
import '../../logic/product_price_bands_state.dart';
import '../routing/product_subroute_page.dart';
import '../widgets/pcc/product_form_dialog.dart';
import '../widgets/price/base_unit_required_box.dart';
import '../widgets/price/price_bands_narrow_body.dart';
import '../widgets/price/price_bands_web_body.dart';
import '../widgets/price/product_retry_body.dart';
import '../widgets/product_form_bottom_bar.dart';
import '../routing/product_pcc_base.dart';
import 'edit_product_unit_price_band_page.dart';

class ProductPriceBandsRouteArgs {
  final String productId;
  final String productName;

  ProductPriceBandsRouteArgs({
    required this.productId,
    this.productName = '',
  });
}

/// Tên sản phẩm đã biết theo `productId`. Back trình duyệt từ `…/price-bands/edit` dựng lại SP-12
/// **không** `extra` và với State mới (route mở bằng `push` có `pageKey` ngẫu nhiên, route dựng từ
/// URL có `pageKey` theo đường dẫn) ⇒ giữ tên ngoài State để phụ đề SP-12 và tên gửi sang SP-13 không mất.
final _knownProductNames = <String, String>{};

String _productNameFor(ProductPriceBandsRouteArgs args) {
  if (args.productName.isNotEmpty) {
    _knownProductNames[args.productId] = args.productName;
    return args.productName;
  }
  return _knownProductNames[args.productId] ?? '';
}

class ProductPriceBandsPage extends StatelessWidget {
  const ProductPriceBandsPage({super.key, required this.args});

  final ProductPriceBandsRouteArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductPriceBandsCubit(
        productPriceRepository: GetIt.instance<ProductPriceRepository>(),
        productId: args.productId,
      )..loadPriceBands(),
      child: _PriceBandsView(args: args),
    );
  }
}

class _PriceBandsView extends StatefulWidget {
  const _PriceBandsView({required this.args});

  final ProductPriceBandsRouteArgs args;

  @override
  State<_PriceBandsView> createState() => _PriceBandsViewState();
}

class _PriceBandsViewState extends State<_PriceBandsView> {
  bool? _wasCurrent;
  late String _productName = _productNameFor(widget.args);

  @override
  void didUpdateWidget(covariant _PriceBandsView old) {
    super.didUpdateWidget(old);
    final name = _productNameFor(widget.args);
    if (name.isNotEmpty) _productName = name;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = ModalRoute.of(context)?.isCurrent ?? true;
    // Trở lại trên cùng (đóng SP-13 hoặc Back) → tải lại; `await push` không tin cậy với Back trình duyệt.
    if (_wasCurrent == false && current) {
      context.read<ProductPriceBandsCubit>().loadPriceBands(silent: true);
    }
    _wasCurrent = current;
  }

  void _close() {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.pop();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _edit(ProductUnitPriceBandRowDto row) {
    final base = productPccBase(GoRouterState.of(context).matchedLocation);
    context.push(
      '$base/price-bands/edit',
      extra: EditProductUnitPriceBandRouteArgs(
        row: row,
        productId: widget.args.productId,
        productName: _productName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDialog = ProductSubrouteScope.maybeOf(context)?.isDialog ?? false;
    final cubit = context.read<ProductPriceBandsCubit>();
    return BlocBuilder<ProductPriceBandsCubit, ProductPriceBandsState>(
      builder: (context, state) {
        final loading = state is ProductPriceBandsInitial || state is ProductPriceBandsLoading;
        final noUnit = state is ProductPriceBandsMissingBaseUnit;

        if (isDialog) {
          final Widget body;
          if (loading) {
            body = const SizedBox(
              height: 160,
              child: Center(
                child: SizedBox(width: 36, height: 36, child: CircularProgressIndicator()),
              ),
            );
          } else if (state is ProductPriceBandsFailure) {
            body = ProductRetryBody(
              message: state.error,
              onRetry: state.canRetry ? cubit.loadPriceBands : null,
              dialog: true,
            );
          } else if (noUnit) {
            body = const BaseUnitRequiredBox(kind: BaseUnitRequiredKind.priceBands);
          } else if (state is ProductPriceBandsLoaded && state.data.rows.isEmpty) {
            body = const Center(child: VText('Chưa có đơn vị bán nào.'));
          } else if (state is ProductPriceBandsLoaded) {
            body = PriceBandsWebBody(data: state.data, onEdit: _edit);
          } else {
            body = const SizedBox.shrink();
          }
          return KeyedSubtree(
            key: const Key('wgt_e06_u02_fr01_01'),
            child: ProductFormDialog(
              title: 'Khung giá bán',
              subtitle: _productName,
              groups: [body],
            ),
          );
        }

        final colors = context.vColors;
        final Widget body;
        if (loading) {
          body = const Center(child: CircularProgressIndicator());
        } else if (state is ProductPriceBandsFailure) {
          body = ProductRetryBody(
            message: state.error,
            onRetry: state.canRetry ? cubit.loadPriceBands : null,
          );
        } else if (noUnit) {
          body = Column(
            children: [
              const Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(VSpacing.space4),
                  child: BaseUnitRequiredBox(kind: BaseUnitRequiredKind.priceBands),
                ),
              ),
              ProductFormBottomBar(onCancel: _close, saveEnabled: false, onSave: null),
            ],
          );
        } else if (state is ProductPriceBandsLoaded && state.data.rows.isEmpty) {
          body = const Center(child: VText('Chưa có đơn vị bán nào.'));
        } else if (state is ProductPriceBandsLoaded) {
          body = PriceBandsNarrowBody(data: state.data, onEdit: _edit);
        } else {
          body = const SizedBox.shrink();
        }
        return VPageScaffold(
          key: const Key('wgt_e06_u02_fr01_01'),
          title: 'Khung giá bán',
          titleStyle: VTypography.headingH3.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
          subtitle: _productName.isNotEmpty ? _productName : null,
          centerTitle: false,
          leading: hidesBackButton(context) ? null : IconButton(
            icon: VIcon(icon: VIcons.arrowBack, color: colors.textPrimary),
            onPressed: _close,
          ),
          body: body,
        );
      },
    );
  }
}
