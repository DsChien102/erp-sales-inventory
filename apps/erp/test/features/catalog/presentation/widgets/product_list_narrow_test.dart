import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/logic/product_list_filter.dart';
import 'package:erp/features/catalog/presentation/widgets/list/product_list_narrow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/list_page_harness.dart';
import '../../support/paged_product_repository.dart';

/// 25 sản phẩm: p2 ngừng KD, p3 không giá, p4 hết hàng; không dòng nào có ảnh.
List<ProductListItemDto> _items() => [
  for (var i = 1; i <= 25; i++)
    listItem(
      i,
      status: i == 2 ? ProductBusinessStatus.inactive : ProductBusinessStatus.active,
      price: i == 3 ? null : 125000,
      stock: i == 4 ? 0 : 24,
      readiness: i > 8 ? ReadinessStatus.incomplete : ReadinessStatus.readyToSell,
    ),
];

Finder _row(String id) => find.byKey(ValueKey('product_row_$id'));

Finder _chip(ProductListFilter f) => find.byKey(ValueKey('chip_product_${f.name}'));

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

/// Font test (Ahem) rộng hơn Inter nên chip có thể nằm ngoài khung: cuộn tới trước.
Future<void> _tapChip(WidgetTester tester, ProductListFilter f) async {
  await tester.ensureVisible(_chip(f));
  await tester.pump();
  await tester.tap(_chip(f));
  await settleList(tester);
}

Future<void> _scrollToEnd(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.fling(find.byType(ListView), const Offset(0, -5000), 3000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }
}

