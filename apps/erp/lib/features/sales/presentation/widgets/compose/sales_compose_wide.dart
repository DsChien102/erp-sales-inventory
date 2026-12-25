import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:flutter/material.dart';

import '../../../logic/sales_compose_view.dart';
import '../../../logic/sales_draft_list_view.dart';
import '../../bloc/sales_order_draft/sales_compose_state.dart';
import '../../lookups/sales_catalog_product_lookup.dart';
import '../../models/sales_order_draft/sales_compose_line_vm.dart';
import '../../models/shared/sales_sellable_product_vm.dart';
import '../../support/sales_external_lookups.dart';
import '../sales_compose_order_note_tile.dart';
import '../sales_compose_product_search_bar.dart';
import '../sales_product_thumbnail.dart';
import 'package:erp/core/widgets/web_list/web_list.dart';
import 'sales_compose_parts.dart';
import 'sales_compose_web_qty_field.dart';

/// SG-02 web (≥ 1024) — đầu trang gọn + 2 cột (bảng giỏ hàng | cột thanh toán).
/// Theo `compose-web.js` + `t5.css:883-971`.
class SalesComposeWide extends StatelessWidget {
  const SalesComposeWide({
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
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final width = MediaQuery.sizeOf(context).width;
    final layout = salesComposeWebLayout(width);

    return Scaffold(
      key: const Key('wgt_sg02_compose_page'),
      backgroundColor: colors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WebListPageHead(
            dense: true,
            title: 'Tạo đơn hàng',
            onBack: onBack,
            backKey: const Key('btn_compose_back'),
            action: _DraftsGhostButton(
              draftCount: draftCount,
              onPressed: onOpenDrafts,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32, 0, 32, 24), // t5.css:656
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _CartPanel(
                      state: state,
                      layout: layout,
                      onSelectProduct: onSelectProduct,
                      onQuantityChanged: onQuantityChanged,
                      onDiscount: onDiscount,
                      onDeleteLine: onDeleteLine,
                      onChangeUnit: onChangeUnit,
                      onStockExceeded: onStockExceeded,
                      searchProducts: searchProducts,
                      resolveBarcode: resolveBarcode,
                    ),
                  ),
                  const SizedBox(width: 16), // t5.css:656
                  SizedBox(
                    key: const Key('compose_side_panel'),
                    width: layout.sideWidth,
                    child: _SidePanel(
                      state: state,
                      onSelectCustomer: onSelectCustomer,
                      onCreateCustomer: onCreateCustomer,
                      onNoteChanged: onNoteChanged,
                      onSaveDraft: onSaveDraft,
                      onCheckout: onCheckout,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Màn đang mở đơn nháp trên web (T5-F2 Q28).
class SalesComposeLoadingWide extends StatelessWidget {
  const SalesComposeLoadingWide({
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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WebListPageHead(
            dense: true,
            title: 'Tạo đơn hàng',
            onBack: onBack,
            backKey: const Key('btn_compose_back'),
            action: const _DraftsGhostButton(draftCount: null, onPressed: null),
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
    );
  }
}

class _DraftsGhostButton extends StatelessWidget {
  const _DraftsGhostButton({
    required this.draftCount,
    required this.onPressed,
  });

  final int? draftCount;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    if (draftCount == null) {
      return const VSkeleton(
        key: Key('btn_compose_open_drafts_loading'),
        width: 132, // Q4
        height: 40,
        borderRadius: VRadius.r8,
        semanticLabel: 'Đang tải số đơn nháp',
      );
    }
    return SizedBox(
      height: 40, // t5.css:596
      child: OutlinedButton.icon(
        key: const Key('btn_compose_open_drafts'),
        onPressed: onPressed,
        icon: VIcon(
          icon: VIcons.fileText,
          size: 18, // t5.css:597
          color: colors.textSecondary,
        ),
        label: Text(
          composeDraftsLabel(draftCount!),
          style: VTypography.bodyDefault.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: colors.surface,
          side: BorderSide(color: colors.borderStrong), // t5.css:596
          padding: const EdgeInsets.symmetric(horizontal: 12), // t5.css:596
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VRadius.button),
          ),
        ),
      ),
    );
  }
}

class _CartPanel extends StatelessWidget {
  const _CartPanel({
    required this.state,
    required this.layout,
    required this.onSelectProduct,
    required this.onQuantityChanged,
    required this.onDiscount,
    required this.onDeleteLine,
    required this.onChangeUnit,
    required this.onStockExceeded,
    this.searchProducts,
    this.resolveBarcode,
  });

  final SalesComposeState state;
  final SalesComposeWebLayout layout;
  final ValueChanged<SalesSellableProductVm> onSelectProduct;
  final String? Function(String lineId, int quantity) onQuantityChanged;
  final ValueChanged<SalesComposeLineVm> onDiscount;
  final ValueChanged<String> onDeleteLine;
  final ValueChanged<SalesComposeLineVm> onChangeUnit;
  final VoidCallback onStockExceeded;
  final SalesProductSearchFn? searchProducts;
  final SalesProductBarcodeResolveFn? resolveBarcode;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.borderDefault),
        borderRadius: BorderRadius.circular(VRadius.card), // t5.css:598
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(VRadius.card - 1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ), // t5.css:600
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colors.borderDefault)),
              ),
              child: SalesComposeProductSearchBar(
                style: SalesComposeSearchStyle.web,
                onSelectProduct: onSelectProduct,
                searchProducts:
                    searchProducts ?? SalesCatalogProductLookup.bindSearch(),
                resolveBarcode:
                    resolveBarcode ?? SalesCatalogProductLookup.bindBarcode(),
              ),
            ),
            if (state.lines.isEmpty)
              const Expanded(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(32), // t5.css:659
                    child: VEmptyState(
                      child: VEmptyHeader(
                        children: [
                          VEmptyMedia(icon: VIcons.info),
                          VEmptyTitle(composeEmptyTitle),
                          VEmptyDescription(composeEmptyDescription),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            else ...[
              _CartHeader(showAmount: layout.showAmount),
              Expanded(
                child: ListView.builder(
                  itemCount: state.lines.length,
                  itemBuilder: (context, index) {
                    final line = state.lines[index];
                    return _CartRow(
                      key: Key('row_compose_line_${line.identity.lineId}'),
                      line: line,
                      showAmount: layout.showAmount,
                      isLast: index == state.lines.length - 1,
                      onQuantityChanged: onQuantityChanged,
                      onDiscount: onDiscount,
                      onDeleteLine: onDeleteLine,
                      onChangeUnit: onChangeUnit,
                      onStockExceeded: onStockExceeded,
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CartHeader extends StatelessWidget {
  const _CartHeader({required this.showAmount});

  final bool showAmount;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final style = VTypography.caption.copyWith(
      height: 18 / 12, // t5.css:608
      fontWeight: FontWeight.w600,
      color: colors.textSecondary,
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 8), // t5.css:607
      decoration: BoxDecoration(
        color: VColors.neutral50, // t5.css:607
        border: Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          Expanded(child: Text('Sản phẩm', style: style)),
          const SizedBox(width: 16), // t5.css:606
          SizedBox(
            width: 150, // t5.css:606
            child: Text('Đơn giá', textAlign: TextAlign.right, style: style),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 120, // t5.css:606
            child: Text('Số lượng', textAlign: TextAlign.center, style: style),
          ),
          if (showAmount) ...[
            const SizedBox(width: 16),
            SizedBox(
              width: 120, // t5.css:606
              child: Text(
                'Thành tiền',
                textAlign: TextAlign.right,
                style: style,
              ),
            ),
          ],
          const SizedBox(width: 16),
          const SizedBox(width: 72), // t5.css:606
        ],
      ),
    );
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow({
    super.key,
    required this.line,
    required this.showAmount,
    required this.isLast,
    required this.onQuantityChanged,
    required this.onDiscount,
    required this.onDeleteLine,
    required this.onChangeUnit,
    required this.onStockExceeded,
  });

  final SalesComposeLineVm line;
  final bool showAmount;
  final bool isLast;
  final String? Function(String lineId, int quantity) onQuantityChanged;
  final ValueChanged<SalesComposeLineVm> onDiscount;
  final ValueChanged<String> onDeleteLine;
  final ValueChanged<SalesComposeLineVm> onChangeUnit;
  final VoidCallback onStockExceeded;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final warning = line.warningText;
    final warningTone = composeStockWarningTone(line.warningLevel.name);
    final warningColor = switch (warningTone) {
      VComponentTone.danger => colors.danger,
      _ => colors.warning,
    };

    final appliedMinor = line.pricing.appliedUnitPrice.amountMinor;
    final listMinor = line.resolvedListPrice.amountMinor;
    final showStrike = composeShowsStrikePrice(
      appliedMinor: appliedMinor,
      listMinor: listMinor,
    );

    void updateQty(int next) {
      final err = onQuantityChanged(line.identity.lineId, next);
      if (err != null) onStockExceeded();
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 10), // t5.css:606
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: colors.borderDefault)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Tooltip(
              message: 'Đổi đơn vị bán',
              child: Semantics(
                button: true,
                label: '${line.identity.productName} — đổi đơn vị',
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: InkWell(
                    onTap: () => onChangeUnit(line),
                    borderRadius: BorderRadius.circular(VRadius.r8),
                    child: Row(
                      children: [
                        SalesProductThumbnail(
                          size: 40,
                          imageRef: line.identity.imageRef,
                        ),
                        const SizedBox(width: 12), // t5.css:611
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                line.identity.productName,
                                maxLines: 2, // t5.css:668
                                overflow: TextOverflow.ellipsis,
                                style: VTypography.bodyDefault.copyWith(
                                  height: 22 / 14, // t5.css:613
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                              ),
                              if (warning != null && warning.trim().isNotEmpty)
                                Text(
                                  warning,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: VTypography.caption.copyWith(
                                    height: 18 / 12, // t5.css:614
                                    fontWeight: FontWeight.w600,
                                    color: warningColor,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 150, // t5.css:606
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 6, // t5.css:617
              children: [
                Text(
                  MoneyFormatter.formatMinor(appliedMinor),
                  style: VTypography.bodyDefaultMono.copyWith(
                    fontWeight: FontWeight.w600, // t5.css:618
                    color: colors.textPrimary,
                  ),
                ),
                if (showStrike)
                  Text(
                    MoneyFormatter.formatMinor(listMinor),
                    style: VTypography.bodySmallMono.copyWith(
                      fontSize: 12, // t5.css:619
                      color: colors.textMuted,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                Text(
                  '/${line.identity.unitLabel}',
                  style: VTypography.bodySmall.copyWith(
                    color: colors.textSecondary, // t5.css:620
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 120, // t5.css:606
            child: Center(
              child: SalesComposeWebQtyField(
                lineId: line.identity.lineId,
                quantity: line.input.quantity,
                onCommit: updateQty,
                onIncrement: () => updateQty(line.input.quantity + 1),
                onDecrement: () {
                  if (line.input.quantity <= 1) return;
                  updateQty(line.input.quantity - 1);
                },
              ),
            ),
          ),
          if (showAmount) ...[
            const SizedBox(width: 16),
            SizedBox(
              width: 120, // t5.css:606
              child: Text(
                MoneyFormatter.formatMinor(line.lineTotalMinor),
                textAlign: TextAlign.right,
                style: VTypography.bodyDefaultMono.copyWith(
                  fontWeight: FontWeight.w700, // t5.css:621
                  color: colors.textPrimary,
                ),
              ),
            ),
          ],
          const SizedBox(width: 16),
          SizedBox(
            width: 72, // t5.css:606
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _RowIconButton(
                  key: Key('btn_compose_line_discount_${line.identity.lineId}'),
                  icon: VIcons.tag,
                  semanticLabel: 'Chiết khấu ${line.identity.productName}',
                  hoverBg: colors.surfaceBrand, // t5.css:629
                  hoverFg: colors.textBrand,
                  onTap: () => onDiscount(line),
                ),
                const SizedBox(width: 2), // t5.css:626
                _RowIconButton(
                  key: Key('btn_compose_line_delete_${line.identity.lineId}'),
                  icon: VIcons.delete,
                  semanticLabel: 'Xóa ${line.identity.productName}',
                  hoverBg: colors.dangerBg, // t5.css:630
                  hoverFg: colors.danger,
                  onTap: () => onDeleteLine(line.identity.lineId),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RowIconButton extends StatefulWidget {
  const _RowIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.hoverBg,
    required this.hoverFg,
    required this.onTap,
  });

  final VIcons icon;
  final String semanticLabel;
  final Color hoverBg;
  final Color hoverFg;
  final VoidCallback onTap;

  @override
  State<_RowIconButton> createState() => _RowIconButtonState();
}

class _RowIconButtonState extends State<_RowIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Material(
          color: _hovered ? widget.hoverBg : Colors.transparent,
          borderRadius: BorderRadius.circular(VRadius.r8), // t5.css:627
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(VRadius.r8),
            child: SizedBox(
              width: 32, // t5.css:627
              height: 32,
              child: Center(
                child: VIcon(
                  icon: widget.icon,
                  size: 18, // t5.css:628
                  color: _hovered ? widget.hoverFg : colors.textMuted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({
    required this.state,
    required this.onSelectCustomer,
    required this.onCreateCustomer,
    required this.onNoteChanged,
    required this.onSaveDraft,
    required this.onCheckout,
  });

  final SalesComposeState state;
  final VoidCallback onSelectCustomer;
  final VoidCallback onCreateCustomer;
  final ValueChanged<String> onNoteChanged;
  final VoidCallback onSaveDraft;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final customer = state.customer;
    final isRefreshing =
        state.pricingStatus == SalesComposePricingStatus.refreshing;
    final isSaving = state.saveStatus == SalesComposeSaveStatus.saving;
    final isCheckingOut = state.busy == SalesComposeBusy.checkingOut;
    final canSaveDraft = state.canSaveDraft && !isRefreshing && !isSaving;
    final canCheckout = state.canCheckout && !isRefreshing && !isCheckingOut;
    final totals = state.totals;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            key: const Key('card_compose_customer'),
            padding: const EdgeInsets.all(16), // t5.css:599
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border.all(color: colors.borderDefault),
              borderRadius: BorderRadius.circular(VRadius.card),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    customer.isWalkIn
                        ? Container(
                            width: 36, // t5.css:635
                            height: 36,
                            decoration: const BoxDecoration(
                              color: VColors.neutral150, // t5.css:663
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: VIcon(
                                icon: VIcons.person,
                                size: 18, // t5.css:664
                                color: colors.textSecondary,
                              ),
                            ),
                          )
                        : WebListAvatar(
                            initials: draftInitials(customer.displayName),
                          ),
                    const SizedBox(width: 10), // t5.css:631
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customer.displayName,
                            style: VTypography.bodyDefault.copyWith(
                              height: 22 / 14, // t5.css:633
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                          ),
                          Text(
                            composeCustomerSubtitle(
                              isWalkIn: customer.isWalkIn,
                              phone: customer.phone,
                            ),
                            style: VTypography.bodySmall.copyWith(
                              height: 20 / 13, // t5.css:634
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Cỡ tự nhiên, sát mép phải (t5.css:435 .t5c-grow); chỉ thu
                    // nhỏ khi chữ phóng to vượt 160 (Flexible chia đôi với tên).
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 160),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _CustomerLinkButton(
                              key: const Key('btn_compose_select_customer'),
                              label: customer.isWalkIn ? 'Chọn KH' : 'Đổi KH',
                              onPressed: onSelectCustomer,
                            ),
                            Container(
                              width: 1, // t5.css:638
                              height: 20,
                              color: colors.borderStrong,
                            ),
                            _CustomerLinkButton(
                              key: const Key('btn_compose_create_customer'),
                              label: 'Tạo KH',
                              onPressed: onCreateCustomer,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (customer.isOrganizationWithoutTaxCode) ...[
                  const SizedBox(height: 12), // t5.css:661
                  const VBanner(
                    key: Key('banner_org_no_tax_code'),
                    status: VBannerStatus.warning,
                    title: 'Khách tổ chức chưa có mã số thuế',
                    description:
                        'Vẫn có thể bán hàng nhưng chưa thể phát hành hóa đơn điện tử.',
                  ),
                ],
                if (state.pricingMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    state.pricingMessage!,
                    style: VTypography.bodySmall.copyWith(
                      color: colors.warning,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12), // t5.css:660
          SalesComposeOrderNoteTile(
            note: state.orderNote,
            style: SalesComposeNoteStyle.panel,
            onChanged: onNoteChanged,
          ),
          const SizedBox(height: 12), // t5.css:660
          Container(
            key: const Key('card_compose_payment_summary'),
            padding: const EdgeInsets.all(16), // t5.css:599
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border.all(color: colors.borderDefault),
              borderRadius: BorderRadius.circular(VRadius.card),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Tóm tắt thanh toán',
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 16, // t5.css:666
                    height: 24 / 16,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8), // t5.css:666
                _WebKv(
                  label: 'Tổng tiền hàng (${state.lines.length} sản phẩm)',
                  value: MoneyFormatter.formatMinor(totals.merchandiseAmountMinor),
                ),
                _WebKv(
                  label: 'Giảm giá',
                  value: totals.discountMinor > 0
                      ? '-${MoneyFormatter.formatMinor(totals.discountMinor)}'
                      : MoneyFormatter.formatMinor(0),
                  valueColor: totals.discountMinor > 0 ? colors.danger : null,
                ),
                Container(
                  key: const Key('compose_due_total'),
                  margin: const EdgeInsets.only(top: 8), // t5.css:649
                  padding: const EdgeInsets.all(12), // t5.css:649
                  decoration: BoxDecoration(
                    color: colors.surfaceBrand,
                    borderRadius: BorderRadius.circular(VRadius.r8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Text(
                          'Khách phải trả',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VTypography.bodyDefault.copyWith(
                            fontWeight: FontWeight.w600, // t5.css:650
                            color: colors.textBrand,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8), // t5.css:649
                      if (isRefreshing)
                        const VSkeleton(
                          key: Key('skeleton_compose_summary_total'),
                          width: 120, // Q19
                          height: 28,
                          borderRadius: VRadius.r8,
                          semanticLabel: 'Đang tính lại tổng tiền',
                        )
                      else
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              MoneyFormatter.formatMinor(state.subtotalMinor),
                              style: VTypography.bodyDefaultMono.copyWith(
                                fontSize: 24, // t5.css:651
                                height: 32 / 24,
                                fontWeight: FontWeight.w700,
                                color: colors.textBrand,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16), // t5.css:653
                SizedBox(
                  height: 52, // t5.css:655
                  child: VButton(
                    key: const Key('btn_compose_checkout'),
                    label: 'Thanh toán',
                    variant: VButtonVariant.primary,
                    tone: VComponentTone.success,
                    isLoading: isCheckingOut || (isRefreshing && !isSaving),
                    fullWidth: true,
                    onPressed: canCheckout ? onCheckout : null,
                  ),
                ),
                const SizedBox(height: 8), // t5.css:652
                SizedBox(
                  height: 44, // t5.css:654
                  child: VButton(
                    key: const Key('btn_compose_save_draft'),
                    label: 'Lưu nháp',
                    variant: VButtonVariant.secondary,
                    tone: VComponentTone.success,
                    fullWidth: true,
                    onPressed: canSaveDraft ? onSaveDraft : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerLinkButton extends StatelessWidget {
  const _CustomerLinkButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 32), // t5.css:636
        maximumSize: const Size(double.infinity, 32),
        padding: const EdgeInsets.symmetric(horizontal: 8), // t5.css:636
        foregroundColor: colors.textBrand,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VRadius.r8),
        ),
        textStyle: VTypography.bodyDefault.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Text(label),
    );
  }
}

class _WebKv extends StatelessWidget {
  const _WebKv({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4), // t5.css:645
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: VTypography.bodyDefault.copyWith(
                height: 22 / 14, // t5.css:645
                color: colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12), // t5.css:645
          Text(
            value,
            style: VTypography.bodyDefaultMono.copyWith(
              height: 22 / 14, // t5.css:647
              fontWeight: FontWeight.w600,
              color: valueColor ?? colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
