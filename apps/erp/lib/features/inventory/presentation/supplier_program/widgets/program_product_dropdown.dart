import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/data/supplier_program/supplier_program_models.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../patterns/inventory_meta_text.dart';

/// Ô tìm + thả xuống chọn sản phẩm trên P2 web (Q8 — `.t7pf-ps`, `.t7pf-menu`, `t7.css:1455-1458, 1471-1473`).
class ProgramProductDropdown extends StatefulWidget {
  const ProgramProductDropdown({
    super.key,
    required this.products,
    required this.selectedIds,
    required this.multiple,
    required this.onChanged,
    this.initiallyOpen = false,
    this.fieldKey,
  });

  final List<ProductOption> products;
  final List<String> selectedIds;
  final bool multiple;
  final ValueChanged<List<String>> onChanged;
  final bool initiallyOpen;
  final Key? fieldKey;

  @override
  State<ProgramProductDropdown> createState() => _ProgramProductDropdownState();
}

class _ProgramProductDropdownState extends State<ProgramProductDropdown> {
  final _portal = OverlayPortalController();
  final _link = LayerLink();
  final _controller = TextEditingController();
  final _focus = FocusNode();
  double _triggerWidth = 0;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChanged);
    if (widget.initiallyOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _open();
      });
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChanged);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focus.hasFocus) {
      _open();
    }
    setState(() {});
  }

  void _open() {
    final box = context.findRenderObject() as RenderBox?;
    _triggerWidth = box?.size.width ?? 0;
    if (!_portal.isShowing) {
      _portal.show();
      setState(() {});
    }
  }

  void _close() {
    if (_portal.isShowing) {
      _portal.hide();
      _focus.unfocus();
      setState(() {});
    }
  }

  List<ProductOption> get _filtered {
    final q = VTextNormalizer.normalizeForSearch(_controller.text.trim());
    if (q.isEmpty) return widget.products;
    return widget.products.where((p) {
      final hay = VTextNormalizer.normalizeForSearch('${p.name} ${p.code}');
      return hay.contains(q);
    }).toList();
  }

  void _toggleProduct(ProductOption p) {
    if (!widget.multiple) {
      widget.onChanged([p.productId]);
      _close();
      return;
    }
    final next = List<String>.from(widget.selectedIds);
    if (next.contains(p.productId)) {
      next.remove(p.productId);
    } else {
      next.add(p.productId);
    }
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final focused = _focus.hasFocus || _portal.isShowing;
    final hint = widget.multiple
        ? 'Thêm sản phẩm: tìm tên, mã'
        : 'Chọn sản phẩm: tìm tên, mã';

    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: (overlayContext) {
          final items = _filtered;
          final width = _triggerWidth > 0 ? _triggerWidth : 480.0;
          return Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: _close,
                ),
              ),
              CompositedTransformFollower(
                link: _link,
                showWhenUnlinked: false,
                targetAnchor: Alignment.bottomLeft,
                followerAnchor: Alignment.topLeft,
                offset: const Offset(0, 4), // t7.css:1458
                child: Focus(
                  onKeyEvent: (_, event) {
                    if (event is KeyDownEvent &&
                        event.logicalKey == LogicalKeyboardKey.escape) {
                      _close();
                      return KeyEventResult.handled;
                    }
                    return KeyEventResult.ignored;
                  },
                  child: SizedBox(
                    width: width,
                    child: InventoryDropdownPanel(
                      shadow: kInventoryDropdownShadow, // t7.css:1263 elevation-e3
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 320), // t7.css:1471
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Flexible(
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    for (final p in items)
                                      _ProductMenuRow(
                                        product: p,
                                        selected: widget.selectedIds
                                            .contains(p.productId),
                                        multiple: widget.multiple,
                                        onTap: () => _toggleProduct(p),
                                      ),
                                    if (items.isEmpty)
                                      Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Text(
                                          'Không có sản phẩm phù hợp',
                                          style: VTypography.bodySmall.copyWith(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w400, // t7.css:1264
                                            color: colors.textMuted,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            if (widget.multiple)
                              Container(
                                padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                                decoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(color: colors.borderDefault),
                                  ),
                                ),
                                alignment: Alignment.centerRight,
                                child: VButton(
                                  label: 'Xong',
                                  size: VButtonSize.small,
                                  onPressed: _close,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        child: Container(
          height: 44, // t7.css:536
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: focused ? colors.primary : colors.borderInput,
            ),
            boxShadow: focused
                ? [
                    BoxShadow(
                      color: colors.surfaceBrand,
                      spreadRadius: 3, // t7.css:1455
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              VIcon(
                icon: VIcons.search,
                size: 20,
                color: colors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  key: widget.fieldKey,
                  controller: _controller,
                  focusNode: _focus,
                  onTap: _open,
                  onChanged: (_) {
                    _open();
                    setState(() {});
                  },
                  style: VTypography.bodyDefault.copyWith(
                    fontSize: 14,
                    height: 22 / 14,
                    fontWeight: FontWeight.w400, // t7.css:537
                    color: colors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    hintText: hint,
                    hintStyle: VTypography.bodyDefault.copyWith(
                      fontSize: 14,
                      height: 22 / 14,
                      fontWeight: FontWeight.w400, // t7.css:538
                      color: colors.textMuted,
                    ),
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

class _ProductMenuRow extends StatelessWidget {
  const _ProductMenuRow({
    required this.product,
    required this.selected,
    required this.multiple,
    required this.onTap,
  });

  final ProductOption product;
  final bool selected;
  final bool multiple;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Material(
      color: selected ? colors.surfaceBrand : Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 6,
          ), // t7.css:1472
          child: Row(
            children: [
              if (multiple) ...[
                IgnorePointer(
                  child: VCheckbox(
                    value: selected,
                    onChanged: (_) {},
                  ),
                ),
                const SizedBox(width: 10), // t7.css:1458
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      product.name,
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13, // t7.css:1457
                        height: 1.55,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      joinMeta([product.code, product.baseUom]),
                      style: VTypography.caption.copyWith(
                        fontSize: 12, // t7.css:1457
                        height: 1.55,
                        fontWeight: FontWeight.w400,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
