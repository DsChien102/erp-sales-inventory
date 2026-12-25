import 'package:erp/core/di/injection.dart';
import 'package:erp/features/inventory/data/stock_policy/stock_policy_repository.dart';
import 'package:erp/features/inventory/logic/hub/warehouse_layout.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_cubit.dart';
import 'package:erp/features/inventory/logic/stock_policy/stock_policy_state.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_tabs.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_frame.dart';
import 'package:erp/features/inventory/presentation/stock_policy/stock_policy_narrow.dart';
import 'package:erp/features/inventory/presentation/stock_policy/stock_policy_wide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Trang Chính sách tồn & cận hạn (`/warehouse/stock-policy`, Q2, Q4, Q14).
class StockPolicyPage extends StatefulWidget {
  const StockPolicyPage({
    super.key,
    this.initialTab,
    this.repository,
  });

  final String? initialTab;
  final StockPolicyRepository? repository;

  @override
  State<StockPolicyPage> createState() => _StockPolicyPageState();
}

class _StockPolicyPageState extends State<StockPolicyPage> {
  late final StockPolicyCubit _cubit;
  late int _tabIndex;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTab == 'expiry' ? 1 : 0;
    final repo = widget.repository ?? getIt<StockPolicyRepository>();
    _cubit = StockPolicyCubit(repository: repo);
    _cubit.load();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));

    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<StockPolicyCubit, StockPolicyState>(
        builder: (context, state) {
          if (wide) {
            return Scaffold(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              body: WarehouseWebFrame(
                active: WarehouseTab.policy,
                fillChild: true,
                child: StockPolicyWide(
                  cubit: _cubit,
                  state: state,
                  tabIndex: _tabIndex,
                  onTabChanged: (i) => setState(() => _tabIndex = i),
                ),
              ),
            );
          }
          return StockPolicyNarrow(
            cubit: _cubit,
            state: state,
            tabIndex: _tabIndex,
            onTabChanged: (i) => setState(() => _tabIndex = i),
          );
        },
      ),
    );
  }
}
