// T2-F4 Task 0 — hành vi Đơn vị / Giá cơ sở / Khung giá / Sửa khung giá phải giữ qua việc vẽ lại.
// Chỉ tìm theo chữ / Key. Ba hàm gom chỗ chữ / thao tác sẽ đổi (openUnitActions, openBandEdit,
// selectMethod): Task 3 / 5 chỉ đổi thân ba hàm này, không đổi ca.
// Fixture có sẵn: product-1 (ĐVT cơ sở Hộp, quy đổi Vỉ ×10 có khung giá, Thùng ×100 đã tắt,
// khung Hộp thủ công 120,000 / 95,000); product-6 thiếu ĐVT.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/catalog_router_harness.dart';
import '../support/fake_catalog_scenario.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _openPcc(WidgetTester tester, String productId) async {
  await pumpCatalogApp(
    tester,
    scenario: FakeCatalogScenario.e2eCfValuesSaveOk,
    location: '/products/items/$productId',
  );
  await _settle(tester);
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settle(tester);
}

// ---- ba hàm gom (Task 3 / 5 đổi thân) -------------------------------------------------------

/// Mở thao tác của một đơn vị quy đổi (menu / thẻ mở rộng).
Future<void> openUnitActions(WidgetTester tester, String unitId) async {
  final key = find.byKey(Key('btn_expand_conversion_unit_$unitId'));
  await tester.ensureVisible(key);
  await tester.pump();
  await tester.tap(key);
  await _settle(tester);
}

