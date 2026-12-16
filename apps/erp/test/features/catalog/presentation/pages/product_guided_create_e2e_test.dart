import 'package:erp/core/di/injection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:erp/features/catalog/data/measurement_unit_repository.dart';
import 'package:erp/features/catalog/data/product_repository.dart';
import '../../support/fake_catalog_repositories.dart';

import '../../catalog_e2e_harness.dart';

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('e2e_e02_u01_fr01_01: guided create via ERP DI navigates to PCC', (tester) async {
    await setUpErpCatalogE2E();

    expect(getIt.isRegistered<ProductRepository>(), isTrue);
    expect(getIt<ProductRepository>(), isA<FakeProductRepository>());

    await tester.pumpWidget(buildGuidedCreateRouter());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_e02_u01_fr01_01')), findsOneWidget);

    await createMinimalProduct(tester, name: 'Amoxicillin 100ml');

    expect(find.text('Amoxicillin 100ml'), findsWidgets);
  });

  testWidgets('e2e_e02_u01_fr01_note: guided create persists optional note', (tester) async {
    await setUpErpCatalogE2E();

    await tester.pumpWidget(buildGuidedCreateRouter());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('input_guided_name')), 'Thuốc có ghi chú');
    await tester.pump();

    await goToGuidedStep(tester, 5);
    await tester.enterText(
      find.byKey(const Key('input_guided_note')),
      'Hàng nhập từ nhà cung cấp A',
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('btn_guided_save')));
    await tester.pumpAndSettle();

    expect(find.text('Thuốc có ghi chú'), findsWidgets);
    expect(find.text('Đã điền'), findsOneWidget);
  });

  testWidgets('e2e_e02_u01_fr01_01: duplicate SKU opens existing product in PCC', (tester) async {
    await setUpErpCatalogE2E(scenario: FakeCatalogScenario.guidedCreateDupSku);

    await tester.pumpWidget(buildGuidedCreateRouter());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('input_guided_name')), 'Thuốc A');
    await tester.pump();
    await tester.enterText(find.byKey(const Key('input_guided_sku')), 'SKU-001');
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_guided_save')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('btn_open_duplicate_product')), findsOneWidget);
    expect(find.byKey(const Key('wgt_e02_u01_fr01_01')), findsOneWidget);

    await tester.tap(find.byKey(const Key('btn_open_duplicate_product')));
    await tester.pumpAndSettle();

    expect(find.text('Existing Product'), findsWidgets);
    // Fake không có sản phẩm này → báo lỗi + "Thử lại", không gắn nhãn trạng thái (T2-F2 Q6).
    expect(find.text('Thử lại'), findsOneWidget);
    expect(find.text('Thiếu dữ liệu'), findsNothing);
  });

  testWidgets('e2e_e02_u02_fr01_01: guided create with base unit, base cost and store price band', (
    tester,
  ) async {
    // T2-F5: bỏ tồn khởi tạo (US-02.4 → TH-07 BJ-12); kiểm dữ liệu gửi lên thay vì chữ PCC cũ.
    await setUpErpCatalogE2E();

    await tester.pumpWidget(buildGuidedCreateRouter());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('input_guided_name')), 'Paracetamol 650mg mới');
    await tester.pump();

    await goToGuidedStep(tester, 2);
    await tester.enterText(find.byKey(const Key('input_guided_base_unit')), 'Hộp');
    await tester.pump();

    await goToGuidedStep(tester, 3);
    await tester.enterText(find.byKey(const Key('input_guided_base_cost')), '5000');
    await tester.pump();

    await goToGuidedStep(tester, 4);
    await tester.tap(find.byKey(const Key('btn_guided_price_band_confirm')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_guided_save')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wgt_e02_u01_fr01_01')), findsNothing);
    expect(find.text('Paracetamol 650mg mới'), findsWidgets);

    final backend = (getIt<ProductRepository>() as FakeProductRepository).backend;
    final created = backend.products.firstWhere((p) => p.name == 'Paracetamol 650mg mới');
    expect(created.baseUnit.toLowerCase(), 'hộp');
    expect(created.baseCost, 5000);
    expect(created.priceBandSourceType, PriceBandSourceType.ruleBased);
  });

  testWidgets('e2e_e02_u01_fr03_01: base unit dropdown lists all units and filters on type', (
    tester,
  ) async {
    await setUpErpCatalogE2E();

    await tester.pumpWidget(buildGuidedCreateRouter());
    await tester.pumpAndSettle();

    await goToGuidedStep(tester, 2);

    final inputFinder = find.byKey(const Key('input_guided_base_unit'));
    await tester.tap(inputFinder);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dropdown_tenant_measurement_unit_matches')), findsOneWidget);
    expect(find.text('Hộp'), findsOneWidget);
    expect(find.text('Lọ'), findsOneWidget);
    expect(find.text('Vỉ'), findsOneWidget);

    await tester.enterText(inputFinder, 'Hộ');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dropdown_tenant_measurement_unit_matches')), findsOneWidget);
    expect(find.text('Hộp'), findsOneWidget);
    expect(find.text('Lọ'), findsNothing);

    await tester.tap(find.byKey(const Key('dropdown_tenant_measurement_unit_item_unit-hop')));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextField, 'Hộp'), findsOneWidget);
    expect(find.byKey(const Key('dropdown_tenant_measurement_unit_matches')), findsNothing);

    await tester.enterText(inputFinder, 'xyz123');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dropdown_tenant_measurement_unit_matches')), findsNothing);
  });

  testWidgets('e2e_e02_u01_fr03_02: base unit dropdown shows when reaching step 3 via Tiếp', (
    tester,
  ) async {
    await setUpErpCatalogE2E();

    await tester.pumpWidget(buildGuidedCreateRouter());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('input_guided_name')), 'Thuoc test');
    await tester.pump();

    final firstNext = find.text('Tiếp');
    await tester.ensureVisible(firstNext);
    await tester.tap(firstNext);
    await tester.pumpAndSettle();

    final secondNext = find.text('Tiếp');
    await tester.ensureVisible(secondNext);
    await tester.tap(secondNext);
    await tester.pumpAndSettle();

    final inputFinder = find.byKey(const Key('input_guided_base_unit'));
    await tester.ensureVisible(inputFinder);
    await tester.tap(inputFinder);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('dropdown_tenant_measurement_unit_matches')), findsOneWidget);
    expect(find.text('Hộp'), findsOneWidget);
    expect(find.text('Lọ'), findsOneWidget);
  });

  testWidgets('guided create registers new base unit in tenant master list', (
    tester,
  ) async {
    await setUpErpCatalogE2E();
    final unitRepo = getIt<MeasurementUnitRepository>();

    final unitsBefore = await unitRepo.listTenantUnits(limit: 50);
    expect(unitsBefore.any((unit) => unit.name == 'chai'), isFalse);

    await tester.pumpWidget(buildGuidedCreateRouter());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('input_guided_name')), 'Thuoc chai');
    await tester.pump();

    await goToGuidedStep(tester, 2);
    await tester.enterText(find.byKey(const Key('input_guided_base_unit')), 'chai');
    await tester.pump();

    await tester.tap(find.byKey(const Key('btn_guided_save')));
    await tester.pumpAndSettle();

    final unitsAfter = await unitRepo.listTenantUnits(limit: 50);
    expect(unitsAfter.any((unit) => unit.name == 'chai'), isTrue);
    expect(find.text('Thuoc chai'), findsWidgets);
  });
}
