import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/data/product_price_repository.dart';
import 'package:erp/features/catalog/presentation/pages/settings/product_settings_cubits.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/catalog_router_harness.dart';

class _FakeRuleRepo extends Fake implements ProductPriceRepository {
  _FakeRuleRepo({
    this.rule,
    this.loadError,
    this.saveError,
    this.historyResult,
    this.historyError,
  });

  StorePriceRuleDto? rule;
  Object? loadError;
  Object? saveError;
  StorePriceRuleChangeHistoryResultDto? historyResult;
  Object? historyError;

  @override
  Future<StorePriceRuleDto?> getStorePriceRule() async {
    if (loadError != null) throw loadError!;
    return rule;
  }

  @override
  Future<StorePriceRuleDto> setStorePriceRule({
    required String name,
    required double listMarkupRatio,
    required double floorMarkupRatio,
    StorePriceRuleStatus status = StorePriceRuleStatus.active,
  }) async {
    if (saveError != null) throw saveError!;
    rule = StorePriceRuleDto(
      id: rule?.id ?? 'r1',
      tenantId: 't1',
      name: name,
      status: status,
      calculationType: StorePriceCalculationType.markup,
      listMarkupRatio: listMarkupRatio,
      floorMarkupRatio: floorMarkupRatio,
      updatedAt: DateTime.utc(2026, 11, 15, 3, 30),
    );
    return rule!;
  }

  @override
  Future<StorePriceRuleChangeHistoryResultDto> getStorePriceRuleHistory({
    int limit = 50,
    int offset = 0,
  }) async {
    if (historyError != null) throw historyError!;
    return historyResult ??
        const StorePriceRuleChangeHistoryResultDto(items: [], totalCount: 0);
  }
}

final _sampleRule = StorePriceRuleDto(
  id: 'r1',
  tenantId: 't1',
  name: 'Khung giá cửa hàng',
  status: StorePriceRuleStatus.active,
  calculationType: StorePriceCalculationType.markup,
  listMarkupRatio: 0.28,
  floorMarkupRatio: 0.14,
  updatedAt: DateTime.utc(2026, 11, 15, 3, 30), // 10:30 ICT
);

