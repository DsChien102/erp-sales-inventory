import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/catalog/data/product_repository.dart';
import 'package:erp/features/catalog/logic/product_list_cubit.dart';
import 'package:erp/features/catalog/logic/product_list_filter.dart';
import 'package:erp/features/catalog/presentation/pages/product_catalog_tab_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'paged_product_repository.dart';

Future<void> settleList(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

/// Dựng riêng trang SP-01 với [repo]; cubit được trả về để kiểm bộ lọc.
Future<ProductListCubit> pumpListPage(
  WidgetTester tester,
  PagedProductRepository repo, {
  Size size = const Size(390, 844),
  bool compact = false,
  double textScale = 1,
  String? selectedId,
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final getIt = GetIt.instance;
  await getIt.reset();
  getIt.registerSingleton<ProductRepository>(repo);

  final cubit = ProductListCubit(productRepository: repo)
    ..fetchProducts(criteria: productListCriteria(ProductListFilter.all));
  addTearDown(cubit.close);

  await tester.pumpWidget(
    MaterialApp(
      theme: VTheme.lightTheme,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: ProductCatalogTabPage(cubit: cubit, compact: compact, selectedId: selectedId),
    ),
  );
  if (settle) await settleList(tester);
  return cubit;
}
