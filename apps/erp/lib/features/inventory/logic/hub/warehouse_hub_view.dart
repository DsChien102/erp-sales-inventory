import '../../data/hub/warehouse_hub_summary.dart';
import '../inventory_format.dart';

/// Số việc chờ trên tab web / thẻ Home iPhone (Q7).
int warehouseTabCount(String tabName, WarehouseHubSummary s) {
  if (!s.activated) return 0;
  return switch (tabName) {
    'stock' => s.problems?.count ?? 0,
    'stocktakes' => s.openStocktakes,
    'valuation' => s.programsReached + s.costRunsTodo,
    _ => 0,
  };
}

/// Phụ đề đầu trang Kho web và AppBar Home iPhone (Q8).
String? warehouseHeadSubtitle(WarehouseHubSummary s) {
  final parts = <String>[];
  if (s.warehouseName.isNotEmpty) {
    parts.add(s.warehouseName);
  }
  if (!s.activated) {
    parts.add('Chưa có biến động');
    return parts.join(' · ');
  }
  if (s.productCount != null) {
    parts.add('${s.productCount} sản phẩm');
  }
  if (s.asOf != null) {
    parts.add('Dữ liệu đến ${formatStockContextAsOf(s.asOf!)}');
  }
  if (parts.isEmpty) return null;
  return parts.join(' · ');
}

/// Phụ đề cho từng thẻ trên lưới Home Kho iPhone (Q23).
String warehouseHubTileSubtitle(String tabName, WarehouseHubSummary s) {
  return switch (tabName) {
    'stock' => !s.activated
        ? 'Chưa có hàng trong kho'
        : _stockTileSubtitle(s),
    'receipts' => 'Nhận hàng theo chứng từ nhà cung cấp',
    'stocktakes' => s.activated && s.openStocktakes > 0
        ? '${s.openStocktakes} phiên đang dở'
        : 'Đếm, rà soát và xử lý chênh lệch',
    'valuation' => _valuationTileSubtitle(s),
    'reports' => 'Thẻ kho, biến động, lãi gộp, nhập hàng theo NCC',
    'policy' => 'Ngưỡng tồn và số ngày cận hạn',
    _ => '',
  };
}

String _stockTileSubtitle(WarehouseHubSummary s) {
  final parts = <String>[];
  if (s.productCount != null) {
    parts.add('${s.productCount} sản phẩm');
  }
  final needAttention = s.problems?.count ?? 0;
  if (needAttention > 0) {
    parts.add('$needAttention cần chú ý');
  }
  return parts.join(' · ');
}

String _valuationTileSubtitle(WarehouseHubSummary s) {
  if (!s.activated) return 'Giá nhập, chi phí mua và giá vốn';
  final parts = <String>[
    if (s.programsReached > 0) '${s.programsReached} chương trình đạt mốc',
    if (s.costRunsPending > 0) '${s.costRunsPending} lần tính chờ công bố',
  ];
  if (parts.isEmpty) return 'Giá nhập, chi phí mua và giá vốn';
  return parts.join(' · ');
}
