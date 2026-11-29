// 4-A, H3: rule domain chạy trước RPC create / update / transform.
//
// `partner_rules.dart`: bảng ca giữ nguyên hành vi của module cũ (đã xoá ở 4-C).
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/partner/data/models/partner_detail.dart';
import 'package:erp/features/partner/data/models/partner_enums.dart';
import 'package:erp/features/partner/data/models/partner_inputs.dart';
import 'package:erp/features/partner/logic/partner_rules.dart';
import 'package:flutter_test/flutter_test.dart';

PersonProfileInput _newPerson({
  String fullName = 'Nguyễn Văn A',
  String phone = '0901234567',
  String? phone2,
  String? email,
  String? taxCode,
  String? invoiceEmail,
}) => PersonProfileInput(
  fullName: fullName,
  phone: phone,
  phone2: phone2,
  email: email,
  taxCode: taxCode,
  invoice: invoiceEmail == null ? null : InvoiceProfileInput(invoiceEmail: invoiceEmail),
);

OrganizationProfileInput _newOrg({
  String name = 'Công ty A',
  String phone = '0281234567',
  String? email,
  String? taxCode,
  String? invoiceEmail,
}) => OrganizationProfileInput(
  organizationType: OrganizationType.company,
  organizationName: name,
  phone: phone,
  email: email,
  taxCode: taxCode,
  invoice: invoiceEmail == null ? null : InvoiceProfileInput(invoiceEmail: invoiceEmail),
);

Matcher _validation([String? message]) => throwsA(
  isA<AppException>()
      .having((e) => e.code, 'code', AppErrorCode.validation)
      .having((e) => e.serverMessage, 'serverMessage', message ?? isNotNull),
);

