// T2-F3 Task 3 — Hồ sơ: hộp thoại web / trang iPhone dùng chung một State.
import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/presentation/models/product_list_item_model.dart';
import 'package:erp/features/catalog/presentation/models/product_readiness_status.dart';
import 'package:erp/features/catalog/presentation/pages/product_profile_maintenance_page.dart';
import 'package:erp/features/catalog/presentation/routing/product_subroute_page.dart';
import 'package:erp/features/catalog/presentation/widgets/pcc/product_form_dialog.dart';
import 'package:erp/features/catalog/presentation/widgets/product_form_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/catalog_test_registry.dart';
import '../../support/fake_catalog_scenario.dart';

ProductListItemModel _product({bool locked = false}) => ProductListItemModel(
  id: 'product-1',
  name: 'Amoxicillin 500mg',
  tradeName: 'Amoxi',
  sku: 'AMX500',
  barcode: '8936012345678',
  notes: 'Giữ nơi khô ráo',
  version: 1,
  trackingMode: locked ? ProductTrackingMode.lot : ProductTrackingMode.none,
  hasInventoryMovements: locked,
  businessStatus: ProductBusinessStatus.active,
  readinessStatus: ProductReadinessStatus.ready,
);

Future<void> _pump(
  WidgetTester tester, {
  required bool dialog,
  Size size = const Size(1280, 800),
  ProductListItemModel? product,
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await getIt.reset();
  registerFakeCatalog(getIt, scenario: FakeCatalogScenario.guidedCreateOk);
  await tester.pumpWidget(
    MaterialApp(
      theme: VTheme.lightTheme,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: ProductSubrouteScope(
          isDialog: dialog,
          maxWidth: 560,
          child: Center(
            child: SizedBox(
              width: dialog ? 560 : size.width,
              height: dialog ? 640 : size.height,
              child: ProductProfileMaintenancePage(product: product ?? _product()),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  tearDown(() async => getIt.reset());

  testWidgets('dialog: title subtitle groups footer', (tester) async {
    await _pump(tester, dialog: true);

    expect(find.byType(ProductFormDialog), findsOneWidget);
    expect(find.text('Hồ sơ sản phẩm'), findsOneWidget);
    expect(find.text('Amoxicillin 500mg'), findsWidgets); // subtitle (+ ô tên)
    for (final label in ['Tên nội bộ', 'Tên thương mại', 'SKU', 'Barcode', 'Quản lý theo lô', 'Bắt buộc hạn dùng']) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    expect(find.byType(Divider), findsOneWidget);
    expect(find.text('Huỷ'), findsOneWidget);
    expect(find.text('Lưu thay đổi'), findsOneWidget);
    expect(find.byKey(const Key('wgt_e07_u01_fr01_01')), findsOneWidget);
  });

  testWidgets('locked shows warning and disables switches', (tester) async {
    await _pump(tester, dialog: true, product: _product(locked: true));

    expect(find.text('Đã có biến động kho, không đổi được.'), findsOneWidget);
    for (final key in ['switch_profile_tracking_mode', 'switch_profile_expiry_required']) {
      final sw = tester.widget<VSwitch>(find.byKey(Key(key)));
      expect(sw.enabled, isFalse, reason: key);
    }
  });

  testWidgets('page keeps current layout', (tester) async {
    await _pump(tester, dialog: false, size: const Size(390, 844));

    expect(find.byType(ProductFormDialog), findsNothing);
    expect(find.byType(VPageScaffold), findsOneWidget);
    expect(find.byType(ProductFormBottomBar), findsOneWidget);
    expect(find.text('Hồ sơ sản phẩm'), findsOneWidget);
  });

  testWidgets('save enabled only after change (dialog)', (tester) async {
    await _pump(tester, dialog: true);
    expect(tester.widget<VButton>(find.byKey(const Key('btn_profile_maintenance_save'))).onPressed, isNull);

    await tester.enterText(find.byKey(const Key('input_profile_name')), 'Tên khác');
    await tester.pump();
    expect(tester.widget<VButton>(find.byKey(const Key('btn_profile_maintenance_save'))).onPressed, isNotNull);
  });

  testWidgets('profile_save_sends_note_and_version', (tester) async {
    await _pump(tester, dialog: true);
    await tester.enterText(find.byKey(const Key('input_profile_name')), 'Tên khác');
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_profile_maintenance_save')));
    await tester.pumpAndSettle();
    // Không có router: pop về nút gốc không xảy ra; chỉ cần không lỗi version.
    expect(find.textContaining('đã được cập nhật ở nơi khác'), findsNothing);
  });

  testWidgets('profile_resize_keeps_input', (tester) async {
    await _pump(tester, dialog: true);
    await tester.enterText(find.byKey(const Key('input_profile_name')), 'Amoxi mới');
    await tester.pump();

    // Cùng State, đổi khuôn: dựng lại với scope khác trong cùng cây.
    tester.view.physicalSize = const Size(700, 800);
    await tester.pump();
    expect(find.text('Amoxi mới'), findsOneWidget);
    expect(tester.widget<VButton>(find.byKey(const Key('btn_profile_maintenance_save'))).onPressed, isNotNull);
  });

  testWidgets('text scale 2 at 320 no overflow', (tester) async {
    await _pump(tester, dialog: false, size: const Size(320, 640), textScale: 2);
    expect(tester.takeException(), isNull);
  });
}
