import 'package:erp/features/inventory/data/stock_policy/stock_policy_models.dart';
import 'package:erp/features/inventory/logic/stock/stock_indicator_rules.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/t7f1_samples.dart';

void main() {
  late List<StockPolicyProduct> products;
  late StockPolicyProduct nob;
  late StockPolicyProduct amx;
  late StockPolicyProduct enro;
  late StockPolicyProduct tylo;
  late StockPolicyProduct oxy;
  late StockPolicyProduct fro;
  late StockPolicyProduct wk;

  setUp(() {
    products = t7PolicyProducts();
    nob = products.firstWhere((p) => p.productId == 'nob');
    amx = products.firstWhere((p) => p.productId == 'amx');
    enro = products.firstWhere((p) => p.productId == 'enro');
    tylo = products.firstWhere((p) => p.productId == 'tylo');
    oxy = products.firstWhere((p) => p.productId == 'oxy');
    fro = products.firstWhere((p) => p.productId == 'fro');
    wk = products.firstWhere((p) => p.productId == 'wk');
  });

  group('policyRulerMax & policyFraction', () {
    test('ruler_max_web_amox', () {
      final max = policyRulerMax([60, 20, 41], 1.15);
      expect(max, closeTo(69.0, 0.001));
      expect(policyFraction(20, max), closeTo(0.2899, 0.001));
    });

    test('ruler_max_sheet_empty_fields', () {
      expect(policyRulerMax([0, 0, 41], 1.25), closeTo(51.25, 0.001));
    });

    test('ruler_single_empty_factor_2', () {
      final max = policyRulerMax([null, null, 11], 2);
      expect(max, closeTo(22.0, 0.001));
      expect(policyFraction(11, max), closeTo(0.5, 0.001));
    });

    test('ruler_row_meter', () {
      final max = policyRulerMax([80, 120], 1.15);
      expect(max, closeTo(138.0, 0.001));
      expect(policyFraction(120, max), closeTo(120 / 138, 0.001));
    });

    test('ruler_zero_available', () {
      final max = policyRulerMax([30, 0], 1.15);
      final frac = policyFraction(0, max);
      expect(frac.isNaN, isFalse);
      expect(frac, 0);
      expect(policyFraction(0, 0), 0);
    });
  });

  group('previewIndicator & thresholdPreviewLabel', () {
    test('preview_amox_20', () {
      expect(previewIndicator(amx, threshold: 20), isNull);
      expect(thresholdPreviewLabel(amx, threshold: 20), 'Không có cảnh báo');
      expect(previewIndicator(amx, threshold: 50), StockIndicator.low);
      expect(thresholdPreviewLabel(amx, threshold: 50), 'Tồn thấp');
    });

    test('preview_tylosin_expired', () {
      expect(previewIndicator(tylo, threshold: 8), StockIndicator.expired);
      expect(thresholdPreviewLabel(tylo, threshold: 8), 'Có lô hết hạn');
    });
  });

  group('expiryRuler', () {
    test('expiry_ruler_nobivac_60', () {
      final lots = rulerLotsOf([nob]);
      final view = expiryRuler(lots: lots, days: 60, current: 60);
      expect(view.max, closeTo(90.0, 0.001));
      expect(view.scaleRight, '90 ngày · 1 lô xa hơn');
      expect(view.inScale, hasLength(1));
      expect(view.inScale.first.lot.code, 'DH2509');
      expect(view.inScale.first.fraction, closeTo(29 / 90, 0.001));
      expect(view.inScale.first.isNear, isTrue);
      expect(view.farCount, 1);
      expect(view.nearLots.map((e) => e.code).toList(), ['DH2509']);
      expect(view.tickFraction, closeTo(60 / 90, 0.001));
    });

    test('expiry_ruler_default_45', () {
      final nonOverride = products.where(
        (p) => p.isLotTracked && p.nearExpiryDaysOverride == null,
      );
      final lots = rulerLotsOf(nonOverride);
      // TY2408 expired must be skipped
      expect(lots.map((l) => l.code).toList(), ['WK2603', 'TY2511', 'FP2606']);

      final view = expiryRuler(lots: lots, days: 45, current: 30);
      expect(view.max, closeTo(180.0, 0.001));
      expect(view.scaleRight, '180 ngày · 2 lô xa hơn');
      expect(view.inScale, hasLength(1));
      expect(view.inScale.first.lot.code, 'WK2603');
      expect(view.inScale.first.isNear, isFalse);
      expect(view.nearLots, isEmpty);
    });

    test('expiry_ruler_days_null', () {
      final lots = rulerLotsOf([nob]);
      final view = expiryRuler(lots: lots, days: null, current: 60);
      expect(view.tickFraction, isNull);
      expect(view.nearLots, isEmpty);
      expect(view.max, closeTo(90.0, 0.001));
    });

    test('expiry_ruler_no_lots', () {
      final view = expiryRuler(lots: const [], days: 20, current: 30);
      expect(view.max, closeTo(45.0, 0.001));
      expect(view.inScale, isEmpty);
      expect(view.nearLots, isEmpty);
      expect(view.scaleRight, '45 ngày');
    });
  });

  group('expiryRowView & filterExpiryRows', () {
    test('expiry_row_nobivac', () {
      final r = expiryRowView(nob, defaultDays: 30);
      expect(r.appliedDays, 60);
      expect(r.isOwn, isTrue);
      expect(r.lot?.code, 'DH2509');
      expect(r.status, ExpiryRowStatus.near);
      expect(r.leftText, '29 ngày');
      expect(r.moreLots, 1);
    });

    test('expiry_row_tylosin', () {
      final r = expiryRowView(tylo, defaultDays: 30);
      expect(r.appliedDays, 30);
      expect(r.isOwn, isFalse);
      expect(r.lot?.code, 'TY2408');
      expect(r.status, ExpiryRowStatus.expired);
      expect(r.leftText, 'quá 31 ngày');
      expect(r.moreLots, 1);
    });

    test('expiry_row_frontline', () {
      final r = expiryRowView(fro, defaultDays: 30);
      expect(r.status, ExpiryRowStatus.ok);
      expect(r.leftText, '577 ngày');
      expect(r.moreLots, 0);
      expect(r.appliedDays, 30);
      expect(r.isOwn, isFalse);
    });

    test('expiry_row_no_lots', () {
      final noLot = StockPolicyProduct(
        productId: 'x',
        name: 'SP mới',
        code: 'SP-000999',
        uom: 'hộp',
        isLotTracked: true,
        available: 0,
        hasExpired: false,
        hasNearExpiry: false,
        lots: const [],
      );
      final r = expiryRowView(noLot, defaultDays: 30);
      expect(r.status, isNull);
      expect(r.leftText, '—');
      expect(r.moreLots, 0);
    });

    test('expiry_row_default_null', () {
      final r = expiryRowView(wk, defaultDays: null);
      expect(r.appliedDays, isNull);
      expect(r.isOwn, isFalse);
    });

    test('expiry_filters', () {
      final rows = products
          .where((p) => p.isLotTracked)
          .map((p) => expiryRowView(p, defaultDays: 30))
          .toList();
      final counts = expiryFilterCounts(rows);
      expect(counts[ExpiryFilter.all], 4);
      expect(counts[ExpiryFilter.own], 1);
      expect(counts[ExpiryFilter.alert], 2);

      expect(
        filterExpiryRows(rows, ExpiryFilter.all, 'dh2509').map((e) => e.product.productId).toList(),
        ['nob'],
      );
      expect(
        filterExpiryRows(rows, ExpiryFilter.all, 'SP-000045').map((e) => e.product.productId).toList(),
        ['wk'],
      );
      expect(
        filterExpiryRows(rows, ExpiryFilter.all, 'tylosin').map((e) => e.product.productId).toList(),
        ['tylo'],
      );
      expect(
        filterExpiryRows(rows, ExpiryFilter.all, 'ca ngu').map((e) => e.product.productId).toList(),
        ['wk'],
      );
      expect(
        filterExpiryRows(rows, ExpiryFilter.own, '').map((e) => e.product.productId).toList(),
        ['nob'],
      );
      expect(
        filterExpiryRows(rows, ExpiryFilter.alert, '').map((e) => e.product.productId).toList(),
        ['nob', 'tylo'],
      );
    });
  });

  // Reference unused vars to keep linter happy.
  test('sample_references', () {
    expect(enro.available, 0);
    expect(oxy.threshold, isNull);
  });
}
