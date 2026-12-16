import 'package:erp/features/pricing/logic/price_rule_history_filter.dart';
import 'package:erp/features/pricing/logic/price_rule_history_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pricing_detail_dto_builder.dart';

void main() {
  // 22/11/2026 09:41 ICT = 22/11/2026 02:41 UTC
  final now = DateTime.utc(2026, 11, 22, 2, 41);

  final a5 = activityUpdated(
    id: 'a5',
    actor: 'Nguyễn Thị Lan',
    createdAt: DateTime.utc(2026, 10, 5, 3, 21), // 05/10/2026 10:21 ICT
    oldPrice: 110000,
    newPrice: 105000,
    oldFrom: '2026-07-01',
    newFrom: '2026-07-01',
    oldTo: null,
    newTo: null,
    reason: 'Theo hợp đồng đại lý Q4',
  );
  final a4 = activityReenabled(
    id: 'a4',
    actor: 'Trần Minh Đức',
    createdAt: DateTime.utc(2026, 9, 18, 1, 5), // 18/09/2026 08:05 ICT
  );
  final a3 = activityDisabled(
    id: 'a3',
    actor: 'Trần Minh Đức',
    createdAt: DateTime.utc(2026, 9, 2, 9, 40), // 02/09/2026 16:40 ICT
    reason: 'Khách tạm ngưng nhập hàng',
  );
  final a2 = activityUpdated(
    id: 'a2',
    actor: 'Nguyễn Thị Lan',
    createdAt: DateTime.utc(2026, 7, 15, 7, 12), // 15/07/2026 14:12 ICT
    oldPrice: 115000,
    newPrice: 110000,
    oldFrom: '2026-07-01',
    newFrom: '2026-07-01',
    oldTo: '2026-12-31',
    newTo: null,
    reason: '',
  );
  final a1 = activityCreated(
    id: 'a1',
    actor: 'Nguyễn Thị Lan',
    createdAt: DateTime.utc(2026, 7, 1, 1, 0), // 01/07/2026 08:00 ICT
    newPrice: 115000,
    newFrom: '2026-07-01',
    newTo: '2026-12-31',
    reason: null,
  );

  final items = [a5, a4, a3, a2, a1];

  group('price_rule_history_view', () {
    test('quick filters', () {
      expect(
        priceRuleHistoryApply(
          items,
          const PriceRuleHistoryFilter(quick: PriceRuleHistoryQuick.priceEdit),
          now: now,
        ).map((e) => e.id),
        ['a5', 'a2', 'a1'],
      );
      expect(
        priceRuleHistoryApply(
          items,
          const PriceRuleHistoryFilter(quick: PriceRuleHistoryQuick.toggle),
          now: now,
        ).map((e) => e.id),
        ['a4', 'a3'],
      );
      expect(
        priceRuleHistoryApply(
          items,
          const PriceRuleHistoryFilter(),
          now: now,
        ).length,
        5,
      );
    });

    test('type filters', () {
      expect(
        priceRuleHistoryApply(
          items,
          const PriceRuleHistoryFilter(type: PriceRuleHistoryType.updated),
          now: now,
        ).map((e) => e.id),
        ['a5', 'a2'],
      );
      expect(
        priceRuleHistoryApply(
          items,
          const PriceRuleHistoryFilter(type: PriceRuleHistoryType.disabled),
          now: now,
        ).map((e) => e.id),
        ['a3'],
      );
    });

    test('time filters', () {
      expect(
        priceRuleHistoryApply(
          items,
          const PriceRuleHistoryFilter(time: PriceRuleHistoryTime.days90),
          now: now,
        ).map((e) => e.id),
        ['a5', 'a4', 'a3'],
      );
      expect(
        priceRuleHistoryApply(
          items,
          const PriceRuleHistoryFilter(time: PriceRuleHistoryTime.days30),
          now: now,
        ),
        isEmpty,
      );
      expect(
        priceRuleHistoryApply(
          items,
          const PriceRuleHistoryFilter(),
          now: now,
        ).length,
        5,
      );

      final exactBoundary = activityUpdated(
        id: 'boundary',
        createdAt: now.subtract(const Duration(days: 7)),
      );
      expect(
        priceRuleHistoryApply(
          [exactBoundary],
          const PriceRuleHistoryFilter(time: PriceRuleHistoryTime.days7),
          now: now,
        ),
        isEmpty,
      );
    });

    test('query matches detail label', () {
      expect(
        priceRuleHistoryApply(
          items,
          const PriceRuleHistoryFilter(query: 'tắt giá'),
          now: now,
        ).map((e) => e.id),
        ['a3'],
      );
      expect(
        priceRuleHistoryApply(
          items,
          const PriceRuleHistoryFilter(query: 'TẮT'),
          now: now,
        ).map((e) => e.id),
        ['a3'],
      );
      expect(
        priceRuleHistoryApply(
          items,
          const PriceRuleHistoryFilter(query: 'đức'),
          now: now,
        ).map((e) => e.id),
        ['a4', 'a3'],
      );
      expect(
        priceRuleHistoryApply(
          items,
          const PriceRuleHistoryFilter(query: 'giá sàn'),
          now: now,
        ),
        isEmpty,
      );
      expect(
        priceRuleHistoryApply(
          items,
          const PriceRuleHistoryFilter(query: '  '),
          now: now,
        ).length,
        5,
      );
    });

    test('order', () {
      expect(
        priceRuleHistoryApply(
          items,
          const PriceRuleHistoryFilter(newestFirst: false),
          now: now,
        ).map((e) => e.id),
        ['a1', 'a2', 'a3', 'a4', 'a5'],
      );
    });

    test('quick counts follow filters', () {
      expect(
        priceRuleHistoryQuickCounts(
          items,
          const PriceRuleHistoryFilter(query: 'đức'),
          now: now,
        ),
        {
          PriceRuleHistoryQuick.all: 2,
          PriceRuleHistoryQuick.priceEdit: 0,
          PriceRuleHistoryQuick.toggle: 2,
        },
      );
      expect(
        priceRuleHistoryQuickCounts(
          items,
          const PriceRuleHistoryFilter(
            type: PriceRuleHistoryType.updated,
            time: PriceRuleHistoryTime.days90,
          ),
          now: now,
        ),
        {
          PriceRuleHistoryQuick.all: 1,
          PriceRuleHistoryQuick.priceEdit: 1,
          PriceRuleHistoryQuick.toggle: 0,
        },
      );
    });

    test('group by month uses ICT', () {
      final boundary = activityUpdated(
        id: 'ict-oct',
        createdAt: DateTime.utc(2026, 9, 30, 17, 30), // 01/10 00:30 ICT
      );
      final singleGroup = priceRuleHistoryGroupByMonth([boundary]);
      expect(singleGroup.map((g) => g.label), ['Tháng 10/2026']);

      final groups = priceRuleHistoryGroupByMonth(items);
      expect(
        groups.map((g) => g.label),
        ['Tháng 10/2026', 'Tháng 9/2026', 'Tháng 7/2026'],
      );
      expect(groups.map((g) => g.items.length), [1, 2, 2]);
    });

    test('row time', () {
      expect(
        priceRuleHistoryRowTime(DateTime.utc(2026, 10, 5, 3, 21)),
        '05/10 · 10:21',
      );
    });

    test('price cell', () {
      expect(
        priceRuleHistoryPriceCell(a5),
        (old: '110.000đ', current: '105.000đ'),
      );
      expect(
        priceRuleHistoryPriceCell(a1),
        (old: null, current: '115.000đ'),
      );
      expect(
        priceRuleHistoryPriceCell(a3),
        (old: null, current: '—'),
      );
      final samePrice = activityUpdated(
        id: 'same',
        oldPrice: 120000,
        newPrice: 120000,
      );
      expect(
        priceRuleHistoryPriceCell(samePrice),
        (old: null, current: '120.000đ'),
      );
    });

    test('period cell without dates', () {
      expect(
        priceRuleHistoryPeriodCell(a3),
        (current: '—', previous: null),
      );
      expect(
        priceRuleHistoryPeriodCell(a4),
        (current: '—', previous: null),
      );
      expect(
        priceRuleHistoryPeriodCell(a1),
        (current: '01/07/2026 – 31/12/2026', previous: null),
      );
      expect(
        priceRuleHistoryPeriodCell(a2),
        (
          current: '01/07/2026 – Không giới hạn',
          previous: 'Trước: 01/07/2026 – 31/12/2026',
        ),
      );
      final changedFromOnly = activityUpdated(
        id: 'from-only',
        oldFrom: '2026-07-01',
        newFrom: '2026-08-01',
        oldTo: null,
        newTo: null,
      );
      expect(
        priceRuleHistoryPeriodCell(changedFromOnly),
        (
          current: '01/08/2026 – Không giới hạn',
          previous: 'Trước: 01/07/2026 – Không giới hạn',
        ),
      );
    });

    test('count text', () {
      expect(priceRuleHistoryCountText(5, wide: false), '5 hoạt động');
      expect(priceRuleHistoryCountText(5, wide: true), '5 kết quả');
    });
  });
}
