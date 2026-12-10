import 'package:flutter/material.dart';
import '../../../../core/config/wide_layout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:erp/features/catalog/data/models.dart' hide ProductChangeHistoryPage;
import 'package:erp/features/catalog/data/product_repository.dart';
import 'package:erp/features/catalog/presentation.dart';
import 'package:c45_design_system/design_system.dart';

import '../widgets/pcc/product_control_center_narrow.dart';
import '../widgets/pcc/product_detail_pane.dart';
import '../widgets/pcc/product_lifecycle_confirm.dart';
import '../widgets/pcc/product_pcc_parts.dart';
import '../widgets/pcc/product_subroute_return_listener.dart';
import '../widgets/product_delete_confirm_dialog.dart';

class ProductControlCenterRouteArgs {
  final ProductListItemModel product;
  const ProductControlCenterRouteArgs({required this.product});
}

class ProductControlCenterPage extends StatelessWidget {
  const ProductControlCenterPage({
    super.key,
    required this.productId,
    this.initialProduct,
    this.onMutated,
  });

  final String productId;
  final ProductListItemModel? initialProduct;
  final VoidCallback? onMutated;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductControlCenterCubit(
        productRepository: GetIt.instance<ProductRepository>(),
      )..loadControlCenter(productId),
      child: _ProductControlCenterView(
        productId: productId,
        initialProduct: initialProduct,
        onMutated: onMutated,
      ),
    );
  }
}

class _ProductControlCenterView extends StatefulWidget {
  const _ProductControlCenterView({
    required this.productId,
    this.initialProduct,
    this.onMutated,
  });

  final String productId;
  final ProductListItemModel? initialProduct;
  final VoidCallback? onMutated;

  @override
  State<_ProductControlCenterView> createState() => _ProductControlCenterViewState();
}

class _ProductControlCenterViewState extends State<_ProductControlCenterView> {
  late ProductListItemModel _product;
  bool _isBottomSheetOpen = false;
  bool _dangerOpen = false;

