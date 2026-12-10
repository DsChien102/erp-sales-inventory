import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/config/wide_layout.dart';

/// Cho màn con biết đang đứng trong hộp thoại (web) hay toàn màn (iPhone).
/// Không có scope (route khai báo thẳng bằng `builder`) → toàn màn.
class ProductSubrouteScope extends InheritedWidget {
  const ProductSubrouteScope({
    super.key,
    required this.isDialog,
    required this.maxWidth,
    required super.child,
  });

  final bool isDialog;
  final double maxWidth;

  static ProductSubrouteScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ProductSubrouteScope>();

  @override
  bool updateShouldNotify(ProductSubrouteScope old) =>
      old.isDialog != isDialog || old.maxWidth != maxWidth;
}

/// Một lớp cho cả hai khổ: `Page.canUpdate` so `runtimeType`, đổi lớp theo bề ngang
/// sẽ thay route và mất State khi kéo cửa sổ.
class ProductSubroutePage<T> extends Page<T> {
  const ProductSubroutePage({
    required LocalKey super.key,
    required this.maxWidth,
    required this.child,
    this.hideWhenCovered = false,
  });

  final double maxWidth;

  /// Web: khi một route khác (không phải đáy) chồng lên, ẩn hộp **và nền mờ** của trang này
  /// (State còn giữ) để chỉ còn một nền mờ — SP-13 chồng lên SP-12.
  final bool hideWhenCovered;
  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => _ProductSubrouteRoute<T>(this);
}

class _ProductSubrouteRoute<T> extends PageRoute<T> {
  _ProductSubrouteRoute(ProductSubroutePage<T> page) : super(settings: page);

  /// Giữ State của màn con khi khung chuyển cảnh đổi giữa hộp thoại và toàn màn.
  final _bodyKey = GlobalKey();

  ProductSubroutePage<T> get _page => settings as ProductSubroutePage<T>;

  bool get _wide => navigator != null && isWideLayout(navigator!.context);

  @override
  bool get opaque => false;

  @override
  bool get maintainState => true;

  @override
  bool get barrierDismissible => false;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration =>
      _wide ? const Duration(milliseconds: 150) : const Duration(milliseconds: 300);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final wide = isWideLayout(context);
    final colors = context.vColors;
    final dismiss = <Type, Action<Intent>>{
      DismissIntent: CallbackAction<DismissIntent>(onInvoke: (_) => navigator?.maybePop()),
    };
    return KeyedSubtree(
      key: _bodyKey,
      child: Shortcuts(
        shortcuts: const {SingleActivator(LogicalKeyboardKey.escape): DismissIntent()},
        child: Actions(
          actions: dismiss,
          child: Focus(
            autofocus: true,
            // Messenger + Scaffold riêng: toast của màn con hiện trên hộp thoại, không chìm dưới nền mờ.
            // Cùng một hình cây ở cả hai khổ.
            child: ScaffoldMessenger(
              child: Scaffold(
                backgroundColor: Colors.transparent,
                resizeToAvoidBottomInset: false,
                // `Scaffold` có action `DismissIntent` riêng (đóng drawer, tắt khi không có drawer) nằm
                // giữa ô đang focus và `Actions` ở trên ⇒ Esc từ ô nhập / nút ⋮ dừng ở đó. Đặt lại
                // action đóng ngay dưới `Scaffold` (T2-F4 review R4, `esc_closes_menu_not_dialog`).
                body: Actions(
                  actions: dismiss,
                  child: _CoverAware(
                    hideWhenCovered: wide && _page.hideWhenCovered,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: wide ? () => navigator?.maybePop() : null,
                          child: ColoredBox(
                            color: wide
                                ? VColors.neutral900.withValues(alpha: 0.48) // overlay-black-48
                                : colors.background,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: wide ? VSpacing.space4 : 0),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: wide
                                  ? BoxConstraints(
                                      minWidth: 0,
                                      maxWidth: _page.maxWidth,
                                      maxHeight:
                                          MediaQuery.sizeOf(context).height * 0.85, // t2.css:189
                                    )
                                  : BoxConstraints.tight(MediaQuery.sizeOf(context)),
                              child: ProductSubrouteScope(
                                isDialog: wide,
                                maxWidth: _page.maxWidth,
                                child: _page.child,
                              ),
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
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (isWideLayout(context)) return FadeTransition(opacity: animation, child: child);
    // Giữ chuyển cảnh (và vuốt quay lại trên iOS) như MaterialPage.
    return Theme.of(
      context,
    ).pageTransitionsTheme.buildTransitions<T>(this, context, animation, secondaryAnimation, child);
  }
}

/// Ẩn thân (giữ State) khi route này không còn là route trên cùng.
class _CoverAware extends StatelessWidget {
  const _CoverAware({required this.hideWhenCovered, required this.child});

  final bool hideWhenCovered;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!hideWhenCovered) return child;
    final isCurrent = ModalRoute.of(context)?.isCurrent ?? true;
    return Visibility(
      visible: isCurrent,
      maintainState: true,
      maintainAnimation: true,
      child: child,
    );
  }
}
