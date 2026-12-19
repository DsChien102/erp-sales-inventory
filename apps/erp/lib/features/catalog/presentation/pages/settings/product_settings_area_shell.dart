import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/config/wide_layout.dart';
import '../../../logic/custom_field_config_cubit.dart';
import '../../../logic/custom_field_config_state.dart';
import '../../../logic/product_settings_view.dart';
import 'product_settings_cubits.dart';

/// Cho các thân web trong khu biết đang ở chế độ hẹp (< 1000px) để thu gọn
/// padding và ẩn cột Thuộc tính (Q4, Q30).
class ProductSettingsLayout extends InheritedWidget {
  const ProductSettingsLayout({
    super.key,
    required this.compact,
    required super.child,
  });

  final bool compact;

  static bool isCompact(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ProductSettingsLayout>()?.compact ?? false;
  }

  @override
  bool updateShouldNotify(ProductSettingsLayout oldWidget) => oldWidget.compact != compact;
}

/// Shell bọc mọi route `/more/product-settings*` (Q3).
class ProductSettingsAreaShell extends StatelessWidget {
  const ProductSettingsAreaShell({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ProductSettingsCubitsScope(
      child: BlocListener<CustomFieldConfigCubit, CustomFieldConfigState>(
        listenWhen: (prev, cur) => cur.actionError != null && prev.actionError != cur.actionError,
        listener: (context, state) {
          final message = state.actionError;
          if (message == null) return;
          VToast.show(
            context,
            title: 'Lỗi',
            message: message,
            type: VToastType.danger,
          );
          context.read<CustomFieldConfigCubit>().clearActionError();
        },
        child: Builder(
          builder: (context) {
            if (!isWideLayout(context)) {
              return child;
            }
            final path = GoRouterState.of(context).uri.path;
            return ProductSettingsWide(
              activeIndex: settingsNavIndexOf(path),
              child: child,
            );
          },
        ),
      ),
    );
  }
}

/// Bố cục hai cột trên web (≥ 840) cho khu Cài đặt sản phẩm (Q4, Q30).
class ProductSettingsWide extends StatelessWidget {
  const ProductSettingsWide({
    super.key,
    required this.activeIndex,
    required this.child,
  });

  final int activeIndex;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    final showBack = MediaQuery.sizeOf(context).width < VBreakpoints.desktop;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 1000; // t2.css:1587
        final navWidth = compact ? 248.0 : 300.0; // t2.css:964, 1588
        final navPadding = compact
            ? const EdgeInsets.symmetric(horizontal: 12, vertical: 16)
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 24);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: navWidth,
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  right: BorderSide(color: colors.borderDefault),
                ),
              ),
              padding: navPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showBack)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12), // t2.css:1582
                      child: Row(
                        children: [
                          if (!hidesBackButton(context))
                          Transform.translate(
                            offset: const Offset(-4, 0),
                            child: IconButton(
                              key: const Key('btn_settings_back'),
                              onPressed: () => context.go('/more/settings'),
                              tooltip: 'Quay lại',
                              constraints: const BoxConstraints.tightFor(
                                width: 40,
                                height: 40,
                              ),
                              padding: EdgeInsets.zero,
                              icon: VIcon(
                                icon: VIcons.arrowBack,
                                size: 22,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Sản phẩm',
                              style: _titleStyle(colors),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                      child: Text(
                        'Sản phẩm',
                        style: _titleStyle(colors),
                      ),
                    ),
                  _SettingsNavItem(
                    index: 0,
                    icon: VIcons.tag,
                    title: 'Giá sàn & Giá niêm yết',
                    description:
                        'Cấu hình khung giá cửa hàng dùng làm mặc định khi định giá sản phẩm',
                    selected: activeIndex == 0,
                    onTap: () => context.go('/more/product-settings/store-price-rule'),
                  ),
                  const SizedBox(height: 4),
                  _SettingsNavItem(
                    index: 1,
                    icon: VIcons.listView,
                    title: 'Nhóm & trường thông tin',
                    description: 'Cấu hình các nhóm và trường thông tin bổ sung cho sản phẩm',
                    selected: activeIndex == 1,
                    onTap: () => context.go('/more/product-settings/custom-fields'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ColoredBox(
                color: colors.background,
                child: ProductSettingsLayout(
                  compact: compact,
                  child: child,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  TextStyle _titleStyle(VColorScheme colors) {
    return TextStyle(
      fontSize: 28, // t2.css:966
      height: 40 / 28,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      color: colors.textPrimary,
    );
  }
}

class _SettingsNavItem extends StatelessWidget {
  const _SettingsNavItem({
    required this.index,
    required this.icon,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final VIcons icon;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.vColors;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: Key('settings_nav_$index'),
          borderRadius: BorderRadius.circular(VRadius.button),
          hoverColor: VColors.neutral50,
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              color: selected ? colors.surfaceBrand : Colors.transparent,
              borderRadius: BorderRadius.circular(VRadius.button),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: selected ? colors.surface : colors.background,
                    borderRadius: BorderRadius.circular(VRadius.input),
                  ),
                  alignment: Alignment.center,
                  child: VIcon(
                    icon: icon,
                    size: 18,
                    color: selected ? colors.primary : colors.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: VTypography.bodyDefault.copyWith(
                          height: 22 / 14,
                          fontWeight: FontWeight.w600,
                          color: selected ? colors.textBrand : colors.textPrimary,
                        ),
                      ),
                      Text(
                        description,
                        style: VTypography.bodySmall.copyWith(
                          height: 20 / 13,
                          fontWeight: FontWeight.w500,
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
      ),
    );
  }
}
