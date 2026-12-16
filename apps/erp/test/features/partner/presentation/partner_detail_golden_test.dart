import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_models.dart';
import 'package:erp/features/inventory/data/goods_receipt/goods_receipt_repository.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_repository.dart';
import 'package:erp/features/inventory/presentation/goods_receipt/receipt_history_section.dart';
import 'package:erp/features/inventory/presentation/supplier_program/supplier_programs_section.dart';
import 'package:erp/features/partner/data/models/partner_models.dart';
import 'package:erp/features/partner/presentation.dart';
import 'package:erp/features/partner/presentation/pages/partner_change_history_page.dart';
import 'package:erp/features/partner/presentation/pages/partner_detail_page.dart';
import 'package:erp/features/receivable/data/receivable_models.dart';
import 'package:erp/features/receivable/data/receivable_repository.dart';
import 'package:erp/features/receivable/presentation/widgets/customer_receivable_summary_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../receivable/presentation/receivable_test_harness.dart' show loadInterFont, repoRoot;
import '../support/scripted_partner_repository.dart';

Future<void> _loadMonoAndIconFonts() async {
  final mono = FontLoader(VTypography.monoFontFamily);
  final monoDir = '${repoRoot()}/packages/c45_design_system/assets/fonts/ttf_JetBrainsMono';
  for (final f in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final bytes = await File('$monoDir/JetBrainsMono-$f.ttf').readAsBytes();
    mono.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await mono.load();

  final configFile = File('${repoRoot()}/.dart_tool/package_config.json');
  final config = jsonDecode(await configFile.readAsString()) as Map<String, dynamic>;
  final entry = (config['packages'] as List).cast<Map<String, dynamic>>().firstWhere(
    (p) => p['name'] == 'lucide_icons_flutter',
  );
  final root = configFile.uri.resolve(entry['rootUri'] as String);
  final ttf = File.fromUri(
    Uri.parse(root.toString().endsWith('/') ? '$root' : '$root/').resolve('assets/lucide.ttf'),
  );
  if (!ttf.existsSync()) return;
  final bytes = await ttf.readAsBytes();
  final lucide = FontLoader('packages/lucide_icons_flutter/Lucide')
    ..addFont(Future.value(ByteData.view(bytes.buffer)));
  await lucide.load();
}

String _goldenPath(String name) => '${repoRoot()}/apps/erp/test/goldens/T3/T3-F3/$name';

const _allActions = [
  PartnerAvailableAction.update,
  PartnerAvailableAction.transform,
  PartnerAvailableAction.deactivate,
  PartnerAvailableAction.delete,
];

final _p1 = PartnerDetailDto(
  partnerId: 'p1',
  partnerType: PartnerType.organization,
  status: PartnerStatus.active,
  displayName: 'Công ty TNHH Thú y An Phát',
  roles: const [PartnerRoleType.customer, PartnerRoleType.supplier],
  availableActions: const [
    PartnerAvailableAction.update,
    PartnerAvailableAction.deactivate,
    PartnerAvailableAction.delete,
  ],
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
      invoiceEmail: 'ketoan@anphat.vn',
      invoiceAddress: '12 Nguyễn Văn Cừ, Phường An Bình, Thành phố Cần Thơ',
    ),
    delivery: DeliveryAddressInput(
      province: 'Thành phố Cần Thơ',
      commune: 'Phường An Bình',
      address: '12 Nguyễn Văn Cừ',
    ),
    note: 'Giao hàng buổi sáng.',
  ),
  contacts: const [
    PartnerContactDto(
      personPartnerId: 'c1',
      displayName: 'Phạm Thu Hà',
      isPrimary: true,
      status: PartnerStatus.active,
      contactRole: 'Quản lý kinh doanh',
      phone: '0905 667 788',
      email: 'ha.pt@anphat.vn',
    ),
    PartnerContactDto(
      personPartnerId: 'c2',
      displayName: 'Lê Văn Tâm',
      isPrimary: false,
      status: PartnerStatus.active,
      contactRole: 'Kế toán',
      phone: '0918 223 344',
    ),
  ],
);

final _p2 = PartnerDetailDto(
  partnerId: 'p2',
  partnerType: PartnerType.person,
  status: PartnerStatus.active,
  displayName: 'Nguyễn Văn Hùng',
  roles: const [PartnerRoleType.customer],
  availableActions: _allActions,
  expectedVersion: 1,
  personProfile: PersonProfileDto(
    title: PersonTitle('Anh'),
    fullName: 'Nguyễn Văn Hùng',
    phone: '0912 345 678',
    email: 'hung.nv@gmail.com',
  ),
);

