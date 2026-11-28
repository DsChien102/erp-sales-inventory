import 'package:erp/core/validation/tax_code.dart' as core;
import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';

import 'partner_create_state.dart';

/// Local form validation for create/edit partner draft.
abstract final class PartnerCreateFormValidator {
  static const List<String> fieldOrder = [
    'roles',
    'fullName',
    'organizationName',
    'phone',
    'secondaryPhone',
    'email',
    'primaryContactName',
    'primaryContactPhone',
    'primaryContactSecondaryPhone',
    'primaryContactEmail',
    'taxCode',
    'invoiceEmail',
  ];

  static String? firstErrorField(Map<String, String> errors) {
    for (final key in fieldOrder) {
      if (errors.containsKey(key)) return key;
    }
    return null;
  }

  static Map<String, String> validateAll(PartnerCreateState state) {
    final errors = <String, String>{};
    if (state.roles.isEmpty) {
      errors['roles'] = 'Vui lòng chọn vai trò giao dịch';
    }
    if (state.partnerType == PartnerType.person && state.fullName.trim().isEmpty) {
      errors['fullName'] = 'Vui lòng nhập họ và tên';
    }
    if (state.partnerType == PartnerType.organization &&
        state.organizationName.trim().isEmpty) {
      errors['organizationName'] = 'Vui lòng nhập tên tổ chức';
    }
    validatePhone(state.phone, 'phone', errors, required: true);
    validatePhone(state.secondaryPhone, 'secondaryPhone', errors);
    validateEmail(state.email, 'email', errors);

    if (state.sections.contains(PartnerCreateSection.primaryContact) &&
        state.primaryContactEnabled) {
      if (state.primaryContactName.trim().isEmpty) {
        errors['primaryContactName'] = 'Vui lòng nhập họ và tên người liên hệ';
      }
      validatePhone(
        state.primaryContactPhone,
        'primaryContactPhone',
        errors,
        required: true,
      );
      validatePhone(
        state.primaryContactSecondaryPhone,
        'primaryContactSecondaryPhone',
        errors,
      );
      validateEmail(
        state.primaryContactEmail,
        'primaryContactEmail',
        errors,
      );
    }

    if (!isValidTaxCode(state.taxCode)) {
      errors['taxCode'] = taxCodeInvalid;
    }
    validateEmail(state.invoiceEmail, 'invoiceEmail', errors);
    return errors;
  }

  static void validatePhone(
    String value,
    String key,
    Map<String, String> errors, {
    bool required = false,
  }) {
    final error = VPhoneValidator.validate(value, isRequired: required);
    if (error != null) errors[key] = error;
  }

  static void validateEmail(
    String value,
    String key,
    Map<String, String> errors,
  ) {
    final error = VEmailValidator.validate(value, isRequired: false);
    if (error != null) errors[key] = error;
  }

  static String digitsOnly(String value) => value.replaceAll(RegExp(r'\D'), '');

  static const taxCodeInvalid = 'MST phải có 10 số, 12 số hoặc dạng 10-3 số';

  /// Strips whitespace; 13 digits typed without separator become `10-3`.
  static String normalizeTaxCode(String value) => core.compactTaxCodeInput(value);

  /// Empty is valid (tax code is optional at this layer). Cùng quy tắc MST với IAM.
  static bool isValidTaxCode(String value) {
    final normalized = normalizeTaxCode(value);
    return normalized.isEmpty || core.isValidTaxCode(normalized);
  }
}
