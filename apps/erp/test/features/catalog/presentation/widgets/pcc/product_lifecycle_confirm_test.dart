import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/logic/product_soft_delete_cubit.dart';
import 'package:erp/features/catalog/presentation/widgets/pcc/product_lifecycle_confirm.dart';
import 'package:erp/features/catalog/presentation/widgets/product_delete_confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/catalog_router_harness.dart';
import '../../../support/fake_catalog_backend.dart';
import '../../../support/fake_catalog_repositories.dart';
import '../../../support/fake_catalog_scenario.dart';
import '../../../support/pcc_fixtures.dart';

const _stockWarning = ProductBusinessStatusWarningDto(
  code: 'hasStock',
  message: 'Sản phẩm vẫn còn tồn kho hiện hành.',
);

Future<void> _pumpHost(
  WidgetTester tester,
  Size size,
  void Function(BuildContext context) open,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: VTheme.lightTheme,
      home: Scaffold(
        body: Builder(
          builder: (context) =>
              TextButton(onPressed: () => open(context), child: const Text('mở')),
        ),
      ),
    ),
  );
  await tester.tap(find.text('mở'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<List<String>> _pumpConfirm(
  WidgetTester tester,
  Size size, {
  ProductLifecycleKind kind = ProductLifecycleKind.deactivate,
  List<ProductBusinessStatusWarningDto>? warnings,
}) async {
  final log = <String>[];
  await _pumpHost(
    tester,
    size,
    (context) => showProductLifecycleConfirm(
      context,
      kind: kind,
      product: ProductLifecycleProduct.fromControlCenter(pccDto()),
      warnings: warnings,
      onConfirm: () => log.add('confirm'),
    ),
  );
  return log;
}

/// Repo xoá điều khiển được bằng tay.
class _Repo extends FakeProductRepository {
  _Repo() : super(backend: FakeCatalogBackend(scenario: FakeCatalogScenario.guidedCreateOk));

  final check = Completer<ProductDeletionEligibilityDto>();
  final deleting = Completer<void>();
  int? sentVersion;

  @override
  Future<ProductDeletionEligibilityDto> checkDeletionEligibility(String productId) => check.future;

  @override
  Future<void> delete({
    required String productId,
    int? expectedVersion,
    String? reason,
    bool confirmAcknowledgeWarnings = false,
  }) {
    sentVersion = expectedVersion;
    return deleting.future;
  }
}

Future<_Repo> _pumpDelete(WidgetTester tester, {Size size = const Size(1280, 800)}) async {
  final repo = _Repo();
  await _pumpHost(
    tester,
    size,
    (context) => ProductDeleteConfirmDialog.show(
      context,
      cubit: ProductSoftDeleteCubit(productRepository: repo),
      productId: 'p1',
      product: ProductLifecycleProduct.fromControlCenter(pccDto()),
      expectedVersion: 7,
    ),
  );
  return repo;
}

ProductDeletionEligibilityDto _eligibility({
  bool canDelete = true,
  List<String> issues = const [],
}) => ProductDeletionEligibilityDto.fromRow({
  'product_id': 'p1',
  'can_delete': canDelete,
  'issues': [
    for (final message in issues) {'code': 'x', 'message': message},
  ],
});

void main() {
  testWidgets('narrow sheet: product card and stacked buttons', (tester) async {
    final log = await _pumpConfirm(tester, const Size(390, 844));

    expect(find.text('Ngừng kinh doanh sản phẩm này?'), findsOneWidget);
    expect(find.text('Amoxicillin 500mg'), findsOneWidget);
    expect(find.text('AMX500 · Tồn 24 hộp'), findsOneWidget);
    expect(
      tester.getCenter(find.text('Ngừng kinh doanh')).dy,
      lessThan(tester.getCenter(find.text('Huỷ')).dy),
    );

    await tester.tap(find.text('Ngừng kinh doanh'));
    await tester.pumpAndSettle();
    expect(log, ['confirm']);
    expect(find.text('Ngừng kinh doanh sản phẩm này?'), findsNothing);
  });

  testWidgets('lifecycle_dialog_at_900', (tester) async {
    await _pumpConfirm(tester, const Size(900, 800));

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Ngừng kinh doanh sản phẩm này?'), findsOneWidget);
    expect(find.textContaining('không xuất hiện khi tạo đơn mới'), findsOneWidget);
    expect(find.text('Amoxicillin 500mg'), findsOneWidget);
    expect(find.text('AMX500'), findsOneWidget);
    final cancel = tester.getCenter(find.text('Huỷ'));
    final primary = tester.getCenter(find.text('Ngừng kinh doanh'));
    expect(primary.dy, cancel.dy);
    expect(primary.dx, greaterThan(cancel.dx));
  });

  testWidgets('warning box', (tester) async {
    await _pumpConfirm(tester, const Size(390, 844), warnings: const [_stockWarning]);

    expect(find.text('Cần xác nhận'), findsOneWidget);
    expect(find.text('• '), findsOneWidget);
    expect(find.text('Sản phẩm vẫn còn tồn kho hiện hành.'), findsOneWidget);
  });

  testWidgets('reactivate copy', (tester) async {
    await _pumpConfirm(tester, const Size(1280, 800), kind: ProductLifecycleKind.reactivate);

    expect(find.text('Kinh doanh lại sản phẩm này?'), findsOneWidget);
    expect(find.text('Sản phẩm sẽ xuất hiện lại khi tạo đơn và nhập hàng.'), findsOneWidget);
    expect(find.text('Kinh doanh lại'), findsOneWidget);
  });

  testWidgets('delete states web', (tester) async {
    final repo = await _pumpDelete(tester);
    expect(find.text('Đang kiểm tra điều kiện...'), findsOneWidget);
    expect(find.text('Huỷ'), findsOneWidget);
    expect(find.text('Xoá sản phẩm'), findsNothing);

    repo.check.complete(_eligibility(issues: ['Có giao dịch lịch sử.']));
    await tester.pump();
    expect(find.text('Lưu ý'), findsOneWidget);
    expect(find.textContaining('không xuất hiện trong danh sách'), findsOneWidget);

    await tester.tap(find.text('Xoá sản phẩm'));
    await tester.pump();
    expect(find.text('Đang xóa...'), findsOneWidget);
    expect(find.text('Huỷ'), findsNothing);
    await tester.tapAt(const Offset(10, 10)); // nền mờ
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Đang xóa...'), findsOneWidget);
  });

  testWidgets('delete blocked web', (tester) async {
    final repo = await _pumpDelete(tester);
    repo.check.complete(
      _eligibility(canDelete: false, issues: ['Sản phẩm đang có trong đơn hàng chưa hoàn tất.']),
    );
    await tester.pump();

    expect(find.text('Sản phẩm "Amoxicillin 500mg" không thể xóa vì:'), findsOneWidget);
    expect(find.text('Sản phẩm đang có trong đơn hàng chưa hoàn tất.'), findsOneWidget);
    expect(find.text('Đóng'), findsOneWidget);
    expect(find.text('Huỷ'), findsNothing);
    expect(find.text('Xoá sản phẩm'), findsNothing);
  });

  testWidgets('delete sends expected version', (tester) async {
    final repo = await _pumpDelete(tester, size: const Size(390, 844));
    repo.check.complete(_eligibility());
    await tester.pump();
    await tester.tap(find.text('Xoá sản phẩm'));
    await tester.pump();

    expect(repo.sentVersion, 7);
  });

  group('trên app', () {
    setUp(setUpCatalogRouterTest);
    tearDown(tearDownCatalogRouterTest);

    testWidgets('delete success web goes to list with toast', (tester) async {
      Future<void> settle() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
      }

      final repo = FakeProductRepository(
        backend: FakeCatalogBackend(scenario: FakeCatalogScenario.guidedCreateOk),
      );
      await pumpCatalogApp(
        tester,
        size: const Size(1280, 800),
        location: '/products/items/product-6',
        backend: repo.backend,
        productRepository: repo,
      );
      await settle();
      final searches = catalogSearchCalls(repo);

      await tester.ensureVisible(find.byKey(const Key('btn_product_lifecycle_danger_toggle')));
      await tester.tap(find.byKey(const Key('btn_product_lifecycle_danger_toggle')));
      await settle();
      await tester.ensureVisible(find.text('Xoá sản phẩm'));
      await tester.tap(find.text('Xoá sản phẩm'));
      await settle();
      await tester.tap(find.text('Xoá sản phẩm').last);
      await settle();

      expect(appRouter.routerDelegate.currentConfiguration.last.matchedLocation, '/products/items');
      expect(find.text('Sản phẩm đã được xóa thành công.'), findsOneWidget);
      expect(catalogSearchCalls(repo), greaterThan(searches));
    });

    testWidgets('pane toast stays inside the pane on web', (tester) async {
      Future<void> settle() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
      }

      await pumpCatalogApp(
        tester,
        size: const Size(1280, 800),
        location: '/products/items/product-1',
      );
      await settle();

      await tester.ensureVisible(find.byKey(const Key('btn_product_lifecycle_danger_toggle')));
      await tester.tap(find.byKey(const Key('btn_product_lifecycle_danger_toggle')));
      await settle();
      await tester.ensureVisible(find.text('Ngừng kinh doanh'));
      await tester.tap(find.text('Ngừng kinh doanh'));
      await settle();
      await tester.tap(find.text('Ngừng kinh doanh').last);
      await settle();

      final toast = find.text('Đã cập nhật trạng thái kinh doanh của sản phẩm.');
      expect(toast, findsOneWidget);
      expect(tester.getTopLeft(toast).dx, greaterThan(1280 - 560));
    });

    testWidgets('dialog scrim at 900 keeps the pane open', (tester) async {
      Future<void> settle() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
      }

      await pumpCatalogApp(tester, size: const Size(900, 800), location: '/products/items/product-1');
      await settle();

      await tester.ensureVisible(find.byKey(const Key('btn_product_lifecycle_danger_toggle')));
      await tester.tap(find.byKey(const Key('btn_product_lifecycle_danger_toggle')));
      await settle();
      await tester.ensureVisible(find.text('Ngừng kinh doanh'));
      await tester.tap(find.text('Ngừng kinh doanh'));
      await settle();
      expect(find.byType(ProductLifecycleDialog), findsOneWidget);

      await tester.tapAt(const Offset(20, 300));
      await settle();

      expect(find.byType(ProductLifecycleDialog), findsNothing);
      expect(
        appRouter.routerDelegate.currentConfiguration.last.matchedLocation,
        '/products/items/product-1',
      );
    });
  });
}
