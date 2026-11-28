import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/router/app_router.dart';
import 'package:erp/features/dashboard/presentation/widgets/erp_bottom_navigation.dart';
import 'package:erp/features/partner/logic/partner_permissions.dart';
import 'package:erp/features/partner/presentation/pages/partner_contact_select_page.dart';
import 'package:erp/features/partner/presentation/pages/partner_contacts_page.dart';
import 'package:erp/features/partner/presentation/pages/partner_detail_page.dart';
import 'package:erp/features/partner/presentation/pages/partner_list_page.dart';
import 'package:erp/features/partner/presentation/pages/partner_transform_page.dart';
import 'package:erp/features/partner/presentation/shared/partner_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_partner_repository.dart';
import '../support/partner_router_harness.dart';

const _wide = Size(1280, 800);
const _detailKey = Key('wgt_e01_u04_fr01_01');
const _noPermissionKey = Key('wgt_e01_u02_fr01_02');

void main() {
  setUp(setUpPartnerRouterTest);
  tearDown(tearDownPartnerRouterTest);

  group('Theme 3 — web toàn trang (1280 × 800)', () {
    testWidgets('1280 /partner: full-width table, no VListDetailLayout', (tester) async {
      final repo = FakePartnerRepository();
      await pumpPartnerApp(tester, repo: repo, size: _wide);

      expect(find.byType(PartnerListPage), findsOneWidget);
      expect(find.byType(PartnerTable), findsOneWidget);
      expect(find.byType(VListDetailLayout), findsNothing);
      expect(find.byType(PartnerDetailPage), findsNothing);
      expect(partnerSearchCalls(repo), 1);
    });

    testWidgets('1280: tapping a row goes to /partner/:id (full page), back returns to the list', (
      tester,
    ) async {
      final repo = FakePartnerRepository();
      await pumpPartnerApp(tester, repo: repo, size: _wide);

      await tester.tap(find.text('Nguyễn Văn A'));
      await tester.pumpAndSettle();

      expect(partnerCurrentPath, '/partner/p-person-1');
      expect(find.byKey(_detailKey), findsOneWidget);
      expect(find.byType(PartnerListPage), findsNothing);

      await tester.tap(find.byTooltip('Quay lại'));
      await tester.pumpAndSettle();

      expect(partnerCurrentPath, '/partner');
      expect(find.byType(PartnerListPage), findsOneWidget);
      expect(partnerSearchCalls(repo), 1);
    });

    testWidgets('1280: deep link /partner/p-person-1 then back goes to the list', (tester) async {
      final repo = FakePartnerRepository();
      await pumpPartnerApp(tester, repo: repo, size: _wide, location: '/partner/p-person-1');

      expect(find.byKey(_detailKey), findsOneWidget);
      expect(partnerSearchCalls(repo), 1);

      await tester.tap(find.byTooltip('Quay lại'));
      await tester.pumpAndSettle();

      expect(partnerCurrentPath, '/partner');
      expect(find.byType(PartnerListPage), findsOneWidget);
    });

    testWidgets('resize 1280 → 700 in detail then back works; and 700 → 1280', (tester) async {
      final repo = FakePartnerRepository();
      await pumpPartnerApp(tester, repo: repo, size: _wide);

      await tester.tap(find.text('Nguyễn Văn A'));
      await tester.pumpAndSettle();
      expect(partnerCurrentPath, '/partner/p-person-1');

      tester.view.physicalSize = const Size(700, 800);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Quay lại'));
      await tester.pumpAndSettle();
      expect(partnerCurrentPath, '/partner');
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Nguyễn Văn A'));
      await tester.pumpAndSettle();
      tester.view.physicalSize = _wide;
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Quay lại'));
      await tester.pumpAndSettle();
      expect(partnerCurrentPath, '/partner');
      expect(tester.takeException(), isNull);
    });

    testWidgets('1280 detail shows ← and it returns to the list', (tester) async {
      await pumpPartnerApp(
        tester,
        repo: FakePartnerRepository(),
        size: _wide,
        location: '/partner/p-person-1',
      );
      expect(
        find.descendant(of: find.byType(PartnerDetailPage), matching: find.byTooltip('Quay lại')),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Quay lại'));
      await tester.pumpAndSettle();
      expect(partnerCurrentPath, '/partner');
    });

    testWidgets('1280: Xem tổ chức uses go (URL /partner/<org>); 390 uses push', (tester) async {
      final repo = FakePartnerRepository(scenario: FakePartnerScenario.detailPersonPrimaryContact);
      await pumpPartnerApp(tester, repo: repo, size: _wide, location: '/partner/p-person-1');

      await tester.tap(find.textContaining('Thao tác'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chuyển thành tổ chức'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xem tổ chức'));
      await tester.pumpAndSettle();

      expect(partnerCurrentPath, '/partner/p-org-primary');
      expect(
        tester.widget<PartnerDetailPage>(find.byType(PartnerDetailPage)).partnerId,
        'p-org-primary',
      );
    });

    testWidgets('1280: delete from detail returns to /partner', (tester) async {
      final repo = FakePartnerRepository(scenario: FakePartnerScenario.detailPersonActive);
      await pumpPartnerApp(tester, repo: repo, size: _wide, location: '/partner/p-person-1');
      final before = partnerSearchCalls(repo);

      await tester.tap(find.textContaining('Thao tác'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa hồ sơ'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('soft_delete_confirm')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));

      expect(find.text('Đã xóa hồ sơ KH & NCC.'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 6));
      expect(partnerCurrentPath, '/partner');
      expect(find.byType(PartnerDetailPage), findsNothing);
      expect(partnerSearchCalls(repo), greaterThan(before));
    });

    testWidgets('W5: ngừng hoạt động → toast, danh sách tải lại (onMutated)', (tester) async {
      final repo = FakePartnerRepository(scenario: FakePartnerScenario.detailPersonActive);
      await pumpPartnerApp(tester, repo: repo, size: _wide, location: '/partner/p-person-1');
      final before = partnerSearchCalls(repo);

      await tester.tap(find.textContaining('Thao tác'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ngừng hoạt động'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('deactivate_confirm')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));

      expect(find.text('Đã ngừng hoạt động KH & NCC.'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 6));
      expect(partnerSearchCalls(repo), greaterThan(before));
    });

    testWidgets('W5: sửa → toast, danh sách tải lại (onMutated)', (tester) async {
      final repo = FakePartnerRepository(scenario: FakePartnerScenario.detailPersonActive);
      await pumpPartnerApp(tester, repo: repo, size: _wide, location: '/partner/p-person-1');
      final before = partnerSearchCalls(repo);

      await tester.tap(find.text('Chỉnh sửa'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('input_full_name')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('input_full_name')), 'Trần Thị Hoa');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn_save_view')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));

      expect(find.byKey(_detailKey), findsOneWidget);
      expect(find.text('Đã cập nhật hồ sơ KH & NCC'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 6));
      expect(partnerSearchCalls(repo), greaterThan(before));
    });

    testWidgets('W4: create opens new profile with created toast', (tester) async {
      final repo = FakePartnerRepository(scenario: FakePartnerScenario.createPersonOk);
      await pumpPartnerApp(tester, repo: repo, size: _wide);

      await tester.tap(find.byKey(const Key('btn_create_partner')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('partner_create_person')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('role_customer')));
      await tester.ensureVisible(find.byKey(const Key('input_full_name')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('input_full_name')), 'Nguyễn Văn Minh');
      await tester.enterText(find.byKey(const Key('input_phone')), '0901234567');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn_save_view')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pump(const Duration(milliseconds: 800));

      expect(partnerCurrentPath, '/partner/p-new-1');
      expect(find.byKey(_detailKey), findsOneWidget);
      expect(find.text('Đã tạo KH & NCC thành công'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 6));
    });

    testWidgets('1280: sheet thao tác trong hồ sơ là VSheetDialog, Esc đóng', (tester) async {
      await pumpPartnerApp(
        tester,
        repo: FakePartnerRepository(scenario: FakePartnerScenario.detailPersonActive),
        size: _wide,
        location: '/partner/p-person-1',
      );

      await tester.tap(find.textContaining('Thao tác'));
      await tester.pumpAndSettle();
      expect(find.byType(VSheetDialog), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(VSheetDialog), findsNothing);
    });
  });

  group('W1, W2, W10 (hẹp 390 × 844)', () {
    testWidgets('W1: list searches once; detail and back keep 1 call', (tester) async {
      final repo = FakePartnerRepository();
      await pumpPartnerApp(tester, repo: repo);
      expect(partnerSearchCalls(repo), 1);

      await tester.tap(find.text('Nguyễn Văn A'));
      await tester.pumpAndSettle();
      appRouter.pop();
      await tester.pumpAndSettle();

      expect(find.byType(PartnerListPage), findsOneWidget);
      expect(partnerSearchCalls(repo), 1);
    });

    testWidgets('W2: no partner.view blocks list and detail, no RPC', (tester) async {
      final repo = FakePartnerRepository();
      await pumpPartnerApp(tester, repo: repo, permissions: const {});
      expect(find.byKey(_noPermissionKey), findsOneWidget);
      expect(find.text('Bạn không có quyền xem\nKH & NCC'), findsOneWidget);

      appRouter.go('/partner/p-person-1');
      await tester.pumpAndSettle();

      expect(find.byKey(_noPermissionKey), findsOneWidget);
      expect(find.text('Bạn không có quyền xem\nKH & NCC'), findsOneWidget);
      expect(find.byKey(_detailKey), findsNothing);
      expect(repo.calls, isNot(contains('getDetail')));
      expect(repo.calls, isNot(contains('search')));
    });

    testWidgets('W2: có partner.view → không thấy màn chặn', (tester) async {
      await pumpPartnerApp(
        tester,
        repo: FakePartnerRepository(),
        permissions: const {PartnerPermissions.view},
      );
      expect(find.text('Bạn không có quyền xem\nKH & NCC'), findsNothing);
      expect(find.byType(PartnerListPage), findsOneWidget);
    });

    testWidgets('W10: xem hồ sơ vẫn thấy thanh tab dưới; nút ← về danh sách', (tester) async {
      await pumpPartnerApp(tester, repo: FakePartnerRepository());
      await tester.tap(find.text('Nguyễn Văn A'));
      await tester.pumpAndSettle();

      expect(find.byKey(_detailKey), findsOneWidget);
      expect(find.byType(ErpBottomNavigation), findsOneWidget);

      await tester.tap(find.byTooltip('Quay lại'));
      await tester.pumpAndSettle();
      expect(find.byKey(_detailKey), findsNothing);
      expect(find.byType(PartnerListPage), findsOneWidget);
      expect(partnerCurrentPath, '/partner');
    });
  });

  group('R1 — 1280: transform thiếu extra, thao tác người liên hệ', () {
    testWidgets('R1-1: /partner/:id/transform thiếu extra → về hồ sơ, không lỗi GlobalKey', (
      tester,
    ) async {
      await pumpPartnerApp(
        tester,
        repo: FakePartnerRepository(scenario: FakePartnerScenario.detailPersonActive),
        size: _wide,
        location: '/partner',
      );
      appRouter.go('/partner/p-person-1/transform');
      await tester.pumpAndSettle();

      expect(find.byType(PartnerTransformPage), findsNothing);
      expect(find.byKey(_detailKey), findsOneWidget);
      expect(partnerCurrentPath, '/partner/p-person-1');
      expect(tester.takeException(), isNull);
    });

    testWidgets('R1-2: vào "Người liên hệ" rồi quay lại → search tăng 1', (tester) async {
      final repo = FakePartnerRepository(
        scenario: FakePartnerScenario.detailOrganizationWithContacts,
      );
      await pumpPartnerApp(tester, repo: repo, size: _wide, location: '/partner/p-org-1');
      final before = partnerSearchCalls(repo);

      await tester.tap(find.text('Người liên hệ'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.textContaining('Xem tất cả ('));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Xem tất cả ('));
      await tester.pumpAndSettle();
      expect(find.byType(PartnerContactsPage), findsOneWidget);
      await tester.tap(find.byTooltip('Quay lại'));
      await tester.pumpAndSettle();

      expect(partnerSearchCalls(repo), before + 1);
    });

    testWidgets('R1-2: thêm người có sẵn từ hồ sơ → search tăng 1', (tester) async {
      final repo = OrganizationDetailMixedSearchRepository();
      await pumpPartnerApp(tester, repo: repo, size: _wide, location: '/partner/p-org-1');

      await tester.tap(find.text('Người liên hệ'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Thêm người liên hệ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Thêm người liên hệ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chọn từ cá nhân có sẵn'));
      await tester.pumpAndSettle();
      expect(find.byType(PartnerContactSelectPage), findsOneWidget);
      await tester.tap(find.text('Nguyễn Văn A').last);
      await tester.pumpAndSettle();
      final before = partnerSearchCalls(repo);

      await tester.tap(find.byKey(const Key('btn_contact_select_submit')));
      await tester.pumpAndSettle();

      expect(repo.calls, contains('addContact'));
      expect(partnerSearchCalls(repo), before + 1);
    });
  });
}
