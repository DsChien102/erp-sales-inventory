import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Một cơ chế tải lại cho PCC: gọi [onReturned] khi đường dẫn trên cùng quay về
/// [basePath] từ một màn con của sản phẩm — kể cả khi quay bằng Back trình duyệt.
///
/// Lịch sử thay đổi chỉ xem nên không tải lại; đóng PCC `/view` về PCC của khu
/// cũng không tính.
class ProductSubrouteReturnListener extends StatefulWidget {
  const ProductSubrouteReturnListener({
    super.key,
    required this.productId,
    required this.basePath,
    required this.onReturned,
    required this.child,
  });

  final String productId;
  final String basePath;
  final VoidCallback onReturned;
  final Widget child;

  @override
  State<ProductSubrouteReturnListener> createState() => _ProductSubrouteReturnListenerState();
}

class _ProductSubrouteReturnListenerState extends State<ProductSubrouteReturnListener> {
  GoRouterDelegate? _delegate;
  String? _previous;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final delegate = GoRouter.maybeOf(context)?.routerDelegate;
    if (delegate == _delegate) return;
    _delegate?.removeListener(_onRouteChanged);
    _delegate = delegate?..addListener(_onRouteChanged);
    _previous = _currentPath();
  }

  @override
  void dispose() {
    _delegate?.removeListener(_onRouteChanged);
    super.dispose();
  }

  String? _currentPath() {
    final configuration = _delegate?.currentConfiguration;
    if (configuration == null || configuration.isEmpty) return null;
    // `last` tính cả route đẩy bằng `push`; `uri` thì không.
    return configuration.last.matchedLocation;
  }

  void _onRouteChanged() {
    final current = _currentPath();
    final previous = _previous;
    if (current == null || current == previous) return;
    _previous = current;
    if (previous == null || current != widget.basePath) return;

    final prefix = '/products/items/${widget.productId}/';
    if (!previous.startsWith(prefix)) return;
    final rest = previous.substring(prefix.length);
    if (rest == 'view' || rest == 'change-history' || rest == 'view/change-history') return;
    widget.onReturned();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
