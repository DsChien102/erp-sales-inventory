import 'package:erp/features/catalog/data/models.dart';
import 'package:erp/features/catalog/logic/product_guided_create_state.dart';
import 'package:erp/features/catalog/presentation/utils/product_create_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CustomFieldGroupConfigDto makeGroup(String name, {String groupId = 'g1', String fieldId = 'f1'}) =>
      CustomFieldGroupConfigDto(
        groupId: groupId,
        name: name,
        sortOrder: 0,
        status: CustomFieldConfigStatus.active,
        fieldCount: 1,
        requiredFieldCount: 0,
        fields: [
          CustomFieldDefinitionDto(
            fieldId: fieldId,
            groupId: groupId,
            name: 'Trường 1',
            fieldType: CustomFieldType.text,
            isRequired: false,
            sortOrder: 0,
            status: CustomFieldConfigStatus.active,
          ),
        ],
      );

  group('product_create_view pure helpers', () {
    test('createPercentText gọn', () {
      expect(createPercentText(0.28 * 100), '28');
      expect(createPercentText(12.5), '12,5');
      expect(createPercentText(35), '35');
      expect(createPercentText(14.000000000000002), '14');
      expect(createPercentText(0), '0');
    });

    test('createStepTitles', () {
      expect(
        createStepTitles(const []),
        ['Nhận diện', 'Ảnh', 'Đơn vị cơ sở', 'Giá cơ sở', 'Khung giá bán', 'Ghi chú'],
      );
      expect(
        createStepTitles([makeGroup('Thông tin dược')]).sublist(5),
        ['Thông tin dược', 'Ghi chú'],
      );
    });

    test('isUnitCommitted: đang gõ thì chưa chốt', () {
      expect(isUnitCommitted('h', editing: true), isFalse);
      expect(isUnitCommitted('hộp', editing: false), isTrue);
      expect(isUnitCommitted('  ', editing: false), isFalse);
    });

    test('createSectionStatus như sectionStatus của prototype', () {
      const s = ProductGuidedCreateState(
        name: 'Amoxicillin 500mg',
        baseUnit: 'hộp',
        baseCost: '80,000',
      );
      final st = createSectionStatus(s, unitCommitted: true);
      expect(st[0], const CreateSectionStatus('Amoxicillin 500mg', CreateSectionTone.done));
      expect(st[1], const CreateSectionStatus('Chưa nhập', CreateSectionTone.none));
      expect(st[2], const CreateSectionStatus('hộp', CreateSectionTone.done));
      expect(st[3].text, '80,000 đ');
      expect(st[3].tone, CreateSectionTone.done);
      expect(st[4], const CreateSectionStatus('Giá cửa hàng', CreateSectionTone.none));
      expect(createSectionStatus(s, unitCommitted: false)[3].text, 'Cần đơn vị cơ sở');
      expect(
        createSectionStatus(const ProductGuidedCreateState(), unitCommitted: false)[0].text,
        'Bắt buộc: tên nội bộ',
      );
      expect(
        createSectionStatus(
          const ProductGuidedCreateState(skuError: 'x'),
          unitCommitted: false,
        )[0].tone,
        CreateSectionTone.error,
      );
    });

    test('createSectionStatus nhóm bổ sung lỗi theo từng nhóm', () {
      final g1 = makeGroup('Nhóm 1');
      final g2 = makeGroup('Nhóm 2', groupId: 'g2', fieldId: 'f2');
      final s = ProductGuidedCreateState(
        customFieldGroups: [g1, g2],
        customFieldValidationErrors: const {'f1': 'Trường này là bắt buộc'},
      );
      final st = createSectionStatus(s, unitCommitted: false);
      expect(st[5], const CreateSectionStatus('Cần sửa', CreateSectionTone.error));
      expect(st[6], const CreateSectionStatus('0/1 trường đã điền', CreateSectionTone.none));
    });

    test('createProgressText', () {
      final titles7 = createStepTitles([makeGroup('Thông tin dược')]);
      expect(
        createProgressText(active: 4, titles: titles7),
        (bold: 'Bước 5/7', rest: ' · Tiếp theo: Thông tin dược'),
      );
      expect(
        createProgressText(active: 6, titles: titles7),
        (bold: 'Bước 7/7', rest: ''),
      );
    });
  });
}
