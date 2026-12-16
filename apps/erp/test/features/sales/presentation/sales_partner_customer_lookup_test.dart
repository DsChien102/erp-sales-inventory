import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:erp/features/sales/presentation/lookups/sales_partner_customer_lookup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../partner/support/scripted_partner_repository.dart';

void main() {
  tearDown(() async {
    await GetIt.instance.reset();
  });

  test('duplicate lookup marks supplier-only partner blocked and tax match', () async {
    await GetIt.instance.reset();
    GetIt.instance.registerSingleton<PartnerRepository>(
      ScriptedPartnerRepository(
        onCall: (method, args) {
          if (method == 'checkDuplicates') {
            return const [
              PartnerDuplicateMatchDto(
                partnerId: 'p-sup',
                displayName: 'Phòng khám Bình An',
                matchedField: PartnerDuplicateMatchField.taxCode,
                matchLevel: PartnerDuplicateMatchLevel.exact,
                partnerType: PartnerType.organization,
                matchedValue: '0312345678',
              ),
            ];
          }
          if (method == 'getDetail') {
            return const PartnerDetailDto(
              partnerId: 'p-sup',
              partnerType: PartnerType.organization,
              status: PartnerStatus.active,
              displayName: 'Phòng khám Bình An',
              roles: [PartnerRoleType.supplier],
              availableActions: [],
              expectedVersion: 1,
              organizationProfile: OrganizationProfileDto(
                organizationType: OrganizationType.other,
                organizationName: 'Phòng khám Bình An',
                phone: '02838224567',
                taxCode: '0312345678',
              ),
            );
          }
          throw StateError('Unexpected call $method');
        },
      ),
    );

    final dup = await SalesPartnerCustomerLookup.bindDuplicateCheck()(
      const SalesQuickCustomerDraft(
        type: SalesQuickCustomerType.organization,
        displayName: 'Test',
        phone: '0900111222',
        taxCode: '0312345678',
      ),
    );

    expect(dup, isNotNull);
    expect(dup!.isBlocked, isTrue);
    expect(dup.matchedByTaxCode, isTrue);
    expect(dup.taxCode, '0312345678');
  });
}