void main() {
  group('PartnerRules (H3)', () {
    test('hồ sơ cá nhân hợp lệ không ném', () {
      expect(() => PartnerRules.checkPersonProfile(_newPerson()), returnsNormally);
    });

    test('SĐT: 7 số sai, 8 và 15 số đúng, 16 số sai', () {
      expect(
        () => PartnerRules.checkPersonProfile(_newPerson(phone: '1234567')),
        _validation('Phone format is invalid'),
      );
      expect(() => PartnerRules.checkPersonProfile(_newPerson(phone: '12345678')), returnsNormally);
      expect(
        () => PartnerRules.checkPersonProfile(_newPerson(phone: '123456789012345')),
        returnsNormally,
      );
      expect(
        () => PartnerRules.checkPersonProfile(_newPerson(phone: '1234567890123456')),
        _validation('Phone format is invalid'),
      );
    });

    test('SĐT đếm chữ số sau khi bỏ ký tự khác; rỗng sai', () {
      expect(
        () => PartnerRules.checkPersonProfile(_newPerson(phone: '090 123 4567')),
        returnsNormally,
      );
      expect(
        () => PartnerRules.checkPersonProfile(_newPerson(phone: '   ')),
        _validation('Phone is required'),
      );
    });

    test('phone2 khác null phải theo cùng luật', () {
      expect(
        () => PartnerRules.checkPersonProfile(_newPerson(phone2: '123')),
        _validation('Phone format is invalid'),
      );
      expect(
        () => PartnerRules.checkPersonProfile(_newPerson(phone2: '0907654321')),
        returnsNormally,
      );
    });

    test('email: a@b sai, a@b.c đúng, rỗng không bị rule email chặn', () {
      expect(
        () => PartnerRules.checkPersonProfile(_newPerson(email: 'a@b')),
        _validation('Email format is invalid'),
      );
      expect(() => PartnerRules.checkPersonProfile(_newPerson(email: 'a@b.c')), returnsNormally);
      expect(() => PartnerRules.checkPersonProfile(_newPerson(email: '')), returnsNormally);
    });

    test('canSetPrimary: false when primary or inactive', () {
      expect(
        PartnerRules.canSetPrimary(
          const PartnerContactDto(
            personPartnerId: 'c1',
            displayName: 'An',
            isPrimary: false,
            status: PartnerStatus.active,
          ),
        ),
        isTrue,
      );
      expect(
        PartnerRules.canSetPrimary(
          const PartnerContactDto(
            personPartnerId: 'c2',
            displayName: 'Bình',
            isPrimary: true,
            status: PartnerStatus.active,
          ),
        ),
        isFalse,
      );
      expect(
        PartnerRules.canSetPrimary(
          const PartnerContactDto(
            personPartnerId: 'c3',
            displayName: 'Chi',
            isPrimary: false,
            status: PartnerStatus.inactive,
          ),
        ),
        isFalse,
      );
    });

    test('MST khác null mà chỉ khoảng trắng sai', () {
      expect(
        () => PartnerRules.checkPersonProfile(_newPerson(taxCode: '  ')),
        _validation('Tax code must not be blank when provided'),
      );
      expect(
        () => PartnerRules.checkPersonProfile(_newPerson(taxCode: '0101234567')),
        returnsNormally,
      );
    });

    test('email hoá đơn sai', () {
      expect(
        () => PartnerRules.checkPersonProfile(_newPerson(invoiceEmail: 'x@y')),
        _validation('Email format is invalid'),
      );
      expect(
        () => PartnerRules.checkPersonProfile(_newPerson(invoiceEmail: 'x@y.vn')),
        returnsNormally,
      );
    });

    test('họ tên chỉ khoảng trắng sai', () {
      expect(
        () => PartnerRules.checkPersonProfile(_newPerson(fullName: '   ')),
        _validation('Display name must not be blank'),
      );
    });

    test('tổ chức: tên rỗng, SĐT, email, MST, email hoá đơn', () {
      expect(() => PartnerRules.checkOrganizationProfile(_newOrg()), returnsNormally);
      expect(
        () => PartnerRules.checkOrganizationProfile(_newOrg(name: ' ')),
        _validation('Display name must not be blank'),
      );
      expect(
        () => PartnerRules.checkOrganizationProfile(_newOrg(phone: '12')),
        _validation('Phone format is invalid'),
      );
      expect(
        () => PartnerRules.checkOrganizationProfile(_newOrg(email: 'a@b')),
        _validation('Email format is invalid'),
      );
      expect(
        () => PartnerRules.checkOrganizationProfile(_newOrg(taxCode: ' ')),
        _validation('Tax code must not be blank when provided'),
      );
      expect(
        () => PartnerRules.checkOrganizationProfile(_newOrg(invoiceEmail: 'x@y')),
        _validation('Email format is invalid'),
      );
    });

    test('roles rỗng sai', () {
      expect(
        () => PartnerRules.checkRoles(const []),
        _validation('Partner must have at least one role'),
      );
      expect(() => PartnerRules.checkRoles(const [PartnerRoleType.customer]), returnsNormally);
    });

    test('loại cá nhân thiếu hồ sơ cá nhân sai', () {
      expect(() => PartnerRules.checkProfileMatchesType(PartnerType.person), _validation());
    });

    test('loại tổ chức có cả hai hồ sơ sai; đúng một hồ sơ khớp thì được', () {
      expect(
        () => PartnerRules.checkProfileMatchesType(
          PartnerType.organization,
          person: _newPerson(),
          organization: _newOrg(),
        ),
        _validation(),
      );
      expect(
        () =>
            PartnerRules.checkProfileMatchesType(PartnerType.organization, organization: _newOrg()),
        returnsNormally,
      );
      expect(
        () => PartnerRules.checkProfileMatchesType(PartnerType.person, organization: _newOrg()),
        _validation(),
      );
    });
  });

  group('partnerMissingDescription & partnerDetailHasSideColumn', () {
    test('missing description has no trailing space; null when complete', () {
      const complete = PartnerDetailDto(
        partnerId: 'p-1',
        partnerType: PartnerType.person,
        status: PartnerStatus.active,
        displayName: 'A',
        roles: [PartnerRoleType.customer],
        availableActions: [],
        expectedVersion: 1,
        personProfile: PersonProfileDto(
          fullName: 'A',
          phone: '0901234567',
          taxCode: '0101234567',
          invoice: InvoiceProfileInput(invoiceAddress: '1 Lê Lợi'),
        ),
      );
      expect(partnerMissingDescription(complete), isNull);

      const missing = PartnerDetailDto(
        partnerId: 'p-2',
        partnerType: PartnerType.person,
        status: PartnerStatus.active,
        displayName: 'B',
        roles: [PartnerRoleType.customer],
        availableActions: [],
        expectedVersion: 1,
        personProfile: PersonProfileDto(fullName: 'B', phone: '0901234567'),
      );
      expect(partnerMissingDescription(missing), 'Thiếu MST và địa chỉ hóa đơn.');
      expect(partnerMissingDescription(missing)!.endsWith(' '), isFalse);
    });

    test('side column is decided by type and roles, not by loading', () {
      const personCustomer = PartnerDetailDto(
        partnerId: 'p-1',
        partnerType: PartnerType.person,
        status: PartnerStatus.active,
        displayName: 'A',
        roles: [PartnerRoleType.customer],
        availableActions: [],
        expectedVersion: 1,
      );
      expect(
        partnerDetailHasSideColumn(
          personCustomer,
          hasCustomerSection: true,
          hasSupplierSections: false,
        ),
        isTrue,
      );
      expect(
        partnerDetailHasSideColumn(
          personCustomer,
          hasCustomerSection: false,
          hasSupplierSections: false,
        ),
        isFalse,
      );

      const sysCustomer = PartnerDetailDto(
        partnerId: 'p-sys',
        partnerType: PartnerType.person,
        status: PartnerStatus.active,
        displayName: 'Khách lẻ',
        roles: [PartnerRoleType.customer],
        availableActions: [],
        expectedVersion: 1,
        isSystem: true,
      );
      expect(
        partnerDetailHasSideColumn(
          sysCustomer,
          hasCustomerSection: true,
          hasSupplierSections: true,
        ),
        isFalse,
      );

      const orgNoRole = PartnerDetailDto(
        partnerId: 'o-1',
        partnerType: PartnerType.organization,
        status: PartnerStatus.active,
        displayName: 'Org',
        roles: [],
        availableActions: [],
        expectedVersion: 1,
      );
      expect(
        partnerDetailHasSideColumn(
          orgNoRole,
          hasCustomerSection: false,
          hasSupplierSections: false,
        ),
        isTrue,
      );
    });

    test('actions for person / organization / inactive / no permission', () {
      const personActive = PartnerDetailDto(
        partnerId: 'p-1',
        partnerType: PartnerType.person,
        status: PartnerStatus.active,
        displayName: 'A',
        roles: [PartnerRoleType.customer],
        availableActions: [
          PartnerAvailableAction.transform,
          PartnerAvailableAction.deactivate,
          PartnerAvailableAction.delete,
        ],
        expectedVersion: 1,
      );
      expect(partnerDetailActionsFor(personActive), [
        PartnerDetailAction.transform,
        PartnerDetailAction.toggleStatus,
        PartnerDetailAction.delete,
      ]);

      const orgInactive = PartnerDetailDto(
        partnerId: 'o-1',
        partnerType: PartnerType.organization,
        status: PartnerStatus.inactive,
        displayName: 'Org',
        roles: [PartnerRoleType.customer],
        availableActions: [
          PartnerAvailableAction.transform,
          PartnerAvailableAction.reactivate,
        ],
        expectedVersion: 1,
      );
      expect(partnerDetailActionsFor(orgInactive), [PartnerDetailAction.toggleStatus]);

      const noPerm = PartnerDetailDto(
        partnerId: 'p-2',
        partnerType: PartnerType.person,
        status: PartnerStatus.active,
        displayName: 'B',
        roles: [PartnerRoleType.customer],
        availableActions: [PartnerAvailableAction.viewHistory],
        expectedVersion: 1,
      );
      expect(partnerDetailActionsFor(noPerm), isEmpty);
    });
  });
}
