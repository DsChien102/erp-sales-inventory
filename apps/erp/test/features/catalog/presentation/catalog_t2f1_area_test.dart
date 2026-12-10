// T2-F1 Task 4 — khu Sản phẩm trên web: bảng đủ ngang / bảng thu hẹp + ngăn 560.
import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/catalog/logic/product_list_cubit.dart';
import 'package:erp/features/catalog/logic/product_list_filter.dart';
import 'package:erp/features/catalog/presentation/pages/product_catalog_tab_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_control_center_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_guided_create_page.dart';
import 'package:erp/features/catalog/presentation/pages/product_note_edit_page.dart';
import 'package:erp/features/catalog/presentation/widgets/image_picker/product_image_add_sheet.dart';
import 'package:erp/features/catalog/presentation/widgets/list/product_list_narrow.dart';
import 'package:erp/features/dashboard/presentation/store_shell.dart';
import 'package:erp/features/catalog/presentation/widgets/pcc/product_lifecycle_confirm.dart';
import 'package:erp/features/catalog/presentation/widgets/pcc/product_route_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../catalog_e2e_harness.dart';
import '../support/catalog_router_harness.dart';
import '../support/fake_catalog_backend.dart';
import '../support/fake_catalog_repositories.dart';
import '../support/paged_product_repository.dart';

const _wide = Size(1280, 800);
const _pccKey = Key('wgt_e01_u02_fr01_01');
const _search = Key('input_product_search');
const _scrim = Key('product_area_scrim');

Finder _row(String id) => find.byKey(ValueKey('product_row_$id'));

/// Dòng đang chọn tô `surfaceBrand`.
bool _selected(WidgetTester tester, String productId) {
  final material = tester.widget<Material>(
    find.descendant(of: _row(productId), matching: find.byType(Material)).first,
  );
  return material.color == tester.element(_row(productId)).vColors.surfaceBrand;
}

ProductListCubit _cubit(WidgetTester tester) =>
    tester.element(find.byType(ProductCatalogTabPage)).read<ProductListCubit>();

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _resize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  await _settle(tester);
}

/// 30 dòng; `product-1`, `product-2` có trong backend giả nên PCC tải được.
PagedProductRepository _paged() => PagedProductRepository([
  for (var i = 1; i <= 30; i++)
    listItem(
      i,
      id: 'product-$i',
      name: i == 6 ? 'Amox ngừng bán' : 'Amox $i',
      status: i == 6 ? ProductBusinessStatus.inactive : ProductBusinessStatus.active,
      readiness: i.isEven ? ReadinessStatus.incomplete : ReadinessStatus.readyToSell,
    ),
]);

