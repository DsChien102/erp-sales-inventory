import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/presentation.dart';
import 'package:erp/features/partner/presentation/pages/partner_contact_form_page.dart';
import 'package:erp/features/partner/presentation/pages/partner_contact_select_page.dart';
import 'package:erp/features/partner/presentation/pages/partner_contacts_page.dart';
import 'package:erp/features/partner/presentation/pages/partner_transform_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont, repoRoot;
import '../support/fake_partner_repository.dart';

Future<void> _loadMonoAndIconFonts() async {
  final mono = FontLoader(VTypography.monoFontFamily);
  final monoDir =
      '${repoRoot()}/packages/c45_design_system/assets/fonts/ttf_JetBrainsMono';
  for (final f in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final bytes = await File('$monoDir/JetBrainsMono-$f.ttf').readAsBytes();
    mono.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await mono.load();

  final configFile = File('${repoRoot()}/.dart_tool/package_config.json');
  final config =
      jsonDecode(await configFile.readAsString()) as Map<String, dynamic>;
  final entry = (config['packages'] as List)
      .cast<Map<String, dynamic>>()
      .firstWhere((p) => p['name'] == 'lucide_icons_flutter');
  final root = configFile.uri.resolve(entry['rootUri'] as String);
  final ttf = File.fromUri(
    Uri.parse(
      root.toString().endsWith('/') ? '$root' : '$root/',
    ).resolve('assets/lucide.ttf'),
  );
  if (!ttf.existsSync()) return;
  final bytes = await ttf.readAsBytes();
  final lucide = FontLoader('packages/lucide_icons_flutter/Lucide')
    ..addFont(Future.value(ByteData.view(bytes.buffer)));
  await lucide.load();
}

String _goldenPath(String name, int width) =>
    '${repoRoot()}/docs/refactor/plans/P10/img/10-8o/flutter-$name-$width.png';

final _orgDetail = PartnerDetailDto(
  partnerId: 'p-org-1',
  partnerType: PartnerType.organization,
  status: PartnerStatus.active,
  displayName: 'Công ty TNHH Thú y An Phát',
  roles: const [PartnerRoleType.customer, PartnerRoleType.supplier],
  availableActions: const [
    PartnerAvailableAction.manageContacts,
    PartnerAvailableAction.update,
  ],
  expectedVersion: 1,
  contacts: const [
    PartnerContactDto(
      personPartnerId: 'c-1',
      displayName: 'Phạm Thu Hà',
      contactRole: 'Quản lý kinh doanh',
      phone: '0905 667 788',
      email: 'ha.pt@anphat.vn',
      isPrimary: true,
      status: PartnerStatus.active,
    ),
    PartnerContactDto(
      personPartnerId: 'c-2',
      displayName: 'Lê Văn Tâm',
      contactRole: 'Kế toán',
      phone: '0918 223 344',
      isPrimary: false,
      status: PartnerStatus.active,
    ),
    PartnerContactDto(
      personPartnerId: 'c-3',
      displayName: 'Võ Minh Khoa',
      contactRole: 'Giao nhận',
      phone: '0937 445 566',
      isPrimary: false,
      status: PartnerStatus.inactive,
    ),
  ],
);

final _orgEmpty = PartnerDetailDto(
  partnerId: 'p-org-1',
  partnerType: PartnerType.organization,
  status: PartnerStatus.active,
  displayName: 'Công ty TNHH Thú y An Phát',
  roles: const [PartnerRoleType.customer, PartnerRoleType.supplier],
  availableActions: const [PartnerAvailableAction.manageContacts],
  expectedVersion: 1,
  contacts: const [],
);

final _personDetail = PartnerDetailDto(
  partnerId: 'p-person-1',
  partnerType: PartnerType.person,
  status: PartnerStatus.active,
  displayName: 'Nguyễn Văn Hùng',
  roles: const [PartnerRoleType.customer],
  availableActions: const [PartnerAvailableAction.transform],
  expectedVersion: 1,
  personProfile: const PersonProfileDto(
    fullName: 'Nguyễn Văn Hùng',
    phone: '0912 345 678',
  ),
);

const _people = [
  PartnerListItemDto(
    partnerId: 'p-1',
    partnerType: PartnerType.person,
    status: PartnerStatus.active,
    displayName: 'Nguyễn Văn Hùng',
    roles: [PartnerRoleType.customer],
    phone: '0912 345 678',
    email: 'hung.nv@gmail.com',
  ),
  PartnerListItemDto(
    partnerId: 'p-2',
    partnerType: PartnerType.person,
    status: PartnerStatus.active,
    displayName: 'Lê Hoàng Phúc',
    roles: [PartnerRoleType.customer],
    phone: '0903 112 233',
    email: 'phuc.lh@gmail.com',
  ),
  PartnerListItemDto(
    partnerId: 'p-3',
    partnerType: PartnerType.person,
    status: PartnerStatus.active,
    displayName: 'Trần Thị Mai',
    roles: [PartnerRoleType.customer],
    phone: '0987 654 321',
  ),
  PartnerListItemDto(
    partnerId: 'p-4',
    partnerType: PartnerType.person,
    status: PartnerStatus.active,
    displayName: 'Đặng Quốc Bảo',
    roles: [PartnerRoleType.customer],
    phone: '0976 554 433',
    email: 'bao.dq@outlook.com',
  ),
];

enum _Pending { none, detail, search, addContact, transform }

class _GoldenRepo extends FakePartnerRepository {
  _GoldenRepo({
    PartnerDetailDto? detail,
    this.detailError,
    this.searchError,
    this.searchItems = _people,
    this.addContactError,
    this.transformError,
    this.pending = _Pending.none,
  }) : _detail = detail ?? _orgDetail;

  final PartnerDetailDto _detail;
  final Object? detailError;
  final Object? searchError;
  final List<PartnerListItemDto> searchItems;
  final Object? addContactError;
  final Object? transformError;
  final _Pending pending;

  /// Future không bao giờ xong: chụp trạng thái đang tải / đang lưu.
  Future<T> _never<T>() => Completer<T>().future;

  @override
  Future<PartnerDetailDto> getDetail(String partnerId) async {
    if (pending == _Pending.detail) return _never();
    if (detailError != null) throw detailError!;
    return _detail;
  }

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
    if (pending == _Pending.search) return _never();
    if (searchError != null) throw searchError!;
    return PartnerSearchResultDto(
      items: searchItems,
      page: page,
      limit: limit,
      total: searchItems.length,
    );
  }

  @override
  Future<AddOrganizationContactResult> addContact({
    required String organizationPartnerId,
    String? personPartnerId,
    PersonProfileInput? newPersonProfile,
    String? contactRole,
    bool isPrimary = false,
  }) async {
    if (pending == _Pending.addContact) return _never();
    if (addContactError != null) throw addContactError!;
    return super.addContact(
      organizationPartnerId: organizationPartnerId,
      personPartnerId: personPartnerId,
      newPersonProfile: newPersonProfile,
      contactRole: contactRole,
      isPrimary: isPrimary,
    );
  }

  @override
  Future<String> transformToOrganization({
    required String partnerId,
    required int expectedVersion,
    required OrganizationProfileInput organizationProfile,
    bool confirmDuplicate = false,
  }) async {
    if (pending == _Pending.transform) return _never();
    if (transformError != null) throw transformError!;
    return partnerId;
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadInterFont();
    await _loadMonoAndIconFonts();
  });

  Future<void> pumpCase(
    WidgetTester tester, {
    required Size size,
    required Widget child,
    bool settle = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final router = GoRouter(
      initialLocation: '/target',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const SizedBox()),
        GoRoute(
          path: '/target',
          builder: (_, _) => child,
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: VTheme.lightTheme,
        routerConfig: router,
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  for (final width in [390, 1280]) {
    final size = Size(width.toDouble(), width == 390 ? 844 : 800);

    testWidgets('contacts__loaded ($width)', (tester) async {
      await pumpCase(
        tester,
        size: size,
        child: PartnerContactsPage(
          partnerId: 'p-org-1',
          repository: _GoldenRepo(),
        ),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath('contacts__loaded', width)),
      );
    });

    testWidgets('contacts__empty ($width)', (tester) async {
      await pumpCase(
        tester,
        size: size,
        child: PartnerContactsPage(
          partnerId: 'p-org-1',
          repository: _GoldenRepo(detail: _orgEmpty),
        ),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath('contacts__empty', width)),
      );
    });

    testWidgets('contacts__error ($width)', (tester) async {
      await pumpCase(
        tester,
        size: size,
        child: PartnerContactsPage(
          partnerId: 'p-org-1',
          repository: _GoldenRepo(detailError: const AppException('NETWORK')),
        ),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath('contacts__error', width)),
      );
    });

    testWidgets('contacts__no-permission ($width)', (tester) async {
      await pumpCase(
        tester,
        size: size,
        child: PartnerContactsPage(
          partnerId: 'p-org-1',
          repository: _GoldenRepo(detailError: const AppException('NO_PERMISSION')),
        ),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath('contacts__no-permission', width)),
      );
    });

    testWidgets('contact-form__new ($width)', (tester) async {
      await pumpCase(
        tester,
        size: size,
        child: PartnerContactFormPage(
          partnerId: 'p-org-1',
          organizationName: 'Công ty TNHH Thú y An Phát',
          repository: _GoldenRepo(),
        ),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath('contact-form__new', width)),
      );
    });

    testWidgets('contact-form__errors ($width)', (tester) async {
      await pumpCase(
        tester,
        size: size,
        child: PartnerContactFormPage(
          partnerId: 'p-org-1',
          organizationName: 'Công ty TNHH Thú y An Phát',
          repository: _GoldenRepo(),
        ),
      );
      await tester.tap(find.byKey(const Key('btn_save_view')));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath('contact-form__errors', width)),
      );
    });

    testWidgets('contact-select__loaded ($width)', (tester) async {
      if (width == 1280) {
        await pumpCase(
          tester,
          size: size,
          child: PartnerContactsPage(
            partnerId: 'p-org-1',
            repository: _GoldenRepo(),
          ),
        );
        await tester.tap(find.text('Thêm người liên hệ'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Chọn từ cá nhân có sẵn'));
        await tester.pumpAndSettle();
      } else {
        await pumpCase(
          tester,
          size: size,
          child: PartnerContactSelectPage(
            partnerId: 'p-org-1',
            organizationName: 'Công ty TNHH Thú y An Phát',
            repository: _GoldenRepo(),
          ),
        );
      }
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath('contact-select__loaded', width)),
      );
    });

    testWidgets('transform__step1 ($width)', (tester) async {
      await pumpCase(
        tester,
        size: size,
        child: PartnerTransformPage(
          partner: _personDetail,
          repository: _GoldenRepo(),
        ),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath('transform__step1', width)),
      );
    });

    testWidgets('transform__step2 ($width)', (tester) async {
      await pumpCase(
        tester,
        size: size,
        child: PartnerTransformPage(
          partner: _personDetail,
          repository: _GoldenRepo(),
        ),
      );
      await tester.tap(find.byKey(const Key('transform_organization_type')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Công ty').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('transform_organization_name')),
        'Công ty TNHH Hùng Phát',
      );
      await tester.enterText(
        find.byKey(const Key('transform_phone')),
        '0292 381 2233',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('transform_continue')));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath('transform__step2', width)),
      );
    });

    testWidgets('transform__blocked-permission ($width)', (tester) async {
      await pumpCase(
        tester,
        size: size,
        child: PartnerTransformPage(
          partner: _personDetail,
          repository: _GoldenRepo(),
          initialBlocked: PartnerTransformBlockedKind.noPermission,
        ),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath('transform__blocked-permission', width)),
      );
    });

    testWidgets('transform__blocked-stale ($width)', (tester) async {
      await pumpCase(
        tester,
        size: size,
        child: PartnerTransformPage(
          partner: _personDetail,
          repository: _GoldenRepo(),
          initialBlocked: PartnerTransformBlockedKind.staleData,
        ),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(_goldenPath('transform__blocked-stale', width)),
      );
    });

    Future<void> snap(WidgetTester tester, String name) => expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(_goldenPath(name, width)),
    );

    Widget contactsPage([_GoldenRepo? repo]) => PartnerContactsPage(
      partnerId: 'p-org-1',
      repository: repo ?? _GoldenRepo(),
    );

    Widget contactForm(_GoldenRepo repo, {bool edit = false}) =>
        PartnerContactFormPage(
          partnerId: 'p-org-1',
          contactId: edit ? 'c-1' : null,
          contact: edit ? _orgDetail.contacts.first : null,
          organizationName: 'Công ty TNHH Thú y An Phát',
          repository: repo,
        );

    Future<void> fillContactForm(WidgetTester tester) async {
      await tester.enterText(
        find.byKey(const Key('input_contact_fullname')),
        'Trần Văn Bình',
      );
      await tester.enterText(
        find.byKey(const Key('input_contact_phone')),
        '0905 123 456',
      );
      await tester.enterText(
        find.byKey(const Key('input_contact_email')),
        'binh.tv@anphat.vn',
      );
      await tester.tap(find.byKey(const Key('input_contact_role')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kế toán').last);
      await tester.pumpAndSettle();
    }

    Widget transformPage([_GoldenRepo? repo]) => PartnerTransformPage(
      partner: _personDetail,
      repository: repo ?? _GoldenRepo(),
    );

    Future<void> fillTransformStepOne(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('transform_organization_type')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Công ty').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('transform_organization_name')),
        'Công ty TNHH Hùng Phát',
      );
      await tester.enterText(
        find.byKey(const Key('transform_phone')),
        '0292 381 2233',
      );
      await tester.pumpAndSettle();
    }

    Future<void> openConfirm(WidgetTester tester) async {
      await fillTransformStepOne(tester);
      await tester.tap(find.byKey(const Key('transform_continue')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('transform_preview_continue')));
      await tester.pumpAndSettle();
    }

    Future<void> openContactsSelect(WidgetTester tester, _GoldenRepo repo,
        {bool settle = true}) async {
      if (width == 1280) {
        await pumpCase(tester, size: size, child: contactsPage(repo));
        await tester.tap(find.text('Thêm người liên hệ'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Chọn từ cá nhân có sẵn'));
        if (settle) {
          await tester.pumpAndSettle();
        } else {
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
        }
      } else {
        await pumpCase(
          tester,
          size: size,
          settle: settle,
          child: PartnerContactSelectPage(
            partnerId: 'p-org-1',
            organizationName: 'Công ty TNHH Thú y An Phát',
            repository: repo,
          ),
        );
      }
    }

    testWidgets('contacts__search ($width)', (tester) async {
      await pumpCase(tester, size: size, child: contactsPage());
      await tester.enterText(find.byKey(const Key('input_contact_search')), 'Hà');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await snap(tester, 'contacts__search');
    });

    testWidgets('contacts__loading ($width)', (tester) async {
      await pumpCase(
        tester,
        size: size,
        settle: false,
        child: contactsPage(_GoldenRepo(pending: _Pending.detail)),
      );
      await snap(tester, 'contacts__loading');
    });

    testWidgets('contact-sheet__add-method ($width)', (tester) async {
      await pumpCase(tester, size: size, child: contactsPage());
      if (width == 1280) {
        await tester.tap(find.text('Thêm người liên hệ'));
      } else {
        await tester.tap(find.byKey(const Key('btn_add_contact_fab')));
      }
      await tester.pumpAndSettle();
      await snap(tester, 'contact-sheet__add-method');
    });

    testWidgets('contact-sheet__actions ($width)', (tester) async {
      await pumpCase(tester, size: size, child: contactsPage());
      await tester.tap(find.text('Lê Văn Tâm'));
      await tester.pumpAndSettle();
      await snap(tester, 'contact-sheet__actions');
    });

    testWidgets('contact-sheet__actions-primary ($width)', (tester) async {
      await pumpCase(tester, size: size, child: contactsPage());
      await tester.tap(find.text('Phạm Thu Hà'));
      await tester.pumpAndSettle();
      await snap(tester, 'contact-sheet__actions-primary');
    });

    testWidgets('contact-sheet__change-primary ($width)', (tester) async {
      await pumpCase(tester, size: size, child: contactsPage());
      if (width == 1280) {
        await tester.tap(find.byTooltip('Đặt làm chính'));
      } else {
        await tester.tap(find.text('Lê Văn Tâm'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Đặt làm chính'));
      }
      await tester.pumpAndSettle();
      await snap(tester, 'contact-sheet__change-primary');
    });

    testWidgets('contact-sheet__remove ($width)', (tester) async {
      await pumpCase(tester, size: size, child: contactsPage());
      if (width == 1280) {
        await tester.tap(find.byTooltip('Gỡ khỏi tổ chức').at(1));
      } else {
        await tester.tap(find.text('Lê Văn Tâm'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Gỡ khỏi tổ chức'));
      }
      await tester.pumpAndSettle();
      await snap(tester, 'contact-sheet__remove');
    });

    testWidgets('contact-form__filled ($width)', (tester) async {
      await pumpCase(tester, size: size, child: contactForm(_GoldenRepo()));
      await fillContactForm(tester);
      await snap(tester, 'contact-form__filled');
    });

    testWidgets('contact-form__submitting ($width)', (tester) async {
      await pumpCase(
        tester,
        size: size,
        child: contactForm(_GoldenRepo(pending: _Pending.addContact)),
      );
      await fillContactForm(tester);
      await tester.tap(find.byKey(const Key('btn_save_view')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await snap(tester, 'contact-form__submitting');
    });

    testWidgets('contact-form__server-error ($width)', (tester) async {
      await pumpCase(
        tester,
        size: size,
        child: contactForm(
          _GoldenRepo(addContactError: const AppException('NETWORK')),
        ),
      );
      await fillContactForm(tester);
      await tester.tap(find.byKey(const Key('btn_save_view')));
      await tester.pumpAndSettle();
      await snap(tester, 'contact-form__server-error');
    });

    testWidgets('contact-form__edit ($width)', (tester) async {
      await pumpCase(tester, size: size, child: contactForm(_GoldenRepo(), edit: true));
      await snap(tester, 'contact-form__edit');
    });

    testWidgets('contact-form__edit-loading ($width)', (tester) async {
      await pumpCase(
        tester,
        size: size,
        settle: false,
        child: contactForm(_GoldenRepo(pending: _Pending.detail), edit: true),
      );
      await snap(tester, 'contact-form__edit-loading');
    });

    testWidgets('contact-select__selected ($width)', (tester) async {
      await openContactsSelect(tester, _GoldenRepo());
      await tester.tap(find.text('Nguyễn Văn Hùng'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Trần Thị Mai'));
      await tester.pumpAndSettle();
      await snap(tester, 'contact-select__selected');
    });

    testWidgets('contact-select__empty ($width)', (tester) async {
      await openContactsSelect(tester, _GoldenRepo(searchItems: const []));
      await snap(tester, 'contact-select__empty');
    });

    testWidgets('contact-select__loading ($width)', (tester) async {
      await openContactsSelect(
        tester,
        _GoldenRepo(pending: _Pending.search),
        settle: false,
      );
      await snap(tester, 'contact-select__loading');
    });

    testWidgets('contact-select__error ($width)', (tester) async {
      await openContactsSelect(
        tester,
        _GoldenRepo(searchError: const AppException('NETWORK')),
      );
      await snap(tester, 'contact-select__error');
    });

    testWidgets('transform__step1-errors ($width)', (tester) async {
      await pumpCase(tester, size: size, child: transformPage());
      await tester.tap(find.byKey(const Key('transform_continue')));
      await tester.pumpAndSettle();
      await snap(tester, 'transform__step1-errors');
    });

    testWidgets('transform__step1-filled ($width)', (tester) async {
      await pumpCase(tester, size: size, child: transformPage());
      await fillTransformStepOne(tester);
      await snap(tester, 'transform__step1-filled');
    });

    testWidgets('transform__step1-duplicate ($width)', (tester) async {
      await pumpCase(
        tester,
        size: size,
        child: transformPage(
          _GoldenRepo(
            transformError: const AppException(
              PartnerErrorCodes.duplicateWarning,
              serverMessage: '{"code":"DUPLICATE_WARNING","field":"phone"}',
            ),
          ),
        ),
      );
      await openConfirm(tester);
      await tester.tap(find.byKey(const Key('transform_confirmation_confirm')));
      await tester.pumpAndSettle();
      await snap(tester, 'transform__step1-duplicate');
    });

    testWidgets('transform__step2-error ($width)', (tester) async {
      await pumpCase(
        tester,
        size: size,
        child: transformPage(
          _GoldenRepo(transformError: const AppException('NETWORK')),
        ),
      );
      await openConfirm(tester);
      await tester.tap(find.byKey(const Key('transform_confirmation_confirm')));
      await tester.pumpAndSettle();
      await snap(tester, 'transform__step2-error');
    });

    testWidgets('transform__confirm ($width)', (tester) async {
      await pumpCase(tester, size: size, child: transformPage());
      await openConfirm(tester);
      await snap(tester, 'transform__confirm');
    });

    testWidgets('transform__submitting ($width)', (tester) async {
      await pumpCase(
        tester,
        size: size,
        child: transformPage(_GoldenRepo(pending: _Pending.transform)),
      );
      await openConfirm(tester);
      await tester.tap(find.byKey(const Key('transform_confirmation_confirm')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await snap(tester, 'transform__submitting');
    });
  }
}
