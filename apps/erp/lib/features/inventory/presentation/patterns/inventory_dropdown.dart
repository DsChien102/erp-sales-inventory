import 'package:c45_design_system/design_system.dart';
import 'package:erp/features/inventory/presentation/patterns/inventory_subroute_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Bóng thả xuống e3 (`--c45-v2-elevation-e3`, `specs/themes/theme-07/03.design/prototype/html/shared/tokens.css:145`).
const List<BoxShadow> kInventoryDropdownShadow = [
  BoxShadow(
    offset: Offset(0, 12),
    blurRadius: 28,
    color: Color(0x240E1116), // rgba(14,17,22,0.14)
  ),
];

/// Khung thả xuống dùng chung cho ô tìm web (Q14 — `.t7ln4-dd`, `t7.css:1263`).
class InventoryDropdownPanel extends StatelessWidget {
  const InventoryDropdownPanel({
    super.key,
    required this.child,
    this.shadow,
  });

  final Widget child;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(6), // t7.css:1263
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.borderDefault),
          borderRadius: BorderRadius.circular(10), // t7.css:1263
          boxShadow: shadow ?? kInventoryDialogShadow,
        ),
        child: child,
      ),
    );
  }
}

/// Một dòng trong danh sách thả xuống (Q14 — `.t7ln4-dd li`, `t7.css:1264`).
class InventoryDropdownRow extends StatelessWidget {
  const InventoryDropdownRow({
    super.key,
    required this.highlighted,
    required this.onHover,
    required this.onTap,
    required this.child,
  });

  final bool highlighted;
  final VoidCallback onHover;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return MouseRegion(
      onEnter: (_) => onHover(),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6), // t7.css:1264
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ), // t7.css:1264
          decoration: BoxDecoration(
            color: highlighted
                ? colors.background
                : Colors.transparent, // t7.css:1264
            borderRadius: BorderRadius.circular(6),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Bọc ô tìm kiếm với overlay thả xuống và điều hướng bàn phím ↑↓ Enter Esc.
class InventoryDropdownField<T> extends StatefulWidget {
  const InventoryDropdownField({
    super.key,
    required this.items,
    required this.focusNode,
    required this.controller,
    required this.onSelect,
    required this.itemBuilder,
    required this.child,
    this.emptyBuilder,
    this.horizontalInset = 0,
    this.verticalGap = 4,
    this.clearOnSelect = true,
    this.openAbove = false,
  });

  final List<T> items;
  final FocusNode focusNode;
  final TextEditingController controller;
  final ValueChanged<T> onSelect;
  final Widget Function(
    BuildContext context,
    T item,
    bool highlighted,
    VoidCallback onHover,
    VoidCallback onTap,
  )
  itemBuilder;
  final WidgetBuilder? emptyBuilder;
  final Widget child;
  final double horizontalInset;
  final double verticalGap;
  final bool clearOnSelect;
  final bool openAbove;

  @override
  State<InventoryDropdownField<T>> createState() =>
      _InventoryDropdownFieldState<T>();
}

class _InventoryDropdownFieldState<T> extends State<InventoryDropdownField<T>> {
  final LayerLink _layerLink = LayerLink();
  final OverlayPortalController _overlayController = OverlayPortalController();
  bool _dismissed = false;
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChange);
    widget.controller.addListener(_onTextChange);
  }

  @override
  void didUpdateWidget(covariant InventoryDropdownField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_onFocusChange);
      widget.focusNode.addListener(_onFocusChange);
    }
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChange);
      widget.controller.addListener(_onTextChange);
    }
  }

  void _onFocusChange() {
    if (!mounted) return;
    if (!widget.focusNode.hasFocus) {
      _overlayController.hide();
    } else if (widget.controller.text.trim().isNotEmpty && !_dismissed) {
      _overlayController.show();
    }
    setState(() {});
  }

  void _onTextChange() {
    if (!mounted) return;
    _dismissed = false;
    _activeIndex = 0;
    if (widget.controller.text.trim().isEmpty) {
      _overlayController.hide();
    } else if (widget.focusNode.hasFocus) {
      _overlayController.show();
    }
    setState(() {});
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    widget.controller.removeListener(_onTextChange);
    super.dispose();
  }

  void _selectItem(T item) {
    if (widget.clearOnSelect) {
      widget.controller.clear();
    }
    _dismissed = false;
    _activeIndex = 0;
    _overlayController.hide();
    widget.onSelect(item);
    setState(() {});
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final items = widget.items;
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _dismissed = true;
      _overlayController.hide();
      return KeyEventResult.handled;
    }
    if (!_overlayController.isShowing || items.isEmpty) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      setState(() => _activeIndex = (_activeIndex + 1) % items.length);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      setState(() {
        _activeIndex = (_activeIndex - 1 + items.length) % items.length;
      });
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter) {
      final idx = _activeIndex.clamp(0, items.length - 1);
      _selectItem(items[idx]);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;

    return CompositedTransformTarget(
      link: _layerLink,
      child: OverlayPortal(
        controller: _overlayController,
        overlayChildBuilder: (overlayContext) {
          final box = context.findRenderObject() as RenderBox?;
          final targetWidth = box?.size.width ?? 480;
          final menuWidth = (targetWidth - widget.horizontalInset * 2).clamp(
            240.0,
            double.infinity,
          );

          return Positioned(
            width: menuWidth,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: widget.openAbove
                  ? Alignment.topLeft
                  : Alignment.topLeft,
              followerAnchor: widget.openAbove
                  ? Alignment.bottomLeft
                  : Alignment.topLeft,
              offset: widget.openAbove
                  ? Offset(widget.horizontalInset, -widget.verticalGap)
                  : Offset(
                      widget.horizontalInset,
                      (box?.size.height ?? 44) + widget.verticalGap,
                    ),
              child: InventoryDropdownPanel(
                child: items.isEmpty
                    ? (widget.emptyBuilder?.call(overlayContext) ??
                          const SizedBox.shrink())
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < items.length; i++)
                            widget.itemBuilder(
                              overlayContext,
                              items[i],
                              i == _activeIndex,
                              () => setState(() => _activeIndex = i),
                              () => _selectItem(items[i]),
                            ),
                        ],
                      ),
              ),
            ),
          );
        },
        child: Focus(onKeyEvent: _handleKey, child: widget.child),
      ),
    );
  }
}
