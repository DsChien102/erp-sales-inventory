// T2-F3 Task 2 — Hồ sơ / Ảnh / Ghi chú / Nhóm bổ sung: route con ở navigator gốc,
// web = hộp thoại giữ route, iPhone = toàn màn.
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/catalog/data/product_repository.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/presentation/mappers/catalog_ui_mapper.dart';
import 'package:erp/features/catalog/presentation/pages/product_catalog_tab_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_readiness_checklist_page.dart';
import 'package:erp/features/catalog/presentation/widgets/pcc/product_route_dialog.dart';
import 'package:erp/features/catalog/logic/product_images_maintenance_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/catalog_router_harness.dart';
import '../../support/fake_catalog_repositories.dart';
import '../../support/fake_catalog_scenario.dart';

const _wide = Size(1280, 800);
const _narrow = Size(390, 844);

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

FakeProductRepository _repo() => getIt<ProductRepository>() as FakeProductRepository;

Future<void> _open(
  WidgetTester tester,
  String location, {
  Size size = _wide,
  String scenario = FakeCatalogScenario.e2eCfValuesSaveOk,
}) async {
  await pumpCatalogApp(tester, scenario: scenario, location: location, size: size);
  await _settle(tester);
}

Future<void> _tapRow(WidgetTester tester, String label) async {
  final finder = find.text(label).first;
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settle(tester);
}

