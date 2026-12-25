import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:flutter/material.dart';

import '../../../logic/sales_compose_view.dart';
import '../../bloc/sales_order_draft/sales_compose_state.dart';
import '../../lookups/sales_catalog_product_lookup.dart';
import '../../models/sales_order_draft/sales_compose_customer_vm.dart';
import '../../models/sales_order_draft/sales_compose_line_vm.dart';
import '../../models/sales_order_draft/sales_compose_totals.dart';
import '../../models/shared/sales_sellable_product_vm.dart';
import '../../support/sales_external_lookups.dart';
import '../sales_amount_highlight_row.dart';
import '../sales_compose_order_note_tile.dart';
import '../sales_compose_product_search_bar.dart';
import '../sales_order_line_row.dart';
import '../sales_product_thumbnail.dart';
import 'sales_compose_parts.dart';

/// SG-02 iPhone / hẹp (< 1024) — theo `compose.js` + `t5.css:1592-1650`, `:2321-2323`.
class SalesComposeNarrow extends StatefulWidget {
  const SalesComposeNarrow({
    super.key,
    required this.state,
    required this.draftCount,
    required this.onBack,
    required this.onOpenDrafts,
    required this.onSelectCustomer,
    required this.onCreateCustomer,
    required this.onSelectProduct,
    required this.onQuantityChanged,
    required this.onDiscount,
    required this.onDeleteLine,
    required this.onChangeUnit,
    required this.onStockExceeded,
    required this.onNoteChanged,
    required this.onSaveDraft,
    required this.onCheckout,
    this.searchProducts,
    this.resolveBarcode,
  });

  final SalesComposeState state;
  final int? draftCount;
  final VoidCallback onBack;
  final VoidCallback onOpenDrafts;
  final VoidCallback onSelectCustomer;
  final VoidCallback onCreateCustomer;
  final ValueChanged<SalesSellableProductVm> onSelectProduct;
  final String? Function(String lineId, int quantity) onQuantityChanged;
  final ValueChanged<SalesComposeLineVm> onDiscount;
  final ValueChanged<String> onDeleteLine;
  final ValueChanged<SalesComposeLineVm> onChangeUnit;
  final VoidCallback onStockExceeded;
  final ValueChanged<String> onNoteChanged;
  final VoidCallback onSaveDraft;
  final VoidCallback onCheckout;
  final SalesProductSearchFn? searchProducts;
  final SalesProductBarcodeResolveFn? resolveBarcode;

  @override
  State<SalesComposeNarrow> createState() => _SalesComposeNarrowState();
}

class _SalesComposeNarrowState extends State<SalesComposeNarrow> {
  bool _searchMenuOpen = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final state = widget.state;
    final isRefreshing =
        state.pricingStatus == SalesComposePricingStatus.refreshing;
    final isSaving = state.saveStatus == SalesComposeSaveStatus.saving;
    final isCheckingOut = state.busy == SalesComposeBusy.checkingOut;

