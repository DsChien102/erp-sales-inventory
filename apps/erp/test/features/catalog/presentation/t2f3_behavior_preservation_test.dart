// T2-F3 Task 0 — hành vi Hồ sơ / Ảnh / Ghi chú / Nhóm bổ sung phải giữ qua việc vẽ lại.
// Chỉ tìm theo chữ / Key, không theo kiểu widget sẽ đổi.
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/catalog/data/product_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/catalog_router_harness.dart';
import '../support/fake_catalog_backend.dart';
import '../support/fake_catalog_repositories.dart';
import '../support/fake_catalog_scenario.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

FakeProductRepository _repo() => getIt<ProductRepository>() as FakeProductRepository;

int _calls(String name) => _repo().calls.where((c) => c == name).length;

Future<FakeCatalogBackend> _openPcc(
  WidgetTester tester,
  String productId, {
  String scenario = FakeCatalogScenario.e2eCfValuesSaveOk,
}) async {
  final backend = await pumpCatalogApp(
    tester,
    scenario: scenario,
    location: '/products/items/$productId',
  );
  await _settle(tester);
  return backend;
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settle(tester);
}

void main() {
  setUp(setUpCatalogRouterTest);
  tearDown(tearDownCatalogRouterTest);

  testWidgets('t0_profile_save_toast_and_back', (tester) async {
    await _openPcc(tester, 'product-1');
    await _tapVisible(tester, find.text('Hồ sơ sản phẩm'));
    expect(catalogCurrentPath, endsWith('/profile-maintenance'));

    await tester.enterText(find.byKey(const Key('input_profile_name')), 'Amoxicillin 500mg mới');
    await tester.pump();
    await _tapVisible(tester, find.byKey(const Key('btn_profile_maintenance_save')));

    expect(find.text('Đã cập nhật hồ sơ sản phẩm'), findsOneWidget);
    expect(catalogCurrentPath, '/products/items/product-1');
  });

  testWidgets('t0_profile_save_disabled_until_change', (tester) async {
    await _openPcc(tester, 'product-1');
    await _tapVisible(tester, find.text('Hồ sơ sản phẩm'));

    await tester.tap(find.byKey(const Key('btn_profile_maintenance_save')), warnIfMissed: false);
    await _settle(tester);

    expect(_calls('updateProfile'), 0);
    expect(catalogCurrentPath, endsWith('/profile-maintenance'));
  });

  testWidgets('t0_images_save_disabled_until_change', (tester) async {
    await _openPcc(tester, 'product-1');
    await _tapVisible(tester, find.text('Ảnh sản phẩm'));
    expect(catalogCurrentPath, endsWith('/images-maintenance'));

    await tester.tap(find.byKey(const Key('btn_images_maintenance_save')), warnIfMissed: false);
    await _settle(tester);

    expect(_calls('updateImages'), 0);
  });

  testWidgets('t0_note_save', (tester) async {
    await _openPcc(tester, 'product-1');
    await _tapVisible(tester, find.text('Ghi chú'));
    expect(catalogCurrentPath, endsWith('/note'));

    await tester.enterText(find.byKey(const Key('input_product_note')), 'Ghi chú mới');
    await tester.pump();
    await _tapVisible(tester, find.byKey(const Key('btn_note_save')));

    expect(find.text('Đã lưu ghi chú sản phẩm'), findsOneWidget);
    expect(catalogCurrentPath, '/products/items/product-1');
    expect(_calls('updateProfile'), 1);
  });

  testWidgets('t0_custom_fields_save', (tester) async {
    await _openPcc(tester, 'product-1');
    await _tapVisible(tester, find.text('Thông tin thuốc'));
    expect(catalogCurrentPath, endsWith('/custom-fields/edit'));

    await tester.enterText(find.byType(TextField).first, 'Vitamin A, D, E');
    await tester.pump();
    await _tapVisible(tester, find.text('Lưu thay đổi'));

    expect(find.text('Lưu thông tin thành công'), findsOneWidget);
    expect(catalogCurrentPath, '/products/items/product-1');
  });

  testWidgets('t0_direct_url_without_extra_goes_back_to_pcc', (tester) async {
    await _openPcc(tester, 'product-1');
    appRouter.go('/products/items/product-1/note');
    await _settle(tester);
    expect(catalogCurrentPath, '/products/items/product-1');
  });
}
