/// Tham số truyền qua route `/partner/:partnerId/contacts/select` (Q16).
class PartnerContactSelectArgs {
  const PartnerContactSelectArgs({
    this.excludePersonPartnerIds = const [],
    this.organizationName,
  });

  final List<String> excludePersonPartnerIds;
  final String? organizationName;
}