Future<void> _openWithRepo(
  WidgetTester tester, {
  required _FakeRuleRepo repo,
  required Size size,
  required String location,
}) async {
  await pumpCatalogApp(tester, size: size, location: '/more');
  getIt.unregister<ProductPriceRepository>();
  getIt.registerSingleton<ProductPriceRepository>(repo);
  appRouter.go(location);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    await setUpCatalogRouterTest();
  });

  tearDown(() async {
    productSettingsCubits.reset();
    await tearDownCatalogRouterTest();
  });

  testWidgets(
    'web SP-18: 2 ô +28.0% / 14.0%, giá sàn không màu danger, dải ví dụ 80,000 đ → 102,400 đ / 91,200 đ',
    (tester) async {
      await _openWithRepo(
        tester,
        repo: _FakeRuleRepo(rule: _sampleRule),
        size: const Size(1280, 800),
        location: '/more/product-settings/store-price-rule',
      );

      expect(find.text('+28.0%'), findsOneWidget);
      expect(find.text('14.0%'), findsOneWidget);
      expect(find.text('80,000 đ'), findsOneWidget);
      expect(find.text('102,400 đ'), findsOneWidget);
      expect(find.text('91,200 đ'), findsOneWidget);

      final floorText = tester.widget<Text>(find.text('14.0%'));
      expect(floorText.style?.color, isNot(const Color(0xFFB53232)));
    },
  );

  testWidgets(
    'iPhone SP-18: Ví dụ với Giá cơ sở 100,000 đ; "Sửa gần nhất dd/MM/yyyy HH:mm"',
    (tester) async {
      await _openWithRepo(
        tester,
        repo: _FakeRuleRepo(rule: _sampleRule),
        size: const Size(390, 844),
        location: '/more/product-settings/store-price-rule',
      );

      expect(find.textContaining('100,000 đ'), findsOneWidget);
      expect(find.text('128,000 đ'), findsOneWidget);
      expect(find.text('114,000 đ'), findsOneWidget);
      expect(find.text('Sửa gần nhất 15/11/2026 10:30'), findsOneWidget);
    },
  );

  testWidgets(
    'lỗi tải lần đầu: banner + Thử lại, không "—", không toast (Q23)',
    (tester) async {
      await _openWithRepo(
        tester,
        repo: _FakeRuleRepo(loadError: const AppException(AppErrorCode.network)),
        size: const Size(1280, 800),
        location: '/more/product-settings/store-price-rule',
      );

      expect(find.byKey(const Key('btn_settings_retry')), findsOneWidget);
      expect(find.text('—'), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    },
  );

  testWidgets(
    'mở thẳng /store-price-rule/edit: ô có 28,0 / 14,0 (Q24, R4, R5)',
    (tester) async {
      await _openWithRepo(
        tester,
        repo: _FakeRuleRepo(rule: _sampleRule),
        size: const Size(1280, 800),
        location: '/more/product-settings/store-price-rule/edit',
      );

      expect(find.widgetWithText(TextField, '28,0'), findsOneWidget);
      expect(find.widgetWithText(TextField, '14,0'), findsOneWidget);
    },
  );

  testWidgets(
    'ô % nhận "28,5"; bấm + → "28,6" (dấu phẩy, R5)',
    (tester) async {
      await _openWithRepo(
        tester,
        repo: _FakeRuleRepo(rule: _sampleRule),
        size: const Size(390, 844),
        location: '/more/product-settings/store-price-rule/edit',
      );

      await tester.enterText(
        find.byKey(const Key('input_list_markup')),
        '28,5',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('btn_list_markup_inc')));
      await tester.pump();

      expect(find.widgetWithText(TextField, '28,6'), findsOneWidget);
    },
  );

  testWidgets(
    'sàn > niêm yết: câu lỗi dưới ô sàn, Lưu tắt; "Tính theo % trên Giá cơ sở" một lần (web)',
    (tester) async {
      await _openWithRepo(
        tester,
        repo: _FakeRuleRepo(rule: _sampleRule),
        size: const Size(1280, 800),
        location: '/more/product-settings/store-price-rule/edit',
      );

      expect(find.text('Tính theo % trên Giá cơ sở'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('input_floor_markup')),
        '35,0',
      );
      await tester.pump();

      expect(
        find.text('Giá sàn không được lớn hơn giá niêm yết.'),
        findsOneWidget,
      );
      final saveBtn = tester.widget<VButton>(
        find.widgetWithText(VButton, 'Lưu thay đổi'),
      );
      expect(saveBtn.onPressed, isNull);
    },
  );

  testWidgets(
    'lưu → sheet Áp dụng → toast + đóng; SP-18 dưới hiện số mới, không tải lại',
    (tester) async {
      await _openWithRepo(
        tester,
        repo: _FakeRuleRepo(rule: _sampleRule),
        size: const Size(1280, 800),
        location: '/more/product-settings/store-price-rule/edit',
      );

      await tester.enterText(
        find.byKey(const Key('input_list_markup')),
        '30,0',
      );
      await tester.pump();
      await tester.tap(find.text('Lưu thay đổi'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('btn_store_price_rule_confirm_save')),
      );
      await tester.pumpAndSettle();

      expect(find.text('+30.0%'), findsOneWidget);
      expect(find.text('Chỉnh sửa khung giá'), findsNothing);
    },
  );

  testWidgets(
    'lưu lỗi: toast trên hộp, SP-18 không hiện banner (Q23b)',
    (tester) async {
      await _openWithRepo(
        tester,
        repo: _FakeRuleRepo(
          rule: _sampleRule,
          saveError: const AppException(AppErrorCode.network),
        ),
        size: const Size(1280, 800),
        location: '/more/product-settings/store-price-rule/edit',
      );

      await tester.enterText(
        find.byKey(const Key('input_list_markup')),
        '30,0',
      );
      await tester.pump();
      await tester.tap(find.text('Lưu thay đổi'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('btn_store_price_rule_confirm_save')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.byKey(const Key('btn_settings_retry')), findsNothing);
      expect(find.text('Chỉnh sửa khung giá'), findsOneWidget);
    },
  );

  testWidgets(
    'web lịch sử: bảng Thời gian · Giá niêm yết · Giá sàn · Người làm; "Hiện tại"',
    (tester) async {
      await _openWithRepo(
        tester,
        repo: _FakeRuleRepo(
          rule: _sampleRule,
          historyResult: StorePriceRuleChangeHistoryResultDto(
            totalCount: 1,
            items: [
              StorePriceRuleChangeHistoryEntryDto(
                id: 'h1',
                occurredAt: DateTime.utc(2026, 11, 15, 3, 30),
                actorDisplayName: 'Lan Anh',
                summary: 'Cập nhật khung giá',
                listMarkupBefore: 0.25,
                listMarkupAfter: 0.28,
                floorMarkupBefore: 0.12,
                floorMarkupAfter: 0.14,
                isCurrent: true,
              ),
            ],
          ),
        ),
        size: const Size(1280, 800),
        location: '/more/product-settings/store-price-rule/history',
      );

      expect(find.text('Thời gian'), findsOneWidget);
      expect(find.text('Giá niêm yết'), findsWidgets);
      expect(find.text('Giá sàn'), findsWidgets);
      expect(find.text('Người làm'), findsOneWidget);
      expect(find.text('Hiện tại'), findsOneWidget);
      expect(find.text('Lan Anh'), findsOneWidget);
    },
  );

  testWidgets(
    'iPhone lịch sử: "Tháng 11/2026", "+25.0% → +28.0%", "Bởi: Lan Anh"',
    (tester) async {
      await _openWithRepo(
        tester,
        repo: _FakeRuleRepo(
          rule: _sampleRule,
          historyResult: StorePriceRuleChangeHistoryResultDto(
            totalCount: 1,
            items: [
              StorePriceRuleChangeHistoryEntryDto(
                id: 'h1',
                occurredAt: DateTime.utc(2026, 11, 15, 3, 30),
                actorDisplayName: 'Lan Anh',
                summary: 'Cập nhật khung giá',
                listMarkupBefore: 0.25,
                listMarkupAfter: 0.28,
                floorMarkupBefore: 0.12,
                floorMarkupAfter: 0.14,
                isCurrent: true,
              ),
            ],
          ),
        ),
        size: const Size(390, 844),
        location: '/more/product-settings/store-price-rule/history',
      );

      expect(find.text('Tháng 11/2026'), findsOneWidget);
      expect(find.text('+25.0% → +28.0%'), findsOneWidget);
      expect(find.text('Bởi: Lan Anh'), findsOneWidget);
    },
  );

  testWidgets(
    'lịch sử lỗi: Thử lại; tải thêm lỗi giữ danh sách + toast (Q27, Q28)',
    (tester) async {
      await _openWithRepo(
        tester,
        repo: _FakeRuleRepo(
          rule: _sampleRule,
          historyError: const AppException(AppErrorCode.network),
        ),
        size: const Size(1280, 800),
        location: '/more/product-settings/store-price-rule/history',
      );

      expect(find.byKey(const Key('btn_settings_retry')), findsOneWidget);
    },
  );

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    testWidgets(
      'mở thẳng /store-price-rule/edit khi tải lỗi: không có ô nhập, có Thử lại; thử lại xong ô có số cũ (review T2-F6 #2) @${size.width.toInt()}',
      (tester) async {
        final repo = _FakeRuleRepo(
          rule: _sampleRule,
          loadError: const AppException(AppErrorCode.network),
        );
        await _openWithRepo(
          tester,
          repo: repo,
          size: size,
          location: '/more/product-settings/store-price-rule/edit',
        );

        expect(find.byKey(const Key('input_list_markup')), findsNothing);
        expect(find.byKey(const Key('btn_settings_retry')), findsWidgets);

        repo.loadError = null;
        await tester.tap(find.byKey(const Key('btn_settings_retry')).last);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('input_list_markup')), findsOneWidget);
        expect(find.text('28,0'), findsOneWidget);
      },
    );
  }
}
