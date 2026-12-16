import 'dart:ui';

import 'package:erp/features/sales/data/models.dart';
import 'package:erp/features/sales/logic/sales_order_list_item_vm.dart';
import 'package:erp/features/sales/logic/sales_order_list_state.dart';
import 'package:erp/features/sales/logic/sales_order_list_view.dart';
import 'package:erp/features/sales/logic/sales_order_saved_search_preset.dart';
import 'package:flutter_test/flutter_test.dart';

SalesOrderListItemVm _vm({
  SalesOrderLifecycleStatus lifecycle = SalesOrderLifecycleStatus.completed,
  SalesSettlementStatus settlement = SalesSettlementStatus.paid,
}) {
  return SalesOrderListItemVm(
    salesOrderId: 'o1',
    orderNumber: 'DH-000130',
    sourceVersion: 1,
    completedAt: DateTime.utc(2026, 11, 22, 3, 32),
    customerLabel: 'Nguyễn Văn Hùng',
    total: const MoneyDto(amountMinor: 441000, currencyCode: 'VND'),
    lifecycleStatus: lifecycle,
    lockStatus: SalesOrderLockStatus.unlocked,
    settlementStatus: settlement,
  );
}

void main() {
  test('time label', () {
    // 2026-11-22 10:30 ICT == 2026-11-22 03:30 UTC
    final now = DateTime.utc(2026, 11, 22, 3, 30);

    expect(orderTimeLabel(DateTime.utc(2026, 11, 22, 3, 32), now: now), '10:32');
    expect(orderTimeLabel(DateTime.utc(2026, 11, 21, 10, 40), now: now), '17:40 21/11');
    expect(orderTimeLabel(DateTime.utc(2025, 12, 31, 8, 5), now: now), '15:05 31/12/2025');
  });

  test('settlement tag web', () {
    expect(
      orderSettlementTag(_vm(settlement: SalesSettlementStatus.paid)),
      const SalesOrderSettlementTag(label: 'Đã thanh toán', tone: SalesOrderTagTone.success),
    );
    expect(
      orderSettlementTag(_vm(settlement: SalesSettlementStatus.noBalance)),
      const SalesOrderSettlementTag(label: 'Đã thanh toán', tone: SalesOrderTagTone.success),
    );
    expect(
      orderSettlementTag(_vm(settlement: SalesSettlementStatus.partiallyPaid)),
      const SalesOrderSettlementTag(label: 'Còn phải thu', tone: SalesOrderTagTone.warning),
    );
    expect(
      orderSettlementTag(_vm(settlement: SalesSettlementStatus.partiallyRefunded)),
      const SalesOrderSettlementTag(label: 'Còn phải thu', tone: SalesOrderTagTone.warning),
    );
    expect(
      orderSettlementTag(_vm(settlement: SalesSettlementStatus.unpaid)),
      const SalesOrderSettlementTag(label: 'Chưa thu', tone: SalesOrderTagTone.warning),
    );
    expect(
      orderSettlementTag(_vm(settlement: SalesSettlementStatus.refunded)),
      const SalesOrderSettlementTag(label: 'Đã hoàn tiền', tone: SalesOrderTagTone.muted),
    );
    expect(
      orderSettlementTag(
        _vm(
          lifecycle: SalesOrderLifecycleStatus.cancelled,
          settlement: SalesSettlementStatus.unpaid,
        ),
      ),
      const SalesOrderSettlementTag(label: '—', tone: SalesOrderTagTone.muted),
    );
  });

  test('row tag iphone', () {
    expect(
      orderRowTag(
        _vm(
          lifecycle: SalesOrderLifecycleStatus.cancelled,
          settlement: SalesSettlementStatus.unpaid,
        ),
      ),
      const SalesOrderSettlementTag(label: 'Đã hủy', tone: SalesOrderTagTone.danger),
    );
    expect(
      orderRowTag(_vm(settlement: SalesSettlementStatus.unpaid)),
      const SalesOrderSettlementTag(label: 'Chưa thu', tone: SalesOrderTagTone.warning),
    );
    expect(
      orderRowTag(_vm(settlement: SalesSettlementStatus.partiallyPaid)),
      const SalesOrderSettlementTag(label: 'Còn phải thu', tone: SalesOrderTagTone.warning),
    );
    expect(
      orderRowTag(_vm(settlement: SalesSettlementStatus.partiallyRefunded)),
      const SalesOrderSettlementTag(label: 'Còn phải thu', tone: SalesOrderTagTone.warning),
    );
    expect(orderRowTag(_vm(settlement: SalesSettlementStatus.paid)), isNull);
    expect(orderRowTag(_vm(settlement: SalesSettlementStatus.refunded)), isNull);
    expect(orderRowTag(_vm(settlement: SalesSettlementStatus.noBalance)), isNull);
  });

  test('body branch', () {
    final item = _vm();
    expect(orderListBodyBranch(const SalesOrderListInitial()), SalesOrderListBodyBranch.skeleton);
    expect(
      orderListBodyBranch(SalesOrderListLoading(items: [item])),
      SalesOrderListBodyBranch.skeleton,
    );
    expect(orderListBodyBranch(const SalesOrderListBlocked()), SalesOrderListBodyBranch.blocked);
    expect(orderListBodyBranch(const SalesOrderListError('err')), SalesOrderListBodyBranch.error);
    expect(
      orderListBodyBranch(
        const SalesOrderListLoaded(
          items: [],
          hasMore: false,
          requestGeneration: 1,
          isDefaultScopeEmpty: true,
        ),
      ),
      SalesOrderListBodyBranch.empty,
    );
    expect(
      orderListBodyBranch(
        const SalesOrderListLoaded(
          items: [],
          hasMore: false,
          requestGeneration: 1,
          query: 'xyz',
        ),
      ),
      SalesOrderListBodyBranch.noResultQuery,
    );
    expect(
      orderListBodyBranch(
        const SalesOrderListLoaded(
          items: [],
          hasMore: false,
          requestGeneration: 1,
          preset: SalesOrderSavedSearchPreset.outstandingReceivable,
        ),
      ),
      SalesOrderListBodyBranch.noResultFilter,
    );
    expect(
      orderListBodyBranch(
        SalesOrderListLoaded(
          items: [item],
          hasMore: false,
          requestGeneration: 1,
          isRefreshing: true,
        ),
      ),
      SalesOrderListBodyBranch.list,
    );
  });

  test('no result description', () {
    expect(
      noResultDescription('xyz', lineBreak: true),
      'Không có đơn phù hợp với “xyz”\ntrong phạm vi hiện tại.',
    );
    expect(
      noResultDescription('xyz', lineBreak: false),
      'Không có đơn phù hợp với “xyz” trong phạm vi hiện tại.',
    );
    expect(
      noResultDescription(null, lineBreak: true),
      'Không có đơn phù hợp trong phạm vi hiện tại.',
    );
    expect(
      noResultDescription('   ', lineBreak: false),
      'Không có đơn phù hợp trong phạm vi hiện tại.',
    );
  });

  test('web layout breakpoint', () {
    expect(ordersUseWebLayout(const Size(1023, 800)), isFalse);
    expect(ordersUseWebLayout(const Size(1024, 800)), isTrue);
  });
}
