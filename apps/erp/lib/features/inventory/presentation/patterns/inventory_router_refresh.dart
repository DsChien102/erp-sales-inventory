import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Tải lại dữ liệu tab khi ngăn xếp route thay đổi (vd. mở hoặc đóng hộp subroute) (Q2, B5).
mixin InventoryRouterRefresh<T extends StatefulWidget> on State<T> {
  GoRouterDelegate? _routerDelegate;
  Uri? _lastUri;

  void onRouteStackChanged();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final delegate = GoRouter.maybeOf(context)?.routerDelegate;
    if (delegate != _routerDelegate) {
      _routerDelegate?.removeListener(_handleRouterChanged);
      _routerDelegate = delegate;
      _lastUri = delegate?.currentConfiguration.uri;
      delegate?.addListener(_handleRouterChanged);
    }
  }

  void _handleRouterChanged() {
    if (!mounted) return;
    final currentUri = _routerDelegate?.currentConfiguration.uri;
    if (currentUri != _lastUri) {
      _lastUri = currentUri;
      onRouteStackChanged();
    }
  }

  @override
  void dispose() {
    _routerDelegate?.removeListener(_handleRouterChanged);
    super.dispose();
  }
}
