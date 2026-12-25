import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/logic/product_list_cubit.dart';
import 'package:erp/features/catalog/logic/product_list_filter.dart';
import 'package:erp/features/catalog/presentation/pages/product_catalog_tab_page.dart';
import 'package:erp/features/catalog/presentation/widgets/list/product_list_parts.dart';
import 'package:erp/features/catalog/presentation/widgets/list/product_list_wide.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/list_page_harness.dart';
import '../../support/paged_product_repository.dart';

const _wide = Size(1280, 800);

/// 25 sản phẩm đang bán: 8 sẵn sàng, 17 thiếu dữ liệu; p3 không giá, p4 hết hàng; p5 ngừng KD.
List<ProductListItemDto> _items([int count = 25]) => [
  for (var i = 1; i <= count; i++)
    listItem(
      i,
      status: i == 5 ? ProductBusinessStatus.inactive : ProductBusinessStatus.active,
      price: i == 3 ? null : 125000,
      stock: i == 4 ? 0 : 24,
      readiness: i > 8 ? ReadinessStatus.incomplete : ReadinessStatus.readyToSell,
    ),
];

Finder _tab(ProductListFilter f) => find.byKey(ValueKey('tab_product_${f.name}'));
Finder _seg(ProductListFilter f) => find.byKey(ValueKey('seg_product_${f.name}'));
Finder _row(String id) => find.byKey(ValueKey('product_row_$id'));
Finder _in(Finder parent, String text) => find.descendant(of: parent, matching: find.text(text));

String _shown(WidgetTester tester) => tester
    .widget<RichText>(
      find.descendant(
        of: find.byKey(const Key('txt_product_shown_count')),
        matching: find.byType(RichText),
      ),
    )
    .text
    .toPlainText();

Future<ProductListCubit> _pump(
  WidgetTester tester, {
  List<ProductListItemDto>? items,
  Size size = _wide,
  bool compact = false,
  PagedProductRepository? repo,
}) => pumpListPage(
  tester,
  repo ?? PagedProductRepository(items ?? _items()),
  size: size,
  compact: compact,
);

