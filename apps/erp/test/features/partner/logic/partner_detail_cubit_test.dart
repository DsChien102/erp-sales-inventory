import 'dart:async';

import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/logic/partner_detail_cubit.dart';
import 'package:erp/features/partner/logic/partner_detail_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/scripted_partner_repository.dart';

PartnerDetailDto _dto(String name) => PartnerDetailDto(
  partnerId: 'p-1',
  partnerType: PartnerType.person,
  status: PartnerStatus.active,
  displayName: name,
  roles: const [PartnerRoleType.customer],
  availableActions: const [],
  expectedVersion: 1,
);

void main() {
  test('refresh keeps the loaded state until the new detail arrives (R11)', () async {
    Completer<PartnerDetailDto>? pending;
    final repo = ScriptedPartnerRepository(
      onCall: (m, _) => m == 'getDetail' ? (pending?.future ?? _dto('Cũ')) : null,
    );
    final cubit = PartnerDetailCubit(repository: repo);
    await cubit.loadDetail('p-1');
    expect(cubit.state, isA<PartnerDetailLoaded>());

    final states = <PartnerDetailState>[];
    final sub = cubit.stream.listen(states.add);
    pending = Completer<PartnerDetailDto>();
    final done = cubit.refresh('p-1');
    await Future<void>.delayed(Duration.zero);
    expect(states, isEmpty);
    expect((cubit.state as PartnerDetailLoaded).dto.displayName, 'Cũ');

    pending.complete(_dto('Mới'));
    await done;
    await Future<void>.delayed(Duration.zero);
    expect(states.single, isA<PartnerDetailLoaded>());
    expect((cubit.state as PartnerDetailLoaded).dto.displayName, 'Mới');
    await sub.cancel();
    await cubit.close();
  });

  test('refresh before the first load behaves like loadDetail', () async {
    final repo = ScriptedPartnerRepository(
      onCall: (m, _) => m == 'getDetail' ? _dto('A') : null,
    );
    final cubit = PartnerDetailCubit(repository: repo);
    final states = <PartnerDetailState>[];
    final sub = cubit.stream.listen(states.add);
    await cubit.refresh('p-1');
    await Future<void>.delayed(Duration.zero);
    expect(states.first, isA<PartnerDetailLoading>());
    expect(states.last, isA<PartnerDetailLoaded>());
    await sub.cancel();
    await cubit.close();
  });
}
