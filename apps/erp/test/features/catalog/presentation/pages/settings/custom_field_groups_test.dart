import 'package:erp/core/di/injection.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/catalog/data/custom_field_repository.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/presentation/pages/settings/product_settings_cubits.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/catalog_router_harness.dart';

class _FakeCfgRepo extends Fake implements CustomFieldRepository {
  _FakeCfgRepo({
    required this.view,
    this.loadError,
    this.reorderError,
    this.onReorderGroups,
    this.onInitTemplate,
  });

  CustomFieldConfigViewDto view;
  Object? loadError;
  Object? reorderError;
  final void Function(List<String>)? onReorderGroups;
  final VoidCallback? onInitTemplate;

  @override
  Future<CustomFieldConfigViewDto> listConfig() async {
    if (loadError != null) throw loadError!;
    return view;
  }

  @override
  Future<void> reorderGroups(List<String> orderedGroupIds) async {
    if (reorderError != null) throw reorderError!;
    onReorderGroups?.call(orderedGroupIds);
  }

  @override
  Future<void> reorderFields({
    required String groupId,
    required List<String> orderedFieldIds,
  }) async {
    if (reorderError != null) throw reorderError!;
  }

  @override
  Future<void> initializeTemplate({String? templateId}) async {
    onInitTemplate?.call();
  }
}

const _sampleView = CustomFieldConfigViewDto(
  groups: [
    CustomFieldGroupConfigDto(
      groupId: 'g1',
      name: 'Thông tin dược',
      iconKey: '💊',
      sortOrder: 0,
      status: CustomFieldConfigStatus.active,
      fieldCount: 4,
      requiredFieldCount: 1,
      fields: [
        CustomFieldDefinitionDto(
          fieldId: 'f1',
          groupId: 'g1',
          name: 'Dạng bào chế',
          fieldType: CustomFieldType.singleSelect,
          options: [],
          isRequired: true,
          isSearchable: true,
          isFilterable: true,
          displayOnList: true,
          sortOrder: 0,
          status: CustomFieldConfigStatus.active,
          hasProductValues: false,
        ),
      ],
    ),
    CustomFieldGroupConfigDto(
      groupId: 'g2',
      name: 'Dinh dưỡng',
      iconKey: '🥛',
      sortOrder: 1,
      status: CustomFieldConfigStatus.active,
      fieldCount: 3,
      requiredFieldCount: 0,
      fields: [],
    ),
    CustomFieldGroupConfigDto(
      groupId: 'g3',
      name: 'Quy cách cũ',
      iconKey: '📦',
      sortOrder: 2,
      status: CustomFieldConfigStatus.inactive,
      fieldCount: 2,
      requiredFieldCount: 1,
      fields: [],
    ),
  ],
);

