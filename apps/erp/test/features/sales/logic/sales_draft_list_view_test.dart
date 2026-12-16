import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_draft_list_item_vm.dart';
import 'package:erp/features/sales/logic/sales_draft_list_state.dart';
import 'package:erp/features/sales/logic/sales_draft_list_view.dart';
import 'package:flutter_test/flutter_test.dart';

SalesDraftListItemVm _vm({
  String draftId = 'd1',
  String customerLabel = 'Nguyễn Văn Hùng',
  String? phone = '0912345678',
  String? note,
  int lineCount = 3,
  String? createdByName = 'Phạm Thu Hà',
  bool isOwnedByMe = true,
  SalesDraftUiStatus uiStatus = SalesDraftUiStatus.composing,
}) {
  return SalesDraftListItemVm(
    draftId: draftId,
    version: 1,
    updatedAt: DateTime.utc(2026, 11, 22, 3, 24),
    customerLabel: customerLabel,
    lineCount: lineCount,
    total: const MoneyDto(amountMinor: 437000, currencyCode: 'VND'),
    uiStatus: uiStatus,
    phone: phone,
    note: note,
    createdByName: createdByName,
    isOwnedByMe: isOwnedByMe,
  );
}

void main() {
  test('timestamp label', () {
    final now = DateTime.utc(2026, 11, 22, 3, 30); // 10:30 ICT
    expect(draftTimestampLabel(DateTime.utc(2026, 11, 22, 3, 24), now: now), '10:24');
    expect(draftTimestampLabel(DateTime.utc(2026, 11, 21, 10, 40), now: now), 'Hôm qua');
    expect(draftTimestampLabel(DateTime.utc(2026, 11, 18, 8, 12), now: now), '18/11');
    expect(
      draftTimestampLabel(
        DateTime.utc(2025, 12, 31, 15, 0), // 22:00 ICT 31/12/2025
        now: DateTime.utc(2026, 1, 1, 2, 0), // 09:00 ICT 01/01/2026
      ),
      'Hôm qua',
    );
  });

  test('phone line', () {
    expect(draftPhoneLine(_vm(phone: null), showCreatedBy: false), 'Không có số điện thoại');
    expect(
      draftPhoneLine(_vm(phone: '0912345678', createdByName: 'Phạm Thu Hà'), showCreatedBy: true),
      '0912345678 · Tạo bởi: Phạm Thu Hà',
    );
    expect(
      draftPhoneLine(_vm(phone: null, createdByName: '0909123456'), showCreatedBy: true),
      'Không có số điện thoại · Tạo bởi: 0909123456',
    );
    expect(
      draftPhoneLine(
        _vm(phone: '0912345678', createdByName: '123e4567-e89b-12d3-a456-426614174000'),
        showCreatedBy: true,
      ),
      '0912345678',
    );
  });

  test('initials', () {
    expect(draftInitials('Nguyễn Văn Hùng'), 'NH');
    expect(draftInitials('Khách lẻ'), 'KL');
    expect(draftInitials('Mai'), 'M');
    expect(draftInitials('  '), '?');
  });

  test('header count', () {
    const counts = SalesDraftCounts(mine: 4, all: 6, filtered: 4);
    expect(
      draftHeaderCount(
        const SalesDraftListLoaded(
          items: [],
          isDefaultEmpty: false,
          scope: SalesDraftScopeFilter.mine,
          counts: counts,
        ),
      ),
      4,
    );
    expect(
      draftHeaderCount(
        const SalesDraftListLoaded(
          items: [],
          isDefaultEmpty: false,
          scope: SalesDraftScopeFilter.all,
          counts: counts,
        ),
      ),
      6,
    );
    expect(
      draftHeaderCount(
        const SalesDraftListLoaded(items: [], isDefaultEmpty: false, counts: null),
      ),
      isNull,
    );
    expect(
      draftHeaderCount(
        const SalesDraftListLoaded(
          items: [],
          isDefaultEmpty: true,
          scope: SalesDraftScopeFilter.mine,
          counts: SalesDraftCounts(mine: 0, all: 2, filtered: 0),
        ),
      ),
      isNull,
    );
    expect(draftHeaderCount(const SalesDraftListBlocked()), isNull);
  });

  test('body branch', () {
    expect(draftListBodyBranch(const SalesDraftListInitial()), SalesDraftListBodyBranch.skeleton);
    expect(
      draftListBodyBranch(const SalesDraftListLoading(items: [], isFirstLoad: true)),
      SalesDraftListBodyBranch.skeleton,
    );
    expect(
      draftListBodyBranch(SalesDraftListLoading(items: [_vm(), _vm(draftId: 'd2'), _vm(draftId: 'd3')], isFirstLoad: false)),
      SalesDraftListBodyBranch.list,
    );
    expect(draftListBodyBranch(const SalesDraftListBlocked()), SalesDraftListBodyBranch.blocked);
    expect(draftListBodyBranch(const SalesDraftListError('err')), SalesDraftListBodyBranch.error);
    expect(
      draftListBodyBranch(const SalesDraftListLoaded(items: [], isDefaultEmpty: false, query: 'xyz')),
      SalesDraftListBodyBranch.noResult,
    );
    expect(
      draftListBodyBranch(const SalesDraftListLoaded(items: [], isDefaultEmpty: true)),
      SalesDraftListBodyBranch.empty,
    );
  });

  test('table layout', () {
    final w1280 = salesDraftTableLayout(1182);
    expect(w1280.showNote, isTrue);
    expect(w1280.customerWidth, closeTo(304.2, 0.2));
    expect(w1280.noteWidth, closeTo(397.8, 0.2));

    final w1024 = salesDraftTableLayout(926);
    expect(w1024.showNote, isTrue);
    expect(w1024.customerWidth, closeTo(193.27, 0.2));
    expect(w1024.noteWidth, closeTo(252.73, 0.2));

    final w840 = salesDraftTableLayout(742);
    expect(w840.showNote, isFalse);
    expect(w840.customerWidth, closeTo(278, 0.2));
  });
}
