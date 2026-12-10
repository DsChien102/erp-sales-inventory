import 'package:erp/core/di/injection.dart';
import 'package:erp/features/catalog/presentation/widgets/list/product_list_narrow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:erp/features/catalog/presentation.dart';

import '../../catalog_e2e_harness.dart';

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('e2e_e07_u03_fr01_01: eligible product can be soft-deleted', (
    tester,
  ) async {
    await setUpErpCatalogE2E(
      scenario: FakeCatalogScenario.scnContractE07U03Fr01_01,
    );

    await tester.pumpWidget(buildCatalogDiscoveryRouter());
    await tester.pumpAndSettle();

    await _openProduct(tester, 'Thuốc thiếu đơn vị');
    await _openDangerSection(tester);
    await tester.tap(find.text('Xoá sản phẩm').last);
    await tester.pumpAndSettle();

    expect(find.text('Xoá sản phẩm này?'), findsOneWidget);
    expect(find.textContaining('không xuất hiện trong danh sách'), findsOneWidget);

    await tester.tap(find.text('Xoá sản phẩm').last);
    await tester.pumpAndSettle();

    _expectNoProductTile('Thuốc thiếu đơn vị');
  });

  testWidgets('e2e_e07_u03_fr01_02: open transaction blocker prevents delete', (
    tester,
  ) async {
    await setUpErpCatalogE2E(
      scenario: FakeCatalogScenario.scnContractE07U03Fr01_02,
    );

    await tester.pumpWidget(buildPccMaintenanceRouter(_product4()));
    await tester.pumpAndSettle();

    await _openDangerSection(tester);
    await tester.tap(find.text('Xoá sản phẩm').last);
    await tester.pumpAndSettle();

    expect(find.text('Xoá sản phẩm này?'), findsOneWidget);
    expect(find.textContaining('không thể xóa'), findsOneWidget);
    expect(find.textContaining('giao dịch mở'), findsOneWidget);
    expect(find.text('Đóng'), findsOneWidget);
  });

  testWidgets('e2e_e07_u03_fr01_03: historical data warning is shown before delete', (
    tester,
  ) async {
    await setUpErpCatalogE2E(
      scenario: FakeCatalogScenario.scnContractE07U03Fr01_03,
    );

    await tester.pumpWidget(buildPccMaintenanceRouter(productWithBaseUnit()));
    await tester.pumpAndSettle();

    await _openDangerSection(tester);
    await tester.tap(find.text('Xoá sản phẩm').last);
    await tester.pumpAndSettle();

    expect(find.text('Lưu ý'), findsOneWidget);
    expect(find.textContaining('giao dịch lịch sử'), findsOneWidget);
  });

  testWidgets('e2e_e07_u03_fr02_01: deleted product is excluded from default list', (
    tester,
  ) async {
    await setUpErpCatalogE2E(
      scenario: FakeCatalogScenario.scnContractE07U03Fr02_01,
    );

    await tester.pumpWidget(buildCatalogDiscoveryRouter());
    await tester.pumpAndSettle();

    await _openProduct(tester, 'Thuốc thiếu đơn vị');
    await _openDangerSection(tester);
    await tester.tap(find.text('Xoá sản phẩm').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xoá sản phẩm').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('input_product_search')),
      'Thuốc thiếu đơn vị',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    _expectNoProductTile('Thuốc thiếu đơn vị');
    expect(find.text('Không tìm thấy sản phẩm'), findsOneWidget);
  });
}

Future<void> _openProduct(WidgetTester tester, String name) async {
  await tester.enterText(find.byKey(const Key('input_product_search')), name);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();

  final productTile = find
      .ancestor(of: find.textContaining(name), matching: find.byType(ProductListRowNarrow))
      .first;
  await tester.ensureVisible(productTile);
  await tester.tap(productTile);
  await tester.pumpAndSettle();
}

Future<void> _openDangerSection(WidgetTester tester) async {
  final dangerSection = find.byKey(const Key('btn_product_lifecycle_danger_toggle'));
  await tester.ensureVisible(dangerSection);
  await tester.tap(dangerSection);
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Xoá sản phẩm'));
  await tester.pumpAndSettle();
}

ProductListItemModel _product4() {
  return const ProductListItemModel(
    id: 'product-4',
    name: 'Vitamin B Complex',
    businessStatus: ProductBusinessStatus.active,
    readinessStatus: ProductReadinessStatus.needsReview,
    baseUnit: 'Chai',
  );
}

void _expectNoProductTile(String name) {
  expect(
    find.descendant(of: find.byType(ProductListRowNarrow), matching: find.textContaining(name)),
    findsNothing,
  );
}
