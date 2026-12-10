import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/catalog/data/custom_field_repository.dart';
import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/logic/custom_field_config_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

final class _MockCustomFieldRepository extends Fake implements CustomFieldRepository {
  _MockCustomFieldRepository({
    this.onListConfig,
    this.onUpsertGroup,
    this.onUpsertField,
    this.onConfigureAttributes,
    this.onReorderGroups,
  });

  final Future<CustomFieldConfigViewDto> Function()? onListConfig;
  final Future<void> Function({
    String? groupId,
    required String name,
    String? iconKey,
    bool isActive,
  })? onUpsertGroup;
  final Future<CustomFieldDefinitionDto> Function({
    required String groupId,
    String? fieldId,
    required String name,
    required CustomFieldType fieldType,
    List<CustomFieldSelectOptionDto> options,
    bool isActive,
  })? onUpsertField;
  final Future<void> Function({
    required String fieldId,
    required bool isRequired,
    required bool isSearchable,
    required bool isFilterable,
    required bool displayOnList,
  })? onConfigureAttributes;
  final Future<void> Function(List<String> orderedGroupIds)? onReorderGroups;

  @override
  Future<CustomFieldConfigViewDto> listConfig() async {
    if (onListConfig != null) {
      return onListConfig!();
    }
    return const CustomFieldConfigViewDto(groups: []);
  }

  @override
  Future<void> reorderGroups(List<String> orderedGroupIds) async {
    if (onReorderGroups != null) {
      return onReorderGroups!(orderedGroupIds);
    }
  }

  @override
  Future<void> upsertGroup({
    String? groupId,
    required String name,
    String? iconKey,
    bool isActive = true,
  }) async {
    if (onUpsertGroup != null) {
      return onUpsertGroup!(
        groupId: groupId,
        name: name,
        iconKey: iconKey,
        isActive: isActive,
      );
    }
    throw UnimplementedError();
  }

  @override
  Future<CustomFieldDefinitionDto> upsertField({
    required String groupId,
    String? fieldId,
    required String name,
    required CustomFieldType fieldType,
    List<CustomFieldSelectOptionDto> options = const [],
    bool isActive = true,
  }) async {
    if (onUpsertField != null) {
      return onUpsertField!(
        groupId: groupId,
        fieldId: fieldId,
        name: name,
        fieldType: fieldType,
        options: options,
        isActive: isActive,
      );
    }
    throw UnimplementedError();
  }

  @override
  Future<void> configureAttributes({
    required String fieldId,
    required bool isRequired,
    required bool isSearchable,
    required bool isFilterable,
    required bool displayOnList,
  }) async {
    if (onConfigureAttributes != null) {
      return onConfigureAttributes!(
        fieldId: fieldId,
        isRequired: isRequired,
        isSearchable: isSearchable,
        isFilterable: isFilterable,
        displayOnList: displayOnList,
      );
    }
    throw UnimplementedError();
  }
}

void main() {
  group('CustomFieldConfigCubit', () {
    test('1. upsertField for new field passes new result.fieldId to configureAttributes', () async {
      String? configuredFieldId;
      final repo = _MockCustomFieldRepository(
        onUpsertField: ({
          required groupId,
          fieldId,
          required name,
          required fieldType,
          options = const [],
          isActive = true,
        }) async {
          return const CustomFieldDefinitionDto(
            fieldId: 'field-new-uuid',
            groupId: 'group-1',
            name: 'Thời gian bảo quản',
            fieldType: CustomFieldType.text,
            isRequired: false,
            isSearchable: false,
            isFilterable: false,
            displayOnList: false,
            sortOrder: 0,
            status: CustomFieldConfigStatus.active,
            hasProductValues: false,
          );
        },
        onConfigureAttributes: ({
          required fieldId,
          required isRequired,
          required isSearchable,
          required isFilterable,
          required displayOnList,
        }) async {
          configuredFieldId = fieldId;
        },
      );

      final cubit = CustomFieldConfigCubit(customFieldRepository: repo);

      final err = await cubit.upsertField(
        groupId: 'group-1',
        name: 'Thời gian bảo quản',
        fieldType: CustomFieldType.text,
        isRequired: true,
        displayOnList: true,
        isSearchable: true,
        isFilterable: false,
      );

      expect(err, isNull);
      expect(configuredFieldId, 'field-new-uuid');
    });

    test('2. upsertGroup trả câu lỗi, không đặt actionError (Q11)', () async {
      final repo = _MockCustomFieldRepository(
        onUpsertGroup: ({groupId, required name, iconKey, isActive = true}) async {
          throw const AppException(
            CatalogErrorCodes.duplicateCustomFieldGroupName,
            details: {'value': 'Thông tin chung'},
          );
        },
      );

      final cubit = CustomFieldConfigCubit(customFieldRepository: repo);

      final err = await cubit.upsertGroup(name: 'Thông tin chung');

      expect(err, 'Tên nhóm đã tồn tại.');
      expect(cubit.state.actionError, isNull);
    });

    test('3. reorderGroups nhận thứ tự phần Đang dùng, nối nhóm tạm tắt (Q9)', () async {
      List<String>? sentIds;
      final repo = _MockCustomFieldRepository(
        onListConfig: () async => const CustomFieldConfigViewDto(
          groups: [
            CustomFieldGroupConfigDto(
              groupId: 'a',
              name: 'A',
              sortOrder: 0,
              status: CustomFieldConfigStatus.active,
            ),
            CustomFieldGroupConfigDto(
              groupId: 'b',
              name: 'B',
              sortOrder: 1,
              status: CustomFieldConfigStatus.inactive,
            ),
            CustomFieldGroupConfigDto(
              groupId: 'c',
              name: 'C',
              sortOrder: 2,
              status: CustomFieldConfigStatus.active,
            ),
          ],
        ),
        onReorderGroups: (ids) async {
          sentIds = ids;
        },
      );

      final cubit = CustomFieldConfigCubit(customFieldRepository: repo);
      await cubit.loadGroups();
      await cubit.reorderGroups(['c', 'a']);

      expect(sentIds, ['c', 'a', 'b']);
      expect(cubit.state.groups.map((g) => g.groupId).toList(), ['c', 'a', 'b']);
    });

    test('4. loadGroups lỗi lần đầu → loadError, không actionError (Q10, Q11)', () async {
      final repo = _MockCustomFieldRepository(
        onListConfig: () async {
          throw const AppException(AppErrorCode.network);
        },
      );

      final cubit = CustomFieldConfigCubit(customFieldRepository: repo);
      await cubit.loadGroups();

      expect(cubit.state.loaded, isFalse);
      expect(cubit.state.loadError, isNotNull);
      expect(cubit.state.loadErrorRetryable, isTrue);
      expect(cubit.state.actionError, isNull);
    });

    test('5. loadGroups lỗi khi đã có nhóm → giữ groups, actionError (Q11)', () async {
      var shouldFail = false;
      final repo = _MockCustomFieldRepository(
        onListConfig: () async {
          if (shouldFail) {
            throw const AppException(AppErrorCode.network);
          }
          return const CustomFieldConfigViewDto(
            groups: [
              CustomFieldGroupConfigDto(groupId: 'a', name: 'A'),
            ],
          );
        },
      );

      final cubit = CustomFieldConfigCubit(customFieldRepository: repo);
      await cubit.loadGroups();
      shouldFail = true;
      await cubit.loadGroups();

      expect(cubit.state.loaded, isTrue);
      expect(cubit.state.groups.length, 1);
      expect(cubit.state.loadError, isNull);
      expect(cubit.state.actionError, isNotNull);
    });
  });
}
