import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/inventory_format.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_rules.dart';

enum StocktakeRecountFilter {
  varianceOnly('Cần đếm lại'),
  matched('Khớp'),
  all('Tất cả');

  const StocktakeRecountFilter(this.label);
  final String label;
}

bool stocktakeNeedsReason(StocktakeLine line, String rawInput) {
  final parsed = parseStocktakeCount(rawInput);
  if (parsed != null) {
    return parsed < (line.bookQty ?? 0);
  }
  return (line.variance ?? 0) < 0;
}

String stocktakeKeepLabel(StocktakeLine line, {required bool web}) {
  final first = line.firstQty ?? 0;
  return web
      ? 'Vẫn ${formatQuantity(first.toDouble())}'
      : 'Vẫn ${formatStockQuantity(first, line.uom)}';
}

String stocktakeQtyUom(num n, String uom) => formatStockQuantity(n, uom);

String stocktakeRecountSubmitError({
  required bool network,
  required String message,
}) => network ? 'Không ghi nhận được. Vui lòng thử lại.' : message;
