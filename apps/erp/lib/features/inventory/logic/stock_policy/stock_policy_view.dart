import 'dart:math' as math;

import 'package:erp/features/inventory/data/stock/stock_models.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_models.dart';
import 'package:erp/features/inventory/logic/stock/stock_indicator_rules.dart';

/// Mốc tối đa của thước: max(các giá trị khác null, 1) × factor (Q6).
double policyRulerMax(Iterable<num?> values, double factor) {
  double maxVal = 1;
  for (final v in values) {
    if (v != null && v.toDouble() > maxVal) {
      maxVal = v.toDouble();
    }
  }
  return maxVal * factor;
}

/// Vị trí [0..1] trên thước (Q6).
double policyFraction(num v, double max) {
  if (max <= 0) return 0;
  final raw = v.toDouble() / max;
  if (raw.isNaN || raw.isInfinite) return 0;
  return raw.clamp(0.0, 1.0);
}

/// Chỉ báo chính sau khi áp ngưỡng mới (Q7).
StockIndicator? previewIndicator(
  StockPolicyProduct p, {
  required int threshold,
}) {
  final all = stockIndicators(
    available: p.available,
    threshold: threshold,
    hasExpired: p.hasExpired,
    hasNearExpiry: p.hasNearExpiry,
  );
  return primaryIndicator(all);
}

/// Nhãn xem trước trên iPhone (Q7, `policy.js:185-186`).
String thresholdPreviewLabel(
  StockPolicyProduct p, {
  required int threshold,
}) {
  final all = stockIndicators(
    available: p.available,
    threshold: threshold,
    hasExpired: p.hasExpired,
    hasNearExpiry: p.hasNearExpiry,
  );
  if (all.contains(StockIndicator.out)) return 'Hết hàng';
  if (all.contains(StockIndicator.expired)) return 'Có lô hết hạn';
  if (all.contains(StockIndicator.low)) return 'Tồn thấp';
  if (all.contains(StockIndicator.nearExpiry)) return 'Có lô cận hạn';
  return 'Không có cảnh báo';
}

final class ExpiryRulerLot {
  final String code;
  final String productName;
  final String expiryLabel;
  final int daysLeft;

  const ExpiryRulerLot({
    required this.code,
    required this.productName,
    required this.expiryLabel,
    required this.daysLeft,
  });
}

final class ExpiryRulerView {
  final double max;
  final List<({ExpiryRulerLot lot, double fraction, bool isNear})> inScale;
  final int farCount;
  final String scaleRight;
  final List<ExpiryRulerLot> nearLots;
  final double? tickFraction;

  const ExpiryRulerView({
    required this.max,
    required this.inScale,
    required this.farCount,
    required this.scaleRight,
    required this.nearLots,
    required this.tickFraction,
  });
}

/// Lấy danh sách lô còn hạn có `daysToExpiry`, xếp tăng dần (Q8).
List<ExpiryRulerLot> rulerLotsOf(Iterable<StockPolicyProduct> products) {
  final res = <ExpiryRulerLot>[];
  for (final p in products) {
    for (final l in p.lots) {
      if (!l.isExpired && l.daysToExpiry != null) {
        res.add(
          ExpiryRulerLot(
            code: l.code,
            productName: p.name,
            expiryLabel: l.expiry?.format() ?? '—',
            daysLeft: l.daysToExpiry!,
          ),
        );
      }
    }
  }
  res.sort((a, b) => a.daysLeft.compareTo(b.daysLeft));
  return res;
}

/// Tính dữ liệu hiển thị cho thước thời gian cận hạn (Q8).
ExpiryRulerView expiryRuler({
  required List<ExpiryRulerLot> lots,
  required int? days,
  required int current,
}) {
  final firstDays = lots.isNotEmpty ? lots.first.daysLeft : 0;
  final maxBase = math.max(
    math.max(days ?? 0, current),
    math.max(firstDays, 30),
  );
  final max = maxBase * 1.5;

  final inScale = <({ExpiryRulerLot lot, double fraction, bool isNear})>[];
  final nearLots = <ExpiryRulerLot>[];
  var farCount = 0;

  for (final l in lots) {
    final isNear = days != null && l.daysLeft <= days;
    if (isNear) nearLots.add(l);
    if (l.daysLeft <= max) {
      inScale.add((
        lot: l,
        fraction: policyFraction(l.daysLeft, max),
        isNear: isNear,
      ));
    } else {
      farCount++;
    }
  }

  final roundedMax = max.round();
  final scaleRight = farCount > 0
      ? '$roundedMax ngày · $farCount lô xa hơn'
      : '$roundedMax ngày';

  return ExpiryRulerView(
    max: max,
    inScale: inScale,
    farCount: farCount,
    scaleRight: scaleRight,
    nearLots: nearLots,
    tickFraction: days == null ? null : policyFraction(days, max),
  );
}

enum ExpiryRowStatus { near, expired, ok }

final class ExpiryRowView {
  final StockPolicyProduct product;
  final int? appliedDays;
  final bool isOwn;
  final StockLot? lot;
  final ExpiryRowStatus? status;
  final String leftText;
  final int moreLots;

