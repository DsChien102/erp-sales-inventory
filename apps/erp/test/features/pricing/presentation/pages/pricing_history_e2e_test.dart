import 'package:erp/features/pricing/presentation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../pricing_e2e_harness.dart';

void main() {
  tearDown(() async {
    await tearDownPricingE2E();
  });

  group('e2e_e02_u10 — history (S10)', () {
    testWidgets(
      'e2e_e02_u10_fr01_01: detail opens history timeline',
      (tester) async {
        await setUpPricingE2E(
          detailScenario: FakePricingScenario.ruleDetailActive,
          historyScenario: FakePricingScenario.historyMixedSources,
        );

        await tester.pumpWidget(
          buildPricingRouter(initialLocation: '/pricing/fake-rule-1'),
        );
        await tester.pumpAndSettle();

        // T4-F5 Q8: bỏ sheet Thao tác, bấm "Xem tất cả lịch sử".
        await tester.ensureVisible(
          find.byKey(const Key('btn_price_rule_detail_history')),
        );
        await tester.tap(find.byKey(const Key('btn_price_rule_detail_history')));
        await tester.pumpAndSettle();

        expect(findByWgtKey('wgt_e02_u10_fr01_01'), findsOneWidget);
        // T4-F6 Q8: iPhone hiển thị tiêu đề 'Lịch sử' và PriceRuleHistoryNarrow.
        expect(find.text('Lịch sử'), findsOneWidget);
        expect(find.byKey(const Key('price_rule_history_narrow')), findsOneWidget);
      },
    );

    testWidgets(
      'activity_sheet_hides_floor_diff', // T4-F6 Q11: đổi có chủ đích
      (tester) async {
        await setUpPricingE2E(
          historyScenario: FakePricingScenario.historyMixedSources,
        );

        await tester.pumpWidget(
          buildPricingRouter(
            initialLocation: '/pricing/fake-rule-1/history',
          ),
        );
        await tester.pumpAndSettle();

        final createdRow = find.byKey(
          const Key('price_rule_history_row_00000000-0000-4000-8000-000000000031'),
        );
        await tester.ensureVisible(createdRow);
        await tester.tap(createdRow);
        await tester.pumpAndSettle();

        expect(find.byType(PriceRuleActivityDetailSheet), findsOneWidget);
        expect(find.text('Chênh lệch giá sàn'), findsNothing);
        expect(find.text('Quyền hạn chế'), findsNothing);
      },
    );

    testWidgets(
      'e2e_e02_u10_fr01_02: history denied shows permission empty',
      (tester) async {
        await setUpPricingE2E(
          historyScenario: FakePricingScenario.historyDenied,
        );

        await tester.pumpWidget(
          buildPricingRouter(
            initialLocation: '/pricing/fake-rule-1/history',
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Bạn không có quyền xem lịch sử giá riêng'),
          findsOneWidget,
        );
      },
    );
  });
}
