import 'package:erp/core/session/session_controller.dart';
import 'package:erp/features/sales/data/return_exchange_repository.dart';
import 'package:erp/features/sales/data/sales_order_repository.dart';
import 'package:erp/features/sales/logic/sales_compose_view.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../lookups/sales_catalog_product_lookup.dart';
import '../widgets/return_exchange/sales_return_create_narrow.dart';
import '../widgets/return_exchange/sales_return_create_wide.dart';

/// SG-12 — Lập phiếu đổi/trả (thin composition root, T5-F7 Q1, Q8, Q11, Q16).
class SalesReturnExchangeCreatePage extends StatefulWidget {
  const SalesReturnExchangeCreatePage({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  State<SalesReturnExchangeCreatePage> createState() =>
      _SalesReturnExchangeCreatePageState();
}

class _SalesReturnExchangeCreatePageState extends State<SalesReturnExchangeCreatePage> {
  late final SalesReturnExchangeSessionCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = SalesReturnExchangeSessionCubit(
      orderId: widget.orderId,
      returnExchangeRepository: GetIt.instance<ReturnExchangeRepository>(),
      orderRepository: GetIt.instance<SalesOrderRepository>(),
      session: GetIt.instance<SessionController>(),
    );
    _cubit.load();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  bool _hasWorkingEdits(SalesReturnExchangeSessionState state) {
    return state.returnEdits.isNotEmpty ||
        state.exchangeEdits.isNotEmpty ||
        state.returnExchangeId != null;
  }

  Future<void> _handlePop(
    BuildContext context,
    SalesReturnExchangeSessionState state,
  ) async {
    if (!_hasWorkingEdits(state)) {
      if (context.mounted) context.pop();
      return;
    }
    final discard = await showSalesReturnDiscardDialog(context);
    if (discard != true || !context.mounted) return;
    final ok = await _cubit.discard();
    if (ok && context.mounted) context.pop();
  }

  Future<List<SalesProductSelection>> _searchExchangeProducts(String query) async {
    final search = SalesCatalogProductLookup.bindSearch();
    final resolveUnits = SalesCatalogProductLookup.bindUnits();
    final products = await search(query);
    final selections = <SalesProductSelection>[];
    for (final p in products) {
      if (p.isBlocked) continue;
      final withUnits = await resolveUnits(p);
      for (final u in withUnits.selectableUnits) {
        selections.add(
          SalesProductSelection.fromProductUnit(
            product: withUnits,
            unit: u,
          ),
        );
      }
    }
    return selections;
  }

  Future<void> _openExchangeProductPicker() async {
    final selected = await showSalesExchangeProductPickerSheet(
      context,
      searchProducts: _searchExchangeProducts,
    );
    if (selected != null && mounted) {
      _cubit.addExchangeProduct(selected);
    }
  }

  Future<void> _handleProceed() async {
    final id = await _cubit.saveAndGetReturnExchangeId();
    if (!mounted || id == null) return;
    final needsRefreshSave = await SalesReturnSettleRoute(
      orderId: widget.orderId,
      returnExchangeId: id,
    ).push<bool>(context);
    if (!mounted) return;
    // Quay về từ quyết toán do PRICE_CHANGED: xoá dấu vết lượt lưu cuối để lần
    // "Tiếp tục" kế tiếp luôn gọi update kể cả khi số tiền xem trước không đổi.
    if (needsRefreshSave == true) {
      _cubit.invalidateSavedDraft();
    }
    try {
      await _cubit.refreshExchangePrices();
    } on Object {
      // Lỗi xem giá: giữ giá hiện có; lưu/định giá ở server vẫn đối chiếu lại.
    }
  }

  bool _showProceedBar(SalesReturnExchangeSessionStatus status) {
    return status == SalesReturnExchangeSessionStatus.ready ||
        status == SalesReturnExchangeSessionStatus.retryableFailure ||
        status == SalesReturnExchangeSessionStatus.stale ||
        status == SalesReturnExchangeSessionStatus.saving;
  }

  @override
  Widget build(BuildContext context) {
    final wide = composeUsesWebLayout(MediaQuery.sizeOf(context));

    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<SalesReturnExchangeSessionCubit, SalesReturnExchangeSessionState>(
        builder: (context, state) {
          final showBar = _showProceedBar(state.status);
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _handlePop(context, state);
            },
            child: wide
                ? SalesReturnCreateWide(
                    state: state,
                    onBack: () => Navigator.maybePop(context),
                    onReload: _cubit.load,
                    onReturnQuantityChanged: _cubit.setReturnQuantity,
                    onExchangeQuantityChanged: _cubit.setExchangeQuantity,
                    searchProducts: _searchExchangeProducts,
                    onAddExchangeProduct: _cubit.addExchangeProduct,
                    onProceed: _handleProceed,
                  )
                : SalesReturnCreateNarrow(
                    state: state,
                    showProceedBar: showBar,
                    onBack: () => Navigator.maybePop(context),
                    onReload: _cubit.load,
                    onReturnQuantityChanged: _cubit.setReturnQuantity,
                    onExchangeQuantityChanged: _cubit.setExchangeQuantity,
                    onAddExchangePressed: _openExchangeProductPicker,
                    onProceed: _handleProceed,
                  ),
          );
        },
      ),
    );
  }
}