  const ExpiryRowView({
    required this.product,
    required this.appliedDays,
    required this.isOwn,
    required this.lot,
    required this.status,
    required this.leftText,
    required this.moreLots,
  });
}

/// Dựng dữ liệu hiển thị một dòng bảng Cận hạn web (Q17).
ExpiryRowView expiryRowView(
  StockPolicyProduct p, {
  required int? defaultDays,
}) {
  final isOwn = p.nearExpiryDaysOverride != null;
  final appliedDays = p.nearExpiryDaysOverride ?? defaultDays;
  final lots = p.lots;
  StockLot? lot;
  for (final l in lots) {
    if (!l.isExpired && l.isNearExpiry) {
      lot = l;
      break;
    }
  }
  lot ??= lots.isNotEmpty ? lots.first : null;

  ExpiryRowStatus? status;
  if (lot != null) {
    if (lots.any((l) => l.isExpired)) {
      status = ExpiryRowStatus.expired;
    } else if (lot.isNearExpiry) {
      status = ExpiryRowStatus.near;
    } else {
      status = ExpiryRowStatus.ok;
    }
  }

  final leftDays = lot?.daysToExpiry;
  final String leftText;
  if (lot == null || leftDays == null) {
    leftText = '—';
  } else if (leftDays < 0) {
    leftText = 'quá ${-leftDays} ngày';
  } else {
    leftText = '$leftDays ngày';
  }

  return ExpiryRowView(
    product: p,
    appliedDays: appliedDays,
    isOwn: isOwn,
    lot: lot,
    status: status,
    leftText: leftText,
    moreLots: lots.length > 1 ? lots.length - 1 : 0,
  );
}

enum ExpiryFilter { all, own, alert }

Map<ExpiryFilter, int> expiryFilterCounts(List<ExpiryRowView> rows) {
  return {
    ExpiryFilter.all: rows.length,
    ExpiryFilter.own: rows.where((r) => r.isOwn).length,
    ExpiryFilter.alert: rows
        .where(
          (r) =>
              r.status == ExpiryRowStatus.near ||
              r.status == ExpiryRowStatus.expired,
        )
        .length,
  };
}

List<ExpiryRowView> filterExpiryRows(
  List<ExpiryRowView> rows,
  ExpiryFilter filter,
  String query,
) {
  final q = normalizePolicySearch(query);
  return rows.where((r) {
    final passFilter = switch (filter) {
      ExpiryFilter.all => true,
      ExpiryFilter.own => r.isOwn,
      ExpiryFilter.alert =>
        r.status == ExpiryRowStatus.near || r.status == ExpiryRowStatus.expired,
    };
    if (!passFilter) return false;
    if (q.isEmpty) return true;
    final lotCodes = r.product.lots.map((l) => l.code).join(' ');
    final hay = normalizePolicySearch(
      '${r.product.name} ${r.product.code} $lotCodes',
    );
    return hay.contains(q);
  }).toList();
}

/// Chuẩn hoá chuỗi tìm kiếm: chữ thường, bỏ dấu tiếng Việt (Q17 / Q26).
String normalizePolicySearch(String input) {
  var s = input.trim().toLowerCase();
  const replacements = {
    'à': 'a', 'á': 'a', 'ạ': 'a', 'ả': 'a', 'ã': 'a',
    'â': 'a', 'ầ': 'a', 'ấ': 'a', 'ậ': 'a', 'ẩ': 'a', 'ẫ': 'a',
    'ă': 'a', 'ằ': 'a', 'ắ': 'a', 'ặ': 'a', 'ẳ': 'a', 'ẵ': 'a',
    'è': 'e', 'é': 'e', 'ẹ': 'e', 'ẻ': 'e', 'ẽ': 'e',
    'ê': 'e', 'ề': 'e', 'ế': 'e', 'ệ': 'e', 'ể': 'e', 'ễ': 'e',
    'ì': 'i', 'í': 'i', 'ị': 'i', 'ỉ': 'i', 'ĩ': 'i',
    'ò': 'o', 'ó': 'o', 'ọ': 'o', 'ỏ': 'o', 'õ': 'o',
    'ô': 'o', 'ồ': 'o', 'ố': 'o', 'ộ': 'o', 'ổ': 'o', 'ỗ': 'o',
    'ơ': 'o', 'ờ': 'o', 'ớ': 'o', 'ợ': 'o', 'ở': 'o', 'ỡ': 'o',
    'ù': 'u', 'ú': 'u', 'ụ': 'u', 'ủ': 'u', 'ũ': 'u',
    'ư': 'u', 'ừ': 'u', 'ứ': 'u', 'ự': 'u', 'ử': 'u', 'ữ': 'u',
    'ỳ': 'y', 'ý': 'y', 'ỵ': 'y', 'ỷ': 'y', 'ỹ': 'y',
    'đ': 'd',
  };
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final ch = s[i];
    buf.write(replacements[ch] ?? ch);
  }
  return buf.toString();
}
