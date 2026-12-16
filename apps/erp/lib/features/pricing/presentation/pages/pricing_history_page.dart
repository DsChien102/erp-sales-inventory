import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../data/customer_price_rule_repository.dart';
import '../../data/models.dart';
import '../../logic/price_rule_history_cubit.dart';
import '../../logic/price_rule_history_state.dart';
import '../routing/pricing_subroute_page.dart';
import '../widgets/history/price_rule_history_narrow.dart';
import '../widgets/history/price_rule_history_wide.dart';
import '../widgets/price_rule_activity_detail_sheet.dart';

/// PR-10 Lịch sử áp dụng & thay đổi giá riêng (T4-F6 Q6, Q7).
class PricingHistoryPage extends StatefulWidget {
  const PricingHistoryPage({super.key, required this.ruleId, this.now});

  final String ruleId;
  final DateTime Function()? now;

  @override
  State<PricingHistoryPage> createState() => _PricingHistoryPageState();
}

class _PricingHistoryPageState extends State<PricingHistoryPage> {
  late final PriceRuleHistoryCubit _cubit;
  final TextEditingController _query = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cubit = PriceRuleHistoryCubit(
      ruleId: widget.ruleId,
      repository: GetIt.instance<CustomerPriceRuleRepository>(),
      now: widget.now ?? DateTime.now,
    )..load();
    _query.addListener(_onQueryChanged);
  }

  void _onQueryChanged() {
    if (_cubit.state.filter.query != _query.text) {
      _cubit.setQuery(_query.text);
    }
  }

  @override
  void dispose() {
    _query.removeListener(_onQueryChanged);
    _query.dispose();
    _cubit.close();
    super.dispose();
  }

  void _back() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go('/pricing/${widget.ruleId}');
    }
  }

  void _close() {
    context.go('/pricing');
  }

  void _onClearQuery() {
    _query.clear();
    _cubit.setQuery('');
  }

  void _onResetAll() {
    _query.clear();
    _cubit.resetAll();
  }

  void _openActivity(CustomerPriceRuleActivityDto activity) {
    PriceRuleActivityDetailSheet.show(
      context: context,
      activity: activity,
      onViewRuleDetail: _back,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDialog = PricingSubrouteScope.maybeOf(context)?.isDialog ?? false;

    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<PriceRuleHistoryCubit, PriceRuleHistoryState>(
        builder: (context, state) {
          final visible = _cubit.visible;
          final quickCounts = _cubit.quickCounts;

          return KeyedSubtree(
            key: const Key('wgt_e02_u10_fr01_01'),
            child: isDialog
                ? PriceRuleHistoryWide(
                    state: state,
                    visible: visible,
                    quickCounts: quickCounts,
                    queryController: _query,
                    onBack: _back,
                    onClose: _close,
                    onRetry: _cubit.retry,
                    onQuick: _cubit.setQuick,
                    onApplyAdvanced: (type, time) =>
                        _cubit.applyAdvanced(type: type, time: time),
                    onClearType: _cubit.clearType,
                    onClearTime: _cubit.clearTime,
                    onClearAdvanced: _cubit.clearAdvanced,
                    onToggleOrder: _cubit.toggleOrder,
                    onResetAll: _onResetAll,
                    onClearQuery: _onClearQuery,
                  )
                : PriceRuleHistoryNarrow(
                    state: state,
                    visible: visible,
                    quickCounts: quickCounts,
                    queryController: _query,
                    onBack: _back,
                    onRetry: _cubit.retry,
                    onQuick: _cubit.setQuick,
                    onApplyAdvanced: (type, time) =>
                        _cubit.applyAdvanced(type: type, time: time),
                    onClearAdvanced: _cubit.clearAdvanced,
                    onToggleOrder: _cubit.toggleOrder,
                    onResetAll: _onResetAll,
                    onClearQuery: _onClearQuery,
                    onOpenActivity: _openActivity,
                  ),
          );
        },
      ),
    );
  }
}
