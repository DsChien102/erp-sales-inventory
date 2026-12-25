// T2-F4 Task 3 — SP-09 hai khuôn (hộp thoại web / trang iPhone), menu ⋮, chân lưu thật, tải lỗi.
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/catalog/data/measurement_unit_repository.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/presentation/models/product_list_item_model.dart';
import 'package:erp/features/catalog/presentation/models/product_readiness_status.dart';
import 'package:erp/features/catalog/presentation/pages/product_measurement_units_page.dart';
import 'package:erp/features/catalog/presentation/routing/product_subroute_page.dart';
import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../support/catalog_test_registry.dart';
import '../../support/fake_catalog_repositories.dart';
import '../../support/fake_catalog_scenario.dart';

const _withBase = ProductListItemModel(
  id: 'product-1',
  name: 'Amoxicillin 500mg',
  businessStatus: ProductBusinessStatus.active,
  readinessStatus: ProductReadinessStatus.ready,
  baseUnit: 'Hộp',
);

const _noBase = ProductListItemModel(
  id: 'product-6',
  name: 'Thuốc thiếu đơn vị',
  businessStatus: ProductBusinessStatus.active,
  readinessStatus: ProductReadinessStatus.needsReview,
);

final class _RecordingUnits extends FakeMeasurementUnitRepository {
  _RecordingUnits({required super.backend, this.failUnits = 0});

  int failUnits;
  int addCalls = 0;
  int setBaseCalls = 0;

  @override
  Future<ProductUnitsDto> listProductUnits(String productId, {bool includeInactive = false}) {
    if (failUnits > 0) {
      failUnits--;
      throw const AppException(AppErrorCode.network);
    }
    return super.listProductUnits(productId, includeInactive: includeInactive);
  }

  @override
  Future<void> addConversionUnit({
    required String productId,
    required String unitName,
    required double conversionRateToBase,
  }) {
    addCalls++;
    return super.addConversionUnit(
      productId: productId,
      unitName: unitName,
      conversionRateToBase: conversionRateToBase,
    );
  }

  @override
  Future<void> setBaseUnit(String productId, BaseUnitSelection selection) {
    setBaseCalls++;
    return super.setBaseUnit(productId, selection);
  }
}

Future<_RecordingUnits> _pump(
  WidgetTester tester, {
  required bool dialog,
  ProductListItemModel product = _withBase,
  int failUnits = 0,
  ThemeData? theme,
}) async {
  final getIt = GetIt.instance;
  await getIt.reset();
  final backend = registerFakeCatalog(getIt, scenario: FakeCatalogScenario.unitDependenciesLocked);
  final repo = _RecordingUnits(backend: backend, failUnits: failUnits);
  getIt.unregister<MeasurementUnitRepository>();
  getIt.registerSingleton<MeasurementUnitRepository>(repo);

  tester.view.physicalSize = Size(dialog ? 1280 : 390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Scaffold(
        body: ProductSubrouteScope(
          isDialog: dialog,
          maxWidth: 600,
          child: ProductMeasurementUnitsPage(product: product),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  tearDown(() => GetIt.instance.reset());

  for (final dialog in [true, false]) {
    final tag = dialog ? 'web' : 'narrow';

    testWidgets('layout_$tag', (tester) async {
      await _pump(tester, dialog: dialog);
      if (dialog) {
        expect(find.text('ĐƠN VỊ CƠ SỞ'), findsOneWidget);
        expect(find.text('ĐƠN VỊ QUY ĐỔI (2)'), findsOneWidget);
        expect(find.text('10 x Hộp'), findsOneWidget);
      } else {
        expect(find.text('Đơn vị cơ sở'), findsOneWidget);
        expect(find.text('Đơn vị quy đổi (2)'), findsOneWidget);
        expect(find.text('= 10 Hộp'), findsOneWidget);
      }
      expect(find.text('giữ để mở'), findsNothing);
    });

    testWidgets('menu_opens_on_tap_$tag', (tester) async {
      await _pump(tester, dialog: dialog);
      await tester.tap(find.byKey(const Key('btn_expand_conversion_unit_product-1-unit-vi')));
      await tester.pumpAndSettle();
      expect(find.text('Tắt đơn vị'), findsOneWidget);
      expect(find.text('Xoá'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Tắt đơn vị'), findsNothing);

      await tester.tap(find.byKey(const Key('btn_expand_conversion_unit_product-1-unit-thung')));
      await tester.pumpAndSettle();
      expect(find.text('Bật đơn vị'), findsOneWidget);
    });

    testWidgets('deactivate_confirm_buttons_fill_$tag', (tester) async {
      // Web dùng cỡ gọn (nút cao 40): nút trong `Expanded` chỉ giãn khi `fullWidth`.
      await _pump(
        tester,
        dialog: dialog,
        theme: VTheme.lightThemeForDensity(
          dialog ? VDensityMode.compact : VDensityMode.comfortable,
        ),
      );
      await tester.tap(find.byKey(const Key('btn_expand_conversion_unit_product-1-unit-vi')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tắt đơn vị'));
      await tester.pumpAndSettle();

      Rect button(String label) => tester.getRect(
        find.descendant(
          of: find.widgetWithText(VButton, label),
          matching: find.byType(TextButton),
        ),
      );
      final cancel = button('Huỷ');
      final confirm = button('Tắt');
      expect(cancel.width, moreOrLessEquals(confirm.width, epsilon: 0.5));
      expect(confirm.left - cancel.right, moreOrLessEquals(16, epsilon: 0.5));
    });

    testWidgets('off_unit_badge_$tag', (tester) async {
      await _pump(tester, dialog: dialog);
      expect(
        find.descendant(
          of: find.byKey(const Key('conversion_unit_item_product-1-unit-thung')),
          matching: find.text('Đã tắt'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('no_footer_and_inline_forms_save_$tag', (tester) async {
      final repo = await _pump(tester, dialog: dialog, product: _noBase);
      expect(find.text('Lưu thay đổi'), findsNothing);
      expect(find.text('Huỷ'), findsNothing);

      await tester.tap(find.text('Thiết lập đơn vị cơ sở'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('input_base_unit_name')), 'Hộp');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(VButton, 'Lưu'));
      await tester.pumpAndSettle();
      expect(repo.setBaseCalls, 1);

      await tester.tap(find.byKey(const Key('btn_add_conversion_unit')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('input_conversion_unit_name')), 'lốc');
      await tester.enterText(find.byKey(const Key('input_conversion_unit_rate')), '5');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn_submit_conversion_unit')));
      await tester.pumpAndSettle();
      expect(repo.addCalls, 1);
      expect(find.byType(ProductMeasurementUnitsPage), findsOneWidget); // màn vẫn mở
    });

    testWidgets('units_load_error_retry_$tag', (tester) async {
      await _pump(tester, dialog: dialog, failUnits: 1);
      expect(find.text('Thử lại'), findsOneWidget);
      expect(find.text('Chưa có đơn vị quy đổi.'), findsNothing);

      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();

      expect(find.text('Thử lại'), findsNothing);
      expect(find.byKey(const Key('conversion_unit_item_product-1-unit-vi')), findsOneWidget);
    });
  }

  testWidgets('text scale 2 at 320 no overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final getIt = GetIt.instance;
    await getIt.reset();
    registerFakeCatalog(getIt, scenario: FakeCatalogScenario.unitDependenciesLocked);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(320, 700), textScaler: TextScaler.linear(2)),
          child: Scaffold(
            body: ProductSubrouteScope(
              isDialog: false,
              maxWidth: 600,
              child: ProductMeasurementUnitsPage(product: _withBase),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn_add_conversion_unit')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
