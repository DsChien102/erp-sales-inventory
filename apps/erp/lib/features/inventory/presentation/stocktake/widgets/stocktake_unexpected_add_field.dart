import 'package:c45_design_system/design_system.dart';
import 'package:erp/core/errors/app_exception.dart';
import 'package:erp/features/inventory/data/core/inventory_error_codes.dart';
import 'package:erp/features/inventory/data/stocktake/stocktake_models.dart';
import 'package:erp/features/inventory/logic/stocktake/stocktake_count_cubit.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dropdown.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_text_link.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_top_toast.dart';
import 'package:erp/features/inventory/presentation/stocktake/widgets/stocktake_unexpected_sheet.dart';
import 'package:flutter/material.dart';
import '../../patterns/inventory_meta_text.dart';

/// Hàng cuối bảng Đếm mù web: ô "Thêm hàng thực tế" thả xuống mở lên trên (Q10, D1 — `.t7cn-addrow`, `t7.css:1338-1340`).
class StocktakeUnexpectedAddField extends StatefulWidget {
  const StocktakeUnexpectedAddField({
    super.key,
    required this.cubit,
    required this.onAdded,
  });

  final StocktakeCountCubit cubit;
  final ValueChanged<StocktakeLine> onAdded;

  @override
  State<StocktakeUnexpectedAddField> createState() =>
      _StocktakeUnexpectedAddFieldState();
}

class _StocktakeUnexpectedAddFieldState
    extends State<StocktakeUnexpectedAddField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  StocktakeUnexpectedOptions? _options;
  bool _loading = false;
  String? _loadError;
  bool _fetchedOnce = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
    _controller.addListener(_onTextChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _controller.removeListener(_onTextChange);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus && !_fetchedOnce && !_loading) {
      _fetchedOnce = true;
      _fetch();
    }
  }

  void _onTextChange() {
    setState(() {});
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final opts = await widget.cubit.fetchUnexpectedOptions();
      if (!mounted) return;
      setState(() {
        _options = opts;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final appError = AppException.from(e);
      setState(() {
        _loading = false;
        _loadError = inventoryErrorMessage(
          appError,
          fallback: appError.userMessage(),
        );
      });
    }
  }

  List<StocktakeUnexpectedProduct> _filteredItems() {
    final products = _options?.products ?? const [];
    final q = VTextNormalizer.normalizeForSearch(_controller.text.trim());
    if (q.isEmpty) return const [];
    return products
        .where((p) {
          final hay = VTextNormalizer.normalizeForSearch('${p.name} ${p.code}');
          return hay.contains(q);
        })
        .take(8)
        .toList(growable: false);
  }

  Future<void> _onSelect(StocktakeUnexpectedProduct product) async {
    if (_submitting) return;
    if (product.isLotTracked) {
      final line = await showStocktakeUnexpectedSheet(
        context,
        cubit: widget.cubit,
        initialProduct: product,
      );
      if (!mounted || line == null) return;
      _controller.clear();
      // Đánh dấu đã tải lại danh sách mới khi mở lại
      _fetchedOnce = false;
      widget.onAdded(line);
      return;
    }

    setState(() => _submitting = true);
    try {
      final line = await widget.cubit.addUnexpected(productId: product.id);
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _fetchedOnce = false;
      });
      _controller.clear();
      widget.onAdded(line);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      final appError = AppException.from(e);
      showInventoryTopToast(
        context,
        message: inventoryErrorMessage(
          appError,
          fallback: appError.userMessage(),
        ),
        type: VToastType.danger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final items = _filteredItems();

    return InventoryDropdownField<StocktakeUnexpectedProduct>(
      items: items,
      focusNode: _focusNode,
      controller: _controller,
      openAbove: true, // t7.css:1340
      horizontalInset: 0,
      verticalGap: 4, // t7.css:1340
      clearOnSelect: false,
      onSelect: _onSelect,
      itemBuilder: (ctx, item, highlighted, onHover, onTap) {
        return InventoryDropdownRow(
          highlighted: highlighted,
          onHover: onHover,
          onTap: onTap,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                item.name,
                style: VTypography.bodySmall.copyWith(
                  fontSize: 13,
                  height: 18 / 13, // t7.css:1266
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(width: 10), // t7.css:1264
              Expanded(
                child: Text(
                  joinMeta([item.code, item.uom]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VTypography.caption.copyWith(
                    fontSize: 12,
                    height: 16 / 12, // t7.css:1266
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        );
      },
      emptyBuilder: (ctx) {
        final textStyle = VTypography.bodySmall.copyWith(
          fontSize: 13,
          height: 18 / 13,
          fontWeight: FontWeight.w400,
          color: colors.textSecondary,
        );
        if (_loading) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Text('Đang tải sản phẩm…', style: textStyle),
          );
        }
        if (_loadError != null) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                Expanded(child: Text(_loadError!, style: textStyle)),
                const SizedBox(width: 8),
                InventoryTextLink(label: 'Thử lại', onTap: _fetch),
              ],
            ),
          );
        }
        final hasAny = (_options?.products ?? const []).isNotEmpty;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Text(
            hasAny
                ? 'Không tìm thấy sản phẩm'
                : 'Không còn sản phẩm để thêm',
            style: textStyle,
          ),
        );
      },
      child: Container(
        height: 44, // t7.css:536
        padding: const EdgeInsets.symmetric(horizontal: 12), // t7.css:536
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(
            color: _focusNode.hasFocus ? colors.primary : colors.borderInput,
          ),
          borderRadius: BorderRadius.circular(8), // t7.css:536
        ),
        child: Row(
          children: [
            VIcon(
              icon: VIcons.add,
              size: 20, // t7.css:536
              color: colors.textSecondary,
            ),
            const SizedBox(width: 8), // t7.css:536
            Expanded(
              child: TextField(
                key: const Key('count_unexpected_add_input'),
                controller: _controller,
                focusNode: _focusNode,
                enabled: !_submitting,
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 14, // t7.css:537 --sh-fs-md
                  height: 22 / 14,
                  fontWeight: FontWeight.w400,
                  color: colors.textPrimary,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText:
                      'Thêm hàng thực tế ngoài phạm vi: tìm tên, mã hoặc quét mã vạch',
                  hintStyle: VTypography.bodyDefault.copyWith(
                    fontSize: 14,
                    height: 22 / 14,
                    fontWeight: FontWeight.w400,
                    color: colors.textMuted, // t7.css:538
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
