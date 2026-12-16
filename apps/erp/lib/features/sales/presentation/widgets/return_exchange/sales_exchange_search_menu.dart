import 'dart:async';

import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/formatting/money_formatter.dart';
import 'package:erp/features/sales/logic/sales_return_exchange_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/shared/sales_sellable_product_vm.dart';
import '../../support/sales_exchange_product_search.dart';

/// SG-12 web — Ô tìm hàng đổi + menu kết quả thả xuống (T5-F7 Q8, ← `.t5x-search` / `.t5x-menu`).
class SalesExchangeSearchMenu extends StatefulWidget {
  const SalesExchangeSearchMenu({
    super.key,
    required this.enabled,
    required this.searchProducts,
    required this.onSelected,
    this.searchController,
    this.initiallyOpen = false,
  });

  final bool enabled;
  final Future<List<SalesProductSelection>> Function(String query) searchProducts;
  final ValueChanged<SalesProductSelection> onSelected;
  final SalesExchangeProductSearch? searchController;

  /// Dùng cho golden chụp trạng thái menu đang mở.
  final bool initiallyOpen;

  @override
  State<SalesExchangeSearchMenu> createState() => _SalesExchangeSearchMenuState();
}

class _SalesExchangeSearchMenuState extends State<SalesExchangeSearchMenu> {
  final LayerLink _layerLink = LayerLink();
  final OverlayPortalController _overlayController = OverlayPortalController();
  late final TextEditingController _textCtrl;
  late final FocusNode _focusNode;
  late final SalesExchangeProductSearch _search;
  late final bool _ownsSearch;
  double _anchorWidth = 0;

