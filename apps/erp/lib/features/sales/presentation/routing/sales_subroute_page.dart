// Chép từ PricingSubroutePage (T4, bản working tree 2026-12-13). Gom về core/ sau.
import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../logic/sales_order_list_view.dart';

/// Cho màn con biết đang đứng trong hộp thoại (web >= 1024) hay toàn màn.
class SalesSubrouteScope extends InheritedWidget {
  const SalesSubrouteScope({
    super.key,
    required this.isDialog,
    required this.maxWidth,
    required super.child,
  });

  final bool isDialog;
  final double maxWidth;

  static SalesSubrouteScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SalesSubrouteScope>();

  @override
  bool updateShouldNotify(SalesSubrouteScope old) =>
      old.isDialog != isDialog || old.maxWidth != maxWidth;
}

/// Một lớp cho cả hai khổ: `Page.canUpdate` so `runtimeType`, đổi lớp theo bề ngang
/// sẽ thay route và mất State khi kéo cửa sổ.
class SalesSubroutePage<T> extends Page<T> {
  const SalesSubroutePage({
    required LocalKey super.key,
    super.name,
    super.arguments,
    required this.maxWidth,
    required this.child,
    this.maxHeightFactor = 0.92, // t5.css:1300
    this.radius = VRadius.card,
    this.shadow,
    this.onDismiss,
  });

  final double maxWidth;
  final double maxHeightFactor;
  final Widget child;
  final double radius;
  final List<BoxShadow>? shadow;
  final VoidCallback? onDismiss;

  @override
  Route<T> createRoute(BuildContext context) => _SalesSubrouteRoute<T>(this);
}

class _SalesSubrouteRoute<T> extends PageRoute<T> {
  _SalesSubrouteRoute(SalesSubroutePage<T> page) : super(settings: page);

  final _bodyKey = GlobalKey();
  final _stackKey = GlobalKey();

  SalesSubroutePage<T> get _page => settings as SalesSubroutePage<T>;

  bool get _wide =>
      navigator != null &&
      ordersUseWebLayout(MediaQuery.sizeOf(navigator!.context));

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
    final wide = ordersUseWebLayout(MediaQuery.sizeOf(context));
    final colors = context.vColors;
    final dismissAction = _page.onDismiss ?? () => navigator?.maybePop();
    final dismiss = <Type, Action<Intent>>{
      DismissIntent: CallbackAction<DismissIntent>(
        onInvoke: (_) {
          dismissAction();
          return null;
        },
      ),
    };
    return KeyedSubtree(
      key: _bodyKey,
      child: Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
        },
        child: Actions(
          actions: dismiss,
          child: Focus(
            autofocus: true,
            // Messenger + Scaffold riêng: toast của hộp nổi trên nền mờ.
            child: ScaffoldMessenger(
              child: Scaffold(
                backgroundColor: Colors.transparent,
                resizeToAvoidBottomInset: false,
                body: Actions(
                  actions: dismiss,
                  child: Stack(
                    key: _stackKey,
                    fit: StackFit.expand,
                    children: [
                      GestureDetector(
                        key: wide ? const Key('sales_subroute_scrim') : null,
                        behavior: HitTestBehavior.opaque,
                        onTap: wide ? dismissAction : null,
                        child: ColoredBox(
                          color: wide
                              ? VColors.neutral900.withValues(alpha: 0.48)
                              : colors.background,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(wide ? VSpacing.space4 : 0),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: wide
                                ? BoxConstraints(
                                    minWidth: 0,
                                    maxWidth: _page.maxWidth,
                                    // `.t5d { max-height: 92% }` tính trên cả
                                    // cửa sổ (t5.css:1300), không trừ lề.
                                    maxHeight:
                                        MediaQuery.sizeOf(context).height *
                                            _page.maxHeightFactor,
                                  )
                                : BoxConstraints.tight(
                                    MediaQuery.sizeOf(context),
                                  ),
                            child: SalesSubrouteScope(
                              isDialog: wide,
                              maxWidth: _page.maxWidth,
                              child: wide && _page.shadow != null
                                  ? DecoratedBox(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          _page.radius,
                                        ),
                                        boxShadow: _page.shadow,
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          _page.radius,
                                        ),
                                        child: _page.child,
                                      ),
                                    )
                                  : _page.child,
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
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (ordersUseWebLayout(MediaQuery.sizeOf(context))) {
      return FadeTransition(opacity: animation, child: child);
    }
    return Theme.of(context).pageTransitionsTheme.buildTransitions<T>(
      this,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}
