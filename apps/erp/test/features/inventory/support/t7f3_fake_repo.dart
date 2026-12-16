import 'dart:async';

import 'package:erp/features/inventory/data/stock_policy/stock_policy_models.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_repository.dart';

import 't7f1_samples.dart';

class FakeT7F3PolicyRepository implements StockPolicyRepository {
  FakeT7F3PolicyRepository({
    StockPolicySnapshot? snapshot,
  }) : snapshot = snapshot ?? t7PolicySnapshot();

  StockPolicySnapshot snapshot;
  Object? loadError;
  Object? saveError;
  Completer<StockPolicySnapshot>? loadCompleter;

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
    if (loadCompleter != null) return loadCompleter!.future;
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
