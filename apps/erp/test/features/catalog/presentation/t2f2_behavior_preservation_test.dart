// T2-F2 Task 0 — hành vi PCC / vòng đời / checklist / lịch sử phải giữ qua việc vẽ lại.
// Viết và chạy xanh trên code sau T2-F1. Chỉ tìm theo chữ / Key, không theo kiểu widget sẽ xoá.
import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/catalog/data/product_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/catalog_router_harness.dart';
import '../support/fake_catalog_repositories.dart';
import '../support/fake_catalog_scenario.dart';

const _dangerToggle = Key('btn_product_lifecycle_danger_toggle');
const _banner = Key('btn_readiness_checklist_banner');
const _stockWarning = 'Sản phẩm vẫn còn tồn kho hiện hành.';

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

FakeProductRepository _repo() => getIt<ProductRepository>() as FakeProductRepository;

int _calls(String name) => _repo().calls.where((c) => c == name).length;

Future<void> _openPcc(
  WidgetTester tester,
  String productId, {
  String scenario = FakeCatalogScenario.guidedCreateOk,
}) async {
  await pumpCatalogApp(tester, scenario: scenario, location: '/products/items/$productId');
  await _settle(tester);
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settle(tester);
}

Future<void> _openDanger(WidgetTester tester) => _tapVisible(tester, find.byKey(_dangerToggle));

Finder _button(String label) => find.widgetWithText(VButton, label);

void main() {
  setUp(setUpCatalogRouterTest);
  tearDown(tearDownCatalogRouterTest);

  testWidgets('t0_return_from_subscreen_reloads', (tester) async {
    await _openPcc(tester, 'product-1');
    final before = _calls('getControlCenter');

    await _tapVisible(tester, find.text('Hồ sơ sản phẩm'));
    expect(catalogCurrentPath, '/products/items/product-1/profile-maintenance');
    appRouter.pop();
    await _settle(tester);

    expect(catalogCurrentPath, '/products/items/product-1');
    expect(_calls('getControlCenter'), before + 1);
  });

  testWidgets('t0_deactivate_confirm_calls_rpc_once', (tester) async {
    await _openPcc(tester, 'product-1');
    await _openDanger(tester);

    await _tapVisible(tester, find.text('Ngừng kinh doanh'));
    await _tapVisible(tester, _button('Ngừng kinh doanh'));

    expect(_calls('deactivate'), 1);
    expect(find.text('Đã cập nhật trạng thái kinh doanh của sản phẩm.'), findsOneWidget);
  });

  testWidgets('t0_warning_reopens_sheet_with_ack', (tester) async {
    await _openPcc(tester, 'product-1', scenario: FakeCatalogScenario.scnContractE07U02Fr01_02);
    await _openDanger(tester);

    await _tapVisible(tester, find.text('Ngừng kinh doanh'));
    await _tapVisible(tester, _button('Ngừng kinh doanh'));

    expect(find.text('Cần xác nhận'), findsOneWidget);
    expect(find.text(_stockWarning), findsOneWidget);

    await _tapVisible(tester, _button('Ngừng kinh doanh'));

    // Lần 2 gửi kèm xác nhận cảnh báo nên backend giả chấp nhận.
    expect(_calls('deactivate'), 2);
    expect(find.text('Đã cập nhật trạng thái kinh doanh của sản phẩm.'), findsOneWidget);
  });

  testWidgets('t0_double_tap_opens_one_sheet', (tester) async {
    await _openPcc(tester, 'product-1');
    await _openDanger(tester);

    final item = find.text('Ngừng kinh doanh');
    await tester.ensureVisible(item);
    await tester.pump();
    await tester.tap(item);
    await tester.tap(item, warnIfMissed: false);
    await _settle(tester);

    expect(find.text('Ngừng kinh doanh sản phẩm này?'), findsOneWidget);
  });

  testWidgets('t0_delete_warning_then_delete', (tester) async {
    await _openPcc(tester, 'product-1', scenario: FakeCatalogScenario.scnContractE07U03Fr01_03);
    await _openDanger(tester);

    await _tapVisible(tester, find.text('Xoá sản phẩm'));
    expect(find.text('Lưu ý'), findsOneWidget);
    expect(_calls('checkDeletionEligibility'), 1);

    await _tapVisible(tester, _button('Xoá sản phẩm'));

    expect(_calls('delete'), 1);
    expect(find.text('Sản phẩm đã được xóa thành công.'), findsOneWidget);
    expect(catalogCurrentPath, '/products/items');
  });

  testWidgets('t0_checklist_cta_opens_units', (tester) async {
    await _openPcc(tester, 'product-6');

    await _tapVisible(tester, find.byKey(_banner));
    expect(catalogCurrentPath, '/products/items/product-6/checklist');

    await _tapVisible(tester, find.text('Thiết lập đơn vị'));
    expect(catalogCurrentPath, '/products/items/product-6/measurement-units');
  });

  testWidgets('t0_history_opens_with_name', (tester) async {
    await _openPcc(tester, 'product-1');

    await _tapVisible(tester, find.text('Lịch sử thay đổi'));

    expect(catalogCurrentPath, '/products/items/product-1/change-history');
    // `hitTestable`: PCC phía sau (route không che kín) không tính.
    expect(find.text('Lịch sử thay đổi').hitTestable(), findsOneWidget);
    expect(find.text('Amoxicillin 500mg').hitTestable(), findsWidgets);
  });
}