const _p4 = PartnerDetailDto(
  partnerId: 'p4',
  partnerType: PartnerType.organization,
  status: PartnerStatus.active,
  displayName: 'Công ty CP Dược Thú y Sài Gòn',
  roles: [PartnerRoleType.supplier],
  availableActions: [
    PartnerAvailableAction.update,
    PartnerAvailableAction.deactivate,
    PartnerAvailableAction.delete,
  ],
  expectedVersion: 1,
  organizationProfile: OrganizationProfileDto(
    organizationType: OrganizationType.company,
    organizationName: 'Công ty CP Dược Thú y Sài Gòn',
    intlName: 'Saigon Vet Pharma JSC',
    phone: '0283 999 1234',
    taxCode: '0301122334-001',
    invoice: InvoiceProfileInput(
      invoiceName: 'CÔNG TY CP DƯỢC THÚ Y SÀI GÒN',
      invoiceAddress: '45 Lê Lợi, Phường Bến Thành, Thành phố Hồ Chí Minh',
    ),
  ),
);

final _p5 = PartnerDetailDto(
  partnerId: 'p5',
  partnerType: PartnerType.person,
  status: PartnerStatus.inactive,
  displayName: 'Trần Thị Mai',
  roles: const [PartnerRoleType.customer],
  availableActions: const [
    PartnerAvailableAction.update,
    PartnerAvailableAction.reactivate,
    PartnerAvailableAction.delete,
  ],
  expectedVersion: 1,
  personProfile: PersonProfileDto(
    title: PersonTitle('Chị'),
    fullName: 'Trần Thị Mai',
    nickname: 'Chị Mai',
    phone: '0987 654 321',
    delivery: const DeliveryAddressInput(province: 'Tỉnh Vĩnh Long'),
  ),
);

const _pSystem = PartnerDetailDto(
  partnerId: 'p6',
  partnerType: PartnerType.organization,
  status: PartnerStatus.active,
  displayName: 'Mua lẻ / khác',
  roles: [PartnerRoleType.supplier],
  availableActions: [PartnerAvailableAction.viewHistory],
  expectedVersion: 1,
  isSystem: true,
  organizationProfile: OrganizationProfileDto(
    organizationType: OrganizationType.other,
    organizationName: 'Mua lẻ / khác',
    phone: '',
  ),
);

final _p7 = PartnerDetailDto(
  partnerId: 'p7',
  partnerType: PartnerType.person,
  status: PartnerStatus.active,
  displayName: 'Lê Hoàng Phúc',
  roles: const [PartnerRoleType.customer, PartnerRoleType.supplier],
  availableActions: _allActions,
  expectedVersion: 1,
  primaryContactOrganizationId: 'org-mt',
  primaryContactOrganizationName: 'Đại lý Thuốc thú y Minh Tâm',
  personProfile: PersonProfileDto(
    title: PersonTitle('Anh'),
    fullName: 'Lê Hoàng Phúc',
    phone: '0903 112 233',
    email: 'phuc.lh@gmail.com',
    taxCode: '8012345678',
    invoice: const InvoiceProfileInput(
      invoiceName: 'LÊ HOÀNG PHÚC',
      invoiceAddress: '88 Trần Hưng Đạo, Phường Ninh Kiều, Thành phố Cần Thơ',
    ),
  ),
);

