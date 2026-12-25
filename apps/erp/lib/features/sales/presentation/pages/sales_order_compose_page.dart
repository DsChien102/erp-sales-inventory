import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/sales/logic/sales_checkout_orchestrator.dart';
import 'package:erp/features/sales/logic/sales_compose_view.dart';
import 'package:erp/features/sales/logic/sales_draft_backend.dart';
import 'package:erp/features/sales/presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../lookups/sales_catalog_product_lookup.dart';
import '../lookups/sales_partner_customer_lookup.dart';
import '../lookups/sales_pricing_lookup.dart';
import '../orchestration/sales_manual_price_orchestrator.dart';
import '../support/sales_compose_leave_guard.dart';
import '../widgets/common/sales_toast.dart';
import '../widgets/compose/sales_compose_narrow.dart';
import '../widgets/compose/sales_compose_wide.dart';

/// SG-02 — Tạo / soạn đơn bán hàng.
class SalesOrderComposePage extends StatefulWidget {
  const SalesOrderComposePage({super.key, this.draftId});

  final String? draftId;

  @override
  State<SalesOrderComposePage> createState() => _SalesOrderComposePageState();
}

class _SalesOrderComposePageState extends State<SalesOrderComposePage> {
  late final SalesComposeCubit _cubit;
  bool _allowPop = false;
  bool _leaveSheetOpen = false;

  /// Chặn bấm nhanh mở 2 [SalesProductUnitSheet] (resolve units + show cùng lúc).
  bool _unitPickerOpen = false;

  static const _stockExceededToast = 'Số lượng vượt quá tồn khả dụng';

  @override
  void initState() {
    super.initState();
    final draftId = widget.draftId?.trim();
    final resolvedId = SalesComposeDraftRef.isNew(draftId ?? '')
        ? SalesComposeDraftRef.newDraft
        : draftId!;
    _cubit = SalesComposeCubit(
      draftId: resolvedId,
      previewPricing: SalesPricingLookup.bindPreview(),
      persistDraft: SalesDraftBackend.bindPersist(),
      restoreDraft: SalesDraftBackend.bindRestore(),
      prepareCheckout: SalesCheckoutOrchestrator.bind(),
      applyManualPriceFlow: SalesManualPriceOrchestrator.bind(),
    )..hydrate();
    SalesComposeLeaveGuard.register(_confirmRouteExit);
  }

  @override
  void dispose() {
    SalesComposeLeaveGuard.unregister(_confirmRouteExit);
    _cubit.close();
    super.dispose();
  }

  void _showStockExceededToast() {
    showSalesToast(
      context,
      title: _stockExceededToast,
      message: '',
      type: VToastType.warning,
    );
  }

  void _showDraftSavedToast() {
    showSalesToast(
      context,
      title: 'Đã lưu đơn nháp.',
      message: '',
      type: VToastType.success,
    );
  }

  Future<void> _openDrafts() async {
    final pick =
        await const SalesDraftsRoute().push<SalesDraftPickResult?>(context);
    if (!mounted || pick == null) return;
    final resolvedId = switch (pick) {
      SalesDraftPickNew() => SalesComposeDraftRef.newDraft,
      SalesDraftPickExisting(:final draftId) => draftId,
    };
    await _cubit.loadDraft(resolvedId);
  }

  Future<void> _openCustomerPicker() async {
    final current = _cubit.state.customer;
    final result = await showSalesCustomerSelectSheet(
      context,
      searchCustomers: SalesPartnerCustomerLookup.bindSearch(),
      selectedPartnerId: current.partnerId,
      selectedWalkIn: current.isWalkIn,
      onCreateCustomer: _openCreateCustomer,
    );
    if (result == null || !mounted) return;
    // Search list items lack invoice profile; resolve detail so checkout
    // snapshot carries Theme-08 buyer identity (Task 3b).
    if (!result.isWalkIn &&
        result.partnerId != null &&
        result.partnerId!.trim().isNotEmpty) {
      try {
        final resolved = await SalesPartnerCustomerLookup.bindResolve()(
          result.partnerId!,
        );
        if (!mounted) return;
        _cubit.applyCustomerSelection(resolved);
        return;
      } catch (_) {
        // Fall through with list selection if detail resolve fails.
      }
    }
    _cubit.applyCustomerSelection(result);
  }