Future<void> _openWithRepo(
  WidgetTester tester, {
  required _FakeCfgRepo repo,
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
    'iPhone: hai phần "Đang dùng (2)" / "Tạm tắt (1)", nhóm tạm tắt không tay kéo',
    (tester) async {
      await _openWithRepo(
        tester,
        repo: _FakeCfgRepo(view: _sampleView),
        size: const Size(390, 844),
        location: '/more/product-settings/custom-fields',
      );

      expect(find.text('Đang dùng (2)'), findsOneWidget);
      expect(find.text('Tạm tắt (1)'), findsOneWidget);
      expect(find.byType(ReorderableDragStartListener), findsNWidgets(2));
    },
  );

  testWidgets(
    'iPhone: kéo nhóm 2 lên đầu → reorderGroups gọi với đủ id (Q9)',
    (tester) async {
      List<String>? reorderedIds;
      await _openWithRepo(
        tester,
        repo: _FakeCfgRepo(
          view: _sampleView,
          onReorderGroups: (ids) => reorderedIds = ids,
        ),
        size: const Size(390, 844),
        location: '/more/product-settings/custom-fields',
      );

      final dragHandle = find.byType(ReorderableDragStartListener).first;
      await tester.timedDrag(
        dragHandle,
        const Offset(0, 70),
        const Duration(milliseconds: 300),
      );
      await tester.pumpAndSettle();

      expect(reorderedIds, ['g2', 'g1', 'g3']);
    },
  );

  testWidgets(
    'web: bảng Nhóm · Trường · Trạng thái; "4 trường • 1 bắt buộc"; VBadge Tạm tắt',
    (tester) async {
      await _openWithRepo(
        tester,
        repo: _FakeCfgRepo(view: _sampleView),
        size: const Size(1280, 800),
        location: '/more/product-settings/custom-fields',
      );

      expect(find.text('Nhóm'), findsOneWidget);
      expect(find.text('Trường'), findsOneWidget);
      expect(find.text('Trạng thái'), findsOneWidget);
      expect(find.text('4 trường • 1 bắt buộc'), findsOneWidget);
      expect(find.text('Tạm tắt'), findsOneWidget);
    },
  );

  testWidgets(
    'lỗi tải lần đầu: "Thử lại", không "Tạo mẫu mặc định", không toast (Q10)',
    (tester) async {
      await _openWithRepo(
        tester,
        repo: _FakeCfgRepo(
          view: const CustomFieldConfigViewDto(groups: []),
          loadError: const AppException(AppErrorCode.network),
        ),
        size: const Size(1280, 800),
        location: '/more/product-settings/custom-fields',
      );

      expect(find.byKey(const Key('btn_settings_retry')), findsOneWidget);
      expect(find.byKey(const Key('btn_init_template')), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    },
  );

  testWidgets(
    'rỗng: Tạo mẫu mặc định → initializeTemplate',
    (tester) async {
      var called = false;
      await _openWithRepo(
        tester,
        repo: _FakeCfgRepo(
          view: const CustomFieldConfigViewDto(groups: []),
          onInitTemplate: () => called = true,
        ),
        size: const Size(1280, 800),
        location: '/more/product-settings/custom-fields',
      );

      await tester.tap(find.byKey(const Key('btn_init_template')));
      await tester.pumpAndSettle();
      expect(called, isTrue);
    },
  );

  testWidgets(
    'web chi tiết: cột Kiểu "Tuỳ chọn" (không "Single select"), chip Bắt buộc / Lọc / Hiển thị (Q12, Q14)',
    (tester) async {
      await _openWithRepo(
        tester,
        repo: _FakeCfgRepo(view: _sampleView),
        size: const Size(1280, 800),
        location: '/more/product-settings/custom-fields/g1',
      );

      expect(find.text('Tuỳ chọn'), findsOneWidget);
      expect(find.text('Single select'), findsNothing);
      expect(find.text('Bắt buộc'), findsOneWidget);
      expect(find.text('Tìm kiếm'), findsOneWidget);
      expect(find.text('Lọc'), findsOneWidget);
      expect(find.text('Hiển thị'), findsOneWidget);
    },
  );

  testWidgets(
    'web chi tiết 900: không cột Thuộc tính',
    (tester) async {
      await _openWithRepo(
        tester,
        repo: _FakeCfgRepo(view: _sampleView),
        size: const Size(900, 800),
        location: '/more/product-settings/custom-fields/g1',
      );

      expect(find.text('Thuộc tính'), findsNothing);
      expect(find.text('Tên trường'), findsOneWidget);
      expect(find.text('Kiểu'), findsOneWidget);
    },
  );

  for (final size in [const Size(1280, 800), const Size(390, 844)]) {
    testWidgets(
      'rỗng (${size.width.toInt()}): đúng một btn_add_field (Q12, Q13)',
      (tester) async {
        await _openWithRepo(
          tester,
          repo: _FakeCfgRepo(view: _sampleView),
          size: size,
          location: '/more/product-settings/custom-fields/g2',
        );
        expect(find.byKey(const Key('btn_add_field')), findsOneWidget);
      },
    );
  }

  testWidgets(
    'lỗi sắp xếp: một SnackBar dù SP-15 và SP-16 cùng gắn (Q3)',
    (tester) async {
      // Thêm 1 trường nữa để kéo được trên SP-16
      const twoFieldsView = CustomFieldConfigViewDto(
        groups: [
          CustomFieldGroupConfigDto(
            groupId: 'g1',
            name: 'Thông tin dược',
            iconKey: '💊',
            sortOrder: 0,
            status: CustomFieldConfigStatus.active,
            fieldCount: 2,
            requiredFieldCount: 1,
            fields: [
              CustomFieldDefinitionDto(
                fieldId: 'f1',
                groupId: 'g1',
                name: 'Dạng bào chế',
                fieldType: CustomFieldType.singleSelect,
                options: [],
                isRequired: true,
                isSearchable: true,
                isFilterable: true,
                displayOnList: true,
                sortOrder: 0,
                status: CustomFieldConfigStatus.active,
                hasProductValues: false,
              ),
              CustomFieldDefinitionDto(
                fieldId: 'f2',
                groupId: 'g1',
                name: 'Hàm lượng',
                fieldType: CustomFieldType.number,
                options: [],
                isRequired: false,
                isSearchable: false,
                isFilterable: false,
                displayOnList: false,
                sortOrder: 1,
                status: CustomFieldConfigStatus.active,
                hasProductValues: false,
              ),
            ],
          ),
        ],
      );

      await _openWithRepo(
        tester,
        repo: _FakeCfgRepo(
          view: twoFieldsView,
          reorderError: const AppException(AppErrorCode.network),
        ),
        size: const Size(390, 844),
        location: '/more/product-settings/custom-fields',
      );

      await tester.tap(find.byKey(const Key('group_row_g1')));
      await tester.pumpAndSettle();

      final dragHandle = find.byType(ReorderableDragStartListener).first;
      await tester.timedDrag(
        dragHandle,
        const Offset(0, 80),
        const Duration(milliseconds: 300),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
    },
  );
}
