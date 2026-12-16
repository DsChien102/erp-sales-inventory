import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/pricing/data/models.dart';
import 'package:erp/features/pricing/data/pricing_errors.dart';
import 'package:erp/features/pricing/logic/price_rule_form_cubit.dart';
import 'package:erp/features/pricing/logic/price_rule_form_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_customer_price_rule_repository.dart';
import '../support/fake_pricing_backend.dart';
import '../support/pricing_detail_dto_builder.dart';

class _NoPermissionRepo extends FakeCustomerPriceRuleRepository {
  @override
  Future<CreateCustomerPriceRuleResult> create({
    required String customerId,
    required String productId,
    required String productUnitId,
    required int rulePriceMinor,
    required String currencyCode,
    required DateTime effectiveFrom,
    DateTime? effectiveTo,
    String? note,
    required bool acknowledgeFloorWarning,
    bool acknowledgeOverwrite = false,
    required String idempotencyKey,
  }) async {
    throw const AppException(PricingErrorCodes.noPermission);
  }
}

void main() {
  final fixedToday = DateTime.utc(2026, 11, 22);

  const sp1 = PriceRuleProductOption(
    productId: 'p1',
    productName: 'SP 1',
    currencyCode: 'VND',
    units: [
      PriceRuleUnitOption(
        productUnitId: 'u1',
        unitName: 'Hộp',
        isBase: true,
        listPriceMinor: 115741,
        floorPriceMinor: 90741,
      ),
      PriceRuleUnitOption(
        productUnitId: 'u2',
        unitName: 'Vỉ',
        isBase: false,
        listPriceMinor: 12500,
      ),
      PriceRuleUnitOption(
        productUnitId: 'u3',
        unitName: 'Viên',
        isBase: false,
      ),
      PriceRuleUnitOption(
        productUnitId: 'u4',
        unitName: 'Thùng (20 hộp)',
        isBase: false,
        listPriceMinor: 2200000,
        floorPriceHidden: true,
      ),
    ],
  );
  const sp2 = PriceRuleProductOption(
    productId: 'p2',
    productName: 'SP 2',
    currencyCode: 'VND',
    units: [],
  );

  group('B4 — form edit keeps note when no reason', () {
    test('b4_update_without_reason_keeps_note', () async {
      final repo = FakeCustomerPriceRuleRepository();
      final cubit = PriceRuleFormCubit(
        // T4-F3 Q8d
        existingRule: buildPricingDetailDto(
          note: 'Ghi chú cũ',
          availableActions: const [CustomerPriceRuleAvailableActions.edit],
        ),
        mode: PriceRuleFormMode.edit,
        repository: repo,
      );

      cubit.updatePrice(100000);
      await cubit.submit(changeReason: null);

      expect(repo.calls.last.method, 'update');
      expect(repo.calls.last.args['note'], 'Ghi chú cũ');

      await cubit.close();
    });
  });

  group('H5 — change reason handling', () {
    test('h5_reason_goes_to_change_reason', () async {
      final repo = FakeCustomerPriceRuleRepository();
      final cubit = PriceRuleFormCubit(
        // T4-F3 Q8d
        existingRule: buildPricingDetailDto(
          note: 'Ghi chú cũ',
          availableActions: const [CustomerPriceRuleAvailableActions.edit],
        ),
        mode: PriceRuleFormMode.edit,
        repository: repo,
      );

      cubit.updatePrice(100000);
      await cubit.submit(changeReason: 'Theo hợp đồng Q3');

      expect(repo.calls.last.method, 'update');
      expect(repo.calls.last.args['note'], 'Ghi chú cũ');
      expect(repo.calls.last.args['changeReason'], 'Theo hợp đồng Q3');

      await cubit.close();
    });

    test('h5_no_reason_sends_null', () async {
      final repo = FakeCustomerPriceRuleRepository();
      final cubit = PriceRuleFormCubit(
        // T4-F3 Q8d
        existingRule: buildPricingDetailDto(
          note: 'Ghi chú cũ',
          availableActions: const [CustomerPriceRuleAvailableActions.edit],
        ),
        mode: PriceRuleFormMode.edit,
        repository: repo,
      );

      cubit.updatePrice(100000);
      await cubit.submit(changeReason: null);

      expect(repo.calls.last.method, 'update');
      expect(repo.calls.last.args['note'], 'Ghi chú cũ');
      expect(repo.calls.last.args['changeReason'], isNull);

      await cubit.close();
    });

    test('h5_overwrite_keeps_reason', () async {
      final repo = FakeCustomerPriceRuleRepository();
      final cubit = PriceRuleFormCubit(
        // T4-F3 Q8d
        existingRule: buildPricingDetailDto(
          note: 'Ghi chú cũ',
          availableActions: const [CustomerPriceRuleAvailableActions.edit],
        ),
        mode: PriceRuleFormMode.edit,
        repository: repo,
      );

      cubit.updatePrice(100000);
      await cubit.confirmOverwrite(changeReason: 'X');

      expect(repo.calls.last.method, 'update');
      expect(repo.calls.last.args['note'], 'Ghi chú cũ');
      expect(repo.calls.last.args['changeReason'], 'X');
      expect(repo.calls.last.args['acknowledgeOverwrite'], isTrue);

      await cubit.close();
    });
  });

  group('T4-F3 Q7/Q8 — PriceRuleFormCubit', () {
    test('create defaults from to today, not dirty', () async {
      final cubit = PriceRuleFormCubit(
        repository: FakeCustomerPriceRuleRepository(),
        today: () => fixedToday,
      );

      final s = cubit.state as PriceRuleFormEditing;
      expect(s.mode, PriceRuleFormMode.create);
      expect(s.effectiveFrom, fixedToday);
      expect(s.isDirty, isFalse);
      expect(s.canSave, isFalse);

      await cubit.close();
    });

    test('create dirty after any input', () async {
      final cubit = PriceRuleFormCubit(
        repository: FakeCustomerPriceRuleRepository(),
        today: () => fixedToday,
      );

      cubit.updatePrice(1);
      final s = cubit.state as PriceRuleFormEditing;
      expect(s.isDirty, isTrue);

      await cubit.close();
    });

    test('edit seeds from rule without reload', () async {
      final repo = FakeCustomerPriceRuleRepository();
      final rule = buildPricingDetailDto(
        id: 'r1',
        priceMinor: 105000,
        note: 'Ghi chú',
        updatedByName: 'Nguyễn Thị Lan',
        availableActions: const [CustomerPriceRuleAvailableActions.edit],
      );
      final cubit = PriceRuleFormCubit(
        repository: repo,
        mode: PriceRuleFormMode.edit,
        existingRule: rule,
      );

      final s = cubit.state as PriceRuleFormEditing;
      expect(s.mode, PriceRuleFormMode.edit);
      expect(repo.getDetailCalls, 0);
      expect(s.seed, 1);
      expect(s.rulePriceMinor, 105000);
      expect(s.note, 'Ghi chú');
      expect(s.updatedByName, 'Nguyễn Thị Lan');
      expect(cubit.existingRule, same(rule));

      await cubit.close();
    });

    test('edit by id loads', () async {
      final rule = buildPricingDetailDto(
        id: 'r1',
        priceMinor: 105000,
        note: 'Ghi chú theo id',
        updatedByName: 'Nguyễn Thị Lan',
        availableActions: const [CustomerPriceRuleAvailableActions.edit],
      );
      final repo = FakeCustomerPriceRuleRepository(
        detailResolver: (_) async => rule,
      );
      final cubit = PriceRuleFormCubit(
        repository: repo,
        mode: PriceRuleFormMode.edit,
        ruleId: 'r1',
      );

      expect(cubit.state, isA<PriceRuleFormLoading>());
      await Future<void>.delayed(Duration.zero);

      final s = cubit.state as PriceRuleFormEditing;
      expect(repo.getDetailCalls, 1);
      expect(s.seed, 1);
      expect(s.rulePriceMinor, 105000);
      expect(s.note, 'Ghi chú theo id');
      expect(s.updatedByName, 'Nguyễn Thị Lan');

      await cubit.close();
    });

    test('edit by id not found', () async {
      final repo = FakeCustomerPriceRuleRepository(
        detailScenario: FakePricingScenario.ruleDetailNotFound,
      );
      final cubit = PriceRuleFormCubit(
        repository: repo,
        mode: PriceRuleFormMode.edit,
        ruleId: 'r404',
      );

      expect(cubit.state, isA<PriceRuleFormLoading>());
      await Future<void>.delayed(Duration.zero);

      expect(
        cubit.state,
        const PriceRuleFormLoadFailed(code: PricingErrorCodes.notFound),
      );
      expect(repo.getDetailCalls, 1);

      await cubit.retryLoad();
      expect(repo.getDetailCalls, 2);
      expect(
        cubit.state,
        const PriceRuleFormLoadFailed(code: PricingErrorCodes.notFound),
      );

      await cubit.close();
    });

    test('edit without edit action is no permission', () async {
      final repo = FakeCustomerPriceRuleRepository(
        detailResolver: (_) async => buildPricingDetailDto(
          id: 'r1',
          availableActions: const [],
        ),
      );
      final cubit = PriceRuleFormCubit(
        repository: repo,
        mode: PriceRuleFormMode.edit,
        ruleId: 'r1',
      );

      final states = <PriceRuleFormState>[];
      final sub = cubit.stream.listen(states.add);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state, const PriceRuleFormNoPermission());
      expect(states.any((s) => s is PriceRuleFormEditing), isFalse);

      await sub.cancel();
      await cubit.close();
    });

    test('no permission on submit is terminal', () async {
      final cubit = PriceRuleFormCubit(
        repository: _NoPermissionRepo(),
        today: () => fixedToday,
      );
      cubit
        ..selectCustomer(customerId: 'c1', customerName: 'Khách 1')
        ..selectProduct(sp1) // T4-F4 Q10
        ..selectProductUnit(sp1.units.first) // T4-F4 Q10
        ..updatePrice(105000);

      final states = <PriceRuleFormState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.submit();
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state, const PriceRuleFormNoPermission());
      expect(states.last, const PriceRuleFormNoPermission());
      expect(
        states.whereType<PriceRuleFormEditing>().every((s) => s.isSubmitting),
        isTrue,
      );

      await sub.cancel();
      await cubit.close();
    });

    test('edit dirty compares baseline', () async {
      final cubit = PriceRuleFormCubit(
        repository: FakeCustomerPriceRuleRepository(),
        mode: PriceRuleFormMode.edit,
        existingRule: buildPricingDetailDto(
          priceMinor: 105000,
          note: null,
          availableActions: const [CustomerPriceRuleAvailableActions.edit],
        ),
      );

      expect((cubit.state as PriceRuleFormEditing).isDirty, isFalse);

      cubit.updatePrice(99000);
      expect((cubit.state as PriceRuleFormEditing).isDirty, isTrue);

      cubit.updatePrice(105000);
      expect((cubit.state as PriceRuleFormEditing).isDirty, isFalse);

      cubit.updateNote('   ');
      expect((cubit.state as PriceRuleFormEditing).isDirty, isFalse);

      await cubit.close();
    });

    test('date change does not flag conflict', () async {
      final cubit = PriceRuleFormCubit(
        repository: FakeCustomerPriceRuleRepository(),
        mode: PriceRuleFormMode.edit,
        existingRule: buildPricingDetailDto(
          availableActions: const [CustomerPriceRuleAvailableActions.edit],
        ),
      );

      cubit.updateDates(effectiveTo: DateTime.utc(2026, 12, 31));
      final s = cubit.state as PriceRuleFormEditing;
      expect(s.conflictingRuleId, isNull);
      expect(s.conflict, isNull);

      await cubit.close();
    });

    test('duplicate stores conflict', () async {
      final repo = FakeCustomerPriceRuleRepository(
        createScenario: FakePricingScenario.createRuleDuplicate,
      );
      final cubit = PriceRuleFormCubit(
        repository: repo,
        today: () => fixedToday,
      );
      cubit
        ..selectCustomer(customerId: 'c1', customerName: 'Khách 1')
        ..selectProduct(sp1) // T4-F4 Q10
        ..selectProductUnit(sp1.units.first) // T4-F4 Q10
        ..updatePrice(105000);

      await cubit.submit();

      final s = cubit.state as PriceRuleFormEditing;
      expect(s.conflictingRuleId, '00000000-0000-4000-8000-000000000099');
      expect(s.conflict?.priceMinor, 105000);
      expect(
        s.conflict?.derivedStatus,
        CustomerPriceRuleDerivedStatus.applying,
      );

      await cubit.close();
    });

    test('state changed keeps form', () async {
      final repo = FakeCustomerPriceRuleRepository(
        updateScenario: FakePricingScenario.updateRuleStateChanged,
      );
      final cubit = PriceRuleFormCubit(
        repository: repo,
        mode: PriceRuleFormMode.edit,
        existingRule: buildPricingDetailDto(
          priceMinor: 105000,
          availableActions: const [CustomerPriceRuleAvailableActions.edit],
        ),
      );

      cubit.updatePrice(99000);
      await cubit.submit();

      final s = cubit.state as PriceRuleFormEditing;
      expect(s.rulePriceMinor, 99000);
      expect(s.hasStateChanged, isTrue);
      expect(s.canSave, isFalse);

      await cubit.close();
    });

    test('reload reseeds and clears stale', () async {
      final refreshed = buildPricingDetailDto(
        id: 'r1',
        priceMinor: 120000,
        note: 'Mới từ server',
        availableActions: const [CustomerPriceRuleAvailableActions.edit],
      );
      final repo = FakeCustomerPriceRuleRepository(
        updateScenario: FakePricingScenario.updateRuleStateChanged,
        detailResolver: (_) async => refreshed,
      );
      final cubit = PriceRuleFormCubit(
        repository: repo,
        mode: PriceRuleFormMode.edit,
        existingRule: buildPricingDetailDto(
          id: 'r1',
          priceMinor: 105000,
          availableActions: const [CustomerPriceRuleAvailableActions.edit],
        ),
      );

      final seedBefore = (cubit.state as PriceRuleFormEditing).seed;
      cubit.updatePrice(99000);
      await cubit.submit();
      expect((cubit.state as PriceRuleFormEditing).hasStateChanged, isTrue);

      await cubit.reloadExistingRule();
      final s = cubit.state as PriceRuleFormEditing;
      expect(s.rulePriceMinor, 120000);
      expect(s.note, 'Mới từ server');
      expect(s.seed, seedBefore + 1);
      expect(s.hasStateChanged, isFalse);
      expect(s.isDirty, isFalse);

      await cubit.close();
    });

    test('reload failure keeps stale', () async {
      final repo = FakeCustomerPriceRuleRepository(
        updateScenario: FakePricingScenario.updateRuleStateChanged,
        detailResolver: (_) async =>
            throw const AppException(PricingErrorCodes.systemError),
      );
      final cubit = PriceRuleFormCubit(
        repository: repo,
        mode: PriceRuleFormMode.edit,
        existingRule: buildPricingDetailDto(
          id: 'r1',
          priceMinor: 105000,
          availableActions: const [CustomerPriceRuleAvailableActions.edit],
        ),
      );

      cubit.updatePrice(99000);
      await cubit.submit();

      final states = <PriceRuleFormState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.reloadExistingRule();
      await Future<void>.delayed(Duration.zero);

      expect(
        states.any(
          (s) => s is PriceRuleFormError && s.code == PricingErrorCodes.systemError,
        ),
        isTrue,
      );
      final s = cubit.state as PriceRuleFormEditing;
      expect(s.hasStateChanged, isTrue);
      expect(s.rulePriceMinor, 99000);

      await sub.cancel();
      await cubit.close();
    });

    test('canSave rules', () async {
      final createCubit = PriceRuleFormCubit(
        repository: FakeCustomerPriceRuleRepository(),
        today: () => fixedToday,
      );
      createCubit
        ..selectCustomer(customerId: 'c1', customerName: 'Khách 1')
        ..selectProduct(sp1) // T4-F4 Q10
        ..updatePrice(105000);
      // Thiếu đơn vị -> false
      expect((createCubit.state as PriceRuleFormEditing).canSave, isFalse);

      createCubit.selectProductUnit(sp1.units.first); // T4-F4 Q10
      expect((createCubit.state as PriceRuleFormEditing).canSave, isTrue);

      final editCubit = PriceRuleFormCubit(
        repository: FakeCustomerPriceRuleRepository(),
        mode: PriceRuleFormMode.edit,
        existingRule: buildPricingDetailDto(
          priceMinor: 105000,
          availableActions: const [CustomerPriceRuleAvailableActions.edit],
        ),
      );
      // Sửa chưa dirty -> false
      expect((editCubit.state as PriceRuleFormEditing).canSave, isFalse);
      editCubit.updatePrice(99000);
      expect((editCubit.state as PriceRuleFormEditing).canSave, isTrue);

      await createCubit.close();
      await editCubit.close();
    });

    test('select product uses base unit prices', () async {
      final cubit = PriceRuleFormCubit(
        repository: FakeCustomerPriceRuleRepository(),
        today: () => fixedToday,
      );

      cubit.selectProduct(sp1);
      final s = cubit.state as PriceRuleFormEditing;
      expect(s.productId, 'p1');
      expect(s.productName, 'SP 1');
      expect(s.productUnitId, isNull);
      expect(s.productUnitName, isNull);
      expect(s.listPriceMinor, 115741);
      expect(s.floorPriceMinor, 90741);
      expect(s.floorPriceHidden, isFalse);
      expect(s.isDirty, isTrue);

      await cubit.close();
    });

    test('select product without base unit', () async {
      final cubit = PriceRuleFormCubit(
        repository: FakeCustomerPriceRuleRepository(),
        today: () => fixedToday,
      );

      cubit.selectProduct(sp2);
      final s = cubit.state as PriceRuleFormEditing;
      expect(s.productId, 'p2');
      expect(s.listPriceMinor, isNull);
      expect(s.floorPriceMinor, isNull);
      expect(s.floorPriceHidden, isFalse);

      await cubit.close();
    });

    test('same product keeps unit', () async {
      final cubit = PriceRuleFormCubit(
        repository: FakeCustomerPriceRuleRepository(),
        today: () => fixedToday,
      );
      cubit
        ..selectProduct(sp1)
        ..selectProductUnit(sp1.units.first);

      final emitted = <PriceRuleFormState>[];
      final sub = cubit.stream.listen(emitted.add);

      cubit.selectProduct(sp1);
      await Future<void>.delayed(Duration.zero);

      expect(emitted, isEmpty);
      expect((cubit.state as PriceRuleFormEditing).productUnitId, 'u1');

      await sub.cancel();
      await cubit.close();
    });

    test('other product clears unit', () async {
      final cubit = PriceRuleFormCubit(
        repository: FakeCustomerPriceRuleRepository(),
        today: () => fixedToday,
      );
      cubit
        ..selectProduct(sp1)
        ..selectProductUnit(sp1.units.first)
        ..selectProduct(sp2);

      final s = cubit.state as PriceRuleFormEditing;
      expect(s.productId, 'p2');
      expect(s.productUnitId, isNull);
      expect(s.productUnitName, isNull);

      await cubit.close();
    });

    test('unit floor hidden vs missing', () async {
      final cubit = PriceRuleFormCubit(
        repository: FakeCustomerPriceRuleRepository(),
        today: () => fixedToday,
      );
      cubit.selectProduct(sp1);

      cubit.selectProductUnit(sp1.units[3]); // Thùng hidden
      var s = cubit.state as PriceRuleFormEditing;
      expect(s.floorPriceHidden, isTrue);
      expect(s.floorPriceMinor, isNull);

      cubit.selectProductUnit(sp1.units[1]); // Vỉ floor null
      s = cubit.state as PriceRuleFormEditing;
      expect(s.floorPriceHidden, isFalse);
      expect(s.floorPriceMinor, isNull);

      await cubit.close();
    });

    test('unit without list price replaces', () async {
      final cubit = PriceRuleFormCubit(
        repository: FakeCustomerPriceRuleRepository(),
        today: () => fixedToday,
      );
      cubit.selectProduct(sp1);
      expect((cubit.state as PriceRuleFormEditing).listPriceMinor, 115741);

      cubit.selectProductUnit(sp1.units[2]); // Viên list null
      expect((cubit.state as PriceRuleFormEditing).listPriceMinor, isNull);

      await cubit.close();
    });

    test('select product and unit emits once', () async {
      final cubit = PriceRuleFormCubit(
        repository: FakeCustomerPriceRuleRepository(),
        today: () => fixedToday,
      );
      final emitted = <PriceRuleFormState>[];
      final sub = cubit.stream.listen(emitted.add);

      cubit.selectProductAndUnit(sp1, sp1.units.first);
      await Future<void>.delayed(Duration.zero);

      expect(emitted, hasLength(1));
      final s = emitted.single as PriceRuleFormEditing;
      expect(s.productId, 'p1');
      expect(s.productUnitId, 'u1');
      expect(s.listPriceMinor, 115741);
      expect(s.floorPriceMinor, 90741);

      await sub.cancel();
      await cubit.close();
    });
  });
}
