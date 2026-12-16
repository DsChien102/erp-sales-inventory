import '../core/inventory_rpc.dart';
import 'warehouse_hub_summary.dart';

class WarehouseHubRepository {
  WarehouseHubRepository({required InventoryRpc rpc}) : _rpc = rpc;

  final InventoryRpc _rpc;
  WarehouseHubSummary? _lastSummary;

  WarehouseHubSummary? get lastSummary => _lastSummary;

  Future<WarehouseHubSummary> getSummary() async {
    final res = await _rpc.query('get_warehouse_hub_summary');
    final activated = res['activated'] as bool? ?? false;
    final warehouseName = res['warehouse_name'] as String? ?? '';
    final productCount = (res['product_count'] as num?)?.toInt();
    final rawAsOf = res['as_of'] as String?;
    final asOf = rawAsOf != null && rawAsOf.isNotEmpty
        ? DateTime.tryParse(rawAsOf)?.toLocal()
        : null;
    WarehouseAttention? problems;
    var openStocktakes = 0;
    var programsReached = 0;
    DateTime? costPeriodToClose;
    var costRunsPending = 0;
    var costRunsTodo = 0;

    final rawProblems = res['problems'];
    if (activated && rawProblems is Map) {
      final map = Map<String, dynamic>.from(rawProblems);
      openStocktakes = (map['stocktakes_open'] as num?)?.toInt() ?? 0;
      programsReached = (map['programs_reached'] as num?)?.toInt() ?? 0;
      final rawPeriod = map['cost_period_to_close'] as String?;
      if (rawPeriod != null && rawPeriod.isNotEmpty) {
        costPeriodToClose = DateTime.tryParse(rawPeriod);
      }
      costRunsPending = (map['cost_runs_pending'] as num?)?.toInt() ?? 0;
      costRunsTodo = (map['cost_runs_todo'] as num?)?.toInt() ?? 0;
      final products = (map['products'] as num?)?.toInt() ?? 0;
      if (products > 0) {
        final out = (map['out'] as num?)?.toInt() ?? 0;
        final low = (map['low'] as num?)?.toInt() ?? 0;
        final expired = (map['expired'] as num?)?.toInt() ?? 0;
        final nearExpiry = (map['near_expiry'] as num?)?.toInt() ?? 0;

        final parts = <String>[
          if (out > 0) '$out hết hàng',
          if (low > 0) '$low tồn thấp',
          if (expired > 0) '$expired có lô hết hạn',
          if (nearExpiry > 0) '$nearExpiry có lô cận hạn',
        ];
        problems = WarehouseAttention(
          count: products,
          text: parts.join(' · '),
        );
      }
    }

    final summary = WarehouseHubSummary(
      activated: activated,
      problems: problems,
      openStocktakes: openStocktakes,
      programsReached: programsReached,
      costPeriodToClose: costPeriodToClose,
      costRunsPending: costRunsPending,
      costRunsTodo: costRunsTodo,
      warehouseName: warehouseName,
      productCount: productCount,
      asOf: asOf,
    );
    _lastSummary = summary;
    return summary;
  }
}