void main() {
  setUp(setUpCatalogRouterTest);
  tearDown(tearDownCatalogRouterTest);

  const rows = {
    'Hồ sơ sản phẩm': 'profile-maintenance',
    'Ảnh sản phẩm': 'images-maintenance',
    'Ghi chú': 'note',
    'Thông tin thuốc': 'custom-fields/edit',
  };

  for (final entry in rows.entries) {
    testWidgets('${entry.value}_dialog_over_area_at_1280', (tester) async {
      await _open(tester, '/products/items/product-1');
      await _tapRow(tester, entry.key);

      expect(catalogCurrentPath, '/products/items/product-1/${entry.value}');
      expect(find.byType(ProductRouteDialog), findsOneWidget);
      // Bảng + ngăn PCC vẫn nằm sau hộp thoại.
      expect(find.byType(ProductCatalogTabPage, skipOffstage: false), findsOneWidget);
    });

    testWidgets('${entry.value}_full_page_at_390', (tester) async {
      await _open(tester, '/products/items/product-1', size: _narrow);
      await _tapRow(tester, entry.key);

      expect(catalogCurrentPath, '/products/items/product-1/${entry.value}');
      expect(find.byType(ProductRouteDialog), findsNothing);
    });
  }

  testWidgets('form_dialog_footer_layout', (tester) async {
    await _open(tester, '/products/items/product-1');
    await _tapRow(tester, 'Hồ sơ sản phẩm');

    final cancel = tester.getRect(find.text('Huỷ'));
    final save = tester.getRect(find.text('Lưu thay đổi'));
    final dialog = tester.getRect(find.byType(ProductRouteDialog));
    expect((cancel.center.dy - save.center.dy).abs(), lessThan(1));
    expect(cancel.right, lessThan(save.left));
    final saveButton = tester.getRect(find.byKey(const Key('btn_profile_maintenance_save')));
    expect(dialog.right - saveButton.right, closeTo(24, 1));
    expect(saveButton.height, closeTo(40, 1));
  });

  testWidgets('back_closes_dialog_reloads_pcc_once', (tester) async {
    await _open(tester, '/products/items/product-1');
    await _tapRow(tester, 'Hồ sơ sản phẩm');
    final before = _repo().calls.where((c) => c == 'getControlCenter').length;

    appRouter.go('/products/items/product-1');
    await _settle(tester);

    expect(find.byType(ProductRouteDialog), findsNothing);
    expect(_repo().calls.where((c) => c == 'getControlCenter').length, before + 1);
  });

  testWidgets('no_extra_redirects', (tester) async {
    await _open(tester, '/products/items/product-1');
    appRouter.go('/products/items/product-1/note');
    await _settle(tester);
    expect(catalogCurrentPath, '/products/items/product-1');
  });

  testWidgets('view_pushes_view_paths', (tester) async {
    await _open(tester, '/products/items/product-1/view', size: _narrow);
    await _tapRow(tester, 'Ghi chú');
    expect(catalogCurrentPath, '/products/items/product-1/view/note');
  });

  testWidgets('profile_then_note_no_stale', (tester) async {
    await _open(tester, '/products/items/product-1', size: _narrow);
    await _tapRow(tester, 'Hồ sơ sản phẩm');
    await tester.enterText(find.byKey(const Key('input_profile_name')), 'Tên mới ABC');
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_profile_maintenance_save')));
    await _settle(tester);
    expect(catalogCurrentPath, '/products/items/product-1');

    await _tapRow(tester, 'Ghi chú');
    await tester.enterText(find.byKey(const Key('input_product_note')), 'Ghi chú sau hồ sơ');
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_note_save')));
    await _settle(tester);

    expect(find.text('Đã lưu ghi chú sản phẩm'), findsOneWidget);
    expect(find.textContaining('đã được cập nhật ở nơi khác'), findsNothing);
  });

  // Review R1: snapshot PCC không được giữ giá trị cũ khi trường đã xoá trắng.
  Finder tradeNameField() => find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.hintText == 'Tên hiển thị cho khách',
      );

  Future<void> saveNote(WidgetTester tester, String text) async {
    await _tapRow(tester, 'Ghi chú');
    await tester.enterText(find.byKey(const Key('input_product_note')), text);
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_note_save')));
    await _settle(tester);
    expect(catalogCurrentPath, '/products/items/product-1');
  }

  Future<void> saveProfile(WidgetTester tester, Finder field, String text) async {
    await _tapRow(tester, 'Hồ sơ sản phẩm');
    await tester.enterText(field, text);
    await tester.pump();
    await tester.tap(find.byKey(const Key('btn_profile_maintenance_save')));
    await _settle(tester);
    expect(catalogCurrentPath, '/products/items/product-1');
  }

  testWidgets('note_cleared_then_profile_save_keeps_empty', (tester) async {
    await _open(tester, '/products/items/product-1', size: _narrow);
    await saveNote(tester, 'Ghi chú A');
    await saveNote(tester, '');
    await saveProfile(tester, find.byKey(const Key('input_profile_name')), 'Tên sau khi xoá ghi chú');

    final cc = await _repo().backend.handleGetControlCenter('product-1');
    expect(cc.profile.name, 'Tên sau khi xoá ghi chú');
    expect(cc.profile.note, isNull);
  });

  testWidgets('trade_name_cleared_then_note_save', (tester) async {
    await _open(tester, '/products/items/product-1', size: _narrow);
    await saveProfile(tester, tradeNameField(), 'TM cũ');
    await saveProfile(tester, tradeNameField(), '');
    await saveNote(tester, 'Ghi chú sau khi xoá tên thương mại');

    final cc = await _repo().backend.handleGetControlCenter('product-1');
    expect(cc.profile.note, 'Ghi chú sau khi xoá tên thương mại');
    expect(cc.profile.tradeName, isNull);
  });

  testWidgets('close_button_closes_dialog', (tester) async {
    await _open(tester, '/products/items/product-1');
    await _tapRow(tester, 'Ghi chú');
    await tester.tap(
      find.descendant(of: find.byType(ProductRouteDialog), matching: find.byTooltip('Đóng')),
    );
    await _settle(tester);
    expect(find.byType(ProductRouteDialog), findsNothing);
  });

  Future<void> pushChecklist(WidgetTester tester, String path, String productId) async {
    final backend = _repo().backend;
    final cc = await backend.handleGetControlCenter(productId);
    final product = CatalogUiMapper.listItemFromControlCenter(cc);
    appRouter.push(
      path,
      extra: ProductReadinessChecklistRouteArgs(
        readinessView: ProductReadinessViewDto(
          productId: productId,
          productName: product.name,
          readinessSummary: const ReadinessSummaryDto(
            status: ReadinessStatus.incomplete,
            blockers: [ReadinessBlockerDto(code: 'missing_image', message: 'Thiếu ảnh')],
          ),
        ),
        product: product,
      ),
    );
    await _settle(tester);
  }

  testWidgets('checklist_from_view_pushes_view_images', (tester) async {
    await _open(tester, '/products/items/product-3/view', size: _narrow);
    await pushChecklist(tester, '/products/items/product-3/view/checklist', 'product-3');

    await tester.tap(find.text('Quản lý ảnh'));
    await _settle(tester);

    expect(catalogCurrentPath, '/products/items/product-3/view/images-maintenance');
  });

  testWidgets('checklist_images_sends_version', (tester) async {
    await _open(tester, '/products/items/product-3', size: _narrow);
    await pushChecklist(tester, '/products/items/product-3/checklist', 'product-3');

    await tester.tap(find.text('Quản lý ảnh'));
    await _settle(tester);
    expect(catalogCurrentPath, '/products/items/product-3/images-maintenance');

    final cubit = tester
        .element(find.byKey(const Key('wgt_e07_u01_fr02_01')))
        .read<ProductImagesMaintenanceCubit>();
    expect(cubit.expectedVersion, isNotNull);

    // Máy khác sửa sản phẩm trước: nếu trang gửi `version` thì lưu bị chặn.
    final cc = await _repo().backend.handleGetControlCenter('product-3');
    await _repo().backend.handleUpdateProfile(
      productId: 'product-3',
      productName: '${cc.profile.name} (máy khác)',
    );

    cubit.addImage(storageKey: 'key-1', slotId: 'slot-1');
    await _settle(tester);
    await tester.tap(find.byKey(const Key('btn_images_maintenance_save')));
    await _settle(tester);

    expect(
      find.text('Sản phẩm đã được cập nhật ở nơi khác. Vui lòng tải lại.'),
      findsOneWidget,
    );
    expect(catalogCurrentPath, '/products/items/product-3/images-maintenance');
  });
}
