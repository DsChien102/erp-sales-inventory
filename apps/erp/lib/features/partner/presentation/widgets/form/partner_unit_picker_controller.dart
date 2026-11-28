import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/config/wide_layout.dart';
import 'package:flutter/material.dart';

import '../../data/vn_administrative_unit.dart';
import '../../shared/partner_dialog.dart';
import 'partner_unit_picker_dialog.dart';
import 'partner_unit_picker_sheet.dart';

class VnUnitSelection {
  const VnUnitSelection({required this.province, this.ward});

  final VnAdministrativeUnit province;
  final VnWard? ward;
}

/// Sắp xếp tỉnh / thành theo chữ tiếng Việt bỏ dấu (`VTextNormalizer.normalizeForSearch`),
/// bằng nhau so chuỗi gốc (Q11).
List<VnAdministrativeUnit> sortUnitsVietnamese(
  List<VnAdministrativeUnit> units,
) {
  final sorted = List<VnAdministrativeUnit>.from(units);
  sorted.sort((a, b) {
    final na = VTextNormalizer.normalizeForSearch(a.fullName);
    final nb = VTextNormalizer.normalizeForSearch(b.fullName);
    final cmp = na.compareTo(nb);
    return cmp != 0 ? cmp : a.fullName.compareTo(b.fullName);
  });
  return sorted;
}

List<VnWard> sortWardsVietnamese(List<VnWard> wards) {
  final sorted = List<VnWard>.from(wards);
  sorted.sort((a, b) {
    final na = VTextNormalizer.normalizeForSearch(a.fullName);
    final nb = VTextNormalizer.normalizeForSearch(b.fullName);
    final cmp = na.compareTo(nb);
    return cmp != 0 ? cmp : a.fullName.compareTo(b.fullName);
  });
  return sorted;
}

/// Mở chọn khu vực hành chính: hộp thoại web ≥ 840 hoặc sheet iPhone < 840.
Future<VnUnitSelection?> showPartnerUnitPicker({
  required BuildContext context,
  required List<VnAdministrativeUnit> units,
  String? province,
  String? ward,
  int initialTab = 0,
}) {
  if (isWideLayout(context)) {
    return showPartnerDialog<VnUnitSelection>(
      context: context,
      maxWidth: 640,
      builder: (_) => PartnerUnitPickerDialog(
        units: units,
        initialProvinceName: province,
        initialWardName: ward,
        initialTab: initialTab,
      ),
    );
  }

  return showVAdaptiveSheet<VnUnitSelection>(
    context: context,
    child: PartnerUnitPickerSheet(
      units: units,
      initialProvinceName: province,
      initialWardName: ward,
      initialTab: initialTab,
    ),
  );
}

/// Trạng thái dùng chung cho sheet iPhone và hộp thoại web chọn khu vực (PT-06).
final class PartnerUnitPickerController extends ChangeNotifier {
  PartnerUnitPickerController({
    required List<VnAdministrativeUnit> units,
    String? initialProvinceName,
    String? initialWardName,
    int initialTab = 0,
  }) : _sortedProvinces = sortUnitsVietnamese(units) {
    if (initialProvinceName != null && initialProvinceName.isNotEmpty) {
      for (final unit in _sortedProvinces) {
        if (unit.fullName == initialProvinceName) {
          _selectedProvince = unit;
          break;
        }
      }
    }
    if (_selectedProvince != null &&
        initialWardName != null &&
        initialWardName.isNotEmpty) {
      for (final ward in _selectedProvince!.wards) {
        if (ward.fullName == initialWardName) {
          _selectedWard = ward;
          break;
        }
      }
    }
    _tab = (initialTab == 1 && _selectedProvince != null) ? 1 : 0;
  }

  final List<VnAdministrativeUnit> _sortedProvinces;
  VnAdministrativeUnit? _selectedProvince;
  VnWard? _selectedWard;
  int _tab = 0;
  String _query = '';

  VnAdministrativeUnit? get selectedProvince => _selectedProvince;
  VnWard? get selectedWard => _selectedWard;
  int get tab => _tab;
  String get query => _query;

  List<VnAdministrativeUnit> get filteredProvinces {
    if (_query.isEmpty) return _sortedProvinces;
    final q = VTextNormalizer.normalizeForSearch(_query);
    return _sortedProvinces
        .where((p) => VTextNormalizer.normalizeForSearch(p.fullName).contains(q))
        .toList(growable: false);
  }

  List<VnWard> get filteredWards {
    final province = _selectedProvince;
    if (province == null) return const [];
    final sorted = sortWardsVietnamese(province.wards);
    if (_query.isEmpty) return sorted;
    final q = VTextNormalizer.normalizeForSearch(_query);
    return sorted
        .where((w) => VTextNormalizer.normalizeForSearch(w.fullName).contains(q))
        .toList(growable: false);
  }

  void setTab(int nextTab) {
    if (nextTab == 1 && _selectedProvince == null) return;
    if (_tab == nextTab) return;
    _tab = nextTab;
    _query = '';
    notifyListeners();
  }

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void selectProvince(VnAdministrativeUnit province) {
    _selectedProvince = province;
    if (_selectedWard?.provinceCode != province.code) {
      _selectedWard = null;
    }
    _tab = 1;
    _query = '';
    notifyListeners();
  }

  VnUnitSelection? selectWard(VnWard ward) {
    _selectedWard = ward;
    final province = _selectedProvince;
    if (province == null) return null;
    return VnUnitSelection(province: province, ward: ward);
  }
}
