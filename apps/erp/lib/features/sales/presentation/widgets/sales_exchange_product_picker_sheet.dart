import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_view.dart';
import 'package:flutter/material.dart';

import '../models/shared/sales_sellable_product_vm.dart';
import '../support/sales_exchange_product_search.dart';

/// SG-12 — Sheet Chọn hàng đổi iPhone (T5-F7 Q8, ← `pickerSheet` `.t5pq-*`).
/// Cao cố định 480, tự vẽ đầu ("Chọn hàng đổi" + nút × tròn 30).
Future<SalesProductSelection?> showSalesExchangeProductPickerSheet(
  BuildContext context, {
  required Future<List<SalesProductSelection>> Function(String query) searchProducts,
  SalesExchangeProductSearch? searchController,
}) {
  return showVBottomSheet<SalesProductSelection>(
    context: context,
    semanticLabel: 'Chọn hàng đổi',
    child: _SalesExchangeProductPickerSheetBody(
      searchProducts: searchProducts,
      externalSearch: searchController,
    ),
  );
}

class _SalesExchangeProductPickerSheetBody extends StatefulWidget {
  const _SalesExchangeProductPickerSheetBody({
    required this.searchProducts,
    this.externalSearch,
  });

  final Future<List<SalesProductSelection>> Function(String query) searchProducts;
  final SalesExchangeProductSearch? externalSearch;

  @override
  State<_SalesExchangeProductPickerSheetBody> createState() =>
      _SalesExchangeProductPickerSheetBodyState();
}

class _SalesExchangeProductPickerSheetBodyState
    extends State<_SalesExchangeProductPickerSheetBody> {
  late final TextEditingController _searchCtrl;
  late final SalesExchangeProductSearch _search;
  late final bool _ownsSearch;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController();
    _ownsSearch = widget.externalSearch == null;
    _search =
        widget.externalSearch ?? SalesExchangeProductSearch(searchProducts: widget.searchProducts);
    _search.addListener(_onSearchChanged);
    if (_search.status == ExchangeProductSearchStatus.idle) {
      unawaited(_search.runNow(''));
    }
  }

  void _onSearchChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _search.removeListener(_onSearchChanged);
    if (_ownsSearch) _search.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final showCaption =
        _search.status == ExchangeProductSearchStatus.ready ||
        _search.status == ExchangeProductSearchStatus.loading;

    return SizedBox(
      height: 480, // t5.css:2144
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16), // t5.css:2144
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Chọn hàng đổi',
                    style: VTypography.headingH3.copyWith(
                      fontSize: 17, // t5.css:2147
                      height: 22 / 17,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: 'Đóng',
                  child: Material(
                    color: colors.background, // t5.css:2148
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(context).pop(),
                      child: SizedBox(
                        width: 30, // t5.css:2148
                        height: 30,
                        child: Center(
                          child: VIcon(
                            icon: VIcons.close,
                            size: 16,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10), // t5.css:2146
            Container(
              height: 40, // t5.css:2149
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: VColors.neutral100, // Q8
                borderRadius: BorderRadius.circular(10), // t5.css:2149
              ),
              child: Row(
                children: [
                  VIcon(icon: VIcons.search, size: 16, color: colors.textMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      key: const Key('input_exchange_product_search'),
                      controller: _searchCtrl,
                      onChanged: _search.search,
                      style: VTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w400, // t5.css: không ghi đậm
                        color: colors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hintText: 'Tìm tên, SKU hoặc barcode',
                        hintStyle: VTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w400, // t5.css: không ghi đậm
                          color: colors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (showCaption) ...[
              const SizedBox(height: 12), // t5.css:2151
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'Chạm sản phẩm để thêm vào phiếu',
                  style: VTypography.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
            ] else
              const SizedBox(height: 12),
            Expanded(child: _buildResults(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    final colors = context.vColors;
    switch (_search.status) {
      case ExchangeProductSearchStatus.idle:
      case ExchangeProductSearchStatus.loading:
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border.all(color: colors.borderDefault),
              borderRadius: BorderRadius.circular(VRadius.card),
            ),
            child: Column(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) Divider(height: 1, indent: 14, color: colors.borderDefault),
                  const _PickerSkeletonRow(),
                ],
              ],
            ),
          ),
        );
      case ExchangeProductSearchStatus.empty:
        return Center(
          key: const Key('wgt_exchange_picker_empty'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44, // t5.css:2165
                  height: 44,
                  decoration: BoxDecoration(
                    color: colors.background,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: VIcon(
                      icon: VIcons.search,
                      size: 22,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Không tìm thấy sản phẩm',
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Thử tìm kiếm với từ khóa khác.',
                  textAlign: TextAlign.center,
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w400, // t5.css: không ghi đậm
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      case ExchangeProductSearchStatus.error:
        return Center(
          key: const Key('wgt_exchange_picker_error'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44, // t5.css:2165
                  height: 44,
                  decoration: BoxDecoration(
                    color: colors.warningBg, // t5.css:2166
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: VIcon(
                      icon: VIcons.warning,
                      size: 22,
                      color: colors.warning,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Không thể tải sản phẩm',
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kiểm tra kết nối mạng rồi thử lại.',
                  textAlign: TextAlign.center,
                  style: VTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.w400, // t5.css: không ghi đậm
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                VButton(
                  label: 'Thử lại',
                  variant: VButtonVariant.secondary,
                  size: VButtonSize.small,
                  onPressed: () => unawaited(_search.runNow(_searchCtrl.text)),
                ),
              ],
            ),
          ),
        );
      case ExchangeProductSearchStatus.ready:
        final items = _search.items;
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: Container(
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border.all(color: colors.borderDefault),
              borderRadius: BorderRadius.circular(VRadius.card),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) Divider(height: 1, indent: 14, color: colors.borderDefault),
                  _PickerRow(
                    item: items[i],
                    onTap: () => Navigator.of(context).pop(items[i]),
                  ),
                ],
              ],
            ),
          ),
        );
    }
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.item,
    required this.onTap,
  });

  final SalesProductSelection item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final st = pickerStockLabel(item.stockQuantity);
    final stockText = st.text.isEmpty ? '' : (st.low ? st.text : 'Tồn ${st.text}');

    return InkWell(
      key: Key('btn_select_exchange_${item.productUnitId}'),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56), // t5.css:2157
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 12, 8), // t5.css:2157
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodySmall.copyWith(
                        height: 18 / 13, // t5.css:2159
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        text: stockText.isEmpty ? item.unitLabel : '${item.unitLabel} · ',
                        style: VTypography.caption.copyWith(
                          fontWeight: FontWeight.w400, // t5.css: không ghi đậm
                          color: colors.textSecondary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                        children: [
                          if (stockText.isNotEmpty)
                            TextSpan(
                              text: stockText,
                              style: st.low
                                  ? TextStyle(
                                      color: colors.warning,
                                      fontWeight: FontWeight.w600,
                                    )
                                  : null,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                MoneyFormatter.formatMinor(item.unitPrice.amountMinor),
                style: VTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 28, // t5.css:2163
                height: 28,
                decoration: BoxDecoration(
                  color: colors.surfaceBrand,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: VIcon(
                    icon: VIcons.add,
                    size: 15,
                    color: colors.textBrand,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerSkeletonRow extends StatelessWidget {
  const _PickerSkeletonRow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(14, 10, 12, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VSkeleton(width: 160, height: 14),
                SizedBox(height: 6),
                VSkeleton(width: 90, height: 12),
              ],
            ),
          ),
          VSkeleton(width: 64, height: 14),
        ],
      ),
    );
  }
}
