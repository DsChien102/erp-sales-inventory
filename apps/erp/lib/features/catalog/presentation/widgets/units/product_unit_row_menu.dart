import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/models.dart';

/// Nút ⋮ của một đơn vị quy đổi + menu "Tắt đơn vị | Bật đơn vị" / "Xoá" (← `.t2un-menu`, `.t2um-menu`).
/// Thay "nhấn giữ để mở" (T2-F4 Q9). [compact] = iPhone.
class ProductUnitRowMenu extends StatefulWidget {
  const ProductUnitRowMenu({
    super.key,
    required this.unit,
    required this.compact,
    required this.onToggle,
    required this.onDelete,
  });

  final ProductUnitDto unit;
  final bool compact;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  State<ProductUnitRowMenu> createState() => _ProductUnitRowMenuState();
}

class _ProductUnitRowMenuState extends State<ProductUnitRowMenu> {
  /// Giữ focus ở nút ⋮ khi mở bằng chuột để Esc đóng **menu** (không đóng hộp thoại phía trên).
  final _anchorFocus = FocusNode(debugLabel: 'unit-row-menu-anchor');

  @override
  void dispose() {
    _anchorFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unit = widget.unit;
    final compact = widget.compact;
    final onToggle = widget.onToggle;
    final onDelete = widget.onDelete;
    final colors = context.vColors;
    final itemHeight = compact ? 44.0 : 40.0;
    final radius = compact ? 8.0 : VRadius.card; // t2.css: .t2um-menu bo 8, .t2un-menu bo 12

    ButtonStyle itemStyle({required bool danger}) => ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(compact ? 180 : 168, itemHeight)),
      maximumSize: WidgetStatePropertyAll(Size(double.infinity, itemHeight)),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: compact ? 14 : 12)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(compact ? 0 : 8)),
      ),
      alignment: Alignment.centerLeft,
      overlayColor: WidgetStatePropertyAll(
        danger ? colors.dangerBg : VColors.neutral50,
      ),
      foregroundColor: WidgetStatePropertyAll(danger ? colors.danger : colors.textPrimary),
      textStyle: WidgetStatePropertyAll(
        VTypography.bodyDefault.copyWith(fontWeight: FontWeight.w500),
      ),
    );

    Widget item({
      required Key key,
      required String label,
      required VoidCallback onPressed,
      VIcons? icon,
      bool danger = false,
    }) {
      return MenuItemButton(
        key: key,
        style: itemStyle(danger: danger),
        onPressed: onPressed,
        leadingIcon: compact && icon != null
            ? VIcon(icon: icon, size: 18, color: danger ? colors.danger : colors.textSecondary)
            : null,
        child: Text(label),
      );
    }

    // Menu rộng 180 (← `.t2un-menu` / `.t2um-menu` min-width 180): web = mục 168 + đệm 6 × 2,
    // iPhone = mục 180. Mép phải menu thẳng mép phải nút ⋮ (như prototype), lệch xuống 4.
    const menuWidth = 180.0;
    final anchorSize = compact ? 44.0 : 36.0;
    return MenuAnchor(
      alignmentOffset: Offset(anchorSize - menuWidth, 4),
      // Bóng bằng `elevation` của panel (bóng tự vẽ bằng `BoxShadow` bị khung cuộn của panel cắt
      // thành dải xám). Web 8 ≈ `0 8 24 α.12` (t2.css:912), iPhone 6 ≈ `elevation-e3`.
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colors.surface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: WidgetStatePropertyAll(compact ? 6 : 8),
        shadowColor: WidgetStatePropertyAll(VColors.neutral900.withValues(alpha: .18)),
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(vertical: compact ? 4 : 6, horizontal: compact ? 0 : 6),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
            side: BorderSide(color: colors.borderDefault),
          ),
        ),
      ),
      menuChildren: [
        item(
          key: Key('btn_toggle_conversion_unit_${unit.id}'),
          label: unit.isActive ? 'Tắt đơn vị' : 'Bật đơn vị',
          icon: unit.isActive ? VIcons.ban : VIcons.play,
          onPressed: onToggle,
        ),
        item(
          key: Key('btn_delete_conversion_unit_${unit.id}'),
          label: 'Xoá',
          icon: VIcons.delete,
          danger: true,
          onPressed: onDelete,
        ),
      ],
      builder: (context, controller, _) {
        final open = controller.isOpen;
        final size = anchorSize;
        return Semantics(
          label: 'Thao tác ${unit.name}',
          button: true,
          child: Focus(
            focusNode: _anchorFocus,
            onKeyEvent: (node, event) {
              if (event is KeyDownEvent &&
                  event.logicalKey == LogicalKeyboardKey.escape &&
                  controller.isOpen) {
                controller.close();
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            },
            child: InkWell(
              key: Key('btn_expand_conversion_unit_${unit.id}'),
              customBorder: compact
                  ? const CircleBorder()
                  : RoundedRectangleBorder(borderRadius: BorderRadius.circular(VRadius.button)),
              onTap: () {
                if (open) {
                  controller.close();
                } else {
                  _anchorFocus.requestFocus();
                  controller.open();
                }
              },
              child: Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: open ? VColors.neutral150 : Colors.transparent,
                  shape: compact ? BoxShape.circle : BoxShape.rectangle,
                  borderRadius: compact ? null : BorderRadius.circular(VRadius.button),
                ),
                child: VIcon(icon: VIcons.moreVert, size: 20, color: colors.textSecondary),
              ),
            ),
          ),
        );
      },
    );
  }
}
