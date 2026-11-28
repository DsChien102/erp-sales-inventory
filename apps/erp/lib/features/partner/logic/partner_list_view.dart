import '../data/models/partner_enums.dart';
import '../data/models/partner_list_item.dart';
import 'partner_list_state.dart';

enum PartnerListEmptyKind { empty, noResult, filtered }

PartnerListEmptyKind partnerListEmptyKind({
  required bool hasQuery,
  required bool isFiltered,
}) {
  if (hasQuery) return PartnerListEmptyKind.noResult;
  if (isFiltered) return PartnerListEmptyKind.filtered;
  return PartnerListEmptyKind.empty;
}

String partnerListHeaderLabel(PartnerListState s, int total) {
  if (s.hasQuery || s.isFiltered) return '$total kết quả phù hợp';
  return 'Danh sách đối tác';
}

String partnerRoleLabel(List<PartnerRoleType> roles) {
  final hasCustomer = roles.contains(PartnerRoleType.customer);
  final hasSupplier = roles.contains(PartnerRoleType.supplier);
  if (hasCustomer && hasSupplier) return 'KH & NCC';
  if (hasCustomer) return 'Khách hàng';
  if (hasSupplier) return 'Nhà cung cấp';
  return '';
}

String partnerItemSubtitle(PartnerListItemDto item) {
  final typeLabel = item.partnerType == PartnerType.person ? 'Cá nhân' : 'Tổ chức';
  final roleLabel = partnerRoleLabel(item.roles);
  if (roleLabel.isEmpty) return typeLabel;
  return '$typeLabel · $roleLabel';
}

String partnerItemMeta(PartnerListItemDto item) {
  final parts = <String>[
    if (item.phone != null && item.phone!.isNotEmpty) item.phone!,
    if (item.taxCode != null && item.taxCode!.isNotEmpty) 'MST ${item.taxCode!}',
  ];
  return parts.join(' · ');
}

String partnerInitials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

List<(String key, String label)> partnerActiveFilterChips(PartnerListState s) {
  final chips = <(String key, String label)>[];
  if (s.roleFilter != null) {
    chips.add((
      'roleFilter',
      switch (s.roleFilter!) {
        PartnerRoleFilter.customer => 'Khách hàng',
        PartnerRoleFilter.supplier => 'Nhà cung cấp',
        PartnerRoleFilter.both => 'KH & NCC',
      },
    ));
  }
  if (s.partnerType != null) {
    chips.add((
      'partnerType',
      switch (s.partnerType!) {
        PartnerType.person => 'Cá nhân',
        PartnerType.organization => 'Tổ chức',
      },
    ));
  }
  if (s.status != null) {
    chips.add((
      'status',
      switch (s.status!) {
        PartnerStatus.active => 'Đang hoạt động',
        PartnerStatus.inactive => 'Ngừng hoạt động',
        PartnerStatus.deleted => 'Đã xóa',
      },
    ));
  }
  if (s.updatedTimeFilter != null) {
    chips.add((
      'updatedTime',
      switch (s.updatedTimeFilter!) {
        PartnerUpdatedTimeFilter.last7Days => '7 ngày gần đây',
        PartnerUpdatedTimeFilter.last30Days => '30 ngày gần đây',
      },
    ));
  }
  return chips;
}
