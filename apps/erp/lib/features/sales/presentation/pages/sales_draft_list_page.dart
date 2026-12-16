import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/config/wide_layout.dart';
import 'package:erp/features/sales/logic/sales_draft_list_cubit.dart';
import 'package:erp/features/sales/logic/sales_draft_list_item_vm.dart';
import 'package:erp/features/sales/logic/sales_draft_list_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../navigation/sales_draft_pick_result.dart';
import '../navigation/sales_typed_routes.dart';
import '../widgets/common/sales_toast.dart';
import '../widgets/drafts/sales_draft_list_narrow.dart';
import '../widgets/drafts/sales_draft_list_wide.dart';
import '../widgets/sales_draft_discard_dialog.dart';

/// SG-01 — Đơn nháp (rẽ bố cục iPhone / web theo `isWideLayout`, T5-F1 Q1).
class SalesDraftListPage extends StatefulWidget {
  const SalesDraftListPage({
    super.key,
    this.now,
  });

  final DateTime Function()? now;

  @override
  State<SalesDraftListPage> createState() => _SalesDraftListPageState();
}

class _SalesDraftListPageState extends State<SalesDraftListPage> {
  late final SalesDraftListCubit _cubit;
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<SalesDraftListCubit>()..load();
    _searchController = TextEditingController(text: _cubit.state.query ?? '');
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      const SalesComposeRoute().pushReplacement(context);
    }
  }

  void _openCreateOrder() {
    if (context.canPop()) {
      context.pop(const SalesDraftPickNew());
    } else {
      const SalesComposeRoute().pushReplacement(context);
    }
  }

  void _openDraft(SalesDraftListItemVm item) {
    if (context.canPop()) {
      context.pop(SalesDraftPickExisting(item.draftId));
    } else {
      SalesComposeRoute(draftId: item.draftId).pushReplacement(context);
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _cubit.searchByKeyword(value);
    });
  }

  void _onClearSearch() {
    _debounce?.cancel();
    _searchController.value = TextEditingValue.empty;
    _cubit.clearSearch();
  }

  Future<void> _discardDraft(SalesDraftListItemVm item) async {
    final now = (widget.now ?? DateTime.now)();
    final confirmed = await showSalesDraftDiscardDialog(
      context,
      item: item,
      now: now,
    );
    if (!confirmed || !mounted) return;

    final ok = await _cubit.discardDraft(
      item.draftId,
      expectedVersion: item.version,
    );
    if (!mounted) return;

    if (ok) {
      showSalesToast(
        context,
        title: 'Đã xóa đơn nháp',
        message: 'Đơn nháp của ${item.customerLabel} đã được xóa.',
        type: VToastType.success,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = (widget.now ?? DateTime.now)();
    final wide = isWideLayout(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<SalesDraftListCubit, SalesDraftListState>(
          listenWhen: (previous, current) =>
              previous.actionMessage != current.actionMessage && current.actionMessage != null,
          listener: (context, state) {
            showSalesToast(
              context,
              title: 'Không xóa được đơn nháp',
              message:
                  state.actionMessage ?? 'Đơn nháp đã thay đổi. Vui lòng tải lại danh sách.',
              type: VToastType.danger,
            );
          },
        ),
        // T5-F1 Q11: xoá lỗi STALE → tự tải lại danh sách.
        BlocListener<SalesDraftListCubit, SalesDraftListState>(
          listenWhen: (previous, current) => !previous.needsReload && current.needsReload,
          listener: (context, _) {
            _cubit.load(isRefresh: true);
          },
        ),
      ],
      child: BlocBuilder<SalesDraftListCubit, SalesDraftListState>(
        builder: (context, state) {
          if (wide) {
            return SalesDraftListWide(
              state: state,
              searchController: _searchController,
              scrollController: _scrollController,
              now: now,
              onBack: _onBack,
              onCreate: _openCreateOrder,
              onOpen: _openDraft,
              onDiscard: _discardDraft,
              onScope: _cubit.setScope,
              onSearchChanged: _onSearchChanged,
              onClearSearch: _onClearSearch,
              onRetry: () => _cubit.load(isRefresh: true),
              onLoadMore: _cubit.loadMore,
              onRefresh: () => _cubit.load(isRefresh: true),
            );
          }
          return SalesDraftListNarrow(
            state: state,
            searchController: _searchController,
            scrollController: _scrollController,
            now: now,
            onBack: _onBack,
            onCreate: _openCreateOrder,
            onOpen: _openDraft,
            onDiscard: _discardDraft,
            onScope: _cubit.setScope,
            onSearchChanged: _onSearchChanged,
            onClearSearch: _onClearSearch,
            onRetry: () => _cubit.load(isRefresh: true),
            onLoadMore: _cubit.loadMore,
            onRefresh: () => _cubit.load(isRefresh: true),
          );
        },
      ),
    );
  }
}