final _historyLogs = <PartnerActionLog>[
  PartnerActionLog(
    actionLogId: 'l1',
    actionType: PartnerActionType.deactivate,
    createdAt: DateTime.utc(2026, 11, 21, 9, 40),
    actorUserId: '3f9a2c1b-7d4e-4f0a-9b1c-2e8d5a6f7c90',
    reason: 'Tạm ngưng hợp tác cuối năm',
    beforeState: const {'status': 'active'},
    afterState: const {'status': 'inactive'},
  ),
  PartnerActionLog(
    actionLogId: 'l2',
    actionType: PartnerActionType.update,
    createdAt: DateTime.utc(2026, 11, 18, 2, 5),
    actorUserId: '3f9a2c1b-7d4e-4f0a-9b1c-2e8d5a6f7c90',
    beforeState: const {
      'organization_profile': {
        'phone': '0283 812 4567',
        'invoice': {'invoice_name': 'CTY AN PHÁT'},
      },
    },
    afterState: const {
      'organization_profile': {
        'phone': '0283 812 9999',
        'email': 'lienhe@anphat.vn',
        'invoice': {'invoice_name': 'CÔNG TY TNHH THÚ Y AN PHÁT'},
      },
    },
  ),
  PartnerActionLog(
    actionLogId: 'l3',
    actionType: PartnerActionType.addContact,
    createdAt: DateTime.utc(2026, 10, 12, 7, 22),
    actorUserId: 'a71c09e4-1b2f-4c3d-8e9f-0a1b2c3d4e5f',
  ),
  PartnerActionLog(
    actionLogId: 'l4',
    actionType: PartnerActionType.create,
    createdAt: DateTime.utc(2026, 10, 2, 1, 15),
    actorUserId: '3f9a2c1b-7d4e-4f0a-9b1c-2e8d5a6f7c90',
  ),
];

class _FakeReceivableRepo extends Fake implements ReceivableRepository {
  _FakeReceivableRepo({this.summary, this.pending});

  final CustomerReceivableSummary? summary;
  final Completer<CustomerReceivableSummary>? pending;

  @override
  Future<CustomerReceivableSummary> getSummary(String customerId) async {
    if (pending != null) return pending!.future;
    return summary ??
        const CustomerReceivableSummary(outstandingMinor: 0, openOrderCount: 0, maxOverdueDays: 0);
  }
}

class _FakeProgramRepo extends Fake implements SupplierProgramRepository {
  List<ProgramRow> rows = const [];
  Completer<List<ProgramRow>>? pending;
  Object? error;

  @override
  Future<List<ProgramRow>> list() async {
    if (pending != null) return pending!.future;
    if (error != null) throw error!;
    return rows;
  }
}

class _FakeReceiptRepo extends Fake implements GoodsReceiptRepository {
  _FakeReceiptRepo({this.rows = const [], this.pending});

  @override
  Stream<String> get recorded => const Stream.empty();

  final List<ReceiptListRow> rows;
  final Completer<List<ReceiptListRow>>? pending;

  @override
  Future<List<ReceiptListRow>> list({String? supplierId, int limit = 100}) async {
    if (pending != null) return pending!.future;
    return rows;
  }
}

