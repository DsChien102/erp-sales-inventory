import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/data/product_price_repository.dart';
import 'package:erp/features/catalog/presentation/pages/edit_product_unit_price_band_page.dart';
import 'package:erp/features/catalog/presentation/routing/product_subroute_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../support/catalog_test_registry.dart';
import '../../support/fake_catalog_backend.dart';
import '../../support/fake_catalog_repositories.dart';

/// Gợi ý giá do test đặt; ghi lại lời gọi lưu.
class _EditRepo extends FakeProductPriceRepository {
  _EditRepo(this.suggestion) : super(backend: FakeCatalogBackend());

  final ProductUnitPriceSuggestionDto suggestion;
  final List<PriceBandSourceType> setCalls = [];
  int applyCalls = 0;

  @override
  Future<ProductUnitPriceSuggestionDto> suggestUnitPrice({
    required String productId,
    String? productUnitId,
  }) async => suggestion;

  @override
  Future<void> setUnitPriceBand({
    required String productId,
    String? productUnitId,
    PriceBandSourceType sourceType = PriceBandSourceType.manual,
    int? listBeforeVat,
    int? listAfterVat,
    int? floorBeforeVat,
    int? floorAfterVat,
    double? listMarkupRatio,
    double? floorMarkupRatio,
    DateTime? effectiveFrom,
    DateTime? effectiveTo,
    ProductPriceBandStatus? status,
  }) async {
    setCalls.add(sourceType);
  }

  @override
  Future<void> applyStorePriceRule({
    required String productId,
    String? productUnitId,
    String? storePriceRuleId,
    int? basePriceVersion,
    bool confirmOverwrite = false,
  }) async {
    applyCalls++;
  }
}

const _okSuggestion = ProductUnitPriceSuggestionDto(
  productId: 'product-9',
  basePrice: 80000,
  currency: 'VND',
  canSuggest: true,
  suggestedListBeforeVat: 102400,
  suggestedFloorBeforeVat: 88000,
  storePriceRuleId: 'r1',
);

const _noBaseSuggestion = ProductUnitPriceSuggestionDto(
  productId: 'product-9',
  basePrice: 0,
  currency: 'VND',
  canSuggest: false,
  storePriceRuleId: 'r1',
);

const _ruleRow = ProductUnitPriceBandRowDto(
  productUnitId: 'product-9-hop',
  unitName: 'Hộp',
  isBaseUnit: true,
  isActive: true,
  isMissing: false,
  sourceType: PriceBandSourceType.ruleBased,
  listAfterVat: 102400,
  floorAfterVat: 88000,
);

const _missingRow = ProductUnitPriceBandRowDto(
  productUnitId: 'product-9-hop',
  unitName: 'Hộp',
  isBaseUnit: true,
  isActive: true,
  isMissing: true,
);

const _customRow = ProductUnitPriceBandRowDto(
  productUnitId: 'product-9-hop',
  unitName: 'Hộp',
  isBaseUnit: true,
  isActive: true,
  isMissing: false,
  sourceType: PriceBandSourceType.customConfig,
  listAfterVat: 90000,
  floorAfterVat: 80000,
  listMarkupRatio: 0.125,
  floorMarkupRatio: 0,
);

const _manualRow = ProductUnitPriceBandRowDto(
  productUnitId: 'product-9-hop',
  unitName: 'Hộp',
  isBaseUnit: false,
  isActive: true,
  isMissing: false,
  sourceType: PriceBandSourceType.manual,
  listAfterVat: 125000,
  floorAfterVat: 110000,
);

