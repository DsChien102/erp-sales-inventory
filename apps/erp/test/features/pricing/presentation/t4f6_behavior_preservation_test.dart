import 'package:erp/features/partner/data/partner_repository.dart';
import 'package:erp/features/pricing/data/customer_price_rule_repository.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../partner/support/fake_partner_repository.dart';
import '../pricing_e2e_harness.dart';

class _CustomHistoryRepo extends FakeCustomerPriceRuleRepository {
  _CustomHistoryRepo(this.items)
      : super(detailScenario: FakePricingScenario.ruleDetailActive);

  final List<CustomerPriceRuleActivityDto> items;

  @override
  Future<CursorPageDto<CustomerPriceRuleActivityDto>> getHistory({
    required String ruleId,
    String? cursor,
    int limit = 50,
  }) async {
    calls.add(
      FakePricingCall('getHistory', {
        'ruleId': ruleId,
        'cursor': cursor,
        'limit': limit,
      }),
    );
    return CursorPageDto<CustomerPriceRuleActivityDto>(
      items: items,
      hasMore: false,
    );
  }
}

void main() {
  tearDown(() async {
    await tearDownPricingE2E();
  });

  group('T4-F6 Task 0 — behavior preservation', () {
    testWidgets('t0_history_first_call', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final repo = await setUpPricingE2E(
        historyScenario: FakePricingScenario.historyMixedSources,
      );

      await tester.pumpWidget(
        buildPricingRouter(initialLocation: '/pricing/fake-rule-1/history'),
      );
      await tester.pumpAndSettle();

      expect(
        repo.calls.any(
          (c) =>
              c.method == 'getDetail' && c.args['ruleId'] == 'fake-rule-1',
        ),
        isTrue,
      );
      expect(
        repo.calls.any(
          (c) =>
              c.method == 'getHistory' &&
              c.args['ruleId'] == 'fake-rule-1' &&
              c.args['cursor'] == null,
        ),
        isTrue,
      );
    });

    testWidgets('t0_history_texts', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await setUpPricingE2E(
        historyScenario: FakePricingScenario.historyDenied,
      );
      await tester.pumpWidget(
        buildPricingRouter(initialLocation: '/pricing/fake-rule-1/history'),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Bạn không có quyền xem lịch sử giá riêng'),
        findsOneWidget,
      );
      expect(find.text('Quay lại'), findsOneWidget);

      await tearDownPricingE2E();
      await setUpPricingE2E(
        historyScenario: FakePricingScenario.historySystemError,
      );
      await tester.pumpWidget(
        buildPricingRouter(initialLocation: '/pricing/fake-rule-1/history'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Không tải được lịch sử'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);

      await tearDownPricingE2E();
      await setUpPricingE2E(
        historyScenario: FakePricingScenario.historyEmptyLegacy,
      );
      await tester.pumpWidget(
        buildPricingRouter(initialLocation: '/pricing/fake-rule-1/history'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chưa có lịch sử thay đổi'), findsOneWidget);
      expect(find.text('Quay lại chi tiết'), findsOneWidget);
    });

    testWidgets('t0_quick_price_edit_includes_created', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final getIt = GetIt.instance;
      await getIt.reset();
      final repo = _CustomHistoryRepo([
        CustomerPriceRuleActivityDto(
          id: 'a-updated',
          activityType: CustomerPriceRuleActivityType.updated,
          actor: const CustomerPriceRuleActivityActorDto(
            actorId: 'u1',
            displayName: 'Nguyễn Thị Lan',
            isSystemActor: false,
          ),
          sourceType: CustomerPriceRuleSourceType.manual,
          oldValue: const {'rule_price_minor': 110000},
          newValue: const {'rule_price_minor': 105000},
          reason: null,
          sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
          sensitiveValuesHidden: false,
          createdAt: DateTime.utc(2026, 10, 5, 3, 21),
        ),
        CustomerPriceRuleActivityDto(
          id: 'a-disabled',
          activityType: CustomerPriceRuleActivityType.disabled,
          actor: const CustomerPriceRuleActivityActorDto(
            actorId: 'u2',
            displayName: 'Trần Minh Đức',
            isSystemActor: false,
          ),
          sourceType: CustomerPriceRuleSourceType.manual,
          oldValue: null,
          newValue: const {'status': 'disabled'},
          reason: null,
          sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
          sensitiveValuesHidden: false,
          createdAt: DateTime.utc(2026, 9, 2, 9, 40),
        ),
        CustomerPriceRuleActivityDto(
          id: 'a-created',
          activityType: CustomerPriceRuleActivityType.created,
          actor: const CustomerPriceRuleActivityActorDto(
            actorId: 'u1',
            displayName: 'Nguyễn Thị Lan',
            isSystemActor: false,
          ),
          sourceType: CustomerPriceRuleSourceType.manual,
          oldValue: const {'status': 'none'},
          newValue: const {'rule_price_minor': 115000},
          reason: null,
          sourceTrace: const CustomerPriceRuleActivitySourceTraceDto(),
          sensitiveValuesHidden: false,
          createdAt: DateTime.utc(2026, 7, 1, 1),
        ),
      ]);
      getIt.registerSingleton<CustomerPriceRuleRepository>(repo);
      getIt.registerSingleton<PartnerRepository>(FakePartnerRepository());

      await tester.pumpWidget(
        buildPricingRouter(initialLocation: '/pricing/fake-rule-1/history'),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('price_rule_history_row_a-disabled')),
        findsOneWidget,
      );

      // T4-F6 Q12: nút chuyển 'Đổi giá'.
      await tester.tap(
        find.byKey(const Key('price_rule_history_quick_priceEdit')),
      );
      await tester.pumpAndSettle();

      // T4-F6 Q9: dòng mới dùng Key price_rule_history_row_<id>.
      expect(
        find.byKey(const Key('price_rule_history_row_a-updated')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('price_rule_history_row_a-created')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('price_rule_history_row_a-disabled')),
        findsNothing,
      );
    });

    testWidgets('t0_search_by_actor', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await setUpPricingE2E(
        historyScenario: FakePricingScenario.historyMixedSources,
      );
      await tester.pumpWidget(
        buildPricingRouter(initialLocation: '/pricing/fake-rule-1/history'),
      );
      await tester.pumpAndSettle();

      // T4-F6 Q8: chạm nút tìm trên thanh đầu rồi gõ vào input_price_rule_history_search.
      await tester.tap(find.byKey(const Key('btn_price_rule_history_search')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('input_price_rule_history_search')),
        'bbbbbbbb',
      );
      await tester.pumpAndSettle();

      // T4-F6 Q9: dòng mới dùng Key price_rule_history_row_<id>.
      expect(
        find.byKey(
          const Key('price_rule_history_row_00000000-0000-4000-8000-000000000031'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const Key('price_rule_history_row_00000000-0000-4000-8000-000000000032'),
        ),
        findsNothing,
      );
      expect(
        find.byKey(
          const Key('price_rule_history_row_00000000-0000-4000-8000-000000000033'),
        ),
        findsNothing,
      );
    });
  });
}
