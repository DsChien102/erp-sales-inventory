import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:flutter/material.dart';

/// Trạng thái và controller của form người liên hệ (PT-09), giữ trên trang (Q17).
class PartnerContactFormFields {
  PartnerContactFormFields({PartnerContactDto? contact})
    : fullNameController = TextEditingController(text: contact?.displayName ?? ''),
      phoneController = TextEditingController(text: contact?.phone ?? ''),
      emailController = TextEditingController(text: contact?.email ?? ''),
      noteController = TextEditingController(text: contact?.note ?? ''),
      isPrimary = contact?.isPrimary ?? false {
    final initialRole = contact?.contactRole;
    if (initialRole != null && initialRole.isNotEmpty) {
      selectedRole = roleOptions.contains(initialRole) ? initialRole : 'Khác';
    }
  }

  static const List<String> roleOptions = [
    'Chủ đại lý',
    'Quản lý kinh doanh',
    'Kế toán',
    'Nhân viên mua hàng',
    'Giao nhận',
    'Phụ trách công nợ',
    'Khác',
  ];

  final TextEditingController fullNameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController noteController;

  final FocusNode fullNameFocusNode = FocusNode();
  final FocusNode phoneFocusNode = FocusNode();
  final FocusNode roleFocusNode = FocusNode();
  final FocusNode emailFocusNode = FocusNode();

  final GlobalKey fullNameFieldKey = GlobalKey();
  final GlobalKey phoneFieldKey = GlobalKey();
  final GlobalKey roleFieldKey = GlobalKey();
  final GlobalKey emailFieldKey = GlobalKey();

  String? selectedRole;
  bool isPrimary = false;

  String? fullNameError;
  String? phoneError;
  String? roleError;
  String? emailError;

  final _PublicNotifier _roleNotifier = _PublicNotifier();

  void notifyRoleChanged() => _roleNotifier.notify();

  Listenable get summaryListenable => Listenable.merge([
    fullNameController,
    phoneController,
    _roleNotifier,
  ]);

  String? get missingNeedText {
    final miss = <String>[
      if (fullNameController.text.trim().isEmpty) 'họ và tên',
      if (selectedRole == null || selectedRole!.isEmpty) 'vai trò',
      if (phoneController.text.trim().isEmpty) 'SĐT chính',
    ];
    if (miss.isEmpty) return null;
    return 'Cần có để lưu: ${miss.join(', ')}';
  }

  void applyContactIfEmpty(PartnerContactDto? contact, PartnerDetailDto? personDetail) {
    if (fullNameController.text.isEmpty) {
      fullNameController.text =
          contact?.displayName ?? personDetail?.personProfile?.fullName ?? '';
    }
    if (phoneController.text.isEmpty) {
      phoneController.text =
          contact?.phone ?? personDetail?.personProfile?.phone ?? '';
    }
    if (emailController.text.isEmpty) {
      emailController.text =
          contact?.email ?? personDetail?.personProfile?.email ?? '';
    }
    if (noteController.text.isEmpty) {
      noteController.text =
          contact?.note ?? personDetail?.personProfile?.note ?? '';
    }
    if (selectedRole == null && contact?.contactRole != null && contact!.contactRole!.isNotEmpty) {
      selectedRole = roleOptions.contains(contact.contactRole)
          ? contact.contactRole
          : 'Khác';
    }
  }

  bool validateAndFocus() {
    final fullName = fullNameController.text.trim();
    fullNameError = fullName.isEmpty ? 'Vui lòng nhập họ tên' : null;

    final role = selectedRole;
    roleError = (role == null || role.isEmpty) ? 'Vui lòng chọn vai trò' : null;

    final phone = phoneController.text.trim();
    phoneError = VPhoneValidator.validate(phone, isRequired: true);

    final email = emailController.text.trim();
    emailError = VEmailValidator.validate(email, isRequired: false);

    final firstInvalid = <(String?, GlobalKey, FocusNode)>[
      (fullNameError, fullNameFieldKey, fullNameFocusNode),
      (roleError, roleFieldKey, roleFocusNode),
      (phoneError, phoneFieldKey, phoneFocusNode),
      (emailError, emailFieldKey, emailFocusNode),
    ].where((entry) => entry.$1 != null).firstOrNull;

    if (firstInvalid != null) {
      final ctx = firstInvalid.$2.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 200),
          alignment: 0.15,
        );
      }
      firstInvalid.$3.requestFocus();
      return false;
    }

    return true;
  }

  void dispose() {
    fullNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    noteController.dispose();
    fullNameFocusNode.dispose();
    phoneFocusNode.dispose();
    roleFocusNode.dispose();
    emailFocusNode.dispose();
    _roleNotifier.dispose();
  }
}

class _PublicNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}
