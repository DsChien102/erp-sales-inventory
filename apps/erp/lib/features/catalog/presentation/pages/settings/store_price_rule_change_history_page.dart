import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../data/product_price_repository.dart';
import '../../../logic/store_price_rule_change_history_cubit.dart';
import '../../../logic/store_price_rule_change_history_state.dart';
import '../../routing/product_subroute_page.dart';
import '../../widgets/settings/store_rule_history_bodies.dart';

/// SP-20 Lịch sử thay đổi khung giá cửa hàng (Q27, Q28).
class StorePriceRuleChangeHistoryPage extends StatelessWidget {
  const StorePriceRuleChangeHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => StorePriceRuleChangeHistoryCubit(
        productPriceRepository: GetIt.instance<ProductPriceRepository>(),
      )..load(),
      child: const _StorePriceRuleChangeHistoryView(),
    );
  }
}

class _StorePriceRuleChangeHistoryView extends StatelessWidget {
  const _StorePriceRuleChangeHistoryView();

  @override
  Widget build(BuildContext context) {
    final isDialog = ProductSubrouteScope.maybeOf(context)?.isDialog ?? false;

    return BlocConsumer<StorePriceRuleChangeHistoryCubit, StorePriceRuleChangeHistoryState>(
      listenWhen: (prev, cur) {
        if (cur is StorePriceRuleChangeHistoryLoaded && cur.loadMoreError != null) {
          return prev is! StorePriceRuleChangeHistoryLoaded ||
              prev.loadMoreError != cur.loadMoreError;
        }
        return false;
      },
      listener: (context, state) {
        if (state is StorePriceRuleChangeHistoryLoaded && state.loadMoreError != null) {
          VToast.show(
            context,
            title: 'Không tải thêm được',
            message: state.loadMoreError!,
            type: VToastType.danger,
          );
          context.read<StorePriceRuleChangeHistoryCubit>().clearLoadMoreError();
        }
      },
      builder: (context, state) {
        void onRetry() => context.read<StorePriceRuleChangeHistoryCubit>().load();
        void onLoadMore() => context.read<StorePriceRuleChangeHistoryCubit>().loadMore();

        if (isDialog) {
          return StoreRuleHistoryWebBody(
            state: state,
            onRetry: onRetry,
            onLoadMore: onLoadMore,
          );
        }
        return StoreRuleHistoryMobileBody(
          state: state,
          onRetry: onRetry,
          onLoadMore: onLoadMore,
        );
      },
    );
  }
}
