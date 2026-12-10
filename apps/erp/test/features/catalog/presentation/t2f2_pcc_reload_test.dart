// T2-F2 Task 3 — PCC tải lại khi quay về màn của nó (một cơ chế), giữ nội dung khi tải lại.
import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/catalog/data/models.dart' hide ProductChangeHistoryPage;
import 'package:erp/features/catalog/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/catalog_router_harness.dart';
import '../support/fake_catalog_backend.dart';
import '../support/fake_catalog_repositories.dart';
import '../support/fake_catalog_scenario.dart';

const _wide = Size(1280, 800);
const _narrow = Size(390, 844);
const _banner = Key('btn_readiness_checklist_banner');
const _model = ProductListItemModel(
  id: 'product-1',
  name: 'Amoxicillin 500mg',
  businessStatus: ProductBusinessStatus.active,
  readinessStatus: ProductReadinessStatus.ready,
);

class _GatedRepository extends FakeProductRepository {
  _GatedRepository() : super(backend: FakeCatalogBackend(scenario: FakeCatalogScenario.guidedCreateOk));

  Completer<void>? gate;
  bool fail = false;
  int loads = 0;

  @override
  Future<ProductControlCenterDto> getControlCenter(String productId) async {
    loads++;
    await gate?.future;
    if (fail) throw const AppException(AppErrorCode.unknown);
    return super.getControlCenter(productId);
  }
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<_GatedRepository> _open(
  WidgetTester tester,
  Size size, {
  String location = '/products/items/product-1',
}) async {
  final repo = _GatedRepository();
  await pumpCatalogApp(
    tester,
    size: size,
    location: location,
    backend: repo.backend,
    productRepository: repo,
  );
  await _settle(tester);
  return repo;
}

Future<void> _go(WidgetTester tester, String location) async {
  appRouter.go(location);
  await _settle(tester);
}

Future<void> _push(WidgetTester tester, String location, Object extra) async {
  appRouter.push(location, extra: extra);
  await _settle(tester);
}

void main() {
  setUp(setUpCatalogRouterTest);
  tearDown(tearDownCatalogRouterTest);

  testWidgets('return_from_subscreen_reloads_once', (tester) async {
    final repo = await _open(tester, _wide);
    final searches = repo.calls.where((c) => c == 'search').length;

    await _push(tester, '/products/items/product-1/profile-maintenance', _model);
    final loads = repo.loads;
    // Back trình duyệt = đổi URL, không hoàn tất future của push.
    await _go(tester, '/products/items/product-1');

    expect(repo.loads, loads + 1);
    expect(repo.calls.where((c) => c == 'search').length, searches + 1); // onMutated
  });

  testWidgets('return_from_history_no_reload', (tester) async {
    final repo = await _open(tester, _wide);
    final loads = repo.loads;

    await _push(tester, '/products/items/product-1/change-history', _model);
    await _go(tester, '/products/items/product-1');

    expect(repo.loads, loads);
  });

  for (final size in [_narrow, _wide]) {
    testWidgets('return_to_view_reloads_once ${size.width.toInt()}', (tester) async {
      final repo = await _open(tester, size, location: '/products/items');
      appRouter.push('/products/items/product-4/view');
      await _settle(tester);
      var loads = repo.loads;

      await tester.ensureVisible(find.byKey(_banner));
      await tester.tap(find.byKey(_banner));
      await _settle(tester);
      expect(catalogCurrentPath, '/products/items/product-4/view/checklist');
      expect(repo.loads, loads + 1); // tải trước khi mở checklist
      loads = repo.loads;

      appRouter.pop();
      await _settle(tester);
      expect(repo.loads, loads + 1);
    });
  }

  testWidgets('deleted_product_by_url_shows_error', (tester) async {
    final repo = await _open(tester, _wide, location: '/products/items');
    await repo.delete(productId: 'product-1');

    await _go(tester, '/products/items/product-1');

    expect(find.text('Sản phẩm không tồn tại hoặc đã bị xoá.'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
    expect(find.text('Hồ sơ sản phẩm'), findsNothing);
    expect(find.text('Nâng cao'), findsNothing);
  });

  for (final size in [_narrow, _wide]) {
    testWidgets('reload_keeps_content ${size.width.toInt()}', (tester) async {
      final repo = await _open(tester, size);
      final scrollable = find
          .ancestor(of: find.text('Hồ sơ sản phẩm'), matching: find.byType(Scrollable))
          .first;
      await tester.drag(scrollable, const Offset(0, -200));
      await _settle(tester);
      final offset = tester.state<ScrollableState>(scrollable).position.pixels;

      await _push(tester, '/products/items/product-1/profile-maintenance', _model);
      repo.gate = Completer<void>();
      await _go(tester, '/products/items/product-1');

      expect(find.text('Sẵn sàng bán'), findsWidgets); // đầu PCC (web: cả dòng danh sách)
      expect(find.byType(VSkeleton), findsNothing);
      expect(find.text('Hồ sơ sản phẩm'), findsOneWidget);
      expect(tester.state<ScrollableState>(scrollable).position.pixels, offset);

      repo.gate!.complete();
      await _settle(tester);
      expect(tester.state<ScrollableState>(scrollable).position.pixels, offset);
    });
  }

  testWidgets('reload_failure_keeps_content', (tester) async {
    final repo = await _open(tester, _wide);

    await _push(tester, '/products/items/product-1/profile-maintenance', _model);
    repo.fail = true;
    await _go(tester, '/products/items/product-1');

    expect(find.text('Đã xảy ra lỗi. Vui lòng thử lại.'), findsOneWidget);
    expect(find.text('Hồ sơ sản phẩm'), findsOneWidget);
    expect(find.text('Sẵn sàng bán'), findsWidgets);
    expect(find.text('Thử lại'), findsNothing);
  });
}