  Future<void> _openCreateCustomer() async {
    final result = await SalesCustomerQuickCreateSheet.show(
      context,
      checkDuplicate: SalesPartnerCustomerLookup.bindDuplicateCheck(),
      createCustomer: SalesPartnerCustomerLookup.bindCreate(),
    );
    if (result == null || !mounted) return;
    _cubit.applyCustomerSelection(result);
  }

  Future<void> _onSelectSuggestedProduct(SalesSellableProductVm product) async {
    if (product.isBlocked) {
      showSalesToast(
        context,
        title: 'Không thể chọn',
        message: product.blockReason ?? 'Sản phẩm không còn bán được.',
        type: VToastType.warning,
      );
      return;
    }
    if (_unitPickerOpen) return;
    _unitPickerOpen = true;

    try {
      late final SalesSellableProductVm resolvedProduct;
      try {
        resolvedProduct = await SalesCatalogProductLookup.bindUnits()(product);
      } on SalesExternalOperationException catch (error) {
        if (!mounted) return;
        showSalesToast(
          context,
          title: 'Không thể tải đơn vị bán',
          message: error.message,
          type: VToastType.danger,
        );
        return;
      }

      if (!mounted) return;
      final units = resolvedProduct.selectableUnits;
      if (units.isEmpty) {
        showSalesToast(
          context,
          title: 'Không có đơn vị bán',
          message: 'Chọn sản phẩm khác.',
          type: VToastType.warning,
        );
        return;
      }

      SalesProductUnitVm? unit;
      if (resolvedProduct.needsUnitPicker) {
        unit = await SalesProductUnitSheet.show(
          context,
          product: resolvedProduct,
        );
        if (unit == null || !mounted) return;
      } else {
        unit = units.first;
      }

      final selection = SalesProductSelection.fromProductUnit(
        product: resolvedProduct,
        unit: unit,
      );
      final err = _cubit.tryIncrementLine(selection);
      if (err != null && mounted) {
        _showStockExceededToast();
      }
    } finally {
      _unitPickerOpen = false;
    }
  }

  Future<void> _onChangeLineUnit(SalesComposeLineVm line) async {
    if (_cubit.state.busy != SalesComposeBusy.none) return;
    if (_unitPickerOpen) return;
    _unitPickerOpen = true;

    try {
      final stub = SalesSellableProductVm(
        productId: line.identity.productId,
        sku: '',
        displayName: line.identity.productName,
        imageRef: line.identity.imageRef,
        units: [
          SalesProductUnitVm(
            productUnitId: line.identity.productUnitId,
            unitCode: '',
            unitName: line.identity.unitLabel,
            unitPrice: line.identity.catalogUnitPrice,
            isDefault: true,
          ),
        ],
      );

      late final SalesSellableProductVm resolvedProduct;
      try {
        resolvedProduct = await SalesCatalogProductLookup.bindUnits()(stub);
      } on SalesExternalOperationException catch (error) {
        if (!mounted) return;
        showSalesToast(
          context,
          title: 'Không thể tải đơn vị bán',
          message: error.message,
          type: VToastType.danger,
        );
        return;
      }

      if (!mounted) return;
      if (resolvedProduct.selectableUnits.isEmpty) {
        showSalesToast(
          context,
          title: 'Không có đơn vị bán',
          message: 'Không thể đổi đơn vị cho sản phẩm này.',
          type: VToastType.warning,
        );
        return;
      }

      final unit = await SalesProductUnitSheet.show(
        context,
        product: resolvedProduct,
        initialUnitId: line.identity.productUnitId,
      );
      if (unit == null || !mounted) return;

      final selection = SalesProductSelection.fromProductUnit(
        product: resolvedProduct,
        unit: unit,
      );
      final err = _cubit.changeLineUnit(line.identity.lineId, selection);
      if (err != null && mounted) {
        _showStockExceededToast();
      }
    } finally {
      _unitPickerOpen = false;
    }
  }

