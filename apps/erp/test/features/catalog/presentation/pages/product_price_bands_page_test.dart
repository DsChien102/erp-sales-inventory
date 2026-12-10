import 'dart:async';

import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/data/product_price_repository.dart';
import 'package:erp/features/catalog/presentation/pages/product_price_bands_page.dart';
import 'package:erp/features/catalog/presentation/routing/product_subroute_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../support/catalog_test_registry.dart';
import '../../support/fake_catalog_backend.dart';
import '../../support/fake_catalog_repositories.dart';
import '../../support/fake_catalog_scenario.dart';

/// Repository giá trả danh sách khung do test dựng (khung chờ, đơn vị tắt, lỗi, đang tải).
class _BandsRepo extends FakeProductPriceRepository {
  _BandsRepo(this.next) : super(backend: FakeCatalogBackend());

  Future<ProductUnitPriceBandsDto> Function() next;
  int listCalls = 0;

  @override
  Future<ProductUnitPriceBandsDto> listUnitPriceBands(String productId) {
    listCalls++;
    return next();
  }
}

const _hop = ProductUnitPriceBandRowDto(
  productUnitId: 'u-hop',
  unitName: 'hộp',
  isBaseUnit: true,
  isActive: true,
  isMissing: false,
  sourceType: PriceBandSourceType.manual,
  listAfterVat: 125000,
  floorAfterVat: 110000,
);
const _thung = ProductUnitPriceBandRowDto(
  productUnitId: 'u-thung',
  unitName: 'thùng',
  isBaseUnit: false,
  isActive: true,
  isMissing: true,
);
const _ket = ProductUnitPriceBandRowDto(
  productUnitId: 'u-ket',
  unitName: 'két',
  isBaseUnit: false,
  isActive: false,
  isMissing: true,
);

ProductUnitPriceBandsDto _data(
  List<ProductUnitPriceBandRowDto> rows, {
  double? basePrice = 80000,
}) => ProductUnitPriceBandsDto(
  productId: 'product-1',
  baseUnitName: 'hộp',
  rows: rows,
  basePrice: basePrice,
);

