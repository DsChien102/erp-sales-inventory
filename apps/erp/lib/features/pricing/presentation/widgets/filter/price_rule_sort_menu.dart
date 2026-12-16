import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../logic/price_rule_list_filters.dart';

enum PriceRuleSortMenuStyle { narrow, wide }

/// Lề trong suốt quanh khung menu web để bóng `t4.css:520` (blur 40, y 16)
/// không bị khung cuộn của `MenuAnchor` cắt (T4-F2 R3).
const EdgeInsets kPricingMenuShadowGutter = EdgeInsets.fromLTRB(24, 0, 24, 48);

const _narrowSortGroups = <List<PriceRuleSortOption>>[
  [PriceRuleSortOption.updatedAtDesc, PriceRuleSortOption.updatedAtAsc],
  [PriceRuleSortOption.customerNameAsc, PriceRuleSortOption.customerNameDesc],
  [PriceRuleSortOption.priceDesc, PriceRuleSortOption.priceAsc],
  [PriceRuleSortOption.warningsFirst],
];

/// PR-02 Menu sắp xếp danh sách giá riêng (← `.t4ws` web, `.t4ms` iPhone; Q9).
class PriceRuleSortMenu extends StatelessWidget {
  const PriceRuleSortMenu({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.style,
    required this.builder,
  });

  final PriceRuleSortOption selected;
  final ValueChanged<PriceRuleSortOption> onSelected;
  final PriceRuleSortMenuStyle style;
  final Widget Function(BuildContext context, MenuController controller) builder;

  @override
  Widget build(BuildContext context) {
    final isWide = style == PriceRuleSortMenuStyle.wide;

    return MenuAnchor(
      consumeOutsideTap: true,
      // Không cắt bóng tự vẽ của khung (T4-F2 R3).
      clipBehavior: Clip.none,
      alignmentOffset: isWide
          // t4.css:520 (rộng 300, top 210 - 203 = 7) + lề chừa bóng bên trái.
          ? Offset(-300 - kPricingMenuShadowGutter.left, 7)
          // t4.css:878-880: rộng 268, đỉnh 248 − 234 = 14; scrim đệm phải 16
          // còn nút sát lề phải 8 của hàng meta (t4.css:825) ⇒ lùi thêm 8.
          : const Offset(-268 - 8, 14),
      style: MenuStyle(
        alignment: isWide ? AlignmentDirectional.bottomEnd : AlignmentDirectional.topEnd,
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
        shadowColor: const WidgetStatePropertyAll(Colors.transparent),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(0),
        side: const WidgetStatePropertyAll(BorderSide.none),
        shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
      ),
      menuChildren: [
        isWide
            ? Padding(
                padding: kPricingMenuShadowGutter,
                child: _WideSortMenuSurface(
                  selected: selected,
                  onSelected: onSelected,
                ),
              )
            : _NarrowSortMenuSurface(
                selected: selected,
                onSelected: onSelected,
              ),
      ],
      builder: (context, controller, _) => builder(context, controller),
    );
  }
}

class _WideSortMenuSurface extends StatelessWidget {
  const _WideSortMenuSurface({
    required this.selected,
    required this.onSelected,
  });

  final PriceRuleSortOption selected;
  final ValueChanged<PriceRuleSortOption> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Focus(
      autofocus: true,
      child: Container(
        key: const Key('price_rule_sort_menu'),
        width: 300, // t4.css:535
        padding: const EdgeInsets.all(6), // t4.css:535
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(VRadius.card),
          border: Border.all(color: colors.borderDefault),
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 4),
              blurRadius: 12,
              color: VColors.neutral900.withValues(alpha: 0.08), // t4.css:520
            ),
            BoxShadow(
              offset: const Offset(0, 16),
              blurRadius: 40,
              color: VColors.neutral900.withValues(alpha: 0.12), // t4.css:520
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Semantics(
            container: true,
            label: 'Sắp xếp danh sách',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 4), // t4.css:536
                  child: Text(
                    'Sắp xếp danh sách',
                    style: VTypography.caption.copyWith(
                      height: 18 / 12,
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                for (final option in PriceRuleSortOption.values)
                  _WideSortMenuItem(
                    option: option,
                    selected: option == selected,
                    onPressed: () => onSelected(option),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WideSortMenuItem extends StatelessWidget {
  const _WideSortMenuItem({
    required this.option,
    required this.selected,
    required this.onPressed,
  });

  final PriceRuleSortOption option;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: MenuItemButton(
        key: ValueKey('price_rule_sort_${option.name}'),
        onPressed: onPressed,
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 36)), // t4.css:537
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 10), // t4.css:537
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(VRadius.input),
            ),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (selected) return colors.surfaceBrand;
            if (states.contains(WidgetState.hovered)) return VColors.neutral50;
            return Colors.transparent;
          }),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                option.label,
                style: VTypography.bodyDefault.copyWith(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? colors.textBrand : colors.textPrimary,
                ),
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 8), // t4.css:537
              VIcon(
                icon: VIcons.check,
                size: 18, // t4.css:541
                color: colors.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NarrowSortMenuSurface extends StatelessWidget {
  const _NarrowSortMenuSurface({
    required this.selected,
    required this.onSelected,
  });

  final PriceRuleSortOption selected;
  final ValueChanged<PriceRuleSortOption> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Focus(
      autofocus: true,
      child: Container(
        key: const Key('price_rule_sort_menu'),
        width: 268, // t4.css:880
        padding: const EdgeInsets.symmetric(vertical: 6), // t4.css:880
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(14), // t4.css:880
          border: Border.all(color: colors.borderDefault),
          boxShadow: VShadows.e3,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Semantics(
            container: true,
            label: 'Sắp xếp danh sách',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4, // t4.css:881
                  ),
                  child: Text(
                    'Sắp xếp theo',
                    style: VTypography.caption.copyWith(
                      height: 16 / 12,
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                for (var g = 0; g < _narrowSortGroups.length; g++) ...[
                  if (g > 0)
                    Divider(
                      height: 9, // t4.css:882 (margin 4px + 1px border)
                      thickness: 1,
                      color: colors.borderDefault,
                    ),
                  for (final option in _narrowSortGroups[g])
                    _NarrowSortMenuItem(
                      option: option,
                      selected: option == selected,
                      onPressed: () => onSelected(option),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NarrowSortMenuItem extends StatelessWidget {
  const _NarrowSortMenuItem({
    required this.option,
    required this.selected,
    required this.onPressed,
  });

  final PriceRuleSortOption option;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: MenuItemButton(
        key: ValueKey('price_rule_sort_${option.name}'),
        onPressed: onPressed,
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 44)), // t4.css:883
          padding: const WidgetStatePropertyAll(
            EdgeInsets.fromLTRB(8, 0, 14, 0), // t4.css:883
          ),
          backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 20, // t4.css:886
              child: Center(
                child: selected
                    ? VIcon(
                        icon: VIcons.check,
                        size: 18, // t4.css:886
                        color: colors.textBrand,
                      )
                    : null,
              ),
            ),
            const SizedBox(width: 8), // t4.css:883
            Expanded(
              child: Text(
                option.label,
                style: VTypography.bodyDefault.copyWith(
                  fontSize: 15, // t4.css:883
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: colors.textPrimary,
                ),
              ),
            ),
            if (option == PriceRuleSortOption.warningsFirst) ...[
              const SizedBox(width: 8),
              VIcon(
                icon: VIcons.warning,
                size: 16, // t4.css:887
                color: colors.warning,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
