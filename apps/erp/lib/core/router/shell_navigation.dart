import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Mở route nằm trong khung cửa hàng. Trang gọi ở ngoài khung thì `push` làm
/// go_router nhân bản khung (màn đỏ) ⇒ dùng `go`.
/// Trong khung: chờ tới khi trang mở ra được pop (nơi gọi còn tải lại dữ liệu sau đó).
/// Ngoài khung: xong ngay.
Future<void> openShellLocation(
  BuildContext context,
  String location, {
  Object? extra,
}) async {
  if (StatefulNavigationShell.maybeOf(context) != null) {
    await context.push(location, extra: extra);
  } else {
    context.go(location, extra: extra);
  }
}
