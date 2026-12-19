import 'package:erp/core/config/wide_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:c45_design_system/design_system.dart';

import '../../data/product_repository.dart';
import '../../logic/product_change_history_cubit.dart';
import '../../logic/product_change_history_state.dart';
import '../routing/product_subroute_page.dart';
import '../widgets/pcc/product_route_dialog.dart';
import '../widgets/pcc/product_change_history_view.dart';

class ProductChangeHistoryPage extends StatelessWidget {
  const ProductChangeHistoryPage({
    super.key,
    required this.productId,
    required this.productName,
  });

  final String productId;
  final String productName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductChangeHistoryCubit(
        productRepository: GetIt.instance<ProductRepository>(),
      )..loadHistory(productId),
      child: _ProductChangeHistoryView(
        productId: productId,
        productName: productName,
      ),
    );
  }
}

class _ProductChangeHistoryView extends StatefulWidget {
  const _ProductChangeHistoryView({
    required this.productId,
    required this.productName,
  });

  final String productId;
  final String productName;

  @override
  State<_ProductChangeHistoryView> createState() => _ProductChangeHistoryViewState();
}

class _ProductChangeHistoryViewState extends State<_ProductChangeHistoryView> {
  final ScrollController _scrollController = ScrollController();

  /// Nạp thêm vừa lỗi: chờ thao tác cuộn mới, không để đà cuộn còn lại gọi lại liên tục.
  bool _waitForNewScroll = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_waitForNewScroll && _isBottom) {
      context.read<ProductChangeHistoryCubit>().loadHistory(widget.productId);
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  /// Trang đầu chưa lấp đầy khung (hộp thoại cao) thì không cuộn được → tải tiếp.
  void _fillViewport() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final position = _scrollController.position;
      if (position.hasContentDimensions && position.maxScrollExtent <= 0) {
        context.read<ProductChangeHistoryCubit>().loadHistory(widget.productId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final dynamicColors = context.vColors;
    const title = 'Lịch sử thay đổi';
    final isDialog = ProductSubrouteScope.maybeOf(context)?.isDialog ?? false;
    final cubit = context.read<ProductChangeHistoryCubit>();
    final body = BlocConsumer<ProductChangeHistoryCubit, ProductChangeHistoryState>(
      listenWhen: (previous, current) =>
          previous.items.length != current.items.length ||
          current.loadMoreError != null && previous.loadMoreError != current.loadMoreError,
      listener: (context, state) {
        final error = state.loadMoreError;
        if (error != null) {
          VToast.show(
            context,
            title: 'Không tải thêm được',
            // VToast chỉ hiện `message`; title dùng cho trình đọc màn hình.
            message: 'Không tải thêm được. $error',
            type: VToastType.danger,
          );
          _waitForNewScroll = true;
          cubit.clearLoadMoreError();
        } else if (!state.hasReachedMax && state.items.isNotEmpty) {
          _fillViewport();
        }
      },
      builder: (context, state) {
        final view = ProductChangeHistoryView(
          state: state,
          controller: _scrollController,
          onRetry: () => cubit.refresh(widget.productId),
          compact: !isDialog,
        );
        final listening = NotificationListener<UserScrollNotification>(
          onNotification: (notification) {
            if (notification.direction != ScrollDirection.idle) _waitForNewScroll = false;
            return false;
          },
          child: view,
        );
        if (isDialog || state.items.isEmpty) return listening;
        return RefreshIndicator(onRefresh: () => cubit.refresh(widget.productId), child: listening);
      },
    );

    if (isDialog) {
      return ProductRouteDialog(title: title, subtitle: widget.productName, body: body);
    }
    return VPageScaffold(
      title: title,
      subtitle: widget.productName,
      leading: hidesBackButton(context) ? null : IconButton(
        icon: VIcon(icon: VIcons.arrowBack, color: dynamicColors.textPrimary),
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/products/items');
          }
        },
      ),
      body: body,
    );
  }
}
