import 'package:erp/features/inventory/data/costing/costing_models.dart';
import 'package:erp/features/inventory/logic/costing/costing_rules.dart';

/// Đánh dấu vừa công bố giá vốn để trang Kết quả hiện toast (Q1h).
class CostPublished {
  const CostPublished();
}

String publishedToast(CostRunView run) {
  return 'Đã công bố giá vốn ${periodLabel(run.periodMonth)} · giá vốn mới đã có hiệu lực';
}

/// Các dòng meta của hộp / biên lai Kết quả công bố giá vốn (Q10, Q11).
List<(String label, String value, bool mono)> resultMeta(CostRunView run) {
  final period = (
    'Kỳ ghi nhận',
    periodLabel(run.periodMonth),
    true,
  );
  if (run.status != CostRunStatus.published) {
    return [period];
  }
  return [
    period,
    ('Phương pháp', methodCopy(run.method).$1, false),
    ('Sản phẩm có giá vốn mới', '${run.changedCount}', true),
    (
      'Công bố lúc',
      run.publishedAt != null ? formatDateTimeDdMmYyyyHm(run.publishedAt!) : '—',
      true,
    ),
  ];
}