/// Mở SP-13 cho đơn vị thứ [index] của SP-12 (0 = đơn vị cơ sở Hộp, 1 = Vỉ).
Future<void> openBandEdit(WidgetTester tester, {int index = 0}) async {
  final btn = find.byWidgetPredicate(
    (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('btn_price_band_edit_'),
  );
  await _tapVisible(tester, btn.at(index));
}

/// Chọn cách tính ở SP-13 bằng chữ lựa chọn.
Future<void> selectMethod(WidgetTester tester, String label) async {
  // Hộp web ghi nhãn đủ, trang iPhone ghi nhãn ngắn.
  const short = {
    'Theo khung giá cửa hàng': 'Giá cửa hàng',
    'Tự động riêng theo cấu hình': 'Tự động riêng',
    'Nhập thủ công': 'Thủ công',
  };
  final full = find.text(label);
  await _tapVisible(tester, full.evaluate().isNotEmpty ? full : find.text(short[label]!));
}

void main() {
  setUp(setUpCatalogRouterTest);
  tearDown(tearDownCatalogRouterTest);

  testWidgets('t0_units_add_conversion', (tester) async {
    await _openPcc(tester, 'product-1');
    await _tapVisible(tester, find.text('Đơn vị đo lường'));
    expect(catalogCurrentPath, endsWith('/measurement-units'));

    await _tapVisible(tester, find.byKey(const Key('btn_add_conversion_unit')));
    await tester.enterText(find.byKey(const Key('input_conversion_unit_name')), 'lốc');
    await tester.enterText(find.byKey(const Key('input_conversion_unit_rate')), '5');
    await tester.pump();
    await _tapVisible(tester, find.byKey(const Key('btn_submit_conversion_unit')));

    expect(find.text('Đã cập nhật đơn vị quy đổi'), findsOneWidget);
    expect(find.text('lốc'), findsWidgets);
  });

  testWidgets('t0_units_add_same_as_base', (tester) async {
    await _openPcc(tester, 'product-1');
    await _tapVisible(tester, find.text('Đơn vị đo lường'));

    await _tapVisible(tester, find.byKey(const Key('btn_add_conversion_unit')));
    await tester.enterText(find.byKey(const Key('input_conversion_unit_name')), 'hộp');
    await tester.enterText(find.byKey(const Key('input_conversion_unit_rate')), '5');
    await tester.pump();
    await _tapVisible(tester, find.byKey(const Key('btn_submit_conversion_unit')));

    expect(find.text('Không thể dùng đơn vị cơ sở làm đơn vị quy đổi'), findsOneWidget);
  });

  testWidgets('t0_units_deactivate', (tester) async {
    await _openPcc(tester, 'product-1');
    await _tapVisible(tester, find.text('Đơn vị đo lường'));

    await openUnitActions(tester, 'product-1-unit-vi');
    await _tapVisible(tester, find.byKey(const Key('btn_toggle_conversion_unit_product-1-unit-vi')));
    await _tapVisible(tester, find.byKey(const Key('btn_confirm_deactivate_conversion_unit')));

    expect(
      find.descendant(
        of: find.byKey(const Key('conversion_unit_item_product-1-unit-vi')),
        matching: find.text('Đã tắt'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('t0_units_delete_blocked_deactivate', (tester) async {
    await _openPcc(tester, 'product-1');
    await _tapVisible(tester, find.text('Đơn vị đo lường'));

    await openUnitActions(tester, 'product-1-unit-vi');
    await _tapVisible(tester, find.byKey(const Key('btn_delete_conversion_unit_product-1-unit-vi')));
    await _tapVisible(tester, find.byKey(const Key('btn_confirm_delete_conversion_unit')));
    expect(find.text('Không thể xóa đơn vị'), findsOneWidget);

    await _tapVisible(tester, find.byKey(const Key('btn_suggest_deactivate_conversion_unit')));
    expect(
      find.descendant(
        of: find.byKey(const Key('conversion_unit_item_product-1-unit-vi')),
        matching: find.text('Đã tắt'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('t0_base_unit_set_from_checklist', (tester) async {
    await _openPcc(tester, 'product-6');
    await _tapVisible(tester, find.byKey(const Key('btn_readiness_checklist_banner')));
    await _tapVisible(tester, find.text('Thiết lập đơn vị'));
    expect(catalogCurrentPath, endsWith('/measurement-units'));

    await _tapVisible(tester, find.text('Thiết lập đơn vị cơ sở'));
    await tester.enterText(find.byKey(const Key('input_base_unit_name')), 'Hộp');
    await tester.pump();
    await _tapVisible(tester, find.text('Lưu'));

    expect(find.text('Đã lưu đơn vị cơ sở'), findsOneWidget);
  });

  testWidgets('t0_base_price_save', (tester) async {
    await _openPcc(tester, 'product-1');
    await _tapVisible(tester, find.text('Giá cơ sở'));
    expect(catalogCurrentPath, endsWith('/manual-base-price'));

    await tester.enterText(find.byKey(const Key('input_base_price_amount')), '85000');
    await tester.pump();
    await _tapVisible(tester, find.byKey(const Key('btn_manual_base_price_save')));

    expect(find.text('Đã lưu giá cơ sở'), findsOneWidget);
    expect(catalogCurrentPath, '/products/items/product-1');
  });

  testWidgets('t0_bands_edit_manual_save', (tester) async {
    await _openPcc(tester, 'product-1');
    await _tapVisible(tester, find.text('Khung giá'));
    expect(catalogCurrentPath, endsWith('/price-bands'));

    await openBandEdit(tester);
    expect(catalogCurrentPath, endsWith('/price-bands/edit'));
    await selectMethod(tester, 'Nhập thủ công');
    final inputs = find.byType(TextField);
    await tester.enterText(inputs.first, '130000');
    await tester.pump();
    await _tapVisible(tester, find.byKey(const Key('btn_price_band_save')));

    expect(find.text('Đã cập nhật khung giá bán.'), findsOneWidget);
    expect(catalogCurrentPath, endsWith('/price-bands'));
    expect(find.textContaining('130,000'), findsWidgets);
  });

  testWidgets('t0_bands_overwrite', (tester) async {
    await _openPcc(tester, 'product-1');
    await _tapVisible(tester, find.text('Khung giá'));
    await openBandEdit(tester);
    await selectMethod(tester, 'Theo khung giá cửa hàng');
    await _tapVisible(tester, find.byKey(const Key('btn_price_band_save')));

    expect(find.byKey(const Key('dlg_price_band_overwrite')), findsOneWidget);
    await _tapVisible(tester, find.byKey(const Key('btn_price_band_overwrite_confirm')));
    expect(find.text('Đã cập nhật khung giá bán.'), findsOneWidget);
  });

  testWidgets('t0_checklist_ctas', (tester) async {
    await _openPcc(tester, 'product-6');
    await _tapVisible(tester, find.byKey(const Key('btn_readiness_checklist_banner')));
    expect(find.text('Thiết lập đơn vị'), findsOneWidget);
  });
}
