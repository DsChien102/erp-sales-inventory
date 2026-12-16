import 'dart:async';

import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/partner/data/models/partner_enums.dart';
import 'package:erp/features/partner/data/models/partner_list_item.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/logic/price_rule_customer_pick_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_pick_state.dart';
import 'package:erp/features/pricing/logic/price_rule_product_pick_cubit.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../partner/support/scripted_partner_repository.dart';
import '../support/fake_customer_price_rule_repository.dart';

PartnerListItemDto _partner(String id, String name) => PartnerListItemDto(
  partnerId: id,
  displayName: name,
  partnerType: PartnerType.person,
  status: PartnerStatus.active,
  roles: const [PartnerRoleType.customer],
);

PriceRuleProductOption _product(String id, String name) =>
    PriceRuleProductOption(
      productId: id,
      productName: name,
      currencyCode: 'VND',
      units: const [
        PriceRuleUnitOption(
          productUnitId: 'u1',
          unitName: 'Hộp',
          isBase: true,
          listPriceMinor: 100000,
        ),
      ],
    );

void main() {
  group('PriceRuleCustomerPickCubit', () {
    test('customer cubit searches with old params', () async {
      final partnerRepo = ScriptedPartnerRepository(
        onCall: (method, args) {
          return PartnerSearchResultDto(
            items: [_partner('c1', 'An Phát')],
            page: 1,
            limit: 30,
            total: 1,
          );
        },
      );
      final cubit = PriceRuleCustomerPickCubit(
        repository: partnerRepo,
        debounce: Duration.zero,
      );

      await cubit.load();

      expect(cubit.state.status, PriceRulePickStatus.loaded);
      expect(cubit.state.items, hasLength(1));
      final call = partnerRepo.callsOf('search').single;
      expect(call.args['query'], isNull);
      expect(call.args['role'], PartnerRoleType.customer);
      expect(call.args['requireAnyRole'], isTrue);
      expect(call.args['status'], PartnerStatus.active);
      expect(call.args['limit'], 30);

      await cubit.close();
    });

    test('customer cubit query trimmed', () async {
      final partnerRepo = ScriptedPartnerRepository(
        onCall: (_, _) => const PartnerSearchResultDto(
          items: [],
          page: 1,
          limit: 30,
          total: 0,
        ),
      );
      final cubit = PriceRuleCustomerPickCubit(
        repository: partnerRepo,
        debounce: Duration.zero,
      );

      await cubit.load();
      expect(partnerRepo.callsOf('search'), hasLength(1));

      cubit.search('  An ');
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.query, 'An');
      expect(partnerRepo.callsOf('search'), hasLength(2));
      expect(partnerRepo.callsOf('search').last.args['query'], 'An');

      cubit.search('An');
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(partnerRepo.callsOf('search'), hasLength(2));

      await cubit.close();
    });

    test('customer cubit error then retry', () async {
      var fail = true;
      final partnerRepo = ScriptedPartnerRepository(
        onCall: (_, _) {
          if (fail) {
            throw const AppException('NETWORK_ERROR');
          }
          return PartnerSearchResultDto(
            items: [_partner('c1', 'An Phát')],
            page: 1,
            limit: 30,
            total: 1,
          );
        },
      );
      final cubit = PriceRuleCustomerPickCubit(
        repository: partnerRepo,
        debounce: Duration.zero,
      );

      await cubit.load();
      expect(cubit.state.status, PriceRulePickStatus.failed);

      fail = false;
      await cubit.retry();
      expect(cubit.state.status, PriceRulePickStatus.loaded);
      expect(cubit.state.items, hasLength(1));

      await cubit.close();
    });

    test('stale response dropped', () async {
      final slowCompleter = Completer<PartnerSearchResultDto>();
      final partnerRepo = ScriptedPartnerRepository(
        onCall: (_, args) {
          final q = args['query'] as String?;
          if (q == 'a') {
            return slowCompleter.future;
          }
          return PartnerSearchResultDto(
            items: [_partner('c-ab', 'AB Vet')],
            page: 1,
            limit: 30,
            total: 1,
          );
        },
      );
      final cubit = PriceRuleCustomerPickCubit(
        repository: partnerRepo,
        debounce: Duration.zero,
      );

      cubit.search('a');
      await Future<void>.delayed(Duration.zero);
      cubit.search('ab');
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      slowCompleter.complete(
        PartnerSearchResultDto(
          items: [_partner('c-a', 'A Vet')],
          page: 1,
          limit: 30,
          total: 1,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.status, PriceRulePickStatus.loaded);
      expect(cubit.state.query, 'ab');
      expect(cubit.state.items.single.partnerId, 'c-ab');

      await cubit.close();
    });

    test('debounce coalesces typing', () {
      fakeAsync((async) {
        final partnerRepo = ScriptedPartnerRepository(
          onCall: (_, _) => const PartnerSearchResultDto(
            items: [],
            page: 1,
            limit: 30,
            total: 0,
          ),
        );
        final cubit = PriceRuleCustomerPickCubit(
          repository: partnerRepo,
          debounce: const Duration(milliseconds: 300),
        );

        cubit.search('a');
        async.elapse(const Duration(milliseconds: 100));
        cubit.search('ab');
        async.elapse(const Duration(milliseconds: 300));

        expect(partnerRepo.callsOf('search'), hasLength(1));
        expect(partnerRepo.callsOf('search').single.args['query'], 'ab');

        unawaited(cubit.close());
      });
    });
  });

  group('PriceRuleProductPickCubit', () {
    test('product cubit passes keyword', () async {
      final repo = FakeCustomerPriceRuleRepository(
        productOptions: [_product('sp1', 'Amoxicillin')],
      );
      final cubit = PriceRuleProductPickCubit(
        repository: repo,
        debounce: Duration.zero,
      );

      cubit.search('amox');
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(repo.productOptionCalls, hasLength(1));
      expect(repo.productOptionCalls.single.args['keyword'], 'amox');
      expect(repo.productOptionCalls.single.args['productId'], isNull);

      await cubit.close();
    });

    test('unit cubit loads by product', () async {
      final repo = FakeCustomerPriceRuleRepository(
        productOptions: [_product('sp1', 'Amoxicillin')],
      );
      final cubit = PriceRuleProductPickCubit(
        repository: repo,
        productId: 'sp1',
        debounce: Duration.zero,
      );

      await cubit.load();

      expect(repo.productOptionCalls, hasLength(1));
      expect(repo.productOptionCalls.single.args['productId'], 'sp1');
      expect(repo.productOptionCalls.single.args['keyword'], isNull);
      expect(cubit.state.status, PriceRulePickStatus.loaded);
      expect(cubit.state.items, hasLength(1));

      await cubit.close();
    });

    test('product cubit error', () async {
      final repo = FakeCustomerPriceRuleRepository(
        productOptions: [_product('sp1', 'Amoxicillin')],
        productOptionsError: const AppException('SYSTEM_ERROR'),
      );
      final cubit = PriceRuleProductPickCubit(
        repository: repo,
        debounce: Duration.zero,
      );

      await cubit.load();
      expect(cubit.state.status, PriceRulePickStatus.failed);

      repo.productOptionsError = null;
      await cubit.retry();
      expect(cubit.state.status, PriceRulePickStatus.loaded);
      expect(repo.productOptionCalls, hasLength(2));

      await cubit.close();
    });

    test('reload keeps old items while loading', () async {
      final completer = Completer<List<PriceRuleProductOption>>();
      final repo = FakeCustomerPriceRuleRepository(
        productOptions: [
          _product('sp1', 'SP 1'),
          _product('sp2', 'SP 2'),
          _product('sp3', 'SP 3'),
        ],
      );
      final cubit = PriceRuleProductPickCubit(
        repository: repo,
        debounce: Duration.zero,
      );

      await cubit.load();
      expect(cubit.state.status, PriceRulePickStatus.loaded);
      expect(cubit.state.items, hasLength(3));

      repo.productOptionsResolver = ({keyword, productId, limit = 30}) =>
          completer.future;
      cubit.search('x');
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.status, PriceRulePickStatus.loading);
      expect(cubit.state.items, hasLength(3));

      completer.complete(const []);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.status, PriceRulePickStatus.loaded);
      expect(cubit.state.items, isEmpty);

      await cubit.close();
    });
  });
}
