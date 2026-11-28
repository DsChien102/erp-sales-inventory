import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/logic/partner_create_cubit.dart';
import 'package:erp/features/partner/presentation/data/vn_administrative_unit.dart';
import 'package:erp/features/partner/presentation/data/vn_administrative_units_loader.dart';
import 'package:erp/features/partner/presentation/pages/partner_create_page.dart';
import 'package:erp/features/partner/presentation/widgets/form/partner_duplicate_dialog.dart';
import 'package:erp/features/partner/presentation/widgets/form/partner_unit_picker_controller.dart';
import 'package:erp/features/partner/presentation/widgets/partner_create_form.dart';
import 'package:erp/features/partner/presentation/widgets/partner_leave_form_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../receivable/presentation/receivable_test_harness.dart'
    show loadInterFont, repoRoot;
import '../support/scripted_partner_repository.dart';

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
    '${repoRoot()}/docs/refactor/plans/P10/img/10-8m/flutter-$name-$width.png';

void main() {
  late List<VnAdministrativeUnit> units;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadInterFont();
    await _loadMonoAndIconFonts();
    units = await VnAdministrativeUnitsLoader.load();
  });

  Widget wrapApp(Widget child, {required Size size}) {
    return MediaQuery(
      data: MediaQueryData(
        size: size,
        padding: size.width < 840
            ? const EdgeInsets.only(bottom: 34)
            : EdgeInsets.zero,
        viewPadding: size.width < 840
            ? const EdgeInsets.only(bottom: 34)
            : EdgeInsets.zero,
      ),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: VTheme.lightTheme,
        home: child,
      ),
    );
  }

  Future<void> captureCase(
    WidgetTester tester, {
    required String name,
    required Size size,
    required Widget child,
    Future<void> Function(WidgetTester)? afterPump,
    bool animated = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(wrapApp(child, size: size));
    if (animated) {
      await tester.pump(const Duration(milliseconds: 200));
    } else {
      await tester.pumpAndSettle();
    }
    if (afterPump != null) {
      await afterPump(tester);
      if (animated) {
        await tester.pump(const Duration(milliseconds: 200));
      } else {
        await tester.pumpAndSettle();
      }
    }

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(_goldenPath(name, size.width.toInt())),
    );
  }

  PartnerCreateCubit makePersonCubit({
    List<PartnerRoleType> roles = const [PartnerRoleType.customer],
    String fullName = 'Nguyễn Văn Hùng',
    String phone = '0912 345 678',
    String email = '',
    String personTitle = '',
    String nickname = '',
    ScriptedPartnerRepository? repo,
  }) {
    return PartnerCreateCubit(
      partnerType: PartnerType.person,
      repository:
          repo ?? ScriptedPartnerRepository(onCall: (_, _) => null),
    )
      ..updateRoles(roles)
      ..updatePersonTitle(personTitle)
      ..updateFullName(fullName)
      ..updateNickname(nickname)
      ..updatePhone(phone)
      ..updateEmail(email);
  }

  PartnerCreateCubit makeOrgCubit({
    ScriptedPartnerRepository? repo,
  }) {
    return PartnerCreateCubit(
      partnerType: PartnerType.organization,
      repository:
          repo ?? ScriptedPartnerRepository(onCall: (_, _) => null),
    )
      ..updateRoles(const [PartnerRoleType.customer, PartnerRoleType.supplier])
      ..updateOrganizationType('Công ty')
      ..updateOrganizationName('Công ty TNHH Thú y An Phát')
      ..updateShortName('An Phát')
      ..updatePhone('0283 812 4567')
      ..updateEmail('lienhe@anphat.vn');
  }

  Future<void> scrollToEnd(WidgetTester tester) async {
    final scrollable = find.byType(Scrollable).first;
    await tester.drag(scrollable, const Offset(0, -1600));
    await tester.pumpAndSettle();
  }

  for (final size in const [Size(390, 844), Size(1280, 800)]) {
    final w = size.width.toInt();

    testWidgets('golden form__person-new ($w)', (tester) async {
      await captureCase(
        tester,
        name: 'form__person-new',
        size: size,
        child: PartnerCreatePage(
          partnerType: PartnerType.person,
          repository: ScriptedPartnerRepository(onCall: (_, _) => null),
          onCreated: (_) {},
          onOpenExisting: (_) {},
        ),
      );
    });

    testWidgets('golden form__person-role-error ($w)', (tester) async {
      final cubit = PartnerCreateCubit(
        partnerType: PartnerType.person,
        repository: ScriptedPartnerRepository(onCall: (_, _) => null),
      );
      await captureCase(
        tester,
        name: 'form__person-role-error',
        size: size,
        child: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: PartnerCreateForm(
              title: 'Tạo cá nhân',
              onCancel: () {},
              onOpenExisting: (_) {},
            ),
          ),
        ),
        afterPump: (_) async {
          await cubit.submit();
        },
      );
    });

    testWidgets('golden form__person-main-filled ($w)', (tester) async {
      final cubit = makePersonCubit(
        personTitle: 'Anh',
        nickname: 'Anh Hùng',
        email: 'hung.nv@gmail.com',
      );
      await captureCase(
        tester,
        name: 'form__person-main-filled',
        size: size,
        child: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: PartnerCreateForm(
              title: 'Tạo cá nhân',
              onCancel: () {},
              onOpenExisting: (_) {},
            ),
          ),
        ),
      );
    });

    testWidgets('golden form__person-main-errors ($w)', (tester) async {
      final cubit = makePersonCubit(
        fullName: '',
        phone: '0912 34',
        email: 'hung.nv@',
      );
      await captureCase(
        tester,
        name: 'form__person-main-errors',
        size: size,
        child: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: PartnerCreateForm(
              title: 'Tạo cá nhân',
              onCancel: () {},
              onOpenExisting: (_) {},
            ),
          ),
        ),
        afterPump: (_) async {
          await cubit.submit();
        },
      );
    });

    testWidgets('golden form__org-new ($w)', (tester) async {
      await captureCase(
        tester,
        name: 'form__org-new',
        size: size,
        child: PartnerCreatePage(
          partnerType: PartnerType.organization,
          repository: ScriptedPartnerRepository(onCall: (_, _) => null),
          onCreated: (_) {},
          onOpenExisting: (_) {},
        ),
      );
    });

    testWidgets('golden form__org-contact ($w)', (tester) async {
      final cubit = makeOrgCubit()
        ..setPrimaryContactEnabled(true)
        ..updatePrimaryContactTitle('Chị')
        ..updatePrimaryContactName('Phạm Thu Hà')
        ..updatePrimaryContactPhone('0905 667 788');
      await captureCase(
        tester,
        name: 'form__org-contact',
        size: size,
        child: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: PartnerCreateForm(
              title: 'Tạo tổ chức',
              onCancel: () {},
              onOpenExisting: (_) {},
            ),
          ),
        ),
      );
    });

    testWidgets('golden form__org-invoice ($w)', (tester) async {
      final cubit = makeOrgCubit();
      await captureCase(
        tester,
        name: 'form__org-invoice',
        size: size,
        child: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: PartnerCreateForm(
              title: 'Tạo tổ chức',
              onCancel: () {},
              onOpenExisting: (_) {},
            ),
          ),
        ),
        afterPump: (t) async {
          await cubit.submit();
          await t.pumpAndSettle();
          await scrollToEnd(t);
        },
      );
    });

    testWidgets('golden form__org-invoice-partial ($w)', (tester) async {
      final cubit = makeOrgCubit()..updateTaxCode('0312345678');
      await captureCase(
        tester,
        name: 'form__org-invoice-partial',
        size: size,
        child: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: PartnerCreateForm(
              title: 'Tạo tổ chức',
              onCancel: () {},
              onOpenExisting: (_) {},
            ),
          ),
        ),
        afterPump: scrollToEnd,
      );
    });

    testWidgets('golden form__delivery-empty ($w)', (tester) async {
      final cubit = makeOrgCubit();
      await captureCase(
        tester,
        name: 'form__delivery-empty',
        size: size,
        child: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: PartnerCreateForm(
              title: 'Tạo tổ chức',
              onCancel: () {},
              onOpenExisting: (_) {},
            ),
          ),
        ),
        afterPump: (t) async {
          if (w < 840) {
            await t.ensureVisible(find.text('Địa chỉ giao hàng'));
            await t.tap(find.text('Địa chỉ giao hàng'));
            await t.pumpAndSettle();
          }
          await scrollToEnd(t);
        },
      );
    });

    testWidgets('golden form__delivery ($w)', (tester) async {
      final cubit = makeOrgCubit()
        ..updateDeliveryProvince('Thành phố Cần Thơ')
        ..updateDeliveryCommune('Phường An Bình')
        ..updateDeliveryAddress('12 Nguyễn Văn Cừ');
      await captureCase(
        tester,
        name: 'form__delivery',
        size: size,
        child: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: PartnerCreateForm(
              title: 'Tạo tổ chức',
              onCancel: () {},
              onOpenExisting: (_) {},
            ),
          ),
        ),
        afterPump: scrollToEnd,
      );
    });

    testWidgets('golden form__note ($w)', (tester) async {
      final cubit = makeOrgCubit()
        ..updateDeliveryProvince('Thành phố Cần Thơ')
        ..updateNote('Khách quen, ưu tiên giao trước 10 giờ.');
      await captureCase(
        tester,
        name: 'form__note',
        size: size,
        child: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: PartnerCreateForm(
              title: 'Tạo tổ chức',
              onCancel: () {},
              onOpenExisting: (_) {},
            ),
          ),
        ),
        afterPump: scrollToEnd,
      );
    });

    testWidgets('golden form__submitting ($w)', (tester) async {
      final dupCompleter = Completer<List<PartnerDuplicateMatchDto>>();
      final cubit = makePersonCubit(
        repo: ScriptedPartnerRepository(
          onCall: (m, _) async => m == 'checkDuplicates'
              ? dupCompleter.future
              : const CreatePartnerResult(partnerId: 'p1'),
        ),
      );
      await captureCase(
        tester,
        name: 'form__submitting',
        size: size,
        animated: true,
        child: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: PartnerCreateForm(
              title: 'Tạo cá nhân',
              onCancel: () {},
              onOpenExisting: (_) {},
            ),
          ),
        ),
        afterPump: (_) async {
          unawaited(cubit.submit());
        },
      );
    });

    testWidgets('golden form__general-error ($w)', (tester) async {
      final cubit = makePersonCubit(
        repo: ScriptedPartnerRepository(
          onCall: (_, _) => throw const AppException(
            PartnerErrorCodes.systemError,
            serverMessage: 'Không thể lưu dữ liệu. Vui lòng thử lại.',
          ),
        ),
      );
      await captureCase(
        tester,
        name: 'form__general-error',
        size: size,
        child: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: PartnerCreateForm(
              title: 'Tạo cá nhân',
              onCancel: () {},
              onOpenExisting: (_) {},
            ),
          ),
        ),
        afterPump: (_) async {
          await cubit.submit();
        },
      );
    });

    testWidgets('golden form__blocked ($w)', (tester) async {
      final cubit = makePersonCubit(
        repo: ScriptedPartnerRepository(
          onCall: (_, _) => throw const AppException(
            PartnerErrorCodes.noPermission,
            serverMessage: 'Bạn chưa có quyền tạo KH & NCC.',
          ),
        ),
      );
      await captureCase(
        tester,
        name: 'form__blocked',
        size: size,
        child: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: PartnerCreateForm(
              title: 'Tạo cá nhân',
              onCancel: () {},
              onOpenExisting: (_) {},
            ),
          ),
        ),
        afterPump: (_) async {
          await cubit.submit();
        },
      );
    });

    testWidgets('golden form__edit-loading ($w)', (tester) async {
      final completer = Completer<PartnerDetailDto>();
      await captureCase(
        tester,
        name: 'form__edit-loading',
        size: size,
        animated: true,
        child: PartnerCreatePage.edit(
          partnerId: 'p1',
          partnerType: PartnerType.organization,
          repository: ScriptedPartnerRepository(
            onCall: (_, _) => completer.future,
          ),
          onUpdated: (_) {},
          onOpenExisting: (_) {},
        ),
      );
    });

    testWidgets('golden form__edit ($w)', (tester) async {
      final orgDetail = PartnerDetailDto(
        partnerId: 'p1',
        partnerType: PartnerType.organization,
        status: PartnerStatus.active,
        displayName: 'Công ty TNHH Thú y An Phát',
        roles: const [PartnerRoleType.customer, PartnerRoleType.supplier],
        availableActions: const [PartnerAvailableAction.update],
        expectedVersion: 1,
        organizationProfile: const OrganizationProfileDto(
          organizationType: OrganizationType.company,
          organizationName: 'Công ty TNHH Thú y An Phát',
          shortName: 'An Phát',
          phone: '0283 812 4567',
          email: 'lienhe@anphat.vn',
          taxCode: '0312345678',
          invoice: InvoiceProfileInput(
            invoiceName: 'CÔNG TY TNHH THÚ Y AN PHÁT',
            invoiceAddress: '12 Nguyễn Văn Cừ, Phường An Bình, Thành phố Cần Thơ',
            invoiceEmail: 'ketoan@anphat.vn',
          ),
          delivery: DeliveryAddressInput(
            province: 'Thành phố Cần Thơ',
            commune: 'Phường An Bình',
            address: '12 Nguyễn Văn Cừ',
          ),
          note: 'Giao hàng buổi sáng.',
        ),
      );
      await captureCase(
        tester,
        name: 'form__edit',
        size: size,
        child: PartnerCreatePage.edit(
          partnerId: 'p1',
          partnerType: PartnerType.organization,
          repository: ScriptedPartnerRepository(onCall: (_, _) => orgDetail),
          onUpdated: (_) {},
          onOpenExisting: (_) {},
        ),
      );
    });

    testWidgets('golden form__edit-dirty ($w)', (tester) async {
      final orgDetail = PartnerDetailDto(
        partnerId: 'p1',
        partnerType: PartnerType.organization,
        status: PartnerStatus.active,
        displayName: 'Công ty TNHH Thú y An Phát',
        roles: const [PartnerRoleType.customer, PartnerRoleType.supplier],
        availableActions: const [PartnerAvailableAction.update],
        expectedVersion: 1,
        organizationProfile: const OrganizationProfileDto(
          organizationType: OrganizationType.company,
          organizationName: 'Công ty TNHH Thú y An Phát',
          shortName: 'An Phát',
          phone: '0283 812 4567',
          email: 'lienhe@anphat.vn',
          taxCode: '0312345678',
        ),
      );
      await captureCase(
        tester,
        name: 'form__edit-dirty',
        size: size,
        child: PartnerCreatePage.edit(
          partnerId: 'p1',
          partnerType: PartnerType.organization,
          repository: ScriptedPartnerRepository(onCall: (_, _) => orgDetail),
          onUpdated: (_) {},
          onOpenExisting: (_) {},
        ),
        afterPump: (t) async {
          await t.enterText(find.byKey(const Key('input_phone')), '0283 812 9999');
        },
      );
    });

    testWidgets('golden form__edit-conflict ($w)', (tester) async {
      final orgDetail = PartnerDetailDto(
        partnerId: 'p1',
        partnerType: PartnerType.organization,
        status: PartnerStatus.active,
        displayName: 'Công ty TNHH Thú y An Phát',
        roles: const [PartnerRoleType.customer, PartnerRoleType.supplier],
        availableActions: const [PartnerAvailableAction.update],
        expectedVersion: 1,
        organizationProfile: const OrganizationProfileDto(
          organizationType: OrganizationType.company,
          organizationName: 'Công ty TNHH Thú y An Phát',
          phone: '0283 812 4567',
        ),
      );
      await captureCase(
        tester,
        name: 'form__edit-conflict',
        size: size,
        child: PartnerCreatePage.edit(
          partnerId: 'p1',
          partnerType: PartnerType.organization,
          repository: ScriptedPartnerRepository(
            onCall: (m, _) {
              if (m == 'getDetail') return orgDetail;
              if (m == 'checkDuplicates') return <PartnerDuplicateMatchDto>[];
              throw const AppException(
                PartnerErrorCodes.stateChanged,
                serverMessage: 'Hồ sơ đã được cập nhật bởi người khác. Vui lòng tải lại rồi thử lại.',
              );
            },
          ),
          onUpdated: (_) {},
          onOpenExisting: (_) {},
        ),
        afterPump: (t) async {
          await t.enterText(find.byKey(const Key('input_phone')), '0283 812 9999');
          await t.pumpAndSettle();
          await t.tap(find.byKey(const Key('btn_save_view')));
        },
      );
    });

    testWidgets('golden form__leave ($w)', (tester) async {
      await captureCase(
        tester,
        name: 'form__leave',
        size: size,
        child: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () =>
                    showPartnerLeaveFormDialog(context: context, onLeave: () {}),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        afterPump: (t) async {
          await t.tap(find.text('open'));
        },
      );
    });

    testWidgets('golden duplicate__exact ($w)', (tester) async {
      await captureCase(
        tester,
        name: 'duplicate__exact',
        size: size,
        child: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showPartnerDuplicate(
                  context: context,
                  level: PartnerDuplicateMatchLevel.exact,
                  matches: const [
                    PartnerDuplicateMatchDto(
                      partnerId: 'p1',
                      displayName: 'Nguyễn Văn Hùng',
                      matchedField: PartnerDuplicateMatchField.phone,
                      matchLevel: PartnerDuplicateMatchLevel.exact,
                      partnerType: PartnerType.person,
                      matchedValue: '0912 345 678',
                    ),
                  ],
                  mine: const PartnerDuplicateInput(
                    isPerson: true,
                    name: 'Nguyễn Văn Hùng',
                    phone: '0912 345 678',
                    email: '',
                  ),
                  onBack: () {},
                  onOpen: (_) {},
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        afterPump: (t) async {
          await t.tap(find.text('open'));
        },
      );
    });

    testWidgets('golden duplicate__possible ($w)', (tester) async {
      await captureCase(
        tester,
        name: 'duplicate__possible',
        size: size,
        child: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showPartnerDuplicate(
                  context: context,
                  level: PartnerDuplicateMatchLevel.possible,
                  matches: const [
                    PartnerDuplicateMatchDto(
                      partnerId: 'p1',
                      displayName: 'Công ty TNHH Thú y An Phát',
                      matchedField: PartnerDuplicateMatchField.phone,
                      matchLevel: PartnerDuplicateMatchLevel.possible,
                      partnerType: PartnerType.organization,
                      matchedValue: '0283 812 4567',
                    ),
                    PartnerDuplicateMatchDto(
                      partnerId: 'p2',
                      displayName: 'Nguyễn Văn Hùng',
                      matchedField: PartnerDuplicateMatchField.email,
                      matchLevel: PartnerDuplicateMatchLevel.possible,
                      partnerType: PartnerType.person,
                      matchedValue: 'hung@anphat.vn',
                    ),
                  ],
                  mine: const PartnerDuplicateInput(
                    isPerson: false,
                    name: 'Công ty TNHH An Phát',
                    phone: '0283 812 4567',
                    email: 'hung@anphat.vn',
                  ),
                  onBack: () {},
                  onOpen: (_) {},
                  onContinue: () {},
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        afterPump: (t) async {
          await t.tap(find.text('open'));
        },
      );
    });

    testWidgets('golden picker__province ($w)', (tester) async {
      await captureCase(
        tester,
        name: 'picker__province',
        size: size,
        child: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () =>
                    showPartnerUnitPicker(context: context, units: units),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        afterPump: (t) async {
          await t.tap(find.text('open'));
        },
      );
    });

    testWidgets('golden picker__province-selected ($w)', (tester) async {
      await captureCase(
        tester,
        name: 'picker__province-selected',
        size: size,
        child: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showPartnerUnitPicker(
                  context: context,
                  units: units,
                  province: 'Thành phố Cần Thơ',
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        afterPump: (t) async {
          await t.tap(find.text('open'));
        },
      );
    });

    testWidgets('golden picker__province-empty ($w)', (tester) async {
      await captureCase(
        tester,
        name: 'picker__province-empty',
        size: size,
        child: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () =>
                    showPartnerUnitPicker(context: context, units: units),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        afterPump: (t) async {
          await t.tap(find.text('open'));
          await t.pumpAndSettle();
          await t.enterText(
            find.byKey(const Key('input_unit_search')),
            'sai gon',
          );
        },
      );
    });

    testWidgets('golden picker__ward ($w)', (tester) async {
      await captureCase(
        tester,
        name: 'picker__ward',
        size: size,
        child: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showPartnerUnitPicker(
                  context: context,
                  units: units,
                  province: 'Thành phố Cần Thơ',
                  ward: 'Phường An Bình',
                  initialTab: 1,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
        afterPump: (t) async {
          await t.tap(find.text('open'));
        },
      );
    });
  }
}
