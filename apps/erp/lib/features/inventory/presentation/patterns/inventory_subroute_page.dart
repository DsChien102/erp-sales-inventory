// Chép từ SalesSubroutePage (T5) — gom về core/ sau.
import 'dart:math' as math;

import 'package:c45_design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../logic/hub/warehouse_layout.dart';

/// Bóng hộp thoại e4 (`--c45-v2-elevation-e4`, `specs/prototype/shared/tokens.css:146`).
const List<BoxShadow> kInventoryDialogShadow = [
  BoxShadow(
    offset: Offset(0, 24),
    blurRadius: 56,
    color: Color(0x330E1116), // tokens.css:146
  ),
];

/// Cho màn con biết đang đứng trong hộp thoại (web >= 1024) hay toàn màn.
class InventorySubrouteScope extends InheritedWidget {
  const InventorySubrouteScope({
    super.key,
    required this.isDialog,
    required this.maxWidth,
    required super.child,
  });

  final bool isDialog;
  final double maxWidth;

  static InventorySubrouteScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<InventorySubrouteScope>();

  @override
  bool updateShouldNotify(InventorySubrouteScope old) =>
      old.isDialog != isDialog || old.maxWidth != maxWidth;
}

/// Một lớp cho cả hai khổ: `Page.canUpdate` so `runtimeType`, đổi lớp theo bề ngang
/// sẽ thay route và mất State khi kéo cửa sổ.
///
/// Ở khổ rộng (>= 1024), route vẫn nằm trong navigator của `StoreShell` nhưng
/// hộp + nền chắn được vẽ vào Overlay gốc bằng `OverlayPortal.targetsRootOverlay`
/// (Q1 — tránh lỗi `keyReservation.contains(key)` của go_router 17.5.0 khi `push`
/// route con trong cùng `ShellRoute`).
class InventorySubroutePage<T> extends Page<T> {
  const InventorySubroutePage({
    required LocalKey super.key,
    super.name,
    super.arguments,
    required this.maxWidth,
    required this.child,
    this.radius = 16,
    this.background,
    this.shadow,
    this.maxHeightInset = 48, // t7.css:673
    this.topInset,
    this.centerWithinBounds = false,
    this.onDismiss,
  });

  final double maxWidth;
  final Widget child;
  final double radius;
  final Color? background;
  final List<BoxShadow>? shadow;
  final double maxHeightInset;
  final double? topInset;
  final bool centerWithinBounds;
  final VoidCallback? onDismiss;

  @override
  Route<T> createRoute(BuildContext context) => _InventorySubrouteRoute<T>(this);
}

class _InventorySubrouteRoute<T> extends PageRoute<T> {
  _InventorySubrouteRoute(InventorySubroutePage<T> page) : super(settings: page);

  final _childKey = GlobalKey();
  final _portalController = OverlayPortalController();
  bool _nextRouteIsSubroute = false;

  InventorySubroutePage<T> get _page => settings as InventorySubroutePage<T>;

  bool get _wide =>
      navigator != null &&
      warehouseUsesWebLayout(MediaQuery.sizeOf(navigator!.context));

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
  void install() {
    super.install();
    _portalController.show();
  }

  @override
  void didChangeNext(Route<dynamic>? nextRoute) {
    super.didChangeNext(nextRoute);
    _nextRouteIsSubroute = nextRoute?.settings is InventorySubroutePage;
    changedInternalState();
  }

  @override
  void didPopNext(Route<dynamic> nextRoute) {
    super.didPopNext(nextRoute);
    _nextRouteIsSubroute = false;
    changedInternalState();
  }

  Widget _wrapDismissAndMessenger({
    required BuildContext context,
    required Widget child,
  }) {
    final dismissAction = _page.onDismiss ?? () => navigator?.maybePop();
    final dismiss = <Type, Action<Intent>>{
      DismissIntent: CallbackAction<DismissIntent>(
        onInvoke: (_) {
          dismissAction();
          return null;
        },
      ),
    };
    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
      },
      child: Actions(
        actions: dismiss,
        child: Focus(
          autofocus: true,
          // Messenger riêng: toast của hộp nổi trong phạm vi hộp.
          child: ScaffoldMessenger(
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final wide = warehouseUsesWebLayout(MediaQuery.sizeOf(context));
    final colors = context.vColors;
    final bg = _page.background ?? colors.background;
    final keyedChild = KeyedSubtree(
      key: _childKey,
      child: _page.child,
    );

    if (!wide) {
      return ColoredBox(
        color: bg,
        child: _wrapDismissAndMessenger(
          context: context,
          child: InventorySubrouteScope(
            isDialog: false,
            maxWidth: _page.maxWidth,
            child: keyedChild,
          ),
        ),
      );
    }

    final dismissAction = _page.onDismiss ?? () => navigator?.maybePop();
    final effectiveShadow = _page.shadow ?? kInventoryDialogShadow;

    return OverlayPortal.targetsRootOverlay(
      controller: _portalController,
      overlayChildBuilder: (overlayCtx) {
        final screenHeight = MediaQuery.sizeOf(overlayCtx).height;
        final insetTop = _page.topInset;
        final maxHeight = insetTop != null
            ? (_page.centerWithinBounds
                ? math.max(0.0, screenHeight - insetTop - 16)
                : math.max(0.0, screenHeight - insetTop - 32)) // t7.css:1305
            : math.max(0.0, screenHeight - _page.maxHeightInset);
        final showBox = isCurrent || (_nextRouteIsSubroute && wide);
        final dialogBox = ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 0,
            maxWidth: _page.maxWidth,
            maxHeight: maxHeight,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_page.radius),
              boxShadow: effectiveShadow,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_page.radius),
              child: Material(
                color: bg,
                child: InventorySubrouteScope(
                  isDialog: true,
                  maxWidth: _page.maxWidth,
                  child: keyedChild,
                ),
              ),
            ),
          ),
        );
        return FadeTransition(
          opacity: animation,
          child: Visibility(
            visible: showBox,
            maintainState: true,
            child: IgnorePointer(
              ignoring: !isCurrent,
              child: ExcludeFocus(
                excluding: !isCurrent,
                child: _wrapDismissAndMessenger(
                  context: overlayCtx,
                  // Overlay riêng của hộp: nội dung hộp vẽ ở Overlay gốc nhưng thuộc cây của
                  // navigator con, nên tooltip / menu trong hộp sẽ bám nhầm Overlay của
                  // navigator đó (assert `node.depth > theater.depth`) và bị hộp che.
                  child: Overlay.wrap(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        GestureDetector(
                          key: const Key('inventory_subroute_scrim'),
                          behavior: HitTestBehavior.opaque,
                          onTap: dismissAction,
                          child: ColoredBox(
                            color: VColors.neutral900.withValues(alpha: 0.48),
                          ),
                        ),
                        if (insetTop != null && _page.centerWithinBounds)
                          Padding(
                            padding: EdgeInsets.fromLTRB(16, insetTop, 16, 16), // shared/shell.css:112 + t7.css:1305
                            child: Center(child: dialogBox),
                          )
                        else if (insetTop != null)
                          Align(
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: EdgeInsets.only(top: insetTop),
                              child: dialogBox,
                            ),
                          )
                        else
                          Center(child: dialogBox),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: const SizedBox.shrink(),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (warehouseUsesWebLayout(MediaQuery.sizeOf(context))) {
      return child;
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