void main() {
  final getIt = GetIt.instance;

  setUp(() async => getIt.reset());
  tearDown(() => getIt.reset());

  Future<void> pumpBands(
    WidgetTester tester, {
    required bool dialog,
    String scenario = FakeCatalogScenario.pccReadyToSell,
    ProductPriceRepository? repo,
    bool settle = true,
  }) async {
    registerFakeCatalog(getIt, scenario: scenario);
    if (repo != null) {
      getIt.unregister<ProductPriceRepository>();
      getIt.registerSingleton<ProductPriceRepository>(repo);
    }
    tester.view.physicalSize = Size(dialog ? 1280 : 390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProductSubrouteScope(
            isDialog: dialog,
            maxWidth: 760,
            child: ProductPriceBandsPage(
              args: ProductPriceBandsRouteArgs(productId: 'product-1', productName: 'Thuốc A'),
            ),
          ),
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
  }

  Finder editButtons() => find.byWidgetPredicate(
    (w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('btn_price_band_edit_'),
  );

  testWidgets('web_table_layout', (tester) async {
    await pumpBands(tester, dialog: true);
    expect(find.text('ĐƠN VỊ & KHUNG GIÁ BÁN'), findsOneWidget);
    expect(find.text('Giá niêm yết'), findsWidgets);
    expect(editButtons(), findsWidgets);
  });

  testWidgets('narrow_groups_layout', (tester) async {
    await pumpBands(tester, dialog: false);
    expect(find.text('ĐƠN VỊ & KHUNG GIÁ BÁN'), findsNothing);
    expect(find.text('Giá cơ sở'), findsWidgets);
    expect(editButtons(), findsWidgets);
    expect(
      find.byWidgetPredicate(
        (w) => w is Text && (w.data == 'Sửa khung giá' || w.data == 'Thiết lập khung giá'),
      ),
      findsWidgets,
    );
  });

  Finder unitTextOrder(List<String> names) =>
      find.byWidgetPredicate((w) => w is Text && names.contains(w.data));

  for (final dialog in [true, false]) {
    final tag = dialog ? 'web' : 'narrow';

    testWidgets('rows_$tag', (tester) async {
      await pumpBands(tester, dialog: dialog, repo: _BandsRepo(() async => _data([_hop, _thung])));
      if (dialog) {
        for (final h in ['Đơn vị', 'Giá cơ sở', 'Giá niêm yết', 'Giá sàn']) {
          expect(find.text(h), findsOneWidget);
        }
        expect(find.text('Đơn vị cơ sở'), findsOneWidget);
        expect(find.text('Sửa'), findsOneWidget);
        expect(find.text('Thiết lập'), findsOneWidget);
      } else {
        expect(find.text('· đơn vị cơ sở'), findsOneWidget);
        expect(find.text('Sửa khung giá'), findsOneWidget);
        expect(find.text('Thiết lập khung giá'), findsOneWidget);
        expect(find.text('Chưa có'), findsWidgets);
      }
      expect(find.text('125,000 đ'), findsOneWidget);
    });

    // R1 (Q18): đơn vị quy đổi không mượn giá cơ sở của đơn vị cơ sở.
    testWidgets('base_price_only_on_base_unit_$tag', (tester) async {
      await pumpBands(tester, dialog: dialog, repo: _BandsRepo(() async => _data([_hop, _thung])));
      expect(find.text('80,000 đ'), findsOneWidget);
    });

    testWidgets('inactive_last_$tag', (tester) async {
      await pumpBands(
        tester,
        dialog: dialog,
        repo: _BandsRepo(() async => _data([_thung, _ket, _hop])),
      );
      final names = tester
          .widgetList<Text>(unitTextOrder(['hộp', 'thùng', 'két']))
          .map((t) => t.data)
          .toList();
      expect(names, ['hộp', 'thùng', 'két']);
      expect(find.text('Không hoạt động'), findsOneWidget);
    });

    testWidgets('pending_band_$tag', (tester) async {
      const pending = ProductUnitPriceBandRowDto(
        productUnitId: 'u-hop',
        unitName: 'hộp',
        isBaseUnit: true,
        isActive: true,
        isMissing: false,
        sourceType: PriceBandSourceType.customConfig,
        listAfterVat: 0,
        floorAfterVat: 0,
        listMarkupRatio: 0.25,
      );
      await pumpBands(
        tester,
        dialog: dialog,
        repo: _BandsRepo(() async => _data([pending], basePrice: null)),
      );
      expect(find.text('0 đ'), findsNothing);
      if (dialog) {
        expect(find.text('Đã cấu hình – chờ Giá cơ sở'), findsOneWidget);
        expect(find.text('Sửa'), findsOneWidget);
      } else {
        expect(find.text('Chờ giá cơ sở'), findsNWidgets(2));
        expect(find.text('Sửa khung giá'), findsOneWidget);
      }
    });

    // R3 (Q17): khung cửa hàng chờ khi đã có giá cơ sở → chờ khung cửa hàng (cả 2 khuôn).
    testWidgets('pending_store_rule_$tag', (tester) async {
      const pending = ProductUnitPriceBandRowDto(
        productUnitId: 'u-hop',
        unitName: 'hộp',
        isBaseUnit: true,
        isActive: true,
        isMissing: false,
        sourceType: PriceBandSourceType.ruleBased,
        listAfterVat: 0,
        floorAfterVat: 0,
      );
      await pumpBands(tester, dialog: dialog, repo: _BandsRepo(() async => _data([pending])));
      if (dialog) {
        expect(find.text('Chờ khung giá cửa hàng'), findsOneWidget);
      } else {
        expect(find.text('Chờ khung cửa hàng'), findsNWidgets(2));
        expect(find.text('Chờ giá cơ sở'), findsNothing);
      }
    });

    testWidgets('error_retry_$tag', (tester) async {
      var fail = true;
      final repo = _BandsRepo(() async {
        if (fail) throw Exception('network');
        return _data([_hop]);
      });
      await pumpBands(tester, dialog: dialog, repo: repo);
      expect(find.text('Thử lại'), findsOneWidget);
      fail = false;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(repo.listCalls, 2);
      expect(find.text('125,000 đ'), findsOneWidget);
    });

    testWidgets('no_permission_no_retry_$tag', (tester) async {
      final repo = _BandsRepo(() async => throw const AppException(AppErrorCode.noPermission));
      await pumpBands(tester, dialog: dialog, repo: repo);
      expect(find.text('Bạn không có quyền thực hiện thao tác này.'), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);
    });

    testWidgets('loading_$tag', (tester) async {
      final pending = Completer<ProductUnitPriceBandsDto>();
      await pumpBands(
        tester,
        dialog: dialog,
        repo: _BandsRepo(() => pending.future),
        settle: false,
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      pending.complete(_data([_hop]));
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  }

  testWidgets('web_no_footer', (tester) async {
    await pumpBands(tester, dialog: true, repo: _BandsRepo(() async => _data([_hop])));
    expect(find.text('Lưu thay đổi'), findsNothing);
  });
}