void main() {
  testWidgets('header, tabs with counts, stock segment', (tester) async {
    await _pump(tester);

    expect(find.text('Sản phẩm'), findsWidgets);
    expect(find.text('25 sản phẩm trong cửa hàng'), findsOneWidget);
    expect(_in(find.byKey(const Key('btn_create_product')), 'Tạo sản phẩm'), findsOneWidget);
    expect(_in(_tab(ProductListFilter.incomplete), '17'), findsOneWidget);
    expect(_in(_seg(ProductListFilter.inStock), '24'), findsOneWidget);
    expect(_in(_seg(ProductListFilter.outOfStock), '1'), findsOneWidget);
  });

  testWidgets('table columns and row cells', (tester) async {
    await _pump(tester);

    for (final head in ['Thông tin bổ sung', 'Giá bán', 'ĐVT']) {
      expect(find.text(head), findsOneWidget, reason: head);
    }
    expect(find.text('Tồn kho'), findsNWidgets(2)); // nhãn nút phân đoạn + cột
    expect(_in(_row('p1'), '125,000 đ'), findsOneWidget);
    expect(_in(_row('p1'), 'hộp'), findsOneWidget);
    expect(_in(_row('p1'), '24'), findsOneWidget);
    expect(_in(_row('p3'), '—'), findsNWidgets(2)); // giá + thông tin bổ sung
    expect(_in(_row('p4'), 'Hết'), findsOneWidget);
    await tester.scrollUntilVisible(_row('p5'), 100, scrollable: find.byType(Scrollable).last);
    expect(_in(_row('p5'), 'Ngừng KD'), findsOneWidget);
  });

  testWidgets('segment selects stock filter', (tester) async {
    final cubit = await _pump(tester);

    await tester.tap(_seg(ProductListFilter.outOfStock));
    await settleList(tester);

    expect(cubit.filter, ProductListFilter.outOfStock);
    for (final f in [
      ProductListFilter.all,
      ProductListFilter.readyToSell,
      ProductListFilter.incomplete,
      ProductListFilter.inactive,
    ]) {
      final semantics = tester.widget<Semantics>(_tab(f));
      expect(semantics.properties.selected, isFalse, reason: f.name);
    }

    await tester.tap(_seg(ProductListFilter.all));
    await settleList(tester);
    expect(cubit.filter, ProductListFilter.all);
  });

  testWidgets('segment "Tất cả" keeps the status tab', (tester) async {
    final cubit = await _pump(tester);
    await tester.tap(_tab(ProductListFilter.incomplete));
    await settleList(tester);

    await tester.tap(_seg(ProductListFilter.all));
    await settleList(tester);

    expect(cubit.filter, ProductListFilter.incomplete);
  });

  testWidgets('foot texts', (tester) async {
    await _pump(tester);
    expect(_shown(tester), 'Hiển thị 20 / 25 sản phẩm');
    expect(find.text('Cuộn xuống để tải thêm'), findsOneWidget);

    await tester.tap(_tab(ProductListFilter.incomplete));
    await settleList(tester);
    expect(_shown(tester), 'Hiển thị 17 sản phẩm');
    expect(find.text('Đã ở cuối danh sách'), findsOneWidget);
  });

  testWidgets('foot uses filtered total', (tester) async {
    await _pump(tester, items: _items(31));
    await tester.tap(_tab(ProductListFilter.incomplete));
    await settleList(tester);
    expect(_shown(tester), 'Hiển thị 20 / 23 sản phẩm');
  });

  testWidgets('search field keeps its height while typing', (tester) async {
    await _pump(tester);
    final field = find.byType(ProductSearchField);
    final before = tester.getSize(field).height;
    await tester.enterText(find.byKey(const Key('input_product_search')), 'Sản');
    await settleList(tester);
    expect(before, 40);
    expect(tester.getSize(field).height, 40);
  });

  testWidgets('foot keeps the total while loading more', (tester) async {
    final repo = PagedProductRepository(_items(31));
    await _pump(tester, repo: repo);
    final gate = Completer<void>();
    repo.gate = gate.future;
    final list = tester.widget<ListView>(find.byType(ListView));
    list.controller!.jumpTo(list.controller!.position.maxScrollExtent);
    await tester.pump();
    expect(find.text('Đang tải thêm...'), findsOneWidget);
    expect(_shown(tester), 'Hiển thị 20 / 31 sản phẩm');
    gate.complete();
    await settleList(tester);
  });

  testWidgets('hides custom fields column below 800', (tester) async {
    await _pump(tester, size: const Size(840, 800));
    expect(find.text('Thông tin bổ sung'), findsNothing);
    expect(find.text('ĐVT'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact shows 3 columns', (tester) async {
    await _pump(tester, compact: true, size: const Size(900, 800));
    expect(find.text('Thông tin bổ sung'), findsNothing);
    expect(find.text('ĐVT'), findsNothing);
    expect(find.text('Giá bán'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact list in a 359px column has no overflow', (tester) async {
    final repo = PagedProductRepository(_items());
    final cubit = ProductListCubit(productRepository: repo)..fetchProducts();
    addTearDown(cubit.close);
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: SizedBox(
            width: 359,
            child: BlocProvider.value(
              value: cubit,
              child: ProductListWide(
                scrollController: controller,
                compact: true,
                onSearch: (_) {},
                onOpen: (_) {},
                onCreate: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await settleList(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty hides header create button', (tester) async {
    await _pump(tester, items: []);
    expect(find.byKey(const Key('btn_create_product')), findsNothing);
    expect(find.text('Tạo sản phẩm'), findsOneWidget);
  });

  testWidgets('error shows retry', (tester) async {
    final repo = PagedProductRepository(_items())..failWhen = (_, _) => Exception('x');
    await _pump(tester, repo: repo);
    expect(find.textContaining('Lỗi: '), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('tall window loads next page without scrolling', (tester) async {
    final repo = PagedProductRepository(_items());
    await _pump(tester, repo: repo, size: const Size(1280, 2400));
    await settleList(tester);
    expect(repo.offsets, [0, 20]);
  });

  testWidgets('tall window does not loop when next page fails', (tester) async {
    final repo = PagedProductRepository(_items())
      ..failWhen = (_, offset) => offset > 0 ? Exception('x') : null;
    await _pump(tester, repo: repo, size: const Size(1280, 2400));
    await settleList(tester);
    await settleList(tester);
    expect(repo.offsets, [0, 20]);
  });

  testWidgets('enter on focused row opens', (tester) async {
    final repo = PagedProductRepository(_items());
    final cubit = ProductListCubit(productRepository: repo)..fetchProducts();
    addTearDown(cubit.close);
    final controller = ScrollController();
    addTearDown(controller.dispose);
    final opened = <String>[];
    tester.view.physicalSize = _wide;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        home: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: ProductListWide(
              scrollController: controller,
              compact: false,
              onSearch: (_) {},
              onOpen: (item) => opened.add(item.id),
              onCreate: () {},
            ),
          ),
        ),
      ),
    );
    await settleList(tester);

    Focus.of(tester.element(_in(_row('p1'), 'Sản phẩm 1'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(opened, ['p1']);
  });

  testWidgets('selecting the hovered row keeps the brand highlight, not black', (tester) async {
    final repo = PagedProductRepository(_items());
    await pumpListPage(tester, repo, size: _wide);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(_row('p1')));
    await tester.pumpAndSettle();

    final cubit = tester.widget<ProductCatalogTabPage>(find.byType(ProductCatalogTabPage)).cubit;
    await tester.pumpWidget(
      MaterialApp(
        theme: VTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
          child: child!,
        ),
        home: ProductCatalogTabPage(cubit: cubit, compact: false, selectedId: 'p1'),
      ),
    );
    await tester.pumpAndSettle();

    final ink = Material.of(
      tester.element(_in(_row('p1'), 'Sản phẩm 1')),
    );
    final brand = VTheme.lightTheme.extension<VColorScheme>()!.surfaceBrand;
    expect(ink, paints..rect(color: brand));
    expect(ink, isNot(paints..rect(color: const Color(0xFF000000))));
  });
}
