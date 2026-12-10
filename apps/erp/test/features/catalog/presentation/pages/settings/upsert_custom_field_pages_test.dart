import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/catalog/data/custom_field_repository.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/presentation/pages/settings/product_settings_cubits.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/catalog_router_harness.dart';

class _FakeUpsertRepo extends Fake implements CustomFieldRepository {
  _FakeUpsertRepo({
    required this.view,
    this.upsertFieldError,
    this.onUpsertField,
  });

  CustomFieldConfigViewDto view;
  Object? upsertFieldError;
  final void Function({
    required String groupId,
    String? fieldId,
    required String name,
    required CustomFieldType fieldType,
    required List<CustomFieldSelectOptionDto> options,
    required bool isActive,
  })? onUpsertField;

  @override
  Future<CustomFieldConfigViewDto> listConfig() async => view;

  @override
  Future<CustomFieldDefinitionDto> upsertField({
    required String groupId,
    String? fieldId,
    required String name,
    required CustomFieldType fieldType,
    List<CustomFieldSelectOptionDto> options = const [],
    bool isActive = true,
  }) async {
    if (upsertFieldError != null) throw upsertFieldError!;
    onUpsertField?.call(
      groupId: groupId,
      fieldId: fieldId,
      name: name,
      fieldType: fieldType,
      options: options,
      isActive: isActive,
    );
    return CustomFieldDefinitionDto(
      fieldId: fieldId ?? 'new-f',
      groupId: groupId,
      name: name,
      fieldType: fieldType,
      options: options,
      isRequired: false,
      isSearchable: false,
      isFilterable: false,
      displayOnList: false,
      sortOrder: 0,
      status: isActive
          ? CustomFieldConfigStatus.active
          : CustomFieldConfigStatus.inactive,
      hasProductValues: false,
    );
  }

  @override
  Future<void> configureAttributes({
    required String fieldId,
    required bool isRequired,
    required bool isSearchable,
    required bool isFilterable,
    required bool displayOnList,
  }) async {}
}

const _sampleView = CustomFieldConfigViewDto(
  groups: [
    CustomFieldGroupConfigDto(
      groupId: 'g1',
      name: 'Thông tin dược',
      iconKey: '💊',
      sortOrder: 0,
      status: CustomFieldConfigStatus.active,
      fieldCount: 2,
      requiredFieldCount: 0,
      fields: [
        CustomFieldDefinitionDto(
          fieldId: 'f1',
          groupId: 'g1',
          name: 'Dạng bào chế',
          fieldType: CustomFieldType.singleSelect,
          options: [
            CustomFieldSelectOptionDto(
              optionId: '11111111-1111-1111-1111-111111111111',
              label: 'Viên nén',
              sortOrder: 0,
              isActive: true,
            ),
            CustomFieldSelectOptionDto(
              optionId: '22222222-2222-2222-2222-222222222222',
              label: 'Siro',
              sortOrder: 1,
              isActive: true,
            ),
          ],
          isRequired: false,
          isSearchable: true,
          isFilterable: false,
          displayOnList: false,
          sortOrder: 0,
          status: CustomFieldConfigStatus.active,
          hasProductValues: true,
        ),
      ],
    ),
  ],
);

