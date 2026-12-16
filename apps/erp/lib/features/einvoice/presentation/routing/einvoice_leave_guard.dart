import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Cầu nối cho `GoRoute.onExit` (Back trình duyệt / đổi mục web = `router.go(...)`,
/// không qua `PopScope`). Theo khuôn `ProductLeaveGuard` (T2-F6).
abstract final class EInvoiceLeaveGuard {
  static Future<bool> Function()? _confirm;

  static void register(Future<bool> Function() confirm) => _confirm = confirm;

  /// Chỉ gỡ nếu [confirm] vẫn là hàm đang giữ.
  static void unregister(Future<bool> Function() confirm) {
    if (_confirm == confirm) _confirm = null;
  }

  static FutureOr<bool> onExit(BuildContext context, GoRouterState state) =>
      _confirm?.call() ?? true;
}