  /// Đường dẫn của PCC lúc gắn: `/products/items/:id` hoặc `…/view`.
  late final String _basePath = GoRouter.maybeOf(context) == null
      ? '/products/items/${widget.productId}'
      : GoRouterState.of(context).matchedLocation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _basePath; // đọc sớm: lúc này route của PCC còn là route của context.
  }

  @override
  void initState() {
    super.initState();
    _product =
        widget.initialProduct ??
        CatalogUiMapper.minimalFromDuplicate(
          productId: widget.productId,
          productName: '',
        );
  }

  @override
  void didUpdateWidget(covariant _ProductControlCenterView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialProduct != null && oldWidget.initialProduct != widget.initialProduct) {
      _product = widget.initialProduct!;
    }
  }

  int? get _version =>
      context.read<ProductControlCenterCubit>().state.controlCenter?.profile.version;

  void _handleDeactivate({bool confirmAcknowledgeWarnings = false}) {
    context.read<ProductControlCenterCubit>().deactivateProduct(
      _product.id,
      confirmAcknowledgeWarnings: confirmAcknowledgeWarnings,
      expectedVersion: _version,
    );
  }

  void _handleReactivate() {
    context.read<ProductControlCenterCubit>().reactivateProduct(
      _product.id,
      expectedVersion: _version,
    );
  }

  void _reload() {
    context.read<ProductControlCenterCubit>().loadControlCenter(_product.id);
  }

  ProductControlCenterDto? get _data =>
      context.read<ProductControlCenterCubit>().state.controlCenter;

  Future<void> _confirmLifecycle(
    ProductLifecycleKind kind, {
    List<ProductBusinessStatusWarningDto>? warnings,
  }) {
    final data = _data;
    if (data == null) return Future.value();
    return _withBottomSheetGuard(
      () => showProductLifecycleConfirm(
        context,
        kind: kind,
        product: ProductLifecycleProduct.fromControlCenter(data),
        warnings: warnings,
        onConfirm: () => switch (kind) {
          ProductLifecycleKind.deactivate => _handleDeactivate(
            confirmAcknowledgeWarnings: warnings != null,
          ),
          ProductLifecycleKind.reactivate => _handleReactivate(),
        },
      ),
    );
  }

  void _handleDelete() {
    final data = _data;
    if (data == null) return;
    _withBottomSheetGuard(
      () => ProductDeleteConfirmDialog.show(
        context,
        cubit: ProductSoftDeleteCubit(productRepository: GetIt.instance<ProductRepository>()),
        productId: _product.id,
        product: ProductLifecycleProduct.fromControlCenter(data),
        expectedVersion: data.profile.version,
        onDeleted: widget.onMutated,
        // Xoá lỗi (vd sản phẩm đã đổi ở nơi khác) → tải lại để lấy bản mới.
        onFailed: () {
          if (mounted) _reload();
        },
      ),
    );
  }

  Future<void> _withBottomSheetGuard(Future<void> Function() action) async {
    if (_isBottomSheetOpen) return;
    setState(() => _isBottomSheetOpen = true);
    try {
      await action();
    } finally {
      if (mounted) {
        setState(() => _isBottomSheetOpen = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ProductControlCenterCubit, ProductControlCenterState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) {
            if (state.status == ProductControlCenterStatus.success && state.controlCenter != null) {
              _product = CatalogUiMapper.listItemFromControlCenter(
                state.controlCenter!,
                base: _product,
              );
            }
            // Tải lại lỗi khi đang có nội dung: báo, giữ nguyên màn.
            if (state.status == ProductControlCenterStatus.failure && state.controlCenter != null) {
              VToast.show(
                context,
                title: 'Lỗi',
                message: state.errorMessage ?? 'Không thể tải chi tiết sản phẩm',
                type: VToastType.danger,
              );
            }
          },
        ),
        BlocListener<ProductControlCenterCubit, ProductControlCenterState>(
          listenWhen: (previous, current) => previous.actionStatus != current.actionStatus,
          listener: (context, state) {
            if (state.actionStatus == ProductLifecycleActionStatus.success) {
              widget.onMutated?.call();
              VToast.show(
                context,
                title: 'Thành công',
                message: 'Đã cập nhật trạng thái kinh doanh của sản phẩm.',
                type: VToastType.success,
              );
              context.read<ProductControlCenterCubit>().resetActionState();
            } else if (state.actionStatus == ProductLifecycleActionStatus.failure) {
              VToast.show(
                context,
                title: 'Lỗi',
                message: state.actionErrorMessage ?? 'Đã xảy ra lỗi khi thực hiện hành động.',
                type: VToastType.danger,
              );
              context.read<ProductControlCenterCubit>().resetActionState();
            } else if (state.actionStatus == ProductLifecycleActionStatus.warning) {
              _confirmLifecycle(ProductLifecycleKind.deactivate, warnings: state.actionWarnings);
              context.read<ProductControlCenterCubit>().resetActionState();
            }
          },
        ),
      ],
      child: BlocBuilder<ProductControlCenterCubit, ProductControlCenterState>(
        builder: (context, state) {
          final effectiveProduct = state.controlCenter != null
              ? CatalogUiMapper.listItemFromControlCenter(
                  state.controlCenter!,
                  base: _product,
                )
              : _product;

          final actions = ProductPccActions.navigate(
            context,
            product: effectiveProduct,
            controlCenter: state.controlCenter,
            basePath: _basePath,
            retry: _reload,
            deactivate: () => _confirmLifecycle(ProductLifecycleKind.deactivate),
            reactivate: () => _confirmLifecycle(ProductLifecycleKind.reactivate),
            delete: _handleDelete,
          );
          void toggleDanger() => setState(() => _dangerOpen = !_dangerOpen);

          return ProductSubrouteReturnListener(
            productId: widget.productId,
            basePath: _basePath,
            onReturned: () {
              _reload();
              widget.onMutated?.call();
            },
            child: KeyedSubtree(
              key: const Key('wgt_e01_u02_fr01_01'),
              child: KeyedSubtree(
                key: const Key('wgt_e02_u03_fr01_01'),
                child: isWideLayout(context)
                    ? ProductDetailPane(
                        state: state,
                        product: effectiveProduct,
                        actions: actions,
                        onClose: () => context.go('/products/items'),
                        dangerOpen: _dangerOpen,
                        onToggleDanger: toggleDanger,
                      )
                    : ProductControlCenterNarrow(
                        state: state,
                        product: effectiveProduct,
                        actions: actions,
                        onBack: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/products/items');
                          }
                        },
                        dangerOpen: _dangerOpen,
                        onToggleDanger: toggleDanger,
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}
