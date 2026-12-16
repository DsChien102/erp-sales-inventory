import 'package:c45_design_system/design_system.dart';

/// 6 tab của trang Kho web và 6 thẻ Home Kho iPhone (Q3, hub-web.js:34-54).
enum WarehouseTab {
  stock,
  receipts,
  stocktakes,
  valuation,
  reports,
  policy;

  String get label => switch (this) {
        WarehouseTab.stock => 'Tồn kho',
        WarehouseTab.receipts => 'Nhận hàng',
        WarehouseTab.stocktakes => 'Kiểm kê',
        WarehouseTab.valuation => 'Giá trị kho',
        WarehouseTab.reports => 'Báo cáo',
        WarehouseTab.policy => 'Chính sách tồn',
      };

  VIcons get icon => switch (this) {
        WarehouseTab.stock => VIcons.warehouse,
        WarehouseTab.receipts => VIcons.cloudUpload,
        WarehouseTab.stocktakes => VIcons.checkList,
        WarehouseTab.valuation => VIcons.coins,
        WarehouseTab.reports => VIcons.history,
        WarehouseTab.policy => VIcons.shield,
      };

  String get route => switch (this) {
        WarehouseTab.stock => '/warehouse/stock',
        WarehouseTab.receipts => '/warehouse/receipts',
        WarehouseTab.stocktakes => '/warehouse/stocktakes',
        WarehouseTab.valuation => '/warehouse/costing',
        WarehouseTab.reports => '/warehouse/reports/stock',
        WarehouseTab.policy => '/warehouse/stock-policy',
      };
}