    return Scaffold(
      key: const Key('wgt_sg02_compose_page'),
      backgroundColor: colors.background,
      bottomNavigationBar: _ComposeFoot(
        subtotalMinor: state.subtotalMinor,
        canSaveDraft: state.canSaveDraft && !isRefreshing && !isSaving,
        canCheckout: state.canCheckout && !isRefreshing && !isCheckingOut,
        showSkeleton: isRefreshing,
        isCheckoutLoading: isCheckingOut || (isRefreshing && !isSaving),
        onSaveDraft: widget.onSaveDraft,
        onCheckout: widget.onCheckout,
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _NarrowNav(
              onBack: widget.onBack,
              draftCount: widget.draftCount,
              onOpenDrafts: widget.onOpenDrafts,
            ),
            Container(
              color: colors.surface,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), // t5.css:510
              child: Semantics(
                header: true,
                child: Text(
                  'Tạo đơn hàng',
                  style: TextStyle(
                    fontSize: 28, // t5.css:511
                    height: 36 / 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  bottom: BorderSide(color: colors.borderDefault), // t5.css:512
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ComposeCustomerRow(
                    customer: state.customer,
                    onSelectCustomer: widget.onSelectCustomer,
                    onCreateCustomer: widget.onCreateCustomer,
                  ),
                  if (state.customer.isOrganizationWithoutTaxCode)
                    const _ComposeTaxLine(),
                  if (state.pricingMessage != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4), // t5.css:521
                      child: Text(
                        state.pricingMessage!,
                        style: VTypography.bodySmall.copyWith(
                          height: 20 / 13,
                          color: colors.warning,
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), // t5.css:522
                    child: SalesComposeProductSearchBar(
                      style: SalesComposeSearchStyle.narrow,
                      onSelectProduct: widget.onSelectProduct,
                      onMenuOpenChanged: (open) {
                        if (_searchMenuOpen == open || !mounted) return;
                        setState(() => _searchMenuOpen = open);
                      },
                      searchProducts: widget.searchProducts ??
                          SalesCatalogProductLookup.bindSearch(),
                      resolveBarcode: widget.resolveBarcode ??
                          SalesCatalogProductLookup.bindBarcode(),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedOpacity(
                opacity: _searchMenuOpen ? 0.3 : 1, // t5.css:2323
                duration: const Duration(milliseconds: 150),
                child: state.lines.isEmpty
                    ? const _ComposeEmpty()
                    : _ComposeLinesAndSummary(
                        lines: state.lines,
                        totals: state.totals,
                        onQuantityChanged: widget.onQuantityChanged,
                        onDiscount: widget.onDiscount,
                        onDeleteLine: widget.onDeleteLine,
                        onChangeUnit: widget.onChangeUnit,
                        onStockExceeded: widget.onStockExceeded,
                      ),
              ),
            ),
            SalesComposeOrderNoteTile(
              note: state.orderNote,
              style: SalesComposeNoteStyle.row,
              onChanged: widget.onNoteChanged,
            ),
          ],
        ),
      ),
    );
  }
}

/// Màn đang mở đơn nháp iPhone (T5-F2 Q28) — giữ hàng ‹ + tiêu đề lớn.
class SalesComposeLoadingNarrow extends StatelessWidget {
  const SalesComposeLoadingNarrow({
    super.key,
    required this.onBack,
  });

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Scaffold(
      key: const Key('wgt_sg02_compose_loading'),
      backgroundColor: colors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _NarrowNav(
              onBack: onBack,
              draftCount: null,
              onOpenDrafts: null,
              showDraftSlot: false,
            ),
            Container(
              color: colors.surface,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), // t5.css:510
              child: Semantics(
                header: true,
                child: Text(
                  'Tạo đơn hàng',
                  style: TextStyle(
                    fontSize: 28, // t5.css:511
                    height: 36 / 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ),
            const Expanded(
              child: Center(
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(strokeWidth: 4),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NarrowNav extends StatelessWidget {
  const _NarrowNav({
    required this.onBack,
    required this.draftCount,
    required this.onOpenDrafts,
    this.showDraftSlot = true,
  });

  final VoidCallback onBack;
  final int? draftCount;
  final VoidCallback? onOpenDrafts;
  final bool showDraftSlot;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      height: 44, // t5.css:507
      color: colors.surface,
      padding: const EdgeInsets.fromLTRB(4, 0, 8, 0), // t5.css:507
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'Quay lại',
            child: InkResponse(
              key: const Key('btn_compose_back'),
              onTap: onBack,
              radius: 24,
              child: SizedBox(
                width: 48, // t5.css:731
                height: 44,
                child: Center(
                  child: VIcon(
                    icon: VIcons.chevronLeft,
                    size: 24,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          const Spacer(),
          if (showDraftSlot)
            draftCount == null
                ? const Padding(
                    padding: EdgeInsets.only(right: 8), // t5.css:509
                    child: VSkeleton(
                      key: Key('btn_compose_open_drafts_loading'),
                      width: 100, // Q4
                      height: 32,
                      borderRadius: VRadius.r8,
                      semanticLabel: 'Đang tải số đơn nháp',
                    ),
                  )
                : TextButton(
                    key: const Key('btn_compose_open_drafts'),
                    onPressed: onOpenDrafts,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 44), // t5.css:508
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      foregroundColor: colors.textBrand,
                      textStyle: VTypography.bodyDefault.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    child: Text(composeDraftsLabel(draftCount!)),
                  ),
        ],
      ),
    );
  }
}

class _ComposeCustomerRow extends StatelessWidget {
  const _ComposeCustomerRow({
    required this.customer,
    required this.onSelectCustomer,
    required this.onCreateCustomer,
  });

  final SalesComposeCustomerVm customer;
  final VoidCallback onSelectCustomer;
  final VoidCallback onCreateCustomer;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final subtitle = composeCustomerSubtitle(
      isWalkIn: customer.isWalkIn,
      phone: customer.phone,
    );
    return Container(
      key: const Key('card_compose_customer'),
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10), // t5.css:513
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          Container(
            width: 40, // t5.css:514
            height: 40,
            decoration: BoxDecoration(
              color: colors.background,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: VIcon(
                icon: VIcons.person,
                size: 20, // t5.css:514
                color: colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12), // t5.css:513
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 15, // t5.css:516
                    height: 22 / 15,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.caption.copyWith(
                    height: 16 / 12, // t5.css:517
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            key: const Key('btn_compose_select_customer'),
            onPressed: onSelectCustomer,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 44), // t5.css:518
              padding: const EdgeInsets.symmetric(horizontal: 8),
              foregroundColor: colors.textBrand,
              textStyle: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            child: Text(customer.isWalkIn ? 'Chọn KH' : 'Đổi KH'),
          ),
          Container(
            width: 1, // t5.css:519
            height: 18,
            color: colors.borderDefault,
          ),
          TextButton(
            key: const Key('btn_compose_create_customer'),
            onPressed: onCreateCustomer,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 44), // t5.css:518
              padding: const EdgeInsets.symmetric(horizontal: 8),
              foregroundColor: colors.textBrand,
              textStyle: VTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Tạo KH'),
          ),
        ],
      ),
    );
  }
}

class _ComposeTaxLine extends StatelessWidget {
  const _ComposeTaxLine();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Semantics(
      liveRegion: true,
      child: Padding(
        key: const Key('banner_org_no_tax_code'),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 6), // t5.css:554
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2), // t5.css:555
              child: VIcon(
                icon: VIcons.warning,
                size: 14, // t5.css:555
                color: colors.warning,
              ),
            ),
            const SizedBox(width: 6), // t5.css:554
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: VTypography.caption.copyWith(
                    height: 17 / 12, // t5.css:556
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                  children: [
                    TextSpan(
                      text: 'Chưa có mã số thuế',
                      style: TextStyle(
                        fontWeight: FontWeight.w600, // t5.css:557
                        color: colors.warning,
                      ),
                    ),
                    const TextSpan(
                      text: ' · Vẫn bán được, chưa thể phát hành hóa đơn điện tử.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComposeEmpty extends StatelessWidget {
  const _ComposeEmpty();

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24), // t5.css:529
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56, // t5.css:531
              height: 56,
              decoration: BoxDecoration(
                color: colors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: colors.borderDefault),
              ),
              child: Center(
                child: VIcon(
                  icon: VIcons.inventory,
                  size: 26, // t5.css:531
                  color: colors.textMuted,
                ),
              ),
            ),
            const SizedBox(height: 12), // margin-bottom 8 + gap 4 (t5.css:530-531)
            Text(
              composeEmptyTitle,
              textAlign: TextAlign.center,
              style: VTypography.bodyDefault.copyWith(
                height: 22 / 14, // t5.css:532
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 4), // t5.css:530
            Text(
              composeEmptyDescription,
              textAlign: TextAlign.center,
              style: VTypography.bodySmall.copyWith(
                height: 20 / 13, // t5.css:533
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComposeLinesAndSummary extends StatelessWidget {
  const _ComposeLinesAndSummary({
    required this.lines,
    required this.totals,
    required this.onQuantityChanged,
    required this.onDiscount,
    required this.onDeleteLine,
    required this.onChangeUnit,
    required this.onStockExceeded,
  });

  final List<SalesComposeLineVm> lines;
  final SalesComposeTotals totals;
  final String? Function(String lineId, int quantity) onQuantityChanged;
  final ValueChanged<SalesComposeLineVm> onDiscount;
  final ValueChanged<String> onDeleteLine;
  final ValueChanged<SalesComposeLineVm> onChangeUnit;
  final VoidCallback onStockExceeded;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 12), // t5.css:527
      children: [
        Container(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.symmetric(
              horizontal: BorderSide(color: colors.borderDefault), // t5.css:534
            ),
          ),
          child: Column(
            children: [
              for (var i = 0; i < lines.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 64, // t5.css:535
                    color: colors.borderDefault,
                  ),
                SalesOrderLineRow(
                  key: Key('row_compose_line_${lines[i].identity.lineId}'),
                  image: SalesProductThumbnail(
                    imageRef: lines[i].identity.imageRef,
                  ),
                  productName: lines[i].identity.productName,
                  unitPriceLabel: lines[i].unitPriceLabel,
                  quantity: lines[i].input.quantity,
                  showSpecialPriceBadge: lines[i].hasSpecialPricing,
                  warningText: lines[i].warningText,
                  tone: composeStockWarningTone(lines[i].warningLevel.name),
                  minQuantity: 1,
                  maxQuantity: lines[i].maxQuantity,
                  onQuantityChanged: (qty) {
                    final err = onQuantityChanged(lines[i].identity.lineId, qty);
                    if (err != null) onStockExceeded();
                  },
                  onDiscount: () => onDiscount(lines[i]),
                  onDelete: () => onDeleteLine(lines[i].identity.lineId),
                  onTap: () => onChangeUnit(lines[i]),
                  onQuantityTap: () async {
                    final raw = await showVNumericKeypadSheet(
                      context: context,
                      mode: VNumericKeypadMode.quantity,
                      title: 'Nhập số lượng',
                      unitLabel: 'Đơn vị: ${lines[i].identity.unitLabel}',
                      initialRaw: '${lines[i].input.quantity}',
                      allowDecimal: false,
                    );
                    if (raw == null) return;
                    final qty = int.tryParse(raw.split('.').first);
                    if (qty == null) return;
                    final err = onQuantityChanged(lines[i].identity.lineId, qty);
                    if (err != null && context.mounted) onStockExceeded();
                  },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12), // t5.css:537
        _ComposeSummaryBlock(
          lineCount: lines.length,
          totals: totals,
        ),
      ],
    );
  }
}

class _ComposeSummaryBlock extends StatelessWidget {
  const _ComposeSummaryBlock({
    required this.lineCount,
    required this.totals,
  });

  final int lineCount;
  final SalesComposeTotals totals;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Container(
      key: const Key('card_compose_payment_summary'),
      padding: const EdgeInsets.all(16), // t5.css:736
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.symmetric(
          horizontal: BorderSide(color: colors.borderDefault), // t5.css:537
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Tóm tắt thanh toán',
            style: VTypography.bodyDefault.copyWith(
              height: 20 / 14, // t5.css:792
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 16), // compose.js:205
          ComposeSummaryKvRow(
            label: 'Tổng tiền hàng ($lineCount sản phẩm)',
            value: MoneyFormatter.formatMinor(totals.merchandiseAmountMinor),
          ),
          const SizedBox(height: 4), // compose.js:206
          ComposeSummaryKvRow(
            label: 'Giảm giá',
            value: totals.discountMinor > 0
                ? '-${MoneyFormatter.formatMinor(totals.discountMinor)}'
                : MoneyFormatter.formatMinor(0),
            valueColor: totals.discountMinor > 0 ? colors.danger : null,
          ),
          const SizedBox(height: 16), // compose.js:207
          SalesAmountHighlightRow(
            label: 'Thành tiền',
            amountMinor: totals.netAmountMinor,
            tone: VComponentTone.primary,
            amountVariant: VTextVariant.bodyDefaultMono, // t5.css:791
          ),
        ],
      ),
    );
  }
}

class _ComposeFoot extends StatelessWidget {
  const _ComposeFoot({
    required this.subtotalMinor,
    required this.canSaveDraft,
    required this.canCheckout,
    required this.showSkeleton,
    required this.isCheckoutLoading,
    required this.onSaveDraft,
    required this.onCheckout,
  });

