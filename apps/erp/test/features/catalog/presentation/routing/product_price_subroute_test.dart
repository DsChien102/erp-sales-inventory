// T2-F4 Task 2 — 4 route giá / đơn vị là route con của PCC (hộp thoại web / trang iPhone).
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/catalog/presentation/pages/edit_product_unit_price_band_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_control_center_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_manual_base_price_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_measurement_units_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_price_bands_page.dart';
import 'package:erp/features/catalog/presentation/widgets/pcc/product_form_dialog.dart';
import 'package:erp/features/catalog/data/product_price_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../support/catalog_router_harness.dart';
import '../../support/fake_catalog_repositories.dart';
import '../../support/fake_catalog_scenario.dart';

const _wide = Size(1280, 900);

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _go(WidgetTester tester, String path) async {
  appRouter.go(path);
  await _settle(tester);
}

Finder _editBtn() => find.byWidgetPredicate(
  (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('btn_price_band_edit_'),
);

int _bandLoads() => (GetIt.instance<ProductPriceRepository>() as FakeProductPriceRepository).calls
    .where((c) => c == 'listUnitPriceBands')
    .length;

/// PCC product-1 (1280) → Khung giá → "Sửa" đơn vị cơ sở.
Future<void> _openEditAtWide(WidgetTester tester) async {
  await pumpCatalogApp(tester, scenario: FakeCatalogScenario.e2eCfValuesSaveOk, size: _wide, location: '/products/items/product-1');
  await _settle(tester);
  await tester.tap(find.text('Khung giá'));
  await _settle(tester);
  await tester.tap(_editBtn().first);
  await _settle(tester);
  expect(catalogCurrentPath, '/products/items/product-1/price-bands/edit');
}

void main() {
  setUp(setUpCatalogRouterTest);
  tearDown(tearDownCatalogRouterTest);

  for (final entry in {
    'Đơn vị đo lường': ('measurement-units', find.byType(ProductMeasurementUnitsPage)),
    'Giá cơ sở': ('manual-base-price', find.byType(ProductManualBasePricePage)),
    'Khung giá': ('price-bands', find.byType(ProductPriceBandsPage)),
  }.entries) {
    testWidgets('dialog_at_1280_${entry.value.$1}', (tester) async {
      await pumpCatalogApp(tester, scenario: FakeCatalogScenario.e2eCfValuesSaveOk, size: _wide, location: '/products/items/product-1');
      await _settle(tester);
      await tester.tap(find.text(entry.key));
      await _settle(tester);
      expect(catalogCurrentPath, '/products/items/product-1/${entry.value.$1}');
      expect(entry.value.$2, findsOneWidget);
      expect(find.byType(ProductFormDialog), findsOneWidget);
      expect(find.byType(ProductControlCenterPage), findsOneWidget); // PCC vẫn ở sau
    });
  }

  testWidgets('bands_without_extra_stays', (tester) async {
    await pumpCatalogApp(tester, scenario: FakeCatalogScenario.e2eCfValuesSaveOk, size: _wide, location: '/products/items/product-1');
    await _go(tester, '/products/items/product-1/price-bands');
    expect(catalogCurrentPath, '/products/items/product-1/price-bands');
    expect(find.byType(ProductPriceBandsPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit_without_extra_redirects_to_bands', (tester) async {
    await pumpCatalogApp(tester, scenario: FakeCatalogScenario.e2eCfValuesSaveOk, size: _wide, location: '/products/items/product-1');
    await _go(tester, '/products/items/product-1/price-bands/edit');
    expect(catalogCurrentPath, '/products/items/product-1/price-bands');
  });

  testWidgets('no_extra_redirects_units_and_base_price', (tester) async {
    await pumpCatalogApp(tester, scenario: FakeCatalogScenario.e2eCfValuesSaveOk, size: _wide, location: '/products/items/product-1');
    for (final sub in ['measurement-units', 'manual-base-price']) {
      await _go(tester, '/products/items/product-1/$sub');
      expect(catalogCurrentPath, '/products/items/product-1');
    }
    await _go(tester, '/products/items/product-1/view/manual-base-price');
    expect(catalogCurrentPath, '/products/items/product-1/view');
  });

  testWidgets('edit_over_bands_keeps_parent_and_single_form', (tester) async {
    await pumpCatalogApp(tester, scenario: FakeCatalogScenario.e2eCfValuesSaveOk, size: _wide, location: '/products/items/product-1');
    await _go(tester, '/products/items/product-1');
    await tester.tap(find.text('Khung giá'));
    await _settle(tester);
    expect(find.byType(ProductPriceBandsPage), findsOneWidget);
    await tester.tap(_editBtn().first);
    await _settle(tester);
    expect(catalogCurrentPath, '/products/items/product-1/price-bands/edit');
    expect(find.byType(EditProductUnitPriceBandPage), findsOneWidget);
    // SP-12 vẫn trong cây (maintainState) nhưng bị ẩn: chỉ còn một hộp thấy được.
    expect(find.byType(ProductFormDialog), findsOneWidget);
    // Đóng SP-13 → SP-12 hiện lại.
    appRouter.pop();
    await _settle(tester);
    expect(catalogCurrentPath, '/products/items/product-1/price-bands');
    expect(find.byType(ProductFormDialog), findsOneWidget);
    expect(find.byType(ProductPriceBandsPage), findsOneWidget);
  });

  testWidgets('narrow_is_full_page', (tester) async {
    await pumpCatalogApp(tester, scenario: FakeCatalogScenario.e2eCfValuesSaveOk, location: '/products/items/product-1');
    await _go(tester, '/products/items/product-1');
    await tester.tap(find.text('Khung giá'));
    await _settle(tester);
    expect(find.byType(ProductPriceBandsPage), findsOneWidget);
    expect(find.byType(ProductFormDialog), findsNothing);
  });

  // Q1 + Q5: Back trình duyệt (go không extra) dựng lại SP-12 — giữ phụ đề, tải lại danh sách.
  testWidgets('browser_back_reloads_bands', (tester) async {
    await _openEditAtWide(tester);
    final subtitle = tester.widget<ProductFormDialog>(find.byType(ProductFormDialog)).subtitle!;
    final before = _bandLoads();
    await _go(tester, '/products/items/product-1/price-bands');
    expect(catalogCurrentPath, '/products/items/product-1/price-bands');
    expect(find.byType(EditProductUnitPriceBandPage), findsNothing);
    expect(find.byType(ProductFormDialog), findsOneWidget);
    final bandsSubtitle = tester.widget<ProductFormDialog>(find.byType(ProductFormDialog)).subtitle;
    expect(bandsSubtitle, isNotEmpty);
    expect(subtitle, startsWith('$bandsSubtitle · '));
    expect(_bandLoads(), before + 1);
  });

  testWidgets('save_edit_reloads_bands_once', (tester) async {
    await _openEditAtWide(tester);
    await tester.tap(find.text('Nhập thủ công'));
    await _settle(tester);
    await tester.enterText(
      find.descendant(of: find.byKey(const Key('input_manual_list_price')), matching: find.byType(EditableText)),
      '130000',
    );
    await tester.pump();
    final before = _bandLoads();
    await tester.tap(find.byKey(const Key('btn_price_band_save')));
    await _settle(tester);
    expect(catalogCurrentPath, '/products/items/product-1/price-bands');
    expect(_bandLoads(), before + 1);
  });

  testWidgets('esc_closes_menu_not_dialog', (tester) async {
    await pumpCatalogApp(tester, scenario: FakeCatalogScenario.e2eCfValuesSaveOk, size: _wide, location: '/products/items/product-1');
    await _settle(tester);
    await tester.tap(find.text('Đơn vị đo lường'));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('btn_expand_conversion_unit_product-1-unit-vi')));
    await _settle(tester);
    expect(find.byKey(const Key('btn_toggle_conversion_unit_product-1-unit-vi')), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _settle(tester);
    expect(find.byKey(const Key('btn_toggle_conversion_unit_product-1-unit-vi')), findsNothing);
    expect(find.byType(ProductMeasurementUnitsPage), findsOneWidget);
    expect(catalogCurrentPath, '/products/items/product-1/measurement-units');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _settle(tester);
    expect(find.byType(ProductMeasurementUnitsPage), findsNothing);
    expect(catalogCurrentPath, '/products/items/product-1');
  });
}
