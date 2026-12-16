import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_models.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_repository.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_cubit.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f1_samples.dart';

class FakeStockPolicyRepository implements StockPolicyRepository {
  FakeStockPolicyRepository(this.snapshot);

  StockPolicySnapshot snapshot;
  Object? loadError;
  Object? saveError;
  int loadCalls = 0;

  final List<({String key, int expectedRevision, List<ThresholdChange> changes})>
      thresholdCalls = [];
  final List<
      ({
        String key,
        int expectedRevision,
        int? defaultDays,
        List<NearExpiryOverride> overrides,
      })> expiryCalls = [];

  @override
  Future<StockPolicySnapshot> load() async {
    loadCalls++;
    if (loadError != null) throw loadError!;
    return snapshot;
  }

  @override
  Future<int> saveThresholds({
    required String idempotencyKey,
    required int expectedRevision,
    required List<ThresholdChange> changes,
  }) async {
    thresholdCalls.add((
      key: idempotencyKey,
      expectedRevision: expectedRevision,
      changes: changes,
    ));
    if (saveError != null) throw saveError!;
    final nextRev = snapshot.revision + 1;
    final byId = {for (final c in changes) c.productId: c};
    snapshot = StockPolicySnapshot(
      revision: nextRev,
      isOwner: snapshot.isOwner,
      nearExpiryDays: snapshot.nearExpiryDays,
      products: snapshot.products.map((p) {
        final c = byId[p.productId];
        if (c == null) return p;
        return StockPolicyProduct(
          productId: p.productId,
          name: p.name,
          code: p.code,
          uom: p.uom,
          isLotTracked: p.isLotTracked,
          available: p.available,
          hasExpired: p.hasExpired,
          hasNearExpiry: p.hasNearExpiry,
          threshold: c.threshold,
          target: c.target,
          nearExpiryDaysOverride: p.nearExpiryDaysOverride,
          lots: p.lots,
        );
      }).toList(),
    );
    return nextRev;
  }

  @override
  Future<int> saveNearExpiry({
    required String idempotencyKey,
    required int expectedRevision,
    required int? defaultDays,
    required List<NearExpiryOverride> overrides,
  }) async {
    expiryCalls.add((
      key: idempotencyKey,
      expectedRevision: expectedRevision,
      defaultDays: defaultDays,
      overrides: overrides,
    ));
    if (saveError != null) throw saveError!;
    final nextRev = snapshot.revision + 1;
    final byId = {for (final o in overrides) o.productId: o.days};
    snapshot = StockPolicySnapshot(
      revision: nextRev,
      isOwner: snapshot.isOwner,
      nearExpiryDays: defaultDays,
      products: snapshot.products
          .map(
            (p) => StockPolicyProduct(
              productId: p.productId,
              name: p.name,
              code: p.code,
              uom: p.uom,
              isLotTracked: p.isLotTracked,
              available: p.available,
              hasExpired: p.hasExpired,
              hasNearExpiry: p.hasNearExpiry,
              threshold: p.threshold,
              target: p.target,
              nearExpiryDaysOverride: byId[p.productId],
              lots: p.lots,
            ),
          )
          .toList(),
    );
    return nextRev;
  }
}

