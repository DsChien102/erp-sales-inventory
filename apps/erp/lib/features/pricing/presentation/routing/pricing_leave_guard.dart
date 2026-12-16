// Chép từ ProductLeaveGuard (T2). Gom về core/ sau — PLAN 10-8 Theme 4.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Cầu nối cho `GoRoute.onExit` (Back trình duyệt = `router.go(...)`, không qua `PopScope`):
/// màn đang mở đăng ký hàm hỏi "Rời khỏi màn hình?"; `onExit` gọi hàm đó.
/// Một màn có hỏi khi rời mở một lúc.
abstract final class PricingLeaveGuard {
  static Future<bool> Function()? _confirm;

  static void register(Future<bool> Function() confirm) => _confirm = confirm;

  /// Chỉ gỡ nếu [confirm] vẫn là hàm đang giữ (tránh gỡ nhầm hàm của màn mới).
  static void unregister(Future<bool> Function() confirm) {
    if (_confirm == confirm) _confirm = null;
  }

  static FutureOr<bool> onExit(BuildContext context, GoRouterState state) =>
      _confirm?.call() ?? true;
}
