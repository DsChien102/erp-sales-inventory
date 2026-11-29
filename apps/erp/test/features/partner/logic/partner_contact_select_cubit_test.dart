import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/logic/partner_contact_select_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_partner_repository.dart';

class _SelectFakeRepo extends FakePartnerRepository {
  PartnerType? lastPartnerType;
  PartnerStatus? lastStatus;
  String? lastQuery;
  int? lastLimit;
  bool shouldThrow = false;
  List<PartnerListItemDto> itemsToReturn = const [
    PartnerListItemDto(
      partnerId: 'p-1',
      partnerType: PartnerType.person,
      status: PartnerStatus.active,
      displayName: 'Nguyễn Văn A',
      roles: [PartnerRoleType.customer],
      phone: '0901111111',
    ),
    PartnerListItemDto(
      partnerId: 'p-2',
      partnerType: PartnerType.person,
      status: PartnerStatus.active,
      displayName: 'Trần Thị B',
      roles: [PartnerRoleType.customer],
      phone: '0902222222',
    ),
    PartnerListItemDto(
      partnerId: 'p-3',
      partnerType: PartnerType.person,
      status: PartnerStatus.active,
      displayName: 'Lê Văn C',
      roles: [PartnerRoleType.customer],
      phone: '0903333333',
    ),
  ];

  @override
  Future<PartnerSearchResultDto> search({
    String? query,
    PartnerType? partnerType,
    PartnerRoleType? role,
    bool requireBothRoles = false,
    bool requireAnyRole = false,
    PartnerStatus? status,
    int? updatedWithinDays,
    int page = 1,
    int limit = 20,
    String? sort,
  }) async {
    calls.add('search');
    lastQuery = query;
    lastPartnerType = partnerType;
    lastStatus = status;
    lastLimit = limit;
    if (shouldThrow) {
      throw const AppException('NETWORK_ERROR');
    }
    return PartnerSearchResultDto(
      items: itemsToReturn,
      page: page,
      limit: limit,
      total: itemsToReturn.length,
    );
  }
}

void main() {
  test('load filters excluded ids and keeps only active persons query', () async {
    final repo = _SelectFakeRepo();
    final cubit = PartnerContactSelectCubit(
      repository: repo,
      excludePersonPartnerIds: const ['p-2'],
    );
    addTearDown(cubit.close);

    await cubit.load();

    expect(repo.lastPartnerType, PartnerType.person);
    expect(repo.lastStatus, PartnerStatus.active);
    expect(repo.lastLimit, 30);
    expect(cubit.state.items.map((e) => e.partnerId).toList(), ['p-1', 'p-3']);
    expect(cubit.state.isLoading, isFalse);
    expect(cubit.state.errorMessage, isNull);
  });

  test('new search keeps selections still in results', () async {
    final repo = _SelectFakeRepo();
    final cubit = PartnerContactSelectCubit(repository: repo);
    addTearDown(cubit.close);

    await cubit.load();
    cubit.toggle('p-1');
    cubit.toggle('p-2');
    expect(cubit.state.selectedIds, {'p-1', 'p-2'});

    repo.itemsToReturn = const [
      PartnerListItemDto(
        partnerId: 'p-1',
        partnerType: PartnerType.person,
        status: PartnerStatus.active,
        displayName: 'Nguyễn Văn A',
        roles: [PartnerRoleType.customer],
        phone: '0901111111',
      ),
    ];
    await cubit.load('Nguyễn');

    expect(repo.lastQuery, 'Nguyễn');
    expect(cubit.state.selectedIds, {'p-1'});
  });

  test('error sets message; retry reloads', () async {
    final repo = _SelectFakeRepo()..shouldThrow = true;
    final cubit = PartnerContactSelectCubit(repository: repo);
    addTearDown(cubit.close);

    await cubit.load();
    expect(cubit.state.errorMessage, isNotNull);
    expect(cubit.state.isLoading, isFalse);

    repo.shouldThrow = false;
    await cubit.retry();
    expect(cubit.state.errorMessage, isNull);
    expect(cubit.state.items, hasLength(3));
  });
}
