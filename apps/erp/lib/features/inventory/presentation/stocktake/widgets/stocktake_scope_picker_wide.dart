import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_create_state.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_create_view.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dropdown.dart';
import 'package:flutter/material.dart';
import '../../patterns/inventory_meta_text.dart';

/// Ô tìm + thả xuống hoặc dòng đã chọn phạm vi sản phẩm / lô trên web (Q11).
class StocktakeScopePickerWide extends StatefulWidget {
  const StocktakeScopePickerWide({
    super.key,
    required this.state,
    required this.searchController,
    required this.searchFocusNode,
    required this.onSelectProduct,
    required this.onSelectLot,
    required this.onChangeTarget,
  });

  final StocktakeCreateState state;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final ValueChanged<String> onSelectProduct;
  final ValueChanged<String> onSelectLot;
  final VoidCallback onChangeTarget;

  @override
  State<StocktakeScopePickerWide> createState() =>
      _StocktakeScopePickerWideState();
}

class _StocktakeScopePickerWideState extends State<StocktakeScopePickerWide> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    widget.searchFocusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant StocktakeScopePickerWide oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchFocusNode != widget.searchFocusNode) {
      oldWidget.searchFocusNode.removeListener(_onFocusChange);
      widget.searchFocusNode.addListener(_onFocusChange);
    }
  }

  void _onFocusChange() {
    if (!mounted) return;
    setState(() => _focused = widget.searchFocusNode.hasFocus);
  }

  @override
  void dispose() {
    widget.searchFocusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  List<_ScopeOption> _filteredOptions() {
    final opts = widget.state.options;
    if (opts == null) return const [];
    final q = VTextNormalizer.normalizeForSearch(
      widget.searchController.text.trim(),
    );
    if (q.isEmpty) return const [];

    final results = <_ScopeOption>[];
    if (widget.state.scopeKind == StocktakeScopeKind.product) {
      for (final p in opts.products) {
        final matchName = VTextNormalizer.normalizeForSearch(p.name).contains(q);
        final matchCode = VTextNormalizer.normalizeForSearch(p.code).contains(q);
        if (matchName || matchCode) {
          results.add(
            _ScopeOption(
              id: p.id,
              isLot: false,
              title: p.name,
              subtitle: joinMeta([p.code, '${p.lineCount} mặt hàng']),
            ),
          );
          if (results.length >= 8) break;
        }
      }
    } else if (widget.state.scopeKind == StocktakeScopeKind.lot) {
      for (final l in opts.lots) {
        final matchName =
            VTextNormalizer.normalizeForSearch(l.productName).contains(q);
        final matchCode = VTextNormalizer.normalizeForSearch(l.code).contains(q);
        final matchLot =
            VTextNormalizer.normalizeForSearch(l.lotCode).contains(q);
        if (matchName || matchCode || matchLot) {
          final hsd = formatStocktakeLotExpiry(l.expiryDate, l.expiryPrecision);
          final expiryText = l.isExpired && hsd != null
              ? 'Hết hạn $hsd'
              : l.isExpired
              ? 'Hết hạn'
              : hsd != null
              ? 'HSD $hsd'
              : null;
          final subParts = <String>[
            if (l.code.isNotEmpty) l.code,
            ?expiryText,
          ];
          results.add(
            _ScopeOption(
              id: l.id,
              isLot: true,
              title: '${l.productName} · Lô ${l.lotCode}',
              subtitle: subParts.join(' · '),
            ),
          );
          if (results.length >= 8) break;
        }
      }
    }
    return results;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final picked = webPickedTarget(widget.state);

    if (picked != null) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ), // t7.css:1315
        decoration: BoxDecoration(
          color: colors.background, // t7.css:1315
          border: Border.all(color: colors.borderDefault), // t7.css:1315
          borderRadius: BorderRadius.circular(10), // t7.css:1315
        ),
        child: Row(
          children: [
            VIcon(
              icon: picked.expiredIcon ? VIcons.warning : VIcons.inventory,
              size: 20, // t7.css:1316
              color: colors.textSecondary,
            ),
            const SizedBox(width: 12), // t7.css:1315
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    picked.title,
                    style: VTypography.bodySmall.copyWith(
                      fontSize: 13,
                      height: 20 / 13, // t7.css:1205
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    picked.detail,
                    style: VTypography.caption.copyWith(
                      fontSize: 12,
                      height: 18 / 12, // t7.css:1206
                      fontWeight: FontWeight.w400,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            InkWell(
              onTap: widget.onChangeTarget,
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Text(
                  'Đổi',
                  style: VTypography.bodySmall.copyWith(
                    fontSize: 13,
                    height: 18 / 13,
                    fontWeight: FontWeight.w600,
                    color: colors.textBrand,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final items = _filteredOptions();
    final isProduct = widget.state.scopeKind == StocktakeScopeKind.product;

    return InventoryDropdownField<_ScopeOption>(
      items: items,
      focusNode: widget.searchFocusNode,
      controller: widget.searchController,
      horizontalInset: 0, // t7.css:1318
      onSelect: (opt) {
        if (opt.isLot) {
          widget.onSelectLot(opt.id);
        } else {
          widget.onSelectProduct(opt.id);
        }
      },
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Text(
          'Không tìm thấy phạm vi',
          style: VTypography.bodySmall.copyWith(
            fontSize: 13,
            height: 18 / 13,
            fontWeight: FontWeight.w400,
            color: colors.textSecondary,
          ),
        ),
      ),
      itemBuilder: (context, opt, highlighted, onHover, onTap) {
        return InventoryDropdownRow(
          highlighted: highlighted,
          onHover: onHover,
          onTap: onTap,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                opt.title,
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13,
                  height: 18 / 13, // t7.css:1265
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(width: 10), // t7.css:1264
              Expanded(
                child: Text(
                  opt.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.caption.copyWith(
                    fontSize: 12,
                    height: 16 / 12, // t7.css:1265
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        );
      },
      child: Container(
        height: 44, // t7.css:536
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(
            color: _focused ? colors.primary : colors.borderInput,
          ),
          borderRadius: BorderRadius.circular(VRadius.input),
        ),
        child: Row(
          children: [
            VIcon(
              icon: VIcons.search,
              size: 20, // t7.css:537
              color: colors.textSecondary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                key: const Key('stocktake_scope_search'),
                controller: widget.searchController,
                focusNode: widget.searchFocusNode,
                onChanged: (_) => setState(() {}),
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 14,
                  height: 22 / 14, // t7.css:538
                  fontWeight: FontWeight.w400,
                  color: colors.textPrimary,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: isProduct
                      ? 'Tìm sản phẩm theo tên, mã'
                      : 'Tìm lô theo mã lô hoặc tên sản phẩm',
                  hintStyle: VTypography.bodyDefault.copyWith(
                    fontSize: 14,
                    height: 22 / 14,
                    color: colors.textMuted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScopeOption {
  const _ScopeOption({
    required this.id,
    required this.isLot,
    required this.title,
    required this.subtitle,
  });

  final String id;
  final bool isLot;
  final String title;
  final String subtitle;
}