Future<void> _openDangerSection(WidgetTester tester) async {
  final dangerSection = find.byKey(const Key('btn_product_lifecycle_danger_toggle'));
  await tester.scrollUntilVisible(
    dangerSection,
    300,
    scrollable: find.descendant(
      of: find.byType(ProductControlCenterPage),
      matching: find.byType(Scrollable),
    ).first,
  );
  await tester.tap(dangerSection);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

class _PccCompleterRepository extends FakeProductRepository {
  _PccCompleterRepository({required super.backend});

  final Completer<ProductControlCenterDto> product2Completer = Completer<ProductControlCenterDto>();

  @override
  Future<ProductControlCenterDto> getControlCenter(String productId) {
    if (productId == 'product-2') {
      return product2Completer.future;
    }
    return super.getControlCenter(productId);
  }
}

void main() {
  setUp(setUpCatalogRouterTest);
  tearDown(tearDownCatalogRouterTest);

  group('T2-F1 — khu Sản phẩm web', () {
    testWidgets('area_list_only_without_pane', (tester) async {
      await pumpCatalogApp(tester, size: _wide);

      expect(find.byType(ProductCatalogTabPage), findsOneWidget);
      expect(find.text('Chọn một sản phẩm để xem chi tiết.'), findsNothing);
      expect(find.byType(ProductControlCenterPage), findsNothing);
      // 1280 − thanh bên 84: bảng chiếm hết bề ngang khu.
      expect(tester.getSize(find.byType(ProductCatalogTabPage)).width, 1196);
      expect(tester.takeException(), isNull);
    });

    testWidgets('area_create_button_shows_create_page', (tester) async {
      await pumpCatalogApp(tester, size: _wide);

      await tester.tap(find.byKey(const Key('btn_create_product')));
      await _settle(tester);

      // Trang tạo là route gốc: hiện toàn màn, không nằm trong ngăn đang ẩn.
      expect(find.byType(ProductGuidedCreatePage).hitTestable(), findsOneWidget);
      expect(tester.getSize(find.byType(ProductGuidedCreatePage)).width, _wide.width);
      expect(tester.takeException(), isNull);
    });

    testWidgets('area_select_row_opens_pane_and_url', (tester) async {
      await pumpCatalogApp(tester, size: _wide);

      await tester.tap(find.text('Amoxicillin 500mg').first);
      await _settle(tester);

      expect(catalogCurrentPath, '/products/items/product-1');
      expect(find.byKey(_pccKey), findsOneWidget);
      expect(tester.getSize(find.byType(ProductControlCenterPage)).width, 560);
      expect(tester.getTopRight(find.byType(ProductControlCenterPage)).dx, 1280);
      expect(tester.getSize(find.byType(ProductCatalogTabPage)).width, 1196 - 561);
      expect(find.byKey(_scrim), findsNothing);
      expect(_selected(tester, 'product-1'), isTrue);
      expect(_selected(tester, 'product-2'), isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('area_single_list_instance', (tester) async {
      final repo = _paged()..failWhen = (_, offset) => offset > 0 ? Exception('x') : null;
      await pumpCatalogApp(
        tester,
        size: _wide,
        productRepository: repo,
        location: '/products/items/product-1',
      );
      expect(find.byType(ProductCatalogTabPage, skipOffstage: false), findsOneWidget);

      await tester.fling(_row('product-3'), const Offset(0, -3000), 3000);
      await _settle(tester);

      expect(find.textContaining('Không tải thêm được'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('area_filter_kept_when_opening_pane', (tester) async {
      await pumpCatalogApp(tester, size: _wide, productRepository: _paged());
      await tester.tap(find.byKey(const ValueKey('tab_product_incomplete')));
      await _settle(tester);

      await tester.tap(_row('product-2'));
      await _settle(tester);

      expect(find.byKey(_pccKey), findsOneWidget);
      expect(_cubit(tester).filter, ProductListFilter.incomplete);
      final tab = tester.widget<Semantics>(find.byKey(const ValueKey('tab_product_incomplete')));
      expect(tab.properties.selected, isTrue);
    });

    testWidgets('area_overlay_below_920', (tester) async {
      await pumpCatalogApp(
        tester,
        size: const Size(900, 800),
        location: '/products/items/product-1',
      );

      expect(find.byKey(_scrim), findsOneWidget);
      expect(tester.getSize(find.byType(ProductCatalogTabPage)).width, 900);
      expect(tester.getSize(find.byType(ProductControlCenterPage)).width, 560);

      await tester.tapAt(const Offset(100, 400));
      await _settle(tester);

      expect(catalogCurrentPath, '/products/items');
      expect(find.byKey(_scrim), findsNothing);
      expect(find.byType(ProductControlCenterPage), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('pane_has_close_button', (tester) async {
      await pumpCatalogApp(tester, size: _wide, location: '/products/items/product-1');
      Finder icon(VIcons icon) => find.descendant(
        of: find.byType(ProductControlCenterPage),
        matching: find.byWidgetPredicate(
          (w) => w is IconButton && w.icon is VIcon && (w.icon as VIcon).icon == icon,
        ),
      );
      expect(icon(VIcons.arrowBack), findsNothing);

      await tester.tap(find.byTooltip('Đóng'));
      await _settle(tester);
      expect(catalogCurrentPath, '/products/items');

      await _resize(tester, const Size(390, 844));
      appRouter.go('/products/items/product-1');
      await _settle(tester);
      expect(icon(VIcons.arrowBack), findsOneWidget);
      expect(icon(VIcons.close), findsNothing);
    });

    testWidgets('resize_wide_to_narrow_keeps_filter', (tester) async {
      await pumpCatalogApp(tester, size: _wide, productRepository: _paged());
      await tester.enterText(find.byKey(_search), 'amox');
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('tab_product_inactive')));
      await _settle(tester);
      await tester.tap(_row('product-6'));
      await _settle(tester);

      await _resize(tester, const Size(700, 800));
      await tester.tap(find.byWidgetPredicate(
        (w) => w is IconButton && w.icon is VIcon && (w.icon as VIcon).icon == VIcons.arrowBack,
      ));
      await _settle(tester);

      expect(catalogCurrentPath, '/products/items');
      expect(find.byType(ProductListNarrow), findsOneWidget);
      expect(_cubit(tester).filter, ProductListFilter.inactive);
      expect(tester.widget<TextField>(find.byKey(_search)).controller!.text, 'amox');
      expect(tester.takeException(), isNull);
    });

    testWidgets('resize_narrow_to_wide_after_push', (tester) async {
      await pumpCatalogApp(tester, size: const Size(700, 800), productRepository: _paged());
      await tester.tap(_row('product-1'));
      await _settle(tester);

      await _resize(tester, _wide);

      expect(find.byKey(_pccKey), findsOneWidget);
      expect(tester.getSize(find.byType(ProductControlCenterPage)).width, 560);
      expect(_selected(tester, 'product-1'), isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('area_list_state_kept', (tester) async {
      await pumpCatalogApp(tester, size: _wide, productRepository: _paged());
      await tester.enterText(find.byKey(_search), 'a');
      await _settle(tester);

      ScrollController controller() => tester
          .widget<ListView>(
            find.descendant(
              of: find.byType(ProductCatalogTabPage),
              matching: find.byType(ListView),
            ),
          )
          .controller!;
      controller().jumpTo(300);
      await _settle(tester);
      final state = tester.state(find.byType(ProductCatalogTabPage));

      appRouter.go('/products/items/product-1');
      await _settle(tester);
      await _resize(tester, const Size(900, 800));
      await tester.tapAt(const Offset(100, 400));
      await _settle(tester);

      expect(tester.state(find.byType(ProductCatalogTabPage)), same(state));
      expect(tester.widget<TextField>(find.byKey(_search)).controller!.text, 'a');
      expect(controller().offset, greaterThan(0));
      expect(tester.takeException(), isNull);
    });

    testWidgets('area_switch_a_to_b: đổi từ sản phẩm A sang B không giữ dữ liệu A khi B đang tải', (tester) async {
      final backend = FakeCatalogBackend(scenario: FakeCatalogScenario.searchWithReadiness);
      final repo = _PccCompleterRepository(backend: backend);

      await pumpCatalogApp(
        tester,
        productRepository: repo,
        size: _wide,
        location: '/products/items/product-1',
      );
      expect(find.text('Amoxicillin 500mg'), findsWidgets);

      await tester.tap(find.text('Paracetamol 500mg').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(catalogCurrentPath, '/products/items/product-2');
      expect(
        find.descendant(
          of: find.byType(ProductControlCenterPage),
          matching: find.text('Amoxicillin 500mg'),
        ),
        findsNothing,
      );

      repo.product2Completer.complete(backend.handleGetControlCenter('product-2'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Paracetamol 500mg'), findsWidgets);
      expect(_selected(tester, 'product-2'), isTrue);
      expect(_selected(tester, 'product-1'), isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('area_deactivate_refreshes_list: ngừng KD kích hoạt onMutated tải lại danh sách', (tester) async {
      final repo = FakeProductRepository(
        backend: FakeCatalogBackend(scenario: FakeCatalogScenario.pccReadyToSell),
      );
      await pumpCatalogApp(
        tester,
        productRepository: repo,
        size: _wide,
        location: '/products/items/product-1',
      );
      final beforeCalls = catalogSearchCalls(repo);

      await _openDangerSection(tester);
      final deactivateButton = find.descendant(
        of: find.byType(ProductControlCenterPage),
        matching: find.text('Ngừng kinh doanh'),
      );
      await tester.ensureVisible(deactivateButton);
      await tester.tap(deactivateButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Xác nhận ngừng kinh doanh trên sheet
      await tester.tap(find.text('Ngừng kinh doanh').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Đã cập nhật trạng thái kinh doanh của sản phẩm.'), findsOneWidget);
      expect(catalogSearchCalls(repo), greaterThan(beforeCalls));
      expect(tester.takeException(), isNull);
    });

    testWidgets('area_delete_clears_pane: xoá sản phẩm đưa ô phải về rỗng và URL về /products/items', (tester) async {
      final repo = FakeProductRepository(
        backend: FakeCatalogBackend(scenario: FakeCatalogScenario.pccReadyToSell),
      );
      await pumpCatalogApp(
        tester,
        productRepository: repo,
        size: _wide,
        location: '/products/items/product-1',
      );
      final beforeCalls = catalogSearchCalls(repo);

      await _openDangerSection(tester);
      final deleteButton = find.descendant(
        of: find.byType(ProductControlCenterPage),
        matching: find.text('Xoá sản phẩm'),
      );
      await tester.ensureVisible(deleteButton);
      await tester.tap(deleteButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Bấm nút Xoá sản phẩm trong hộp thoại xác nhận
      await tester.tap(find.text('Xoá sản phẩm').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(catalogCurrentPath, '/products/items');
      expect(find.byType(ProductControlCenterPage), findsNothing);
      expect(catalogSearchCalls(repo), greaterThan(beforeCalls));
      expect(tester.takeException(), isNull);
    });

    testWidgets('subscreen_dialog_and_back: web mở màn con thành hộp thoại (T2-F3), đóng về 2 cột', (tester) async {
      await pumpCatalogApp(tester, size: _wide, location: '/products/items/product-1');

      await tester.scrollUntilVisible(
        find.text('Ghi chú'),
        200,
        scrollable: find.descendant(
          of: find.byType(ProductControlCenterPage),
          matching: find.byType(Scrollable),
        ).first,
      );
      await tester.tap(find.text('Ghi chú'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Màn ghi chú là hộp thoại ở navigator gốc, đè lên khu (bảng + ngăn PCC vẫn ở sau).
      expect(find.byType(ProductNoteEditPage), findsOneWidget);
      expect(find.byType(ProductRouteDialog), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(StoreShell),
          matching: find.byType(ProductNoteEditPage),
        ),
        findsNothing,
      );
      expect(find.byType(ProductCatalogTabPage, skipOffstage: false), findsOneWidget);

      // Đóng hộp thoại
      await tester.tap(
        find.descendant(of: find.byType(ProductRouteDialog), matching: find.byTooltip('Đóng')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Về lại 2 cột
      expect(find.byType(ProductCatalogTabPage), findsOneWidget);
      expect(find.byKey(_pccKey), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('subscreen_no_extra_back_to_pane: mở màn con trực tiếp không extra trên split về PCC 2 cột', (tester) async {
      await pumpCatalogApp(tester, size: _wide, location: '/products/items/product-1');

      appRouter.go('/products/items/product-1/note');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(catalogCurrentPath, '/products/items/product-1');
      expect(find.byType(ProductCatalogTabPage), findsOneWidget);
      expect(find.byKey(_pccKey), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('sheets_are_dialogs_1280: mở sheet trên màn 1280 là VSheetDialog thay vì BottomSheet, đóng bằng Escape', (tester) async {
      await pumpCatalogApp(tester, size: _wide, location: '/products/items/product-1');

      // 2. Sheet ngừng kinh doanh
      await _openDangerSection(tester);
      final deactivateButton = find.descendant(
        of: find.byType(ProductControlCenterPage),
        matching: find.text('Ngừng kinh doanh'),
      );
      await tester.ensureVisible(deactivateButton);
      await tester.tap(deactivateButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(ProductLifecycleDialog), findsOneWidget); // T2-F2: hộp thoại riêng
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Ngừng kinh doanh sản phẩm này?'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(ProductLifecycleDialog), findsNothing);

      // 3. Sheet chọn nguồn ảnh (ProductImageAddSheet)
      ProductImageAddSheet.show(tester.element(find.byType(ProductCatalogTabPage)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(VSheetDialog), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Thêm ảnh sản phẩm'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(VSheetDialog), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('area_deep_link_selects_row: mở thẳng URL hiện 2 cột và chọn dòng', (tester) async {
      await pumpCatalogApp(tester, size: _wide, location: '/products/items/product-1');

      expect(find.byType(ProductCatalogTabPage), findsOneWidget);
      expect(find.byKey(_pccKey), findsOneWidget);
      expect(_selected(tester, 'product-1'), isTrue);
      expect(tester.takeException(), isNull);
    });
  });
}