  /// `closeAfterSave`: trả `true` khi được phép đóng màn (đã lưu, hoặc nháp
  /// không còn để lưu).
  Future<bool> _saveDraft({required bool closeAfterSave}) async {
    final result = await _cubit.saveDraft();
    if (!mounted) return false;
    switch (result) {
      case SalesDraftSaveResult.failed:
        return false;
      case SalesDraftSaveResult.draftGone:
        showSalesToast(
          context,
          title: 'Đơn nháp không còn',
          message: closeAfterSave
              ? 'Đơn nháp này đã bị xoá hoặc thay đổi ở nơi khác.'
              : 'Đơn nháp này đã bị xoá hoặc thay đổi ở nơi khác. Đã chuyển sang đơn mới.',
          type: VToastType.warning,
        );
      case SalesDraftSaveResult.saved:
        _showDraftSavedToast();
    }
    // Đang đóng màn: nơi gọi tự rời đi.
    if (closeAfterSave) return true;
    await _cubit.startNewDraft();
    if (!mounted) return false;
    await context.read<SalesDraftListCubit>().load();
    return result == SalesDraftSaveResult.saved;
  }

  void _leaveToHome() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(SalesNav.ordersList);
    }
  }

  Future<void> _requestLeave() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_cubit.state.shouldConfirmLeave) {
      _leaveToHome();
      return;
    }
    if (!await _confirmLeave() || !mounted) return;
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _leaveToHome();
    });
  }

  /// Hỏi khi còn thay đổi chưa lưu; `true` = được rời màn.
  Future<bool> _confirmLeave() async {
    if (_leaveSheetOpen) return false;
    _leaveSheetOpen = true;
    final action = await showSalesComposeLeaveSheet(context);
    _leaveSheetOpen = false;
    if (!mounted) return false;
    return switch (action) {
      null || SalesComposeLeaveAction.continueEditing => false,
      SalesComposeLeaveAction.saveAndClose => _saveDraft(closeAfterSave: true),
      SalesComposeLeaveAction.discardAndClose => true,
    };
  }

  /// `onExit` của route (thanh bên, Back trình duyệt). Chỉ hỏi khi người dùng
  /// đang ở màn soạn / nháp; màn thanh toán, kết quả nằm trên thì cho qua.
  Future<bool> _confirmRouteExit() async {
    if (!mounted || _allowPop || !_cubit.state.shouldConfirmLeave) return true;
    final top = GoRouter.of(context)
        .routerDelegate
        .currentConfiguration
        .last
        .matchedLocation;
    if (!top.startsWith('/sales/compose') && !top.startsWith('/sales/drafts')) {
      return true;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    return _confirmLeave();
  }

  Future<void> _checkout() async {
    final result = await _cubit.startCheckout();
    if (!mounted || result == null) return;
    switch (result) {
      case SalesCheckoutPrepareReady(:final args):
        await SalesCheckoutRoute($extra: args).push(context);
        if (!mounted) return;
        await _cubit.refreshPricingPreview();
      case SalesCheckoutPrepareBlocked(:final message):
        showSalesToast(
          context,
          title: 'Chưa thể thanh toán',
          message: message,
          type: VToastType.warning,
        );
      case SalesCheckoutPrepareFailed(:final message):
        showSalesToast(
          context,
          title: 'Chưa thể thanh toán',
          message: message,
          type: VToastType.warning,
        );
    }
  }

  Future<void> _openPriceAdjust(SalesComposeLineVm line) async {
    if (_cubit.state.busy != SalesComposeBusy.none) return;
    SalesManualPriceResult? applied;
    await SalesComposePriceAdjustSheet.show(
      context,
      line: line,
      canSavePrivatePrice: !_cubit.state.customer.isWalkIn,
      onSubmit: (sheetContext, draft) async {
        final outcome = await _cubit.adjustPrice(
          line: line,
          draft: draft,
          confirmBelowFloor: () async =>
              sheetContext.mounted &&
              await SalesComposePriceAdjustSheet.confirmBelowFloor(sheetContext),
          confirmOverwrite: () async =>
              sheetContext.mounted &&
              await SalesComposePriceAdjustSheet.confirmOverwrite(sheetContext),
        );
        applied = outcome;
        return outcome != null && outcome is! SalesManualPriceCancelled;
      },
    );
    final outcome = applied;
    if (!mounted || outcome == null) return;

    switch (outcome) {
      case SalesManualPriceApplied(:final savedPrivatePrice):
        showSalesToast(
          context,
          title: savedPrivatePrice
              ? 'Đã lưu và áp dụng giá riêng'
              : 'Đã áp dụng điều chỉnh giá',
          message: '',
          type: VToastType.success,
        );
      case SalesManualPriceFailed(:final message):
        showSalesToast(
          context,
          title: 'Không thể áp dụng giá',
          message: message,
          type: VToastType.danger,
        );
      case SalesManualPriceCancelled():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: MultiBlocListener(
        listeners: [
          BlocListener<SalesComposeCubit, SalesComposeState>(
            listenWhen: (previous, current) =>
                previous.saveMessage != current.saveMessage &&
                current.saveMessage != null,
            listener: (context, state) {
              showSalesToast(
                context,
                title: 'Chưa lưu được',
                message: state.saveMessage ??
                    'Thêm ít nhất một sản phẩm trước khi lưu nháp.',
                type: VToastType.warning,
              );
            },
          ),
        ],
        child: BlocBuilder<SalesComposeCubit, SalesComposeState>(
          builder: (context, state) {
            final useWeb = composeUsesWebLayout(MediaQuery.sizeOf(context));
            if (state is SalesComposeLoading) {
              return useWeb
                  ? SalesComposeLoadingWide(onBack: _leaveToHome)
                  : SalesComposeLoadingNarrow(onBack: _leaveToHome);
            }

            final canPop = _allowPop || !state.shouldConfirmLeave;
            return PopScope<Object?>(
              canPop: canPop,
              onPopInvokedWithResult: (didPop, _) {
                FocusManager.instance.primaryFocus?.unfocus();
                if (!didPop) _requestLeave();
              },
              child: BlocBuilder<SalesDraftListCubit, SalesDraftListState>(
                buildWhen: (previous, current) =>
                    previous.totalCount != current.totalCount ||
                    previous.counts != current.counts ||
                    previous.runtimeType != current.runtimeType ||
                    (previous is SalesDraftListLoading &&
                        current is SalesDraftListLoading &&
                        previous.isFirstLoad != current.isFirstLoad),
                builder: (context, draftListState) {
                  final draftCount = composeDraftCount(draftListState);
                  if (useWeb) {
                    return SalesComposeWide(
                      state: state,
                      draftCount: draftCount,
                      onBack: _requestLeave,
                      onOpenDrafts: _openDrafts,
                      onSelectCustomer: _openCustomerPicker,
                      onCreateCustomer: _openCreateCustomer,
                      onSelectProduct: _onSelectSuggestedProduct,
                      onQuantityChanged: _cubit.updateQuantity,
                      onDiscount: _openPriceAdjust,
                      onDeleteLine: (lineId) => _cubit.removeLine(lineId),
                      onChangeUnit: _onChangeLineUnit,
                      onStockExceeded: _showStockExceededToast,
                      onNoteChanged: _cubit.setOrderNote,
                      onSaveDraft: () => _saveDraft(closeAfterSave: false),
                      onCheckout: _checkout,
                    );
                  }
                  return SalesComposeNarrow(
                    state: state,
                    draftCount: draftCount,
                    onBack: _requestLeave,
                    onOpenDrafts: _openDrafts,
                    onSelectCustomer: _openCustomerPicker,
                    onCreateCustomer: _openCreateCustomer,
                    onSelectProduct: _onSelectSuggestedProduct,
                    onQuantityChanged: _cubit.updateQuantity,
                    onDiscount: _openPriceAdjust,
                    onDeleteLine: (lineId) => _cubit.removeLine(lineId),
                    onChangeUnit: _onChangeLineUnit,
                    onStockExceeded: _showStockExceededToast,
                    onNoteChanged: _cubit.setOrderNote,
                    onSaveDraft: () => _saveDraft(closeAfterSave: false),
                    onCheckout: _checkout,
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
