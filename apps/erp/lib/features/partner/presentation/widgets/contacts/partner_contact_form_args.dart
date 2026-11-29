import 'package:erp/features/partner/data/models/partner_models.dart';

/// Tham số truyền qua route `/partner/:partnerId/contacts/new` và `/…/:contactId/edit`
/// (Q5, Q6: dòng phụ / cột tóm tắt cần tên tổ chức mà route không có).
class PartnerContactFormArgs {
  const PartnerContactFormArgs({this.contact, this.organizationName});

  final PartnerContactDto? contact;
  final String? organizationName;

  /// Đọc `extra` của route: nhận [PartnerContactFormArgs], [PartnerContactDto] (dạng cũ) hoặc `null`.
  static PartnerContactFormArgs fromExtra(Object? extra) => switch (extra) {
    PartnerContactFormArgs a => a,
    PartnerContactDto c => PartnerContactFormArgs(contact: c),
    _ => const PartnerContactFormArgs(),
  };
}
