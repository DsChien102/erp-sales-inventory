import 'package:erp/core/di/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/wide_layout.dart';
import '../data/product_repository.dart';
import '../logic/product_list_cubit.dart';
import '../logic/product_list_filter.dart';
import 'pages/product_catalog_tab_page.dart';
import 'product_area_wide.dart';

/// Shell khu Sản phẩm: giữ một [ProductListCubit] cho cả danh sách và chi tiết (PCC).
/// Web rộng: shell tự dựng danh sách + ngăn chi tiết; hẹp: trả [child].
class ProductAreaShell extends StatelessWidget {
  const ProductAreaShell({
    super.key,
    required this.child,
    this.selectedId,
    this.productRepository,
    this.cubit,
  });

  final Widget child;
  final String? selectedId;
  final ProductRepository? productRepository;

  /// Chỉ cho test: dùng cubit có sẵn, shell không tạo và không tải.
  final ProductListCubit? cubit;

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(
        value: cubit!,
        child: Builder(builder: (context) => _buildLayout(context, cubit!)),
      );
    }
    return BlocProvider(
      create: (_) => ProductListCubit(
        productRepository: productRepository ?? getIt<ProductRepository>(),
      )..fetchProducts(criteria: productListCriteria(ProductListFilter.all)),
      child: Builder(
        builder: (context) => _buildLayout(context, context.read<ProductListCubit>()),
      ),
    );
  }

  Widget _buildLayout(BuildContext context, ProductListCubit listCubit) {
    if (!isWideLayout(context)) return child;
    return ProductAreaWide(
      list: ProductCatalogTabPage(
        cubit: listCubit,
        selectedId: selectedId,
        compact: selectedId != null,
      ),
      paneOpen: selectedId != null,
      onClosePane: () => context.go('/products/items'),
      child: child,
    );
  }
}
