import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/hub/warehouse_web_search_field.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class InventoryFilterOption<T> {
  final String title;
  final String? subtitle;
  final T? value;

  const InventoryFilterOption({
    required this.title,
    this.subtitle,
    required this.value,
  });
}

/// Nút thả xuống lọc có ô tìm + phím ↑↓ Enter Esc (Q7b — `.t7pg-dd`, `.t7ln4-dd.t7pg-menu`, `t7.css:1434-1442`).
class InventoryFilterDropdownButton<T> extends StatefulWidget {
  const InventoryFilterDropdownButton({
    super.key,
    this.buttonKey,
    required this.label,
    this.active = false,
    required this.searchHint,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.menuWidth = 320,
    this.customTrigger,
    this.matchTriggerWidth = false,
    this.initiallyOpen = false,
  });

  final Key? buttonKey;
  final String label;
  final bool active;
  final String searchHint;
  final List<InventoryFilterOption<T>> options;
  final T? selected;
  final ValueChanged<T?> onSelected;
  final double menuWidth;
  final Widget Function(BuildContext context, bool open, VoidCallback toggle)?
      customTrigger;
  final bool matchTriggerWidth;
  final bool initiallyOpen;

  @override
  State<InventoryFilterDropdownButton<T>> createState() =>
      _InventoryFilterDropdownButtonState<T>();
}

class _InventoryFilterDropdownButtonState<T>
    extends State<InventoryFilterDropdownButton<T>> {
  final _portal = OverlayPortalController();
  final _link = LayerLink();
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  int _activeIndex = 0;
  double _triggerWidth = 0;

  @override
  void initState() {
    super.initState();
    if (widget.initiallyOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _open();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  List<InventoryFilterOption<T>> get _filtered {
    final q = VTextNormalizer.normalizeForSearch(_searchController.text.trim());
    if (q.isEmpty) return widget.options;
    return widget.options.where((o) {
      final hay = VTextNormalizer.normalizeForSearch(
        '${o.title} ${o.subtitle ?? ''}',
      );
      return hay.contains(q);
    }).toList();
  }

  void _open() {
    final box = context.findRenderObject() as RenderBox?;
    _triggerWidth = box?.size.width ?? 0;
    _searchController.clear();
    final selIdx = widget.options.indexWhere((o) => o.value == widget.selected);
    _activeIndex = selIdx >= 0 ? selIdx : 0;
    _portal.show();
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _portal.isShowing) {
        _searchFocus.requestFocus();
      }
    });
  }

  void _close() {
    if (!_portal.isShowing) return;
    _portal.hide();
    setState(() {});
  }

  void _toggle() {
    if (_portal.isShowing) {
      _close();
    } else {
      _open();
    }
  }

  void _pick(InventoryFilterOption<T> opt) {
    _close();
    widget.onSelected(opt.value);
  }

  KeyEventResult _handleKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final items = _filtered;
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _close();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      if (items.isNotEmpty) {
        setState(() {
          _activeIndex = (_activeIndex + 1) % items.length;
        });
      }
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      if (items.isNotEmpty) {
        setState(() {
          _activeIndex = (_activeIndex - 1 + items.length) % items.length;
        });
      }
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter) {
      if (items.isNotEmpty && _activeIndex >= 0 && _activeIndex < items.length) {
        _pick(items[_activeIndex]);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final width =
        widget.matchTriggerWidth && _triggerWidth > 0 ? _triggerWidth : widget.menuWidth;

    final trigger = widget.customTrigger != null
        ? widget.customTrigger!(context, _portal.isShowing, _toggle)
        : InkWell(
            key: widget.buttonKey,
            onTap: _toggle,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 40, // t7.css:1434
              padding: const EdgeInsets.symmetric(horizontal: 12), // t7.css:1434
              decoration: BoxDecoration(
                color: widget.active ? colors.surfaceBrand : colors.surface,
                borderRadius: BorderRadius.circular(8), // t7.css:1434
                border: Border.all(
                  color:
                      widget.active ? colors.borderBrand : colors.borderStrong,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13, // t7.css:1434
                        height: 1.55,
                        fontWeight: FontWeight.w600,
                        color: widget.active
                            ? colors.textBrand
                            : colors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6), // t7.css:1434
                  VIcon(
                    icon: VIcons.chevronDown,
                    size: 16, // t7.css:1435
                    color: widget.active
                        ? colors.textBrand
                        : colors.textSecondary,
                  ),
                ],
              ),
            ),
          );

    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: (overlayContext) {
          final items = _filtered;
          if (_activeIndex >= items.length) {
            _activeIndex = items.isEmpty ? 0 : items.length - 1;
          }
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
                offset: const Offset(0, 4), // t7.css:1436
                child: Focus(
                  onKeyEvent: _handleKey,
                  child: SizedBox(
                    width: width,
                    child: InventoryDropdownPanel(
                      shadow: kInventoryDropdownShadow, // t7.css:1263 elevation-e3
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 360),
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8), // t7.css:1437
                                decoration: BoxDecoration(
                                  color: colors.background, // t7.css:1265
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: WarehouseWebSearchField(
                                  controller: _searchController,
                                  focusNode: _searchFocus,
                                  hint: widget.searchHint,
                                  showShortcut: false, // R3: proto không có "/" trong thả xuống
                                  onChanged: (_) => setState(() {
                                    _activeIndex = 0;
                                  }),
                                ),
                              ),
                              for (var i = 0; i < items.length; i++)
                                _FilterMenuRow<T>(
                                  option: items[i],
                                  selected: items[i].value == widget.selected,
                                  highlighted: i == _activeIndex,
                                  onTap: () => _pick(items[i]),
                                ),
                              if (items.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Text(
                                    'Không có kết quả',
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
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        child: trigger,
      ),
    );
  }
}

class _FilterMenuRow<T> extends StatelessWidget {
  const _FilterMenuRow({
    required this.option,
    required this.selected,
    required this.highlighted,
    required this.onTap,
  });

  final InventoryFilterOption<T> option;
  final bool selected;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final bg = selected
        ? colors.surfaceBrand
        : highlighted
            ? colors.background
            : Colors.transparent;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(6), // t7.css:1264
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 12, 8), // t7.css:1264, 1436
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      option.title,
                      style: VTypography.bodySmall.copyWith(
                        fontSize: 13, // t7.css:1264
                        height: 1.55,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    if (option.subtitle != null &&
                        option.subtitle!.isNotEmpty)
                      Text(
                        option.subtitle!,
                        style: VTypography.caption.copyWith(
                          fontSize: 12, // t7.css:1440
                          height: 1.55,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 8),
                VIcon(
                  icon: VIcons.check,
                  size: 16,
                  color: colors.primary, // t7.css:1436
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
