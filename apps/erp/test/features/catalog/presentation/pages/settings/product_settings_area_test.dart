import 'dart:async';

import 'package:erp/core/di/injection.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/catalog/data/custom_field_repository.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/presentation/pages/settings/product_settings_cubits.dart';
import 'package:erp/features/dashboard/presentation/widgets/erp_side_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/catalog_router_harness.dart';

class _SpyCustomFieldRepo extends Fake implements CustomFieldRepository {
  _SpyCustomFieldRepo({this.completer});

  int listCalls = 0;
  Completer<CustomFieldConfigViewDto>? completer;

  static const sampleView = CustomFieldConfigViewDto(
    groups: [
      CustomFieldGroupConfigDto(
        groupId: 'g1',
        name: 'Thông tin dược',
        iconKey: '💊',
        sortOrder: 0,
        status: CustomFieldConfigStatus.active,
        fieldCount: 1,
        requiredFieldCount: 0,
        fields: [
          CustomFieldDefinitionDto(
            fieldId: 'f1',
            groupId: 'g1',
            name: 'Dạng bào chế',
            fieldType: CustomFieldType.text,
            options: [],
            isRequired: false,
            isSearchable: true,
            isFilterable: false,
            displayOnList: false,
            sortOrder: 0,
            status: CustomFieldConfigStatus.active,
            hasProductValues: false,
          ),
        ],
      ),
    ],
  );