void main() {
  testWidgets('header shows title and total', (tester) async {
    await pumpListPage(tester, PagedProductRepository(_items()));

    expect(find.text('Sản phẩm'), findsOneWidget);
    expect(find.text('25 sản phẩm'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is VIcon && w.icon == VIcons.moreVert), findsNothing);
    expect(find.byKey(const Key('btn_create_product')), findsOneWidget);
  });

  testWidgets('row texts', (tester) async {
    await pumpListPage(tester, PagedProductRepository(_items()));

    expect(_in(_row('p1'), 'Sản phẩm 1'), findsOneWidget);
    expect(_in(_row('p1'), '125,000 đ'), findsOneWidget);
    expect(_in(_row('p1'), '24 hộp'), findsOneWidget);
    expect(_in(_row('p3'), 'Chưa có giá'), findsOneWidget);
    expect(_in(_row('p4'), 'Hết hàng'), findsOneWidget);
    expect(_in(_row('p2'), 'Ngừng KD'), findsOneWidget);
    final opacity = find.ancestor(of: _in(_row('p2'), 'Sản phẩm 2'), matching: find.byType(Opacity));
    expect(tester.widget<Opacity>(opacity.first).opacity, 0.6);
  });

  testWidgets('status chips show counts and select', (tester) async {
    final cubit = await pumpListPage(tester, PagedProductRepository(_items()));

    expect(_in(_chip(ProductListFilter.incomplete), 'Thiếu dữ liệu'), findsOneWidget);
    expect(_in(_chip(ProductListFilter.incomplete), '17'), findsOneWidget);

    await _tapChip(tester, ProductListFilter.incomplete);

    expect(cubit.filter, ProductListFilter.incomplete);
  });

  testWidgets('stock button opens sheet and applies', (tester) async {
    final items = [
      for (var i = 1; i <= 29; i++) listItem(i),
      for (var i = 30; i <= 48; i++) listItem(i, stock: 0),
    ];
    final cubit = await pumpListPage(tester, PagedProductRepository(items));

    await tester.tap(find.text('Tồn kho'));
    await settleList(tester);
    expect(find.text('Lọc theo tồn kho'), findsOneWidget);
    expect(_in(find.byKey(const ValueKey('stock_option_inStock')), '29'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('stock_option_outOfStock')));
    await settleList(tester);

    expect(cubit.filter, ProductListFilter.outOfStock);
    expect(_in(find.byKey(const Key('btn_product_stock_filter')), 'Hết hàng'), findsOneWidget);
  });

  testWidgets('stock sheet "Tất cả" keeps the status filter', (tester) async {
    final cubit = await pumpListPage(tester, PagedProductRepository(_items()));
    await _tapChip(tester, ProductListFilter.incomplete);

    await tester.tap(find.text('Tồn kho'));
    await settleList(tester);
    await tester.tap(find.byKey(const ValueKey('stock_option_all')));
    await settleList(tester);

    expect(cubit.filter, ProductListFilter.incomplete);
  });

  testWidgets('shown text uses filtered total', (tester) async {
    final items = [
      for (var i = 1; i <= 18; i++) listItem(i),
      for (var i = 19; i <= 48; i++) listItem(i, readiness: ReadinessStatus.incomplete),
    ];
    await pumpListPage(tester, PagedProductRepository(items));
    expect(_shown(tester), 'Hiển thị 20 / 48 sản phẩm');

    await _tapChip(tester, ProductListFilter.incomplete);
    expect(_shown(tester), 'Hiển thị 20 / 30 sản phẩm');

    await _scrollToEnd(tester);
    await tester.drag(find.byType(ListView), const Offset(0, 5000));
    await tester.pump(const Duration(seconds: 1));
    expect(_shown(tester), 'Hiển thị 30 sản phẩm');
  });

  testWidgets('error shows retry; permission has none', (tester) async {
    final repo = PagedProductRepository(_items())..failWhen = (_, _) => Exception('x');
    await pumpListPage(tester, repo);

    expect(find.textContaining('Lỗi: '), findsOneWidget);
    repo.failWhen = null;
    await tester.tap(find.text('Thử lại'));
    await settleList(tester);
    expect(_row('p1'), findsOneWidget);
  });

  testWidgets('permission error has no retry', (tester) async {
    final repo = PagedProductRepository(_items())
      ..failWhen = (_, _) => const AppException(AppErrorCode.noPermission);
    await pumpListPage(tester, repo);

    expect(find.textContaining('Lỗi: '), findsOneWidget);
    expect(find.text('Thử lại'), findsNothing);
  });

  testWidgets('load-more failure toast once', (tester) async {
    final repo = PagedProductRepository(_items())
      ..failWhen = (_, offset) => offset > 0 ? Exception('x') : null;
    await pumpListPage(tester, repo);

    await tester.fling(find.byType(ListView), const Offset(0, -5000), 3000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.textContaining('Không tải thêm được'), findsOneWidget);
    expect(repo.offsets.where((o) => o == 20).length, 1);
    expect(_row('p20'), findsOneWidget);

    // Cuộn tiếp ở cuối thì thử lại được.
    repo.failWhen = null;
    await tester.drag(find.byType(ListView), const Offset(0, 100));
    await tester.pump(const Duration(seconds: 1));
    await tester.drag(find.byType(ListView), const Offset(0, -150));
    await settleList(tester);
    expect(repo.offsets.where((o) => o == 20).length, 2);
  });

  testWidgets('loading shows 8 skeleton rows; more shows 3', (tester) async {
    final first = Completer<void>();
    final repo = PagedProductRepository(_items())..gate = first.future;
    final cubit = await pumpListPage(tester, repo, settle: false);
    await tester.pump();
    expect(find.byType(ProductListRowSkeleton), findsNWidgets(8));

    repo.gate = null;
    first.complete();
    await settleList(tester);

    final more = Completer<void>();
    repo.gate = more.future;
    unawaited(cubit.fetchProducts());
    await tester.pump();
    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.pump();
    expect(find.byType(ProductListRowSkeleton), findsNWidgets(3));
    more.complete();
    await settleList(tester);
  });

  testWidgets('text scale 2.0 at 320 has no overflow', (tester) async {
    final items = [
      listItem(
        1,
        name: 'Amoxicillin trihydrate 500mg viên nén bao phim',
        status: ProductBusinessStatus.inactive,
        price: 125000000,
        stock: null,
      ),
      ..._items().skip(1),
    ];
    await pumpListPage(
      tester,
      PagedProductRepository(items),
      size: const Size(320, 640),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
  });
}
