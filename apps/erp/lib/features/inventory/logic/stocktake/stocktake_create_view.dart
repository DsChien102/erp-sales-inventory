import 'package:erp/features/inventory/data/models/lot_date.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_create_state.dart';

const kStocktakeReasonChips = [
  'Kiểm kê định kỳ',
  'Nghi lệch tồn',
  'Hàng hết hạn / hư hỏng',
];

String? formatStocktakeLotExpiry(DateTime? date, String? precision) {
  if (date == null) return null;
  final lotDate = switch (precision) {
    'YEAR' => LotDate(year: date.year),
    'MONTH' => LotDate(year: date.year, month: date.month),
    _ => LotDate(year: date.year, month: date.month, day: date.day),
  };
  return lotDate.format();
}

StocktakeOpenSession? localStocktakeConflict(
  StocktakeFormOptions o,
  StocktakeScopeKind kind, {
  String? productId,
}) {
  if (kind != StocktakeScopeKind.all && productId == null) {
    return null;
  }
  for (final s in o.openSessions) {
    if (s.scopeKind == StocktakeScopeKind.all ||
        kind == StocktakeScopeKind.all ||
        (productId != null && s.productIds.contains(productId))) {
      return s;
    }
  }
  return null;
}

String webScopeHelp(StocktakeScopeKind k, StocktakeFormOptions o) => switch (k) {
  StocktakeScopeKind.all =>
    '${o.allCount} mặt hàng · ${o.products.length} sản phẩm',
  StocktakeScopeKind.product => 'Chọn một sản phẩm',
  StocktakeScopeKind.lot => 'Chọn lô cụ thể, vd. lô hết hạn',
};

({String title, String detail, bool expiredIcon})? webPickedTarget(
  StocktakeCreateState s,
) {
  final opts = s.options;
  if (opts == null) return null;
  if (s.scopeKind == StocktakeScopeKind.product) {
    final p = s.selectedProduct;
    if (p == null) return null;
    final lotCodes = opts.lots
        .where((l) => l.productId == p.id)
        .map((l) => l.lotCode)
        .toList(growable: false);
    final lotSegment = lotCodes.isNotEmpty
        ? 'Lô ${lotCodes.join(', ')}'
        : 'Không theo lô';
    final detail = [
      if (p.code.isNotEmpty) p.code,
      lotSegment,
      '${p.lineCount} mặt hàng',
    ].join(' · ');
    return (title: p.name, detail: detail, expiredIcon: false);
  }
  if (s.scopeKind == StocktakeScopeKind.lot) {
    final l = s.selectedLot;
    if (l == null) return null;
    final hsd = formatStocktakeLotExpiry(l.expiryDate, l.expiryPrecision);
    final parts = <String>[
      if (l.isExpired && hsd != null)
        'Hết hạn $hsd'
      else if (l.isExpired)
        'Hết hạn'
      else if (hsd != null)
        'HSD $hsd',
      if (s.fromStockDetail) 'mở từ Chi tiết tồn',
      '1 mặt hàng',
    ];
    return (
      title: '${l.productName} · Lô ${l.lotCode}',
      detail: parts.join(' · '),
      expiredIcon: l.isExpired,
    );
  }
  return null;
}

List<({String name, String lot})> scopePreviewItems(StocktakeCreateState s) {
  final opts = s.options;
  if (opts == null || !s.isScopeKnown) return const [];
  if (s.scopeKind == StocktakeScopeKind.lot) {
    final l = s.selectedLot!;
    return [(name: l.productName, lot: 'Lô ${l.lotCode}')];
  }
  if (s.scopeKind == StocktakeScopeKind.product) {
    final p = s.selectedProduct!;
    final lots = opts.lots
        .where((l) => l.productId == p.id)
        .map((l) => (name: l.productName, lot: 'Lô ${l.lotCode}'))
        .toList(growable: false);
    return lots.isNotEmpty ? lots : [(name: p.name, lot: 'Không theo lô')];
  }

  final lotsByProduct = <String, List<StocktakeLotOption>>{};
  for (final l in opts.lots) {
    lotsByProduct.putIfAbsent(l.productId, () => []).add(l);
  }
  final items = <({String name, String lot})>[];
  for (final p in opts.products) {
    final pLots = lotsByProduct[p.id];
    if (pLots != null && pLots.isNotEmpty) {
      for (final l in pLots) {
        items.add((name: l.productName, lot: 'Lô ${l.lotCode}'));
      }
    } else {
      items.add((name: p.name, lot: 'Không theo lô'));
    }
  }
  return items;
}

String mobileScopeDesc(StocktakeScopeKind kind) => switch (kind) {
  StocktakeScopeKind.all => 'Toàn bộ sản phẩm × lô đang có trong kho',
  StocktakeScopeKind.product => 'Mọi lô của sản phẩm đã chọn',
  StocktakeScopeKind.lot => 'Riêng lô đã chọn',
};

String? webCreateBlocker(StocktakeCreateState s) {
  if (!s.isScopeKnown) return 'Chọn phạm vi cụ thể';
  if (s.reason.trim().isEmpty) return 'Nhập lý do kiểm kê';
  if (s.activeConflict != null) return 'Chọn phạm vi khác';
  return null;
}

String? mobileCreateBlocker(StocktakeCreateState s) {
  if (!s.isScopeKnown) {
    return s.scopeKind == StocktakeScopeKind.product
        ? 'Chọn sản phẩm cần kiểm'
        : 'Chọn lô cần kiểm';
  }
  if (s.reason.trim().isEmpty) return 'Nhập lý do kiểm kê';
  return null;
}

String mobileOpenLabel(StocktakeCreateState s) =>
    s.isScopeKnown ? 'Mở phiên · ${s.scopeLineCount} mặt hàng' : 'Mở phiên kiểm kê';
