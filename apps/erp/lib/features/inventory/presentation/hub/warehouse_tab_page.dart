import 'package:flutter/material.dart';

import '../../logic/hub/warehouse_layout.dart';

/// Page cho route gốc của các tab Kho đã chuyển khung web (Q2).
/// Khổ rộng: không hiệu ứng chuyển trang (duration = 0).
/// Khổ hẹp: transition 300ms mặc định của Theme.
class WarehouseTabPage<T> extends Page<T> {
  const WarehouseTabPage({
    required LocalKey super.key,
    super.name,
    super.arguments,
    super.restorationId,
    required this.child,
  });

  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => _WarehouseTabPageRoute<T>(this);
}

class _WarehouseTabPageRoute<T> extends PageRoute<T> {
  _WarehouseTabPageRoute(WarehouseTabPage<T> page) : super(settings: page);

  WarehouseTabPage<T> get _page => settings as WarehouseTabPage<T>;

  bool get _isWide {
    final nav = navigator;
    if (nav == null) return false;
    return warehouseUsesWebLayout(MediaQuery.sizeOf(nav.context));
  }

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration =>
      _isWide ? Duration.zero : const Duration(milliseconds: 300);

  @override
  Duration get reverseTransitionDuration =>
      _isWide ? Duration.zero : const Duration(milliseconds: 300);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) =>
      _page.child;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (_isWide) return child;
    return Theme.of(context).pageTransitionsTheme.buildTransitions<T>(
          this,
          context,
          animation,
          secondaryAnimation,
          child,
        );
  }
}
