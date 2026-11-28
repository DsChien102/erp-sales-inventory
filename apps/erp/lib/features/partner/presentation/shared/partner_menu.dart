import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PartnerMenuItem {
  const PartnerMenuItem({
    required this.label,
    this.subtitle,
    this.icon,
    this.danger = false,
    this.checked,
    required this.onSelected,
    this.key,
  });

  final String label;
  final String? subtitle;
  final VIcons? icon;
  final bool danger;
  final bool? checked;
  final VoidCallback onSelected;
  final Key? key;
}

class PartnerMenuDivider {
  const PartnerMenuDivider();
}

/// Menu thả xuống dùng chung cho web (`.wd-menu`, `.wd-mi`).
class PartnerMenu extends StatefulWidget {
  const PartnerMenu({
    super.key,
    required this.entries,
    required this.anchorBuilder,
    this.width = 340,
    this.alignEnd = true,
    this.semanticLabel,
  });

  final List<Object> entries;
  final Widget Function(BuildContext, MenuController) anchorBuilder;
  final double width;
  final bool alignEnd;
  final String? semanticLabel;

  @override
  State<PartnerMenu> createState() => _PartnerMenuState();
}

class _PartnerMenuState extends State<PartnerMenu> {
  final MenuController _controller = MenuController();
  bool _listeningEsc = false;

  void _attachEsc() {
    if (_listeningEsc) return;
    _listeningEsc = true;
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  void _detachEsc() {
    if (!_listeningEsc) return;
    _listeningEsc = false;
    HardwareKeyboard.instance.removeHandler(_onKey);
  }

  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape &&
        _controller.isOpen) {
      _controller.close();
      return true;
    }
    return false;
  }

  @override
  void dispose() {
    _detachEsc();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;

    return MenuAnchor(
      controller: _controller,
      onOpen: _attachEsc,
      onClose: _detachEsc,
      alignmentOffset: const Offset(0, 6), // detail-web.css:84
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colors.surface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        shadowColor: const WidgetStatePropertyAll(Color(0x240E1116)),
        elevation: const WidgetStatePropertyAll(8),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(6)), // detail-web.css:84
        minimumSize: WidgetStatePropertyAll(Size(widget.width, 0)),
        maximumSize: WidgetStatePropertyAll(Size(widget.width, double.infinity)),
        side: WidgetStatePropertyAll(BorderSide(color: colors.borderDefault)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VRadius.card),
          ),
        ),
      ),
      menuChildren: [
        for (final entry in widget.entries)
          switch (entry) {
            PartnerMenuDivider() => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), // detail-web.css:86
              child: Divider(height: 1, thickness: 1, color: colors.borderDefault),
            ),
            PartnerMenuItem() => _PartnerMenuItemButton(item: entry),
            _ => const SizedBox.shrink(),
          },
      ],
      builder: (context, controller, child) => Semantics(
        label: widget.semanticLabel,
        child: widget.anchorBuilder(context, controller),
      ),
    );
  }
}

class _PartnerMenuItemButton extends StatelessWidget {
  const _PartnerMenuItemButton({required this.item});

  final PartnerMenuItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final isSort = item.checked != null;
    final isChecked = item.checked == true;

    final titleColor = item.danger
        ? colors.danger
        : (isChecked ? colors.textBrand : colors.textPrimary);
    final iconColor = item.danger
        ? colors.danger
        : (isChecked ? colors.primary : colors.textSecondary);

    return MenuItemButton(
      key: item.key,
      onPressed: item.onSelected,
      style: ButtonStyle(
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: 12,
            vertical: isSort ? 8 : 10, // list-web.css:147 / detail-web.css:87
          ),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VRadius.button),
          ),
        ),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered) || states.contains(WidgetState.focused)) {
            return item.danger ? colors.dangerBg : VColors.neutral50;
          }
          return Colors.transparent;
        }),
      ),
      child: Row(
        crossAxisAlignment: isSort ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          if (isSort) ...[
            SizedBox(
              width: 20,
              height: 22,
              child: isChecked
                  ? Center(
                      child: VIcon(
                        icon: VIcons.check,
                        size: 18,
                        color: iconColor,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
          ] else if (item.icon != null) ...[
            SizedBox(
              width: 20,
              height: 22,
              child: Center(
                child: VIcon(
                  icon: item.icon!,
                  size: 18,
                  color: iconColor,
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.label,
                  style: VTypography.bodyDefault.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 22 / 14,
                    color: titleColor,
                  ),
                ),
                if (item.subtitle != null)
                  Text(
                    item.subtitle!,
                    style: VTypography.caption.copyWith(
                      height: 18 / 12,
                      color: colors.textSecondary,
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
