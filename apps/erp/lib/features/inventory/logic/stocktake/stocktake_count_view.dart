import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_rules.dart';

enum StocktakeLotState { unexpected, expired, sellable }

String stocktakeCountTitle(StocktakeSession? s) =>
    s == null ? 'Đếm mù' : 'Đếm mù · ${s.code}';

String stocktakeCountMobileSubtitle(StocktakeSession s) =>
    '${s.code} · ${s.scopeLabel}';

String stocktakeLineIndexLabel(StocktakeSession s, StocktakeLine line) {
  if (line.isUnexpected) return '+';
  var idx = 0;
  for (final l in s.lines) {
    if (l.isUnexpected) continue;
    idx++;
    if (l.lineId == line.lineId) return '$idx';
  }
  return '';
}

String stocktakeLotText(StocktakeLine line) =>
    line.lotCode != null ? 'Lô ${line.lotCode}' : 'Không theo lô';

StocktakeLotState stocktakeLotState(StocktakeLine line) {
  if (line.isUnexpected) return StocktakeLotState.unexpected;
  if (line.isExpired) return StocktakeLotState.expired;
  return StocktakeLotState.sellable;
}

String? stocktakeNextFocus(
  List<String> visibleIds,
  Map<String, String> inputs,
  String currentId,
) {
  final idx = visibleIds.indexOf(currentId);
  if (idx < 0) return null;
  for (var i = idx + 1; i < visibleIds.length; i++) {
    final id = visibleIds[i];
    if (parseStocktakeCount(inputs[id] ?? '') == null) {
      return id;
    }
  }
  return null;
}

String stocktakeCountSubmitError({
  required bool network,
  required String message,
}) => network ? 'Không nộp được kết quả. Vui lòng thử lại.' : message;