void main() {
  final getIt = GetIt.instance;
  late _FakeProgramRepo programRepo;

  setUpAll(() async {
    await loadInterFont();
    await _loadMonoAndIconFonts();
  });

  setUp(() async {
    await getIt.reset();
    programRepo = _FakeProgramRepo()
      ..rows = [
        ProgramRow(
          id: 'pr1',
          name: 'Giảm giá Vemedim quý IV',
          supplierId: 'p1',
          supplierName: 'An Phát',
          kind: ProgramKind.tierDiscount,
          status: ProgramStatus.active,
          startedOn: DateTime.utc(2026, 10, 1),
          productIds: const ['1'],
          productCount: 1,
          commonUom: 'hộp',
          tiers: const [ProgramTier(minQty: 10, discountPercent: 5)],
          progressQty: 0,
        ),
        ProgramRow(
          id: 'pr2',
          name: 'Thưởng doanh số 2026',
          supplierId: 'p1',
          supplierName: 'An Phát',
          kind: ProgramKind.volumeRebate,
          status: ProgramStatus.reached,
          startedOn: DateTime.utc(2026, 10, 1),
          productIds: const ['1'],
          productCount: 1,
          commonUom: 'hộp',
          tiers: const [],
          targetQty: 1000,
          progressQty: 1200,
          rebatePercent: 5,
        ),
      ];
    getIt.registerSingleton<SupplierProgramRepository>(programRepo);
  });

  tearDown(() async => getIt.reset());

  Future<void> snap(
    WidgetTester tester,
    String caseName,
    int width,
    Widget widget, {
    bool settle = true,
    bool scrollEnd = false,
    void Function(BuildContext pageContext)? act,
  }) async {
    final size = width == 390 ? const Size(390, 844) : const Size(1280, 800);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: VTheme.lightTheme,
        home: widget,
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }

    if (act != null) {
      act(tester.element(find.byKey(const Key('wgt_e01_u04_fr01_01'))));
      await tester.pumpAndSettle();
    }

    if (scrollEnd) {
      final scroll = find.byType(Scrollable);
      if (scroll.evaluate().isNotEmpty) {
        final ctrl = tester.state<ScrollableState>(scroll.first).position;
        ctrl.jumpTo(ctrl.maxScrollExtent);
        await tester.pumpAndSettle();
      }
    }

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(_goldenPath('flutter-$caseName-$width.png')),
    );
  }

  Widget buildDetail(
    PartnerDetailDto dto, {
    ReceivableRepository? recRepo,
    GoodsReceiptRepository? rcRepo,
    bool showCreateToast = false,
    bool showTransformToast = false,
    Object? detailError,
    bool loadingDetail = false,
  }) {
    final pendingDetail = Completer<PartnerDetailDto>();
    final repo = ScriptedPartnerRepository(
      onCall: (m, _) {
        if (m == 'getDetail') {
          if (loadingDetail) return pendingDetail.future;
          if (detailError != null) throw detailError;
          return dto;
        }
        return null;
      },
    );
    final receivableRepo =
        recRepo ??
        _FakeReceivableRepo(
          summary: dto.partnerId == 'p1'
              ? const CustomerReceivableSummary(
                  outstandingMinor: 18000000,
                  openOrderCount: 3,
                  maxOverdueDays: 8,
                )
              : dto.partnerId == 'p7'
              ? const CustomerReceivableSummary(
                  outstandingMinor: 2350000,
                  openOrderCount: 1,
                  maxOverdueDays: 0,
                )
              : const CustomerReceivableSummary(
                  outstandingMinor: 0,
                  openOrderCount: 0,
                  maxOverdueDays: 0,
                ),
        );
    final receiptRepo =
        rcRepo ??
        _FakeReceiptRepo(
          rows: dto.partnerId == 'p1'
              ? const [
                  ReceiptListRow(
                    receiptId: 'r1',
                    receiptNo: 'PN-261118-01',
                    supplierId: 'p1',
                    supplierName: 'An Phát',
                    supplierIsSystem: false,
                    businessDate: '2026-11-18',
                    lineCount: 3,
                    lotCount: 4,
                    landedTotalVnd: 12500000,
                    createdByName: 'A',
                    createdAt: '2026-11-18T08:00:00Z',
                  ),
                ]
              : dto.partnerId == 'p7'
              ? const [
                  ReceiptListRow(
                    receiptId: 'r2',
                    receiptNo: 'PN-261020-01',
                    supplierId: 'p7',
                    supplierName: 'Phúc',
                    supplierIsSystem: false,
                    businessDate: '2026-10-20',
                    lineCount: 2,
                    lotCount: 2,
                    landedTotalVnd: 4800000,
                    createdByName: 'A',
                    createdAt: '2026-10-20T08:00:00Z',
                  ),
                ]
              : const [],
        );

    return PartnerDetailPage(
      partnerId: dto.partnerId,
      repository: repo,
      showCreateSuccessToast: showCreateToast,
      showTransformSuccessToast: showTransformToast,
      customerSection: (ctx, d, layout) => CustomerReceivableSummaryCard(
        customerId: d.partnerId,
        repository: receivableRepo,
        today: DateTime(2026, 11, 27),
        layout: layout,
      ),
      supplierSections: (ctx, d, layout) => [
        SupplierProgramsSection(partnerId: d.partnerId, layout: layout),
        ReceiptHistorySection(
          supplierId: d.partnerId,
          repository: receiptRepo,
          layout: layout,
          onViewAll: () {},
          onOpenReceipt: (_) {},
        ),
      ],
    );
  }

  for (final w in [390, 1280]) {
    testWidgets('golden detail__org-both $w', (t) async {
      await snap(t, 'detail__org-both', w, buildDetail(_p1));
    });
    testWidgets('golden detail__org-both-end $w', (t) async {
      await snap(t, 'detail__org-both-end', w, buildDetail(_p1), scrollEnd: true);
    });
    testWidgets('golden detail__blocks-loading $w', (t) async {
      programRepo.pending = Completer<List<ProgramRow>>();
      await snap(
        t,
        'detail__blocks-loading',
        w,
        buildDetail(
          _p1,
          recRepo: _FakeReceivableRepo(pending: Completer<CustomerReceivableSummary>()),
          rcRepo: _FakeReceiptRepo(pending: Completer<List<ReceiptListRow>>()),
        ),
        settle: false,
      );
    });
    testWidgets('golden detail__programs-error $w', (t) async {
      programRepo.error = const AppException(AppErrorCode.unknown);
      await snap(t, 'detail__programs-error', w, buildDetail(_p1));
    });
    testWidgets('golden detail__person-missing $w', (t) async {
      await snap(t, 'detail__person-missing', w, buildDetail(_p2));
    });
    testWidgets('golden detail__supplier-empty $w', (t) async {
      programRepo.rows = const [];
      await snap(t, 'detail__supplier-empty', w, buildDetail(_p4));
    });
    testWidgets('golden detail__person-both $w', (t) async {
      programRepo.rows = const [];
      await snap(t, 'detail__person-both', w, buildDetail(_p7));
    });
    testWidgets('golden detail__inactive $w', (t) async {
      await snap(t, 'detail__inactive', w, buildDetail(_p5));
    });
    testWidgets('golden detail__system $w', (t) async {
      await snap(t, 'detail__system', w, buildDetail(_pSystem));
    });
    testWidgets('golden detail__system-end $w', (t) async {
      await snap(t, 'detail__system-end', w, buildDetail(_pSystem), scrollEnd: true);
    });
    testWidgets('golden detail__loading $w', (t) async {
      await snap(t, 'detail__loading', w, buildDetail(_p1, loadingDetail: true), settle: false);
    });
    testWidgets('golden detail__error $w', (t) async {
      await snap(
        t,
        'detail__error',
        w,
        buildDetail(_p1, detailError: const AppException(AppErrorCode.unknown)),
      );
    });
    testWidgets('golden detail__not-found $w', (t) async {
      await snap(
        t,
        'detail__not-found',
        w,
        buildDetail(_p1, detailError: const AppException(AppErrorCode.notFound)),
      );
    });
    testWidgets('golden detail__no-permission $w', (t) async {
      await snap(
        t,
        'detail__no-permission',
        w,
        buildDetail(_p1, detailError: const AppException(AppErrorCode.noPermission)),
      );
    });
    testWidgets('golden detail__toast-created $w', (t) async {
      await snap(t, 'detail__toast-created', w, buildDetail(_p2, showCreateToast: true));
    });
    testWidgets('golden detail__toast-updated $w', (t) async {
      await snap(
        t,
        'detail__toast-updated',
        w,
        buildDetail(_p1),
        act: (ctx) => showPartnerUpdateSuccessToast(ctx),
      );
    });
    testWidgets('golden detail__toast-deactivated $w', (t) async {
      await snap(
        t,
        'detail__toast-deactivated',
        w,
        buildDetail(_p1),
        act: (ctx) => showPartnerDeactivateSuccessToast(ctx),
      );
    });
    testWidgets('golden detail__toast-failed $w', (t) async {
      await snap(
        t,
        'detail__toast-failed',
        w,
        buildDetail(_p1),
        act: (ctx) => showPartnerToast(
          ctx,
          title: 'Không thành công',
          message: 'Hồ sơ đã được cập nhật bởi người khác. Vui lòng tải lại.',
          type: VToastType.danger,
        ),
      );
    });
    testWidgets('golden detail__toast-transformed $w', (t) async {
      await snap(t, 'detail__toast-transformed', w, buildDetail(_p1, showTransformToast: true));
    });
    testWidgets('golden detail-sheet__actions-person $w', (t) async {
      await snap(
        t,
        'detail-sheet__actions-person',
        w,
        Scaffold(body: PartnerActionsSheet(dto: _p2)),
      );
    });
    testWidgets('golden detail-sheet__actions-org $w', (t) async {
      await snap(
        t,
        'detail-sheet__actions-org',
        w,
        Scaffold(body: PartnerActionsSheet(dto: _p1)),
      );
    });
    testWidgets('golden detail-sheet__actions-inactive $w', (t) async {
      await snap(
        t,
        'detail-sheet__actions-inactive',
        w,
        Scaffold(body: PartnerActionsSheet(dto: _p5)),
      );
    });
    testWidgets('golden detail-sheet__deactivate $w', (t) async {
      await snap(
        t,
        'detail-sheet__deactivate',
        w,
        const Scaffold(body: PartnerStatusConfirmSheet(kind: PartnerStatusConfirmKind.deactivate)),
      );
    });
    testWidgets('golden detail-sheet__deactivate-primary $w', (t) async {
      await snap(
        t,
        'detail-sheet__deactivate-primary',
        w,
        const Scaffold(
          body: PartnerStatusConfirmSheet(
            kind: PartnerStatusConfirmKind.deactivate,
            primaryOf: 'Đại lý Thuốc thú y Minh Tâm',
          ),
        ),
      );
    });
    testWidgets('golden detail-sheet__reactivate $w', (t) async {
      await snap(
        t,
        'detail-sheet__reactivate',
        w,
        const Scaffold(body: PartnerStatusConfirmSheet(kind: PartnerStatusConfirmKind.reactivate)),
      );
    });
    testWidgets('golden detail-sheet__delete-confirm $w', (t) async {
      await snap(
        t,
        'detail-sheet__delete-confirm',
        w,
        const Scaffold(body: PartnerSoftDeleteConfirmationSheet()),
      );
    });
    testWidgets('golden detail-sheet__delete-blocked $w', (t) async {
      await snap(
        t,
        'detail-sheet__delete-blocked',
        w,
        const Scaffold(body: PartnerDeleteBlockedSheet(showDeactivateAction: true)),
      );
    });
    testWidgets('golden detail-sheet__delete-blocked-inactive $w', (t) async {
      await snap(
        t,
        'detail-sheet__delete-blocked-inactive',
        w,
        const Scaffold(body: PartnerDeleteBlockedSheet(showDeactivateAction: false)),
      );
    });
    testWidgets('golden detail-sheet__delete-primary-blocked $w', (t) async {
      await snap(
        t,
        'detail-sheet__delete-primary-blocked',
        w,
        const Scaffold(
          body: PartnerDeletePrimaryContactBlockedSheet(
            organizationName: 'Đại lý Thuốc thú y Minh Tâm',
          ),
        ),
      );
    });
    testWidgets('golden detail-sheet__transform-primary-blocked $w', (t) async {
      await snap(
        t,
        'detail-sheet__transform-primary-blocked',
        w,
        const Scaffold(
          body: PartnerTransformPrimaryContactBlockedSheet(
            organizationName: 'Đại lý Thuốc thú y Minh Tâm',
          ),
        ),
      );
    });
    testWidgets('golden detail-sheet__add-contact-method $w', (t) async {
      await snap(
        t,
        'detail-sheet__add-contact-method',
        w,
        const Scaffold(body: PartnerContactAddMethodSheet()),
      );
    });
    testWidgets('golden history__loaded $w', (t) async {
      final repo = ScriptedPartnerRepository(
        onCall: (m, _) => m == 'getActionLogs'
            ? PartnerActionLogPage(
                items: _historyLogs,
                total: _historyLogs.length,
                page: 1,
                limit: 20,
              )
            : null,
      );
      await snap(
        t,
        'history__loaded',
        w,
        PartnerChangeHistoryPage(
          partnerId: 'p1',
          partnerName: 'Công ty TNHH Thú y An Phát',
          repository: repo,
        ),
      );
    });
    testWidgets('golden history__loading $w', (t) async {
      final pending = Completer<PartnerActionLogPage>();
      final repo = ScriptedPartnerRepository(onCall: (_, _) => pending.future);
      await snap(
        t,
        'history__loading',
        w,
        PartnerChangeHistoryPage(
          partnerId: 'p1',
          partnerName: 'Công ty TNHH Thú y An Phát',
          repository: repo,
        ),
        settle: false,
      );
    });
    testWidgets('golden history__empty $w', (t) async {
      final repo = ScriptedPartnerRepository(
        onCall: (_, _) => const PartnerActionLogPage(items: [], total: 0, page: 1, limit: 20),
      );
      await snap(
        t,
        'history__empty',
        w,
        PartnerChangeHistoryPage(
          partnerId: 'p1',
          partnerName: 'Công ty TNHH Thú y An Phát',
          repository: repo,
        ),
      );
    });
    testWidgets('golden history__error $w', (t) async {
      final repo = ScriptedPartnerRepository(
        onCall: (_, _) => throw const AppException(AppErrorCode.unknown),
      );
      await snap(
        t,
        'history__error',
        w,
        PartnerChangeHistoryPage(
          partnerId: 'p1',
          partnerName: 'Công ty TNHH Thú y An Phát',
          repository: repo,
        ),
      );
    });
  }
}