void main() {
  final getIt = GetIt.instance;

  setUp(() async {
    await getIt.reset();
    registerFakeCatalog(getIt);
  });
  tearDown(() => getIt.reset());

  _EditRepo useRepo(ProductUnitPriceSuggestionDto suggestion) {
    final repo = _EditRepo(suggestion);
    getIt.unregister<ProductPriceRepository>();
    getIt.registerSingleton<ProductPriceRepository>(repo);
    return repo;
  }

  Future<void> pumpEdit(
    WidgetTester tester, {
    required bool dialog,
    double scale = 1,
    double? width,
    ProductUnitPriceBandRowDto row = _manualRow,
  }) async {
    final w = width ?? (dialog ? 1280.0 : 390.0);
    tester.view.physicalSize = Size(w, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: Size(w, 844), textScaler: TextScaler.linear(scale)),
          child: Scaffold(
            body: ProductSubrouteScope(
              isDialog: dialog,
              maxWidth: 680,
              child: EditProductUnitPriceBandPage(
                args: EditProductUnitPriceBandRouteArgs(
                  row: row,
                  productId: 'product-9',
                  productName: 'Thuốc multi UOM',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final dialog in [true, false]) {
    final tag = dialog ? 'web' : 'narrow';

    testWidgets('segment_labels_$tag', (tester) async {
      await pumpEdit(tester, dialog: dialog);
      if (dialog) {
        expect(find.text('Theo khung giá cửa hàng'), findsOneWidget);
        expect(find.text('Tự động riêng theo cấu hình'), findsOneWidget);
        expect(find.text('Nhập thủ công'), findsOneWidget);
        expect(find.text('Nhập giá thủ công'), findsOneWidget);
      } else {
        expect(find.text('Giá cửa hàng'), findsOneWidget);
        expect(find.text('Tự động riêng'), findsOneWidget);
        expect(find.text('Thủ công'), findsOneWidget);
        expect(find.text('Giá nhập'), findsOneWidget);
      }
      expect(find.text('Giá sẽ không tự cập nhật khi Giá cơ sở thay đổi.'), findsOneWidget);
    });

    testWidgets('manual_seeded_with_current_prices_$tag', (tester) async {
      await pumpEdit(tester, dialog: dialog);
      final values = tester
          .widgetList<EditableText>(find.byType(EditableText))
          .map((e) => e.controller.text)
          .toList();
      expect(values, containsAll(<String>['125,000', '110,000']));
    });

    testWidgets('floor_error_$tag', (tester) async {
      await pumpEdit(tester, dialog: dialog);
      await tester.enterText(
        find.byKey(const Key('input_manual_floor_price')).evaluate().isEmpty
            ? find.byType(EditableText).last
            : find.descendant(
                of: find.byKey(const Key('input_manual_floor_price')),
                matching: find.byType(EditableText),
              ),
        '130000',
      );
      await tester.pump();
      expect(find.text('Giá sàn không được lớn hơn giá niêm yết.'), findsOneWidget);
      final save = tester.widget<VButton>(find.byKey(const Key('btn_price_band_save')));
      expect(save.onPressed, isNull);
    });

    testWidgets('switch_to_custom_shows_ratio_inputs_$tag', (tester) async {
      await pumpEdit(tester, dialog: dialog);
      await tester.tap(find.text(dialog ? 'Tự động riêng theo cấu hình' : 'Tự động riêng'));
      await tester.pumpAndSettle();
      expect(
        find.text(dialog ? 'Nhập cấu hình tính toán' : 'Tỷ lệ so với giá cơ sở'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('input_custom_list_margin')), findsOneWidget);
    });
  }

  testWidgets('text scale 2 at 320 no overflow', (tester) async {
    final errs = <String>[];
    final old = FlutterError.onError;
    FlutterError.onError = (d) => errs.add(
      d
          .toString()
          .split('\n')
          .where((l) => l.contains('.dart') || l.contains('overflowed'))
          .take(4)
          .join(' | '),
    );
    await pumpEdit(tester, dialog: false, scale: 2, width: 320);
    await tester.tap(find.text('Tự động riêng'));
    await tester.pumpAndSettle();
    FlutterError.onError = old;
    expect(errs, isEmpty);
  });

  List<String> fieldTexts(WidgetTester tester) => tester
      .widgetList<EditableText>(find.byType(EditableText))
      .map((e) => e.controller.text)
      .toList();

  VButton saveButton(WidgetTester tester) =>
      tester.widget<VButton>(find.byKey(const Key('btn_price_band_save')));

  for (final dialog in [true, false]) {
    final tag = dialog ? 'web' : 'narrow';

    testWidgets('store_percent_rows_$tag', (tester) async {
      useRepo(_okSuggestion);
      await pumpEdit(tester, dialog: dialog, row: _ruleRow);
      expect(find.text('102,400 đ'), findsOneWidget);
      if (dialog) {
        expect(find.text('28%'), findsOneWidget);
      } else {
        expect(find.text('+28% so với giá cơ sở'), findsOneWidget);
      }
    });

    testWidgets('store_unavailable_reason_$tag', (tester) async {
      useRepo(_noBaseSuggestion);
      await pumpEdit(tester, dialog: dialog, row: _missingRow);
      expect(
        find.text('Chưa có Giá cơ sở. Khung sẽ được lưu và tự tính giá khi có Giá cơ sở.'),
        findsOneWidget,
      );
      expect(saveButton(tester).onPressed, isNotNull);
    });

    testWidgets('store_suggestion_failed_blocks_save_$tag', (tester) async {
      final repo = _ThrowingSuggestRepo();
      getIt.unregister<ProductPriceRepository>();
      getIt.registerSingleton<ProductPriceRepository>(repo);
      await pumpEdit(tester, dialog: dialog, row: _missingRow);
      expect(find.text('Không thể tải gợi ý giá.'), findsWidgets);
      expect(saveButton(tester).onPressed, isNull);
    });

    testWidgets('store_pending_save_$tag', (tester) async {
      final repo = useRepo(_noBaseSuggestion);
      final w = dialog ? 1280.0 : 390.0;
      tester.view.physicalSize = Size(w, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: nav,
          home: const Scaffold(body: SizedBox()),
        ),
      );
      final result = nav.currentState!.push<Object?>(
        MaterialPageRoute(
          builder: (_) => Scaffold(
            body: ProductSubrouteScope(
              isDialog: dialog,
              maxWidth: 680,
              child: EditProductUnitPriceBandPage(
                args: EditProductUnitPriceBandRouteArgs(
                  row: _missingRow,
                  productId: 'product-9',
                  productName: 'Thuốc',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn_price_band_save')));
      await tester.pumpAndSettle();
      expect(repo.setCalls, [PriceBandSourceType.ruleBased]);
      expect(repo.applyCalls, 0);
      expect(await result, true);
      expect(find.text('Đã cập nhật khung giá bán.'), findsOneWidget);
    });

    testWidgets('floor_error_under_field_$tag', (tester) async {
      await pumpEdit(tester, dialog: dialog);
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('input_manual_floor_price')),
          matching: find.byType(EditableText),
        ),
        '130000',
      );
      await tester.pump();
      final field = tester.getRect(find.byKey(const Key('input_manual_floor_price')));
      final error = tester.getRect(find.byKey(const Key('txt_floor_error')));
      expect(error.top, greaterThanOrEqualTo(field.bottom - 1));
    });

    testWidgets('margin_zero_and_decimal_$tag', (tester) async {
      useRepo(_okSuggestion);
      await pumpEdit(tester, dialog: dialog, row: _customRow);
      final list = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const Key('input_custom_list_margin')),
          matching: find.byType(EditableText),
        ),
      );
      final floor = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const Key('input_custom_floor_margin')),
          matching: find.byType(EditableText),
        ),
      );
      expect(list.controller.text, '12,5');
      expect(floor.controller.text, '0');
      expect(saveButton(tester).onPressed, isNull); // chưa đổi gì
    });

    testWidgets('manual_zero_floor_shows_zero_$tag', (tester) async {
      useRepo(_okSuggestion);
      const row = ProductUnitPriceBandRowDto(
        productUnitId: 'product-9-hop',
        unitName: 'Hộp',
        isBaseUnit: false,
        isActive: true,
        isMissing: false,
        sourceType: PriceBandSourceType.manual,
        listAfterVat: 125000,
        floorAfterVat: 0,
      );
      await pumpEdit(tester, dialog: dialog, row: row);
      final floor = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const Key('input_manual_floor_price')),
          matching: find.byType(EditableText),
        ),
      );
      expect(floor.controller.text, '0'); // review N3: sàn 0 đ của khung thủ công là giá thật
    });

    testWidgets('pending_note_$tag', (tester) async {
      useRepo(_noBaseSuggestion);
      await pumpEdit(tester, dialog: dialog, row: _customRow);
      expect(find.text('Cấu hình sẽ được lưu và tự tính giá khi có Giá cơ sở.'), findsOneWidget);
      if (dialog) {
        expect(find.text('= —'), findsWidgets);
      } else {
        expect(find.text('—'), findsWidgets);
      }
    });
  }

  testWidgets('web_subtitle_has_unit', (tester) async {
    await pumpEdit(tester, dialog: true);
    expect(find.text('Thuốc multi UOM · Hộp'), findsOneWidget);
  });

  testWidgets('narrow_subtitle_product_only', (tester) async {
    await pumpEdit(tester, dialog: false);
    expect(find.text('Thuốc multi UOM'), findsOneWidget);
    expect(find.text('Thuốc multi UOM · Hộp'), findsNothing);
  });

  testWidgets('resize_keeps_input', (tester) async {
    final isDialog = ValueNotifier(true);
    addTearDown(isDialog.dispose);
    tester.view.physicalSize = const Size(1280, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder<bool>(
            valueListenable: isDialog,
            builder: (_, dialog, child) =>
                ProductSubrouteScope(isDialog: dialog, maxWidth: 680, child: child!),
            child: EditProductUnitPriceBandPage(
              args: EditProductUnitPriceBandRouteArgs(
                row: _manualRow,
                productId: 'product-9',
                productName: 'Thuốc',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('input_manual_list_price')),
        matching: find.byType(EditableText),
      ),
      '130000',
    );
    await tester.pump();
    tester.view.physicalSize = const Size(700, 844);
    isDialog.value = false;
    await tester.pumpAndSettle();
    expect(fieldTexts(tester), contains('130,000'));
  });
}

class _ThrowingSuggestRepo extends FakeProductPriceRepository {
  _ThrowingSuggestRepo() : super(backend: FakeCatalogBackend());

  @override
  Future<ProductUnitPriceSuggestionDto> suggestUnitPrice({
    required String productId,
    String? productUnitId,
  }) => Future.error(Exception('network'));
}
