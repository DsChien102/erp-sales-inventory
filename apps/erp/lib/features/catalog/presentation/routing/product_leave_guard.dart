import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Cầu nối cho `GoRoute.onExit` (Back trình duyệt = `router.go(...)`, không qua `PopScope`):
/// màn đang mở đăng ký hàm hỏi "Thoát mà không lưu?"; `onExit` gọi hàm đó.
/// Một màn có hỏi khi rời mở một lúc.
abstract final class ProductLeaveGuard {
  static Future<bool> Function()? _confirm;

  static void register(Future<bool> Function() confirm) => _confirm = confirm;

  /// Chỉ gỡ nếu [confirm] vẫn là hàm đang giữ (tránh gỡ nhầm hàm của màn mới).
  static void unregister(Future<bool> Function() confirm) {
    if (_confirm == confirm) _confirm = null;
  }

  static FutureOr<bool> onExit(BuildContext context, GoRouterState state) =>
      _confirm?.call() ?? true;
}