void main() {
  group('StockPolicyCubit', () {
    late FakeStockPolicyRepository repo;
    late List<String> keys;
    late StockPolicyCubit cubit;

    setUp(() {
      repo = FakeStockPolicyRepository(
        t7PolicySnapshot(overrides: const {'nob': 60, 'fro': 45}),
      );
      keys = ['key-1', 'key-2', 'key-3', 'key-4', 'key-5'];
      var idx = 0;
      cubit = StockPolicyCubit(
        repository: repo,
        newKey: () => keys[idx++],
      );
    });

    test('read_only_ignores_owner', () async {
      repo.snapshot = t7PolicySnapshot(isOwner: false);
      await cubit.load();
      expect(cubit.state.status, StockPolicyStatus.ready);
      expect(cubit.state.readOnly, isFalse);
    });

    test('load_permission_error_is_load_error', () async {
      repo.loadError = const AppException(
        AppErrorCode.noPermission,
        serverMessage: 'Denied',
      );
      await cubit.load();
      expect(cubit.state.status, StockPolicyStatus.loadError);
      expect(cubit.state.saveError, isNotNull);
    });

    test('save_override_keeps_others', () async {
      await cubit.load();
      final ok = await cubit.saveExpiryOverride('tylo', 20);
      expect(ok, isTrue);
      expect(repo.expiryCalls, hasLength(1));
      final call = repo.expiryCalls.first;
      expect(call.defaultDays, 30);
      expect(
        {for (final o in call.overrides) o.productId: o.days},
        {'nob': 60, 'fro': 45, 'tylo': 20},
      );
      expect(cubit.state.savedRevision, 8);
    });

    test('use_default_removes_only_that_product', () async {
      await cubit.load();
      final ok = await cubit.saveExpiryOverride('nob', null);
      expect(ok, isTrue);
      final call = repo.expiryCalls.first;
      expect(
        {for (final o in call.overrides) o.productId: o.days},
        {'fro': 45},
      );
    });

    test('save_override_ignores_default_draft', () async {
      await cubit.load();
      cubit.editDefaultDays('45');
      final ok = await cubit.saveExpiryOverride('nob', 90);
      expect(ok, isTrue);
      expect(repo.expiryCalls.first.defaultDays, 30);
      expect(cubit.state.expiryDraft.defaultDays, '45');
    });

    test('save_default_keeps_overrides', () async {
      await cubit.load();
      final ok = await cubit.saveExpiryDefault(null);
      expect(ok, isTrue);
      final call = repo.expiryCalls.first;
      expect(call.defaultDays, isNull);
      expect(
        {for (final o in call.overrides) o.productId: o.days},
        {'nob': 60, 'fro': 45},
      );
      expect(cubit.state.expiryDraft.defaultDays, '');
    });

    test('save_near_expiry_uses_snapshot_overrides', () async {
      await cubit.load();
      cubit.editDefaultDays('45');
      await cubit.saveNearExpiry();
      final call = repo.expiryCalls.first;
      expect(call.defaultDays, 45);
      expect(
        {for (final o in call.overrides) o.productId: o.days},
        {'nob': 60, 'fro': 45},
      );
      expect(cubit.state.expiryDraft.defaultDays, '45');
      expect(cubit.state.expiryDirty, isFalse);
    });

    test('save_returns_false_on_error_and_sets_failed', () async {
      await cubit.load();
      repo.saveError = const AppException(
        AppErrorCode.network,
        serverMessage: 'offline',
      );
      final ok = await cubit.saveExpiryOverride('nob', 90);
      expect(ok, isFalse);
      expect(cubit.state.saveError, isNotNull);
      expect(cubit.state.lastFailedSave, isA<FailedExpiryOverrideSave>());

      repo.saveError = null;
      await cubit.retryLastSave();
      expect(repo.expiryCalls, hasLength(2));
      expect(repo.expiryCalls[1].key, repo.expiryCalls[0].key);
    });

    test('save_conflict_sets_status', () async {
      await cubit.load();
      repo.saveError = const AppException(
        InventoryErrorCode.versionConflict,
        serverMessage: 'conflict',
      );
      final ok = await cubit.saveExpiryDefault(45);
      expect(ok, isFalse);
      expect(cubit.state.status, StockPolicyStatus.conflict);
      expect(cubit.state.readOnly, isTrue);
    });

    test('reload_keeping_view_no_loading', () async {
      await cubit.load();
      cubit.editDefaultDays('45');
      repo.saveError = const AppException(
        InventoryErrorCode.versionConflict,
        serverMessage: 'conflict',
      );
      await cubit.saveExpiryDefault(45);
      expect(cubit.state.status, StockPolicyStatus.conflict);

      final statuses = <StockPolicyStatus>[];
      final sub = cubit.stream.listen((s) => statuses.add(s.status));
      await cubit.reloadKeepingView();
      await sub.cancel();

      expect(statuses, isNot(contains(StockPolicyStatus.loading)));
      expect(cubit.state.status, StockPolicyStatus.ready);
      expect(cubit.state.saveError, isNull);
      expect(cubit.state.expiryDraft.defaultDays, '45');
    });

    test('save_single_reloads_and_returns_true', () async {
      await cubit.load();
      final beforeLoads = repo.loadCalls;
      final ok = await cubit.saveSingle('amx', '20', '60');
      expect(ok, isTrue);
      expect(repo.loadCalls, beforeLoads + 1);
      expect(cubit.state.savedRevision, 8);
      final amx = cubit.state.snapshot!.products.firstWhere((p) => p.productId == 'amx');
      expect(amx.threshold, 20);
      expect(amx.target, 60);
    });
  });
}
