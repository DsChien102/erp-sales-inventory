import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/logic/partner_list_state.dart';
import 'package:erp/features/partner/logic/partner_list_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('activeFilterCount counts role from quick chip', () {
    const base = PartnerListLoaded(
      items: [],
      total: 0,
      hasReachedMax: true,
      roleFilter: PartnerRoleFilter.customer,
    );
    expect(base.activeFilterCount, 1);
    expect(base.isFiltered, isTrue);

    const all = PartnerListLoaded(
      items: [],
      total: 0,
      hasReachedMax: true,
      roleFilter: PartnerRoleFilter.both,
      partnerType: PartnerType.organization,
      status: PartnerStatus.active,
      updatedTimeFilter: PartnerUpdatedTimeFilter.last7Days,
    );
    expect(all.activeFilterCount, 4);
    expect(PartnerFilterSelection.of(all).count, 4);
  });

  test('empty kind: query -> noResult; filters only -> filtered; none -> empty', () {
    expect(
      partnerListEmptyKind(hasQuery: true, isFiltered: false),
      PartnerListEmptyKind.noResult,
    );
    expect(
      partnerListEmptyKind(hasQuery: true, isFiltered: true),
      PartnerListEmptyKind.noResult,
    );
    expect(
      partnerListEmptyKind(hasQuery: false, isFiltered: true),
      PartnerListEmptyKind.filtered,
    );
    expect(
      partnerListEmptyKind(hasQuery: false, isFiltered: false),
      PartnerListEmptyKind.empty,
    );
  });

  test('header label', () {
    const plain = PartnerListLoaded(items: [], total: 3, hasReachedMax: true);
    expect(partnerListHeaderLabel(plain, 3), 'Danh sách đối tác');

    const clearedQuery = PartnerListLoaded(
      items: [],
      total: 3,
      hasReachedMax: true,
      query: '',
    );
    expect(partnerListHeaderLabel(clearedQuery, 3), 'Danh sách đối tác');

    const filtered = PartnerListLoaded(
      items: [],
      total: 3,
      hasReachedMax: true,
      roleFilter: PartnerRoleFilter.customer,
    );
    expect(partnerListHeaderLabel(filtered, 3), '3 kết quả phù hợp');

    const searched = PartnerListLoaded(
      items: [],
      total: 5,
      hasReachedMax: true,
      query: 'An',
    );
    expect(partnerListHeaderLabel(searched, 5), '5 kết quả phù hợp');
  });

  test('meta joins phone and tax code', () {
    const both = PartnerListItemDto(
      partnerId: '1',
      displayName: 'A',
      partnerType: PartnerType.organization,
      status: PartnerStatus.active,
      roles: [PartnerRoleType.customer],
      phone: '0912 345 678',
      taxCode: '0312345678',
    );
    expect(partnerItemMeta(both), '0912 345 678 · MST 0312345678');

    const taxOnly = PartnerListItemDto(
      partnerId: '2',
      displayName: 'B',
      partnerType: PartnerType.organization,
      status: PartnerStatus.active,
      roles: [PartnerRoleType.customer],
      taxCode: '0312345678',
    );
    expect(partnerItemMeta(taxOnly), 'MST 0312345678');

    const none = PartnerListItemDto(
      partnerId: '3',
      displayName: 'C',
      partnerType: PartnerType.person,
      status: PartnerStatus.active,
      roles: [PartnerRoleType.customer],
    );
    expect(partnerItemMeta(none), '');
  });

  test('initials', () {
    expect(partnerInitials('Công ty TNHH Thú y An Phát'), 'CP');
    expect(partnerInitials('Mai'), 'M');
    expect(partnerInitials(''), '?');
    expect(partnerInitials('   '), '?');
    expect(partnerInitials('đại lý minh tâm'), 'ĐT');
  });

  test('active chips labels and keys', () {
    const state = PartnerListLoaded(
      items: [],
      total: 0,
      hasReachedMax: true,
      roleFilter: PartnerRoleFilter.customer,
      partnerType: PartnerType.organization,
      status: PartnerStatus.active,
      updatedTimeFilter: PartnerUpdatedTimeFilter.last7Days,
    );

    final chips = partnerActiveFilterChips(state);
    expect(chips.map((e) => e.$2).toList(), [
      'Khách hàng',
      'Tổ chức',
      'Đang hoạt động',
      '7 ngày gần đây',
    ]);
    expect(chips.map((e) => e.$1).toList(), [
      'roleFilter',
      'partnerType',
      'status',
      'updatedTime',
    ]);
  });
}