  final int subtotalMinor;
  final bool canSaveDraft;
  final bool canCheckout;
  final bool showSkeleton;
  final bool isCheckoutLoading;
  final VoidCallback onSaveDraft;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Material(
      color: colors.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.borderDefault)), // t5.css:547
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ), // t5.css:547
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 28, // t5.css:549
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Khách phải trả',
                        style: VTypography.bodySmall.copyWith(
                          height: 20 / 13, // t5.css:550
                          color: colors.textSecondary,
                        ),
                      ),
                      if (showSkeleton)
                        const VSkeleton(
                          key: Key('skeleton_compose_summary_total'),
                          width: 96, // t5.css:301
                          height: 22,
                          borderRadius: 6,
                          semanticLabel: 'Đang tính lại tổng tiền',
                        )
                      else
                        Text(
                          MoneyFormatter.formatMinor(subtotalMinor),
                          style: TextStyle(
                            fontSize: 22, // t5.css:551
                            height: 28 / 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: colors.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10), // t5.css:549
                Row(
                  children: [
                    Expanded(
                      flex: 10, // t5.css:552 (1 : 1.6)
                      child: SizedBox(
                        height: 48, // t5.css:553
                        child: VButton(
                          key: const Key('btn_compose_save_draft'),
                          label: 'Lưu nháp',
                          variant: VButtonVariant.secondary,
                          tone: VComponentTone.success,
                          fullWidth: true,
                          onPressed: canSaveDraft ? onSaveDraft : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8), // t5.css:552
                    Expanded(
                      flex: 16, // t5.css:552 (1 : 1.6)
                      child: SizedBox(
                        height: 48, // t5.css:553
                        child: VButton(
                          key: const Key('btn_compose_checkout'),
                          label: 'Thanh toán',
                          variant: VButtonVariant.primary,
                          tone: VComponentTone.success,
                          isLoading: isCheckoutLoading,
                          fullWidth: true,
                          onPressed: canCheckout ? onCheckout : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
