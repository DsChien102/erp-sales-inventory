// T2-F1 Task 0 — hành vi SP-01 phải giữ qua việc vẽ lại. Viết và chạy xanh trên code cũ.
import 'package:erp/features/catalog/data/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/catalog_router_harness.dart';
import '../support/paged_product_repository.dart';

const _search = Key('input_product_search');

/// 25 đang bán (5 thiếu dữ liệu) + 3 ngừng KD = 28.
List<ProductListItemDto> _items() => [
  for (var i = 1; i <= 25; i++)
    listItem(
      i,
      name: i <= 3 ? 'Amoxicillin $i' : null,
      readiness: i > 20 ? ReadinessStatus.incomplete : ReadinessStatus.readyToSell,
    ),
  for (var i = 26; i <= 28; i++) listItem(i, status: ProductBusinessStatus.inactive),
];

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<PagedProductRepository> _open(WidgetTester tester, [List<ProductListItemDto>? items]) async {
  final repo = PagedProductRepository(items ?? _items());
  await pumpCatalogApp(tester, productRepository: repo);
  await _settle(tester);
  return repo;
}

/// Chip lọc: tìm theo nhãn đứng đầu hàng chip.
Future<void> _tapChip(WidgetTester tester, String label) async {
  final chip = find.textContaining(label).first;
  await tester.ensureVisible(chip);
  await tester.tap(chip);
  await _settle(tester);
}

void main() {
  setUp(setUpCatalogRouterTest);
  tearDown(tearDownCatalogRouterTest);

  testWidgets('t0_search_debounced_once', (tester) async {
    final repo = await _open(tester);
    final before = repo.criteria.length;

    await tester.enterText(find.byKey(_search), 'amox');
    await tester.pump(const Duration(milliseconds: 299));
    expect(repo.criteria.length, before);

    await tester.pump(const Duration(milliseconds: 1));
    await _settle(tester);
    expect(repo.criteria.length, before + 1);
    expect(repo.criteria.last.keyword, 'amox');
    expect(repo.criteria.last.sortOrder, ProductSortOrder.relevanceDesc);
  });

  testWidgets('t0_chip_criteria', (tester) async {
    final repo = await _open(tester);

    await _tapChip(tester, 'Sẵn sàng bán');
    expect(repo.criteria.last.readinessFilter, ProductReadinessFilter.readyToSell);
    expect(repo.criteria.last.businessStatuses, {
      ProductBusinessStatus.active,
      ProductBusinessStatus.inactive,
    });

    await _tapChip(tester, 'Ngừng KD');
    expect(repo.criteria.last.businessStatuses, {ProductBusinessStatus.inactive});
    expect(repo.criteria.last.readinessFilter, isNull);

    final calls = repo.criteria.length;
    await _tapChip(tester, 'Ngừng KD');
    expect(repo.criteria.length, calls);
  });

  testWidgets('t0_chip_keeps_keyword', (tester) async {
    final repo = await _open(tester);
    await tester.enterText(find.byKey(_search), 'amox');
    await tester.pump(const Duration(milliseconds: 300));
    await _settle(tester);

    await _tapChip(tester, 'Thiếu dữ liệu');
    expect(repo.criteria.last.keyword, 'amox');
    expect(repo.criteria.last.readinessFilter, ProductReadinessFilter.incomplete);
  });

  testWidgets('t0_scroll_loads_page_2', (tester) async {
    final repo = await _open(tester);
    expect(repo.offsets, [0]);

    await tester.fling(find.text('Sản phẩm 4'), const Offset(0, -6000), 3000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(repo.offsets.where((o) => o == 20).length, 1);
  });

  testWidgets('t0_title_count', (tester) async {
    await _open(tester);
    expect(find.text('28 sản phẩm'), findsOneWidget);
  });

  testWidgets('t0_empty_copies', (tester) async {
    await _open(tester, []);
    expect(find.text('Chưa có sản phẩm nào được tạo'), findsOneWidget);
    expect(find.text('Tạo sản phẩm'), findsOneWidget);
  });

  testWidgets('t0_empty_search_copy', (tester) async {
    await _open(tester);
    await tester.enterText(find.byKey(_search), 'khong-co');
    await tester.pump(const Duration(milliseconds: 300));
    await _settle(tester);

    expect(find.text('Không tìm thấy sản phẩm'), findsOneWidget);
    expect(
      find.text('Hãy thử tìm kiếm với từ khóa khác hoặc tạo sản phẩm mới.'),
      findsOneWidget,
    );
  });

  testWidgets('t0_end_note', (tester) async {
    await _open(tester, [listItem(1), listItem(2)]);
    expect(find.text('Đã ở cuối danh sách'), findsOneWidget);
  });
}