  @override
  void initState() {
    super.initState();
    _textCtrl = TextEditingController();
    _focusNode = FocusNode()..addListener(_handleFocus);
    _ownsSearch = widget.searchController == null;
    _search =
        widget.searchController ??
        SalesExchangeProductSearch(searchProducts: widget.searchProducts);
    _search.addListener(_onSearchUpdated);
    if (widget.initiallyOpen && widget.enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _openMenu();
      });
    }
  }

  @override
  void didUpdateWidget(covariant SalesExchangeSearchMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _overlayController.isShowing) {
      _closeMenu();
      _focusNode.unfocus();
    }
  }

  @override
  void dispose() {
    _search.removeListener(_onSearchUpdated);
    if (_ownsSearch) _search.dispose();
    _focusNode
      ..removeListener(_handleFocus)
      ..dispose();
    _textCtrl.dispose();
    super.dispose();
  }

  void _onSearchUpdated() {
    if (mounted) setState(() {});
  }

  void _handleFocus() {
    if (!widget.enabled) return;
    if (_focusNode.hasFocus) {
      _openMenu();
    }
  }

  void _openMenu() {
    final box = context.findRenderObject() as RenderBox?;
    if (box != null) {
      _anchorWidth = box.size.width;
    }
    if (!_overlayController.isShowing) {
      _overlayController.show();
    }
    if (_search.status == ExchangeProductSearchStatus.idle) {
      unawaited(_search.runNow(_textCtrl.text));
    }
    if (mounted) setState(() {});
  }

  void _closeMenu() {
    if (_overlayController.isShowing) {
      _overlayController.hide();
    }
    if (mounted) setState(() {});
  }

  void _selectItem(SalesProductSelection item) {
    widget.onSelected(item);
    _textCtrl.clear();
    _closeMenu();
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return TapRegion(
      groupId: this,
      onTapOutside: (_) {
        if (_overlayController.isShowing) {
          _closeMenu();
          _focusNode.unfocus();
        }
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () {
            _closeMenu();
            _focusNode.unfocus();
          },
        },
        child: CompositedTransformTarget(
          link: _layerLink,
          child: OverlayPortal(
            controller: _overlayController,
            overlayChildBuilder: (overlayContext) {
              return CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: const Offset(0, 48), // t5.css:1475
                child: Align(
                  alignment: Alignment.topLeft,
                  child: TapRegion(
                    groupId: this,
                    child: SizedBox(
                      width: _anchorWidth > 0 ? _anchorWidth : 400,
                      child: _WebExchangeMenuPanel(
                        search: _search,
                        onSelect: _selectItem,
                        onRetry: () => unawaited(_search.runNow(_textCtrl.text)),
                      ),
                    ),
                  ),
                ),
              );
            },
            child: Opacity(
              opacity: widget.enabled ? 1 : 0.5, // t5.css:1474
              child: IgnorePointer(
                ignoring: !widget.enabled,
                child: VSearchBar(
                  key: const Key('input_exchange_product_search'),
                  controller: _textCtrl,
                  focusNode: _focusNode,
                  enabled: widget.enabled,
                  hintText: 'Tìm hàng đổi: tên, SKU hoặc barcode',
                  onChanged: (value) {
                    if (!_overlayController.isShowing) _openMenu();
                    _search.search(value);
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WebExchangeMenuPanel extends StatelessWidget {
  const _WebExchangeMenuPanel({
    required this.search,
    required this.onSelect,
    required this.onRetry,
  });

  final SalesExchangeProductSearch search;
  final ValueChanged<SalesProductSelection> onSelect;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 350), // Q8 / t5.css:1475
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(VRadius.card),
          border: Border.all(color: colors.borderStrong),
          boxShadow: [
            BoxShadow(
              color: VColors.neutral900.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(6), // t5.css:1475
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 6), // t5.css:1476
                child: Text(
                  'Chạm sản phẩm để thêm vào phiếu.',
                  style: VTypography.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              _buildBody(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final colors = context.vColors;
    switch (search.status) {
      case ExchangeProductSearchStatus.idle:
      case ExchangeProductSearchStatus.loading:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Row(
                  children: [
                    VSkeleton(width: 40, height: 40),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          VSkeleton(width: 200, height: 14),
                          SizedBox(height: 6),
                          VSkeleton(width: 120, height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      case ExchangeProductSearchStatus.empty:
        return const Padding(
          key: Key('wgt_exchange_picker_empty'),
          padding: EdgeInsets.all(20), // t5.css:1487
          child: VEmptyState(
            child: VEmptyHeader(
              children: [
                VEmptyMedia(iconData: Icons.search_off_outlined),
                VEmptyTitle('Không tìm thấy sản phẩm'),
                VEmptyDescription('Thử tìm kiếm với từ khóa khác'),
              ],
            ),
          ),
        );
      case ExchangeProductSearchStatus.error:
        return Padding(
          key: const Key('wgt_exchange_picker_error'),
          padding: const EdgeInsets.all(20), // t5.css:1487
          child: VEmptyState(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const VEmptyHeader(
                  children: [
                    VEmptyMedia(iconData: Icons.error_outline),
                    VEmptyTitle('Không thể tải sản phẩm'),
                    VEmptyDescription(
                      'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                VEmptyContent(
                  child: VButton(
                    label: 'Thử lại',
                    variant: VButtonVariant.secondary,
                    size: VButtonSize.small,
                    onPressed: onRetry,
                  ),
                ),
              ],
            ),
          ),
        );
      case ExchangeProductSearchStatus.ready:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in search.items)
              _WebMenuProductRow(
                item: item,
                onTap: () => onSelect(item),
                colors: colors,
              ),
          ],
        );
    }
  }
}

class _WebMenuProductRow extends StatelessWidget {
  const _WebMenuProductRow({
    required this.item,
    required this.onTap,
    required this.colors,
  });

  final SalesProductSelection item;
  final VoidCallback onTap;
  final VColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final st = pickerStockLabel(item.stockQuantity);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(VRadius.input),
      child: InkWell(
        key: Key('btn_select_exchange_${item.productUnitId}'),
        borderRadius: BorderRadius.circular(VRadius.input),
        hoverColor: colors.surfaceBrand, // t5.css:1478
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8), // t5.css:1477
          child: Row(
            children: [
              Container(
                width: 40, // t5.css:1485
                height: 40,
                decoration: BoxDecoration(
                  color: VColors.neutral150,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: VIcon(
                    icon: VIcons.image,
                    size: 20,
                    color: colors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 12), // t5.css:1477
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.productName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodyDefault.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.unitLabel,
                      style: VTypography.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                MoneyFormatter.formatMinor(item.unitPrice.amountMinor),
                style: VTypography.bodyDefaultMono.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 56, // t5.css:1477
                child: Text(
                  st.text,
                  textAlign: TextAlign.right,
                  style: VTypography.bodySmall.copyWith(
                    color: st.low ? colors.warning : colors.textSecondary,
                    fontWeight: st.low ? FontWeight.w600 : FontWeight.w400,
                    fontFeatures: const [FontFeature.tabularFigures()],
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