  @override
  Future<CustomFieldConfigViewDto> listConfig() {
    listCalls++;
    if (completer != null) {
      return completer!.future;
    }
    return Future.value(sampleView);
  }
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
    '1280: /more/product-settings có thanh bên + cột trái, mục 0 chọn, phải là SP-18, không ←',
    (tester) async {
      await pumpCatalogApp(
        tester,
        size: const Size(1280, 800),
        location: '/more/product-settings',
      );

      expect(find.byType(ErpSideNavigation), findsOneWidget);
      expect(find.text('Sản phẩm'), findsWidgets);
      expect(find.byKey(const Key('settings_nav_0')), findsOneWidget);
      expect(find.byKey(const Key('settings_nav_1')), findsOneWidget);
      expect(find.byKey(const Key('btn_settings_back')), findsNothing);
      expect(find.text('Giá sàn & Giá niêm yết'), findsWidgets);
    },
  );

  testWidgets(
    '900: không thanh bên, có btn_settings_back → /more/settings',
    (tester) async {
      await pumpCatalogApp(
        tester,
        size: const Size(900, 800),
        location: '/more/product-settings',
      );

      expect(find.byType(ErpSideNavigation), findsNothing);
      expect(find.byKey(const Key('btn_settings_back')), findsOneWidget);

      await tester.tap(find.byKey(const Key('btn_settings_back')));
      await tester.pumpAndSettle();

      expect(catalogCurrentPath, '/more/settings');
    },
  );

  testWidgets(
    '839 × 800: /more/product-settings là danh sách iPhone "Cài đặt sản phẩm"',
    (tester) async {
      await pumpCatalogApp(
        tester,
        size: const Size(839, 800),
        location: '/more/product-settings',
      );

      expect(find.text('Cài đặt sản phẩm'), findsOneWidget);
      expect(find.byKey(const Key('settings_nav_0')), findsNothing);
      expect(find.text('Khung giá mặc định khi định giá sản phẩm'), findsOneWidget);
    },
  );

  testWidgets(
    'chạm settings_nav_1 → /more/product-settings/custom-fields, mục 1 chọn',
    (tester) async {
      await pumpCatalogApp(
        tester,
        size: const Size(1280, 800),
        location: '/more/product-settings',
      );

      await tester.tap(find.byKey(const Key('settings_nav_1')));
      await tester.pumpAndSettle();

      expect(catalogCurrentPath, '/more/product-settings/custom-fields');
    },
  );

  testWidgets(
    'mở thẳng /more/product-settings/custom-fields/g1 (không extra) ra chi tiết nhóm',
    (tester) async {
      final spy = _SpyCustomFieldRepo();
      await pumpCatalogApp(
        tester,
        size: const Size(1280, 800),
        location: '/more',
      );
      getIt.unregister<CustomFieldRepository>();
      getIt.registerSingleton<CustomFieldRepository>(spy);

      appRouter.go('/more/product-settings/custom-fields/g1');
      await tester.pumpAndSettle();

      expect(find.text('Thông tin dược'), findsOneWidget);
      expect(find.text('Dạng bào chế'), findsOneWidget);
    },
  );

  testWidgets(
    'mở thẳng /more/product-settings/custom-fields/upsert-group?groupId=g1 → chuyển /custom-fields/g1/edit',
    (tester) async {
      final spy = _SpyCustomFieldRepo();
      await pumpCatalogApp(
        tester,
        size: const Size(1280, 800),
        location: '/more',
      );
      getIt.unregister<CustomFieldRepository>();
      getIt.registerSingleton<CustomFieldRepository>(spy);

      appRouter.go('/more/product-settings/custom-fields/upsert-group?groupId=g1');
      await tester.pumpAndSettle();

      expect(catalogCurrentPath, '/more/product-settings/custom-fields/g1/edit');
      expect(find.text('Sửa nhóm thông tin'), findsOneWidget);
    },
  );

  testWidgets(
    'cubit nhóm chỉ tải 1 lần khi đi qua 3 trang của khu',
    (tester) async {
      final spy = _SpyCustomFieldRepo();
      await pumpCatalogApp(
        tester,
        size: const Size(1280, 800),
        location: '/more',
      );
      getIt.unregister<CustomFieldRepository>();
      getIt.registerSingleton<CustomFieldRepository>(spy);

      appRouter.go('/more/product-settings/custom-fields');
      await tester.pumpAndSettle();
      expect(spy.listCalls, 1);

      appRouter.go('/more/product-settings/custom-fields/g1');
      await tester.pumpAndSettle();
      expect(spy.listCalls, 1);

      appRouter.go('/more/product-settings/store-price-rule');
      await tester.pumpAndSettle();
      expect(spy.listCalls, 1);
    },
  );

  for (final size in [const Size(390, 844), const Size(1280, 800)]) {
    testWidgets(
      'mở thẳng /store-price-rule/edit và /custom-fields/g1/upsert-field ở ${size.width.toInt()}: đọc được cubit, không ProviderNotFound',
      (tester) async {
        final spy = _SpyCustomFieldRepo();
        await pumpCatalogApp(
          tester,
          size: size,
          location: '/more',
        );
        getIt.unregister<CustomFieldRepository>();
        getIt.registerSingleton<CustomFieldRepository>(spy);

        appRouter.go('/more/product-settings/store-price-rule/edit');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull);
        expect(find.text('Chỉnh sửa khung giá'), findsOneWidget);

        appRouter.go('/more/product-settings/custom-fields/g1/upsert-field');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull);
        expect(find.text('Tạo trường thông tin'), findsOneWidget);
      },
    );
  }

  testWidgets(
    'rời khu (go /more): 2 cubit đóng; vào lại tải lại (Q3)',
    (tester) async {
      final spy = _SpyCustomFieldRepo();
      await pumpCatalogApp(
        tester,
        size: const Size(1280, 800),
        location: '/more',
      );
      getIt.unregister<CustomFieldRepository>();
      getIt.registerSingleton<CustomFieldRepository>(spy);

      appRouter.go('/more/product-settings/custom-fields');
      await tester.pumpAndSettle();
      expect(productSettingsCubits.isActive, isTrue);
      expect(spy.listCalls, 1);

      appRouter.go('/more');
      await tester.pumpAndSettle();
      expect(productSettingsCubits.isActive, isFalse);

      appRouter.go('/more/product-settings/custom-fields');
      await tester.pumpAndSettle();
      expect(productSettingsCubits.isActive, isTrue);
      expect(spy.listCalls, 2);
    },
  );

  testWidgets(
    'mở thẳng /custom-fields/g1/upsert-field?fieldId=f1 khi cubit tải chậm: tải xong ô tên có chữ cũ; mở khi cubit đã tải: điền ngay (R4)',
    (tester) async {
      final completer = Completer<CustomFieldConfigViewDto>();
      final spy = _SpyCustomFieldRepo(completer: completer);

      await pumpCatalogApp(
        tester,
        size: const Size(1280, 800),
        location: '/more',
      );
      getIt.unregister<CustomFieldRepository>();
      getIt.registerSingleton<CustomFieldRepository>(spy);

      // Mở thẳng link khi cubit đang tải chậm
      appRouter.go('/more/product-settings/custom-fields/g1/upsert-field?fieldId=f1');
      await tester.pump();
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsWidgets);

      // Hoàn tất tải
      completer.complete(_SpyCustomFieldRepo.sampleView);
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextField, 'Dạng bào chế'), findsOneWidget);

      // Mở lại khi cubit đã tải sẵn -> điền ngay
      appRouter.go('/more/product-settings/custom-fields/g1');
      await tester.pumpAndSettle();
      appRouter.go('/more/product-settings/custom-fields/g1/upsert-field?fieldId=f1');
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextField, 'Dạng bào chế'), findsOneWidget);
    },
  );
}