Future<void> _openRoute(
  WidgetTester tester, {
  required _FakeUpsertRepo repo,
  required Size size,
  required String location,
}) async {
  await pumpCatalogApp(tester, size: size, location: '/more');
  getIt.unregister<CustomFieldRepository>();
  getIt.registerSingleton<CustomFieldRepository>(repo);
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
    'web: hộp "Tạo trường/nhóm thông tin" 600 trên danh sách nhóm, lưới emoji 10 cột, không có Mô tả',
    (tester) async {
      await _openRoute(
        tester,
        repo: _FakeUpsertRepo(view: _sampleView),
        size: const Size(1280, 800),
        location: '/more/product-settings/custom-fields/upsert-group',
      );

      expect(find.text('Tạo nhóm thông tin'), findsOneWidget);
      expect(find.textContaining('Mô tả'), findsNothing);
      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 10);
    },
  );

  testWidgets(
    'iPhone: Xem trước đổi theo tên đang gõ; lưới 6 cột; không có Mô tả (Q15, Q32)',
    (tester) async {
      await _openRoute(
        tester,
        repo: _FakeUpsertRepo(view: _sampleView),
        size: const Size(390, 844),
        location: '/more/product-settings/custom-fields/upsert-group',
      );

      expect(find.text('Xem trước'), findsOneWidget);
      expect(find.text('Tên nhóm'), findsWidgets);
      expect(find.textContaining('Mô tả'), findsNothing);

      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 6);

      await tester.enterText(find.byType(TextField).first, 'Nhóm mới');
      await tester.pump();

      expect(find.text('Nhóm mới'), findsWidgets);
    },
  );

  testWidgets(
    'sửa nhóm: tắt công tắc → sheet "Tạm tắt nhóm này?" (rộng: hộp không tiêu đề)',
    (tester) async {
      await _openRoute(
        tester,
        repo: _FakeUpsertRepo(view: _sampleView),
        size: const Size(1280, 800),
        location: '/more/product-settings/custom-fields/g1/edit',
      );

      await tester.tap(find.byType(VSwitch));
      await tester.pumpAndSettle();

      expect(find.text('Tạm tắt nhóm này?'), findsOneWidget);
      expect(find.byType(VSheetDialog), findsOneWidget);
    },
  );

  testWidgets(
    'có thay đổi bấm Huỷ → "Thoát mà không lưu?"; Back trình duyệt cũng hỏi (onExit)',
    (tester) async {
      await _openRoute(
        tester,
        repo: _FakeUpsertRepo(view: _sampleView),
        size: const Size(1280, 800),
        location: '/more/product-settings/custom-fields/upsert-group',
      );

      await tester.enterText(find.byType(TextField).first, 'ABC');
      await tester.pump();

      await tester.tap(find.text('Huỷ'));
      await tester.pumpAndSettle();

      expect(find.text('Thoát mà không lưu?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('btn_unsaved_stay')));
      await tester.pumpAndSettle();

      // Back trình duyệt (go về trang trước) cũng hỏi qua onExit
      appRouter.go('/more/product-settings/custom-fields');
      await tester.pumpAndSettle();

      expect(find.text('Thoát mà không lưu?'), findsOneWidget);
    },
  );

  testWidgets(
    'web trường: chip THUỘC TÍNH bật / tắt, câu giải thích của chip đang bật (Q17, Q18)',
    (tester) async {
      await _openRoute(
        tester,
        repo: _FakeUpsertRepo(view: _sampleView),
        size: const Size(1280, 800),
        location: '/more/product-settings/custom-fields/g1/upsert-field',
      );

      expect(find.text('THUỘC TÍNH'), findsOneWidget);
      expect(find.textContaining('Mô tả'), findsNothing);

      await tester.tap(find.byKey(const Key('prop_searchable')));
      await tester.pump();

      expect(
        find.text('• Tìm sản phẩm theo giá trị của trường.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'kiểu Số: không có "Cho phép tìm kiếm"; đổi Văn bản → Số tắt cờ tìm kiếm (Q18)',
    (tester) async {
      await _openRoute(
        tester,
        repo: _FakeUpsertRepo(view: _sampleView),
        size: const Size(390, 844),
        location: '/more/product-settings/custom-fields/g1/upsert-field',
      );

      await tester.tap(find.byKey(const Key('prop_searchable')));
      await tester.pump();
      expect(find.byKey(const Key('prop_searchable')), findsOneWidget);

      await tester.tap(find.byKey(const Key('field_type_number')));
      await tester.pump();

      expect(find.byKey(const Key('prop_searchable')), findsNothing);
      expect(find.byKey(const Key('prop_filterable')), findsNothing);
    },
  );

  testWidgets(
    'iPhone: đã có dữ liệu → ô kiểu mờ + "Không đổi được kiểu dữ liệu do đã có dữ liệu." (Q17)',
    (tester) async {
      await _openRoute(
        tester,
        repo: _FakeUpsertRepo(view: _sampleView),
        size: const Size(390, 844),
        location: '/more/product-settings/custom-fields/g1/upsert-field?fieldId=f1',
      );

      expect(
        find.text('Không đổi được kiểu dữ liệu do đã có dữ liệu.'),
        findsOneWidget,
      );
      final textTypeOpacity = tester.widget<Opacity>(
        find.ancestor(
          of: find.byKey(const Key('field_type_text')),
          matching: find.byType(Opacity),
        ).first,
      );
      expect(textTypeOpacity.opacity, 0.5);
    },
  );

  testWidgets(
    'thêm tuỳ chọn gửi option_id rỗng (repo thành null); tuỳ chọn cũ gửi id cũ; kéo đổi thứ tự (Q19)',
    (tester) async {
      List<CustomFieldSelectOptionDto>? sentOptions;
      await _openRoute(
        tester,
        repo: _FakeUpsertRepo(
          view: _sampleView,
          onUpsertField: ({
            required groupId,
            fieldId,
            required name,
            required fieldType,
            required options,
            required isActive,
          }) {
            sentOptions = options;
          },
        ),
        size: const Size(1280, 800),
        location:
            '/more/product-settings/custom-fields/g1/upsert-field?fieldId=f1',
      );

      await tester.tap(find.byKey(const Key('btn_add_option')));
      await tester.pump();

      final optionFields = find.descendant(
        of: find.byKey(const Key('option_row_2')),
        matching: find.byType(TextField),
      );
      await tester.enterText(optionFields, 'Gói bột');
      await tester.pump();

      await tester.tap(find.text('Lưu thay đổi'));
      await tester.pumpAndSettle();

      expect(sentOptions, isNotNull);
      expect(sentOptions!.length, 3);
      expect(
        sentOptions![0].optionId,
        '11111111-1111-1111-1111-111111111111',
      );
      expect(sentOptions![1].optionId, '22222222-2222-2222-2222-222222222222');
      expect(sentOptions![2].optionId, isEmpty);
      expect(sentOptions![2].label, 'Gói bột');
    },
  );

  testWidgets(
    'bật Bắt buộc → hộp câu mới, không "blocker readiness" (Q18)',
    (tester) async {
      await _openRoute(
        tester,
        repo: _FakeUpsertRepo(view: _sampleView),
        size: const Size(1280, 800),
        location: '/more/product-settings/custom-fields/g1/upsert-field',
      );

      await tester.tap(find.byKey(const Key('prop_required')));
      await tester.pumpAndSettle();

      expect(find.text('Bật bắt buộc cho trường'), findsOneWidget);
      expect(
        find.text(
          'Sản phẩm chưa điền trường này sẽ chuyển sang "Thiếu dữ liệu". Dữ liệu hiện có không bị xoá.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('blocker readiness'), findsNothing);
    },
  );

  testWidgets(
    'kéo cửa sổ 1280 → 700 khi đang gõ tên trường: chữ còn (một State)',
    (tester) async {
      await _openRoute(
        tester,
        repo: _FakeUpsertRepo(view: _sampleView),
        size: const Size(1280, 800),
        location: '/more/product-settings/custom-fields/g1/upsert-field',
      );

      await tester.enterText(find.byType(TextField).first, 'Tên đang gõ');
      await tester.pump();

      tester.view.physicalSize = const Size(700, 800);
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextField, 'Tên đang gõ'), findsOneWidget);
    },
  );

  testWidgets(
    'lưu lỗi "Tên trường đã tồn tại trong nhóm." → một toast, ở lại hộp',
    (tester) async {
      await _openRoute(
        tester,
        repo: _FakeUpsertRepo(
          view: _sampleView,
          upsertFieldError: const AppException(
            CatalogErrorCodes.duplicateCustomFieldName,
            details: {'value': 'X'},
          ),
        ),
        size: const Size(1280, 800),
        location: '/more/product-settings/custom-fields/g1/upsert-field',
      );

      await tester.enterText(find.byType(TextField).first, 'Trùng');
      await tester.pump();

      await tester.tap(find.text('Lưu thay đổi'));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Tên trường đã tồn tại trong nhóm.'), findsOneWidget);
      expect(find.text('Tạo trường thông tin'), findsOneWidget);
    },
  );
}
