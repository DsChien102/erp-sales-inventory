import 'package:equatable/equatable.dart';

import '../../data/models.dart';
import '../../logic/product_guided_create_state.dart';
import 'catalog_currency_formatters.dart';

enum CreateSectionTone { none, done, error }

class CreateSectionStatus extends Equatable {
  const CreateSectionStatus(this.text, this.tone);

  final String text;
  final CreateSectionTone tone;

  @override
  List<Object?> get props => [text, tone];
}

List<String> createStepTitles(List<CustomFieldGroupConfigDto> groups) {
  return [
    'Nhận diện',
    'Ảnh',
    'Đơn vị cơ sở',
    'Giá cơ sở',
    'Khung giá bán',
    for (final g in groups) g.name,
    'Ghi chú',
  ];
}

bool isUnitCommitted(String baseUnit, {required bool editing}) {
  return baseUnit.trim().isNotEmpty && !editing;
}

int countFilledCustomFields(
  CustomFieldGroupConfigDto group,
  Map<String, ProductCustomFieldValueInput> values,
) {
  var count = 0;
  for (final field in group.fields) {
    final val = values[field.fieldId];
    if (val != null && !val.isEmpty) {
      count++;
    }
  }
  return count;
}

List<CreateSectionStatus> createSectionStatus(
  ProductGuidedCreateState s, {
  required bool unitCommitted,
}) {
  final identStatus = (s.showValidationErrors && !s.isStep1Valid) || s.hasDuplicateError
      ? const CreateSectionStatus('Cần sửa', CreateSectionTone.error)
      : s.name.trim().isNotEmpty
          ? CreateSectionStatus(s.name.trim(), CreateSectionTone.done)
          : const CreateSectionStatus('Bắt buộc: tên nội bộ', CreateSectionTone.none);

  final imagesStatus = s.imageDrafts.isNotEmpty
      ? CreateSectionStatus('${s.imageDrafts.length} ảnh', CreateSectionTone.done)
      : const CreateSectionStatus('Chưa nhập', CreateSectionTone.none);

  final unitStatus = unitCommitted
      ? CreateSectionStatus(s.baseUnit.trim(), CreateSectionTone.done)
      : const CreateSectionStatus('Chưa nhập', CreateSectionTone.none);

  final CreateSectionStatus costStatus;
  if (!unitCommitted) {
    costStatus = const CreateSectionStatus('Cần đơn vị cơ sở', CreateSectionTone.none);
  } else if (s.showValidationErrors && s.baseCostError != null) {
    costStatus = const CreateSectionStatus('Cần sửa', CreateSectionTone.error);
  } else if (s.baseCost.trim().isNotEmpty) {
    final parsed = parseCatalogCurrencyAmount(s.baseCost);
    costStatus = CreateSectionStatus(
      parsed != null ? formatCatalogCurrency(parsed) : '${s.baseCost.trim()} đ',
      CreateSectionTone.done,
    );
  } else {
    costStatus = const CreateSectionStatus('Chưa nhập', CreateSectionTone.none);
  }

  final CreateSectionStatus priceStatus;
  if (!unitCommitted) {
    priceStatus = const CreateSectionStatus('Cần đơn vị cơ sở', CreateSectionTone.none);
  } else if (s.manualPriceError != null) {
    priceStatus = const CreateSectionStatus('Cần sửa', CreateSectionTone.error);
  } else {
    final label = switch (s.pricingMethod) {
      'customAuto' => 'Tự động riêng',
      'manual' => 'Thủ công',
      _ => 'Giá cửa hàng',
    };
    priceStatus = CreateSectionStatus(label, CreateSectionTone.none);
  }

  final groupStatuses = s.customFieldGroups.map((group) {
    final hasError = group.fields.any((f) => s.customFieldValidationErrors.containsKey(f.fieldId));
    if (hasError) {
      return const CreateSectionStatus('Cần sửa', CreateSectionTone.error);
    }
    final filled = countFilledCustomFields(group, s.customFieldValues);
    return CreateSectionStatus(
      '$filled/${group.fields.length} trường đã điền',
      filled > 0 ? CreateSectionTone.done : CreateSectionTone.none,
    );
  });

  final noteStatus = s.note.trim().isNotEmpty
      ? const CreateSectionStatus('Đã nhập', CreateSectionTone.done)
      : const CreateSectionStatus('Chưa nhập', CreateSectionTone.none);

  return [
    identStatus,
    imagesStatus,
    unitStatus,
    costStatus,
    priceStatus,
    ...groupStatuses,
    noteStatus,
  ];
}

({String bold, String rest}) createProgressText({
  required int active,
  required List<String> titles,
}) {
  final n = titles.length;
  final stepNum = active + 1;
  final bold = 'Bước $stepNum/$n';
  final rest = active < n - 1 ? ' · Tiếp theo: ${titles[active + 1]}' : '';
  return (bold: bold, rest: rest);
}

String createPercentText(double p) {
  final rounded = double.parse(p.toStringAsFixed(2));
  if (rounded == 0) return '0';
  var s = rounded.toStringAsFixed(2);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  return s.replaceAll('.', ',');
}
