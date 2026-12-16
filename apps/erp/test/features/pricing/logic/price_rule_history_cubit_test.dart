import 'dart:async';

import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/data/pricing_errors.dart';
import 'package:erp/features/pricing/logic/price_rule_history_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_history_filter.dart';
import 'package:erp/features/pricing/logic/price_rule_history_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_customer_price_rule_repository.dart';
import '../support/fake_pricing_backend.dart';
import '../support/pricing_detail_dto_builder.dart';

void main() {
  final fixedNow = DateTime.utc(2026, 11, 22, 2, 41);

  group('PriceRuleHistoryCubit', () {
    test('loads all pages', () async {
      final repo = FakeCustomerPriceRuleRepository(
        historyScenario: FakePricingScenario.historyLong,
        historyLongCount: 230,
      );
      final cubit = PriceRuleHistoryCubit(
        ruleId: 'rule-1',
        repository: repo,
        now: () => fixedNow,
      );
      addTearDown(cubit.close);

      await cubit.load();

      final historyCalls =
          repo.calls.where((c) => c.method == 'getHistory').toList();
      expect(historyCalls.length, 3);
      expect(historyCalls.map((c) => c.args['limit']), [100, 100, 100]);
      expect(historyCalls.map((c) => c.args['cursor']), [null, '100', '200']);
      expect(cubit.state.status, PriceRuleHistoryStatus.loaded);
      expect(cubit.state.items.length, 230);
      expect(cubit.state.truncated, isFalse);
    });

    test('stops on bad paging', () async {
      final repo = FakeCustomerPriceRuleRepository(
        historyResolver: ({required ruleId, cursor, limit = 50}) async {
          if (cursor == null) {
            return CursorPageDto(
              items: [activityCreated(id: 'a1')],
              nextCursor: 'same',
              hasMore: true,
            );
          }
          return CursorPageDto(
            items: [activityUpdated(id: 'a2')],
            nextCursor: 'same',
            hasMore: true,
          );
        },
      );
      final cubit = PriceRuleHistoryCubit(
        ruleId: 'rule-1',
        repository: repo,
        now: () => fixedNow,
      );
      addTearDown(cubit.close);

      await cubit.load();

      final historyCalls =
          repo.calls.where((c) => c.method == 'getHistory').toList();
      expect(historyCalls.length, 2);
      expect(cubit.state.items.map((e) => e.id), ['a1', 'a2']);
      expect(cubit.state.truncated, isFalse);

      // Empty page with cursor also stops
      final emptyRepo = FakeCustomerPriceRuleRepository(
        historyResolver: ({required ruleId, cursor, limit = 50}) async {
          if (cursor == null) {
            return CursorPageDto(
              items: [activityCreated(id: 'a1')],
              nextCursor: 'c2',
              hasMore: true,
            );
          }
          return const CursorPageDto(
            items: [],
            nextCursor: 'c3',
            hasMore: true,
          );
        },
      );
      final cubit2 = PriceRuleHistoryCubit(
        ruleId: 'rule-1',
        repository: emptyRepo,
        now: () => fixedNow,
      );
      addTearDown(cubit2.close);
      await cubit2.load();
      expect(
        emptyRepo.calls.where((c) => c.method == 'getHistory').length,
        2,
      );
      expect(cubit2.state.items.length, 1);
      expect(cubit2.state.truncated, isFalse);
    });

    test('no emit after close', () async {
      final secondPage = Completer<CursorPageDto<CustomerPriceRuleActivityDto>>();
      final repo = FakeCustomerPriceRuleRepository(
        historyResolver: ({required ruleId, cursor, limit = 50}) async {
          if (cursor == null) {
            return CursorPageDto(
              items: [activityCreated(id: 'a1')],
              nextCursor: 'c2',
              hasMore: true,
            );
          }
          return secondPage.future;
        },
      );
      final cubit = PriceRuleHistoryCubit(
        ruleId: 'rule-1',
        repository: repo,
        now: () => fixedNow,
      );

      final loadFuture = cubit.load();
      await Future<void>.delayed(Duration.zero);
      await cubit.close();
      secondPage.complete(
        CursorPageDto(
          items: [activityUpdated(id: 'a2')],
          nextCursor: null,
          hasMore: false,
        ),
      );
      await expectLater(loadFuture, completes);
    });

    test('mixed sources two pages', () async {
      final repo = FakeCustomerPriceRuleRepository(
        historyScenario: FakePricingScenario.historyMixedSources,
      );
      final cubit = PriceRuleHistoryCubit(
        ruleId: 'rule-1',
        repository: repo,
        now: () => fixedNow,
      );
      addTearDown(cubit.close);

      await cubit.load();

      expect(repo.calls.where((c) => c.method == 'getHistory').length, 2);
      expect(cubit.state.items.length, 4);
      expect(cubit.state.truncated, isFalse);
    });

    test('stops at cap', () async {
      final repo = FakeCustomerPriceRuleRepository(
        historyScenario: FakePricingScenario.historyLong,
        historyLongCount: 1050,
      );
      final cubit = PriceRuleHistoryCubit(
        ruleId: 'rule-1',
        repository: repo,
        now: () => fixedNow,
      );
      addTearDown(cubit.close);

      await cubit.load();

      expect(repo.calls.where((c) => c.method == 'getHistory').length, 10);
      expect(cubit.state.items.length, kPriceRuleHistoryCap);
      expect(cubit.state.truncated, isTrue);
    });

    test('loads detail and history together', () async {
      final repo = FakeCustomerPriceRuleRepository();
      final cubit = PriceRuleHistoryCubit(
        ruleId: 'rule-1',
        repository: repo,
        now: () => fixedNow,
      );
      addTearDown(cubit.close);

      await cubit.load();

      expect(cubit.state.status, PriceRuleHistoryStatus.loaded);
      expect(cubit.state.rule, isNotNull);
    });

    test('no permission from history', () async {
      final repo = FakeCustomerPriceRuleRepository(
        historyScenario: FakePricingScenario.historyDenied,
      );
      final cubit = PriceRuleHistoryCubit(
        ruleId: 'rule-1',
        repository: repo,
        now: () => fixedNow,
      );
      addTearDown(cubit.close);

      await cubit.load();

      expect(cubit.state.status, PriceRuleHistoryStatus.noPermission);
    });

    test('error keeps message', () async {
      final repoValidation = FakeCustomerPriceRuleRepository(
        historyResolver: ({required ruleId, cursor, limit = 50}) async {
          throw const AppException(
            PricingErrorCodes.validationError,
            serverMessage: 'Dữ liệu không hợp lệ.',
          );
        },
      );
      final cubit1 = PriceRuleHistoryCubit(
        ruleId: 'rule-1',
        repository: repoValidation,
        now: () => fixedNow,
      );
      addTearDown(cubit1.close);
      await cubit1.load();
      expect(cubit1.state.status, PriceRuleHistoryStatus.error);
      expect(cubit1.state.message, 'Thông tin nhập không hợp lệ.');

      final repoNotFound = FakeCustomerPriceRuleRepository(
        historyScenario: FakePricingScenario.historyNotFound,
      );
      final cubit2 = PriceRuleHistoryCubit(
        ruleId: 'rule-1',
        repository: repoNotFound,
        now: () => fixedNow,
      );
      addTearDown(cubit2.close);
      await cubit2.load();
      expect(cubit2.state.status, PriceRuleHistoryStatus.error);
      expect(cubit2.state.message, 'Không tìm thấy giá riêng này.');

      final repoUnknown = FakeCustomerPriceRuleRepository(
        historyResolver: ({required ruleId, cursor, limit = 50}) async {
          throw StateError('boom');
        },
      );
      final cubit3 = PriceRuleHistoryCubit(
        ruleId: 'rule-1',
        repository: repoUnknown,
        now: () => fixedNow,
      );
      addTearDown(cubit3.close);
      await cubit3.load();
      expect(cubit3.state.status, PriceRuleHistoryStatus.error);
      expect(cubit3.state.message, 'Đã xảy ra lỗi không xác định');
    });

    test('filters do not call server', () async {
      final repo = FakeCustomerPriceRuleRepository(
        historyScenario: FakePricingScenario.historyMixedSources,
      );
      final cubit = PriceRuleHistoryCubit(
        ruleId: 'rule-1',
        repository: repo,
        now: () => fixedNow,
      );
      addTearDown(cubit.close);

      await cubit.load();
      final callCountAfterLoad = repo.calls.length;

      cubit.setQuick(PriceRuleHistoryQuick.priceEdit);
      cubit.applyAdvanced(
        type: PriceRuleHistoryType.updated,
        time: PriceRuleHistoryTime.days90,
      );
      cubit.setQuery('lan');
      cubit.toggleOrder();
      cubit.resetAll();

      expect(repo.calls.length, callCountAfterLoad);
    });

    test('clear actions', () async {
      final repo = FakeCustomerPriceRuleRepository(
        historyScenario: FakePricingScenario.historyMixedSources,
      );
      final cubit = PriceRuleHistoryCubit(
        ruleId: 'rule-1',
        repository: repo,
        now: () => fixedNow,
      );
      addTearDown(cubit.close);
      await cubit.load();

      cubit.setQuick(PriceRuleHistoryQuick.priceEdit);
      cubit.applyAdvanced(
        type: PriceRuleHistoryType.updated,
        time: PriceRuleHistoryTime.days30,
      );
      cubit.setQuery('lan');
      cubit.toggleOrder(); // newestFirst = false

      cubit.clearType();
      expect(cubit.state.filter.type, PriceRuleHistoryType.all);
      expect(cubit.state.filter.time, PriceRuleHistoryTime.days30);

      cubit.applyAdvanced(
        type: PriceRuleHistoryType.updated,
        time: PriceRuleHistoryTime.days30,
      );
      cubit.clearAdvanced();
      expect(cubit.state.filter.type, PriceRuleHistoryType.all);
      expect(cubit.state.filter.time, PriceRuleHistoryTime.all);
      expect(cubit.state.filter.quick, PriceRuleHistoryQuick.priceEdit);
      expect(cubit.state.filter.query, 'lan');

      cubit.resetAll();
      expect(cubit.state.filter.quick, PriceRuleHistoryQuick.all);
      expect(cubit.state.filter.type, PriceRuleHistoryType.all);
      expect(cubit.state.filter.time, PriceRuleHistoryTime.all);
      expect(cubit.state.filter.query, '');
      expect(cubit.state.filter.newestFirst, isFalse);
    });

    test('retry reloads', () async {
      var fail = true;
      final repo = FakeCustomerPriceRuleRepository(
        historyResolver: ({required ruleId, cursor, limit = 50}) async {
          if (fail) throw const AppException(PricingErrorCodes.systemError);
          return CursorPageDto(
            items: [activityCreated(id: 'a1')],
            hasMore: false,
          );
        },
      );
      final cubit = PriceRuleHistoryCubit(
        ruleId: 'rule-1',
        repository: repo,
        now: () => fixedNow,
      );
      addTearDown(cubit.close);

      await cubit.load();
      expect(cubit.state.status, PriceRuleHistoryStatus.error);

      fail = false;
      await cubit.retry();
      expect(cubit.state.status, PriceRuleHistoryStatus.loaded);
      expect(cubit.state.items.length, 1);
    });
  });
}
